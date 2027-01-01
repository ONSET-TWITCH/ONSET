import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/network_metering.dart';

import '../../fixtures/vod_playlists.dart';
import '../../helpers/fake_vod_host.dart';

class FakeMetering implements NetworkMetering {
  bool? metered = false;
  final events = StreamController<bool?>.broadcast(sync: true);

  void become(bool? value) {
    metered = value;
    events.add(value);
  }

  @override
  Future<bool?> isMetered() async => metered;

  @override
  Stream<bool?> changes() => events.stream;
}

class FullDiskService extends VodDownloadService {
  FullDiskService(FakeVodHost host)
    : super(Dio()..httpClientAdapter = host, host.vods);

  @override
  Future<void> save(
    Uri url,
    File file, {
    CancelToken? cancel,
    void Function(int bytes)? onBytes,
  }) {
    if (file.path.endsWith('part-1')) throw diskFull();
    return super.save(url, file, cancel: cancel, onBytes: onBytes);
  }
}

Vod _vod(String id) => Vod(
  id: id,
  title: 'Video $id',
  lengthSeconds: 57,
  createdAt: DateTime.utc(2026, 12, 20),
  viewCount: 5,
  ownerId: '42',
  ownerLogin: 'streamer',
  ownerDisplayName: 'Streamer',
  previewThumbnailUrl: 'https://static-cdn.jtvnw.net/$id.jpg',
  gameId: '509658',
  gameName: 'Just Chatting',
  type: VodType.archive,
);

const _low = HlsVariant(name: '160p', url: 'x', bandwidth: 290828);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('onset/downloads');

  late Directory storage;
  late FakeVodHost host;
  late FakeMetering metering;
  late SettingsStore settings;
  late List<MethodCall> notices;

  setUp(() async {
    storage = await Directory.systemTemp.createTemp('vod_downloads');
    addTearDown(() => storage.delete(recursive: true));
    host = FakeVodHost()..answerUsher();
    metering = FakeMetering();
    settings = SettingsStore.fromJson({});
    notices = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      notices.add(call);
      return null;
    });
  });

  VodDownloadsStore open({
    VodDownloadService? service,
    List<Duration> retryDelays = const [Duration.zero, Duration.zero],
  }) => VodDownloadsStore(
    service: service ?? host.service,
    settings: settings,
    storage: () async => storage,
    metering: metering,
    retryDelays: retryDelays,
  );

  Future<void> until(bool Function() done) async {
    for (var i = 0; !done() && i < 500; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue, reason: 'waited too long');
  }

  VodDownload of(VodDownloadsStore store, String id) => store.find(id)!.value;

  File videoOf(VodDownloadsStore store, VodDownload download) =>
      File('${File(store.videoPath(download)).parent.path}/video.ts');

  Future<Completer<void>> holdAt(String part) async {
    final gate = Completer<void>();
    host.onPart = (name) async {
      if (name == part) await gate.future;
      return null;
    };
    return gate;
  }

  test('downloads one at a time, the others wait their turn', () async {
    final gate = Completer<void>();
    host.onPart = (name) async {
      if (!gate.isCompleted) await gate.future;
      return null;
    };
    final store = open();
    await store.add(_vod('1'), _low);
    await store.add(_vod('2'), _low);
    await store.add(_vod('1'), _low);
    await until(() => host.asked.isNotEmpty);

    expect(store.items, hasLength(2));
    expect(of(store, '1').state, VodDownloadState.downloading);
    expect(of(store, '2').state, VodDownloadState.queued);

    gate.complete();
    await until(() => store.items.every((item) => item.value.done));
    for (final item in store.items) {
      expect(
        await videoOf(store, item.value).readAsBytes(),
        await joined(vodMediaParts),
      );
      expect(store.thumbnail(item.value).existsSync(), isTrue);
    }
    expect(store.usedBytes, 2 * (await joined(vodMediaParts)).length);
    await until(() => notices.isNotEmpty && notices.last.method == 'stop');
    expect(notices.first.method, 'start');
    expect(notices.first.arguments, {
      'title': 'Video 1',
      'text': '0%',
      'progress': 0,
      'channelLabel': 'Downloads',
      'cancelLabel': 'Cancel',
    });
    expect(notices.where((call) => call.method == 'start'), hasLength(1));
  });

  test('pauses, then goes on where it was', () async {
    final gate = await holdAt('4.ts');
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => host.asked.contains('4.ts'));
    store.pause(store.find('1')!);
    gate.complete();
    await until(() => notices.last.method == 'stop');

    final paused = of(store, '1');
    expect(paused.state, VodDownloadState.paused);
    expect(paused.parts, greaterThan(0));
    host.asked.clear();

    store.resume(store.find('1')!);
    await until(() => of(store, '1').done);
    expect(host.asked, isNot(contains('0.ts')));
    expect(
      await videoOf(store, of(store, '1')).readAsBytes(),
      await joined(vodMediaParts),
    );
  });

  test('a restart of the app resumes what was running', () async {
    await holdAt('4.ts');
    final before = open();
    await before.add(_vod('1'), _low);
    await until(() => host.asked.contains('4.ts'));
    await until(() => of(before, '1').parts > 0);
    final folder = File(before.videoPath(of(before, '1'))).parent;
    final copy = Directory('${storage.path}/later/vod_downloads')
      ..createSync(recursive: true);
    final moved = Directory(
      '${copy.path}/${folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty)}',
    )..createSync();
    for (final file in folder.listSync().whereType<File>()) {
      file.copySync('${moved.path}/${file.uri.pathSegments.last}');
    }
    before.pause(before.find('1')!);

    host
      ..asked.clear()
      ..onPart = null;
    final after = VodDownloadsStore(
      service: host.service,
      settings: settings,
      storage: () async => copy.parent,
      metering: metering,
    );
    await after.ready;
    await until(() => of(after, '1').done);

    expect(host.asked, isNot(contains('0.ts')));
    final download = of(after, '1');
    expect(
      await videoOf(after, download).readAsBytes(),
      await joined(vodMediaParts),
    );
    expect(download.vod.title, 'Video 1');
    expect(download.vod.ownerDisplayName, 'Streamer');
    expect(download.vod.gameName, 'Just Chatting');
    expect(download.vod.type, VodType.archive);
    expect(download.vod.lengthSeconds, 58);
  });

  test('what cannot be read back is dropped with its files', () async {
    final folder = Directory('${storage.path}/vod_downloads/1-1')
      ..createSync(recursive: true);
    File('${folder.path}/download.json').writeAsStringSync('{"half');
    File('${folder.path}/video.ts').writeAsBytesSync([1]);
    final store = open();
    await store.ready;

    expect(store.items, isEmpty);
    expect(folder.existsSync(), isFalse);
  });

  test('cancelling frees the space and lets the next one start', () async {
    final gate = await holdAt('4.ts');
    final store = open();
    await store.add(_vod('1'), _low);
    await store.add(_vod('2'), _low);
    await until(() => host.asked.contains('4.ts'));
    final folder = File(store.videoPath(of(store, '1'))).parent;

    final removed = store.remove(store.find('1')!);
    gate.complete();
    await removed;

    expect(store.find('1'), isNull);
    expect(folder.existsSync(), isFalse);
    await until(() => of(store, '2').done);
  });

  test('the notification cancels the download it shows', () async {
    final gate = await holdAt('0.ts');
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => host.asked.isNotEmpty);

    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall('cancel')),
      null,
    );
    gate.complete();

    await until(() => store.items.isEmpty);
  });

  test('waits for Wi-Fi unless mobile data is allowed', () async {
    metering.metered = true;
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => of(store, '1').state == VodDownloadState.waitingWifi);
    expect(host.usherUrls, isEmpty);

    metering.become(false);
    await until(() => of(store, '1').done);

    metering.metered = true;
    await store.add(_vod('2'), _low);
    await until(() => of(store, '2').state == VodDownloadState.waitingWifi);
    settings.downloadOnMobileData = true;
    await until(() => of(store, '2').done);
  });

  test('stops when the phone leaves Wi-Fi, goes on when it is back', () async {
    final gate = await holdAt('4.ts');
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => host.asked.contains('4.ts'));

    metering.become(true);
    gate.complete();
    await until(() => of(store, '1').state == VodDownloadState.waitingWifi);
    await until(() => notices.last.method == 'update');
    await until(
      () => (notices.last.arguments as Map)['text'] == 'Waiting for Wi-Fi',
    );
    expect((notices.last.arguments as Map)['waiting'], isTrue);
    expect(notices.map((call) => call.method), isNot(contains('stop')));

    metering.become(false);
    await until(() => of(store, '1').done);
    expect(
      await videoOf(store, of(store, '1')).readAsBytes(),
      await joined(vodMediaParts),
    );
  });

  test('paused while Twitch is slow to answer, it stays paused', () async {
    final gate = Completer<void>();
    host.onMaster = () async {
      await gate.future;
      return null;
    };
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => host.usherUrls.isNotEmpty);
    store.pause(store.find('1')!);
    metering.become(true);
    metering.become(false);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(of(store, '1').state, VodDownloadState.paused);
    expect(notices.last.method, 'stop');
    gate.complete();
  });

  test('removed while Twitch is slow to answer, it never comes back and the '
      'next one starts', () async {
    final gate = Completer<void>();
    var asked = 0;
    host.onMaster = () async {
      if (asked++ == 0) await gate.future;
      return null;
    };
    final store = open();
    await store.add(_vod('1'), _low);
    await store.add(_vod('2'), _low);
    await until(() => host.usherUrls.isNotEmpty);
    final folder = File(store.videoPath(of(store, '1'))).parent;
    final removed = store.remove(store.find('1')!);
    expect(File('${folder.path}/download.json').existsSync(), isFalse);
    await removed;
    expect(folder.existsSync(), isFalse);
    await until(() => of(store, '2').done);
    gate.complete();
  });

  test('pausing what waits for Wi-Fi takes the notification away', () async {
    final gate = await holdAt('4.ts');
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => host.asked.contains('4.ts'));
    metering.become(true);
    gate.complete();
    await until(
      () =>
          notices.last.method == 'update' &&
          (notices.last.arguments as Map)['waiting'] == true,
    );
    store.pause(store.find('1')!);
    await until(() => notices.last.method == 'stop');
  });

  test('a retry on mobile data waits for Wi-Fi instead', () async {
    host.onPart = (_) {
      metering.metered = true;
      throw const SocketException('left Wi-Fi');
    };
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => of(store, '1').state == VodDownloadState.waitingWifi);
    expect(host.usherUrls, hasLength(1));
  });

  test('asks for a new playlist when Twitch refuses a segment', () async {
    var refusals = 0;
    host.onPart = (name) => name == '3-muted.ts' && refusals++ == 0
        ? FakeVodHost.status(403)
        : null;
    final store = open();
    await store.add(_vod('1'), _low);
    await until(() => of(store, '1').done);

    expect(host.usherUrls.map((url) => url.fresh), [false, true]);
  });

  test(
    'gives up without a network, and tries again when the app is back',
    () async {
      host.onPart = (_) => throw const SocketException('offline');
      final store = open();
      await store.add(_vod('1'), _low);
      await until(() => of(store, '1').state == VodDownloadState.failed);
      expect(of(store, '1').problem, VodDownloadProblem.network);
      expect(host.usherUrls, hasLength(3));

      host.onPart = null;
      store.onAppResumed();
      await until(() => of(store, '1').done);
      expect(of(store, '1').problem, isNull);
    },
  );

  test('coming back to the app ends the pause before a retry', () async {
    host.onPart = (_) => throw const SocketException('offline');
    final store = open(retryDelays: const [Duration(hours: 1)]);
    await store.add(_vod('1'), _low);
    await until(() => of(store, '1').retrying);
    expect(of(store, '1').state, VodDownloadState.downloading);

    host.onPart = null;
    store.onAppResumed();
    await until(() => of(store, '1').done);
  });

  test('a full disk stops with a reason, not a crash', () async {
    final store = open(service: FullDiskService(host));
    await store.add(_vod('1'), _low);
    await until(() => of(store, '1').state == VodDownloadState.failed);

    expect(of(store, '1').problem, VodDownloadProblem.storageFull);
    expect(host.usherUrls, hasLength(1));
    final saved = File(
      '${File(store.videoPath(of(store, '1'))).parent.path}/download.json',
    ).readAsStringSync();
    expect((jsonDecode(saved) as Map)['problem'], 'storageFull');
    expect(saved, isNot(contains('token')));
  });

  test('nothing runs and nothing is written without a download', () async {
    final store = open();
    await store.ready;
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(metering.events.hasListener, isFalse);
    expect(storage.listSync(), isEmpty);
    expect(notices, isEmpty);
  });
}
