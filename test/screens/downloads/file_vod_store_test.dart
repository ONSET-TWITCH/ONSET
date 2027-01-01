import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/screens/downloads/stores/file_vod_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';
import 'package:onset/services/audio_focus.dart';
import 'package:onset/services/background_audio.dart';

import '../../helpers/fake_clip_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const media = MethodChannel('onset/background-audio-test');
  const focus = MethodChannel('onset/audio-focus-test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late File file;
  late FakeClipBackend backend;
  late List<MethodCall> calls;

  setUp(() {
    final folder = Directory.systemTemp.createTempSync('file_vod');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/video.ts')..writeAsBytesSync([1]);
    backend = FakeClipBackend();
    calls = [];
    for (final channel in [media, focus]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return channel == focus ? true : null;
      });
    }
  });

  FileVodStore open({
    String? path,
    Duration startAt = Duration.zero,
    Duration errorGrace = const Duration(milliseconds: 20),
  }) {
    final store = FileVodStore(
      path: path ?? file.path,
      duration: const Duration(hours: 1),
      settingsStore: SettingsStore.fromJson({})..backgroundAudio = true,
      startAt: startAt,
      mediaTitle: 'Streamer',
      mediaSubtitle: 'Morning stream',
      backend: backend,
      backgroundAudio: BackgroundAudio(channel: media, supported: true),
      audioFocus: AudioFocus(channel: focus, supported: true),
      errorGrace: errorGrace,
    );
    addTearDown(store.dispose);
    return store;
  }

  Future<void> android(String channel, String method, Object arguments) =>
      messenger.handlePlatformMessage(
        channel,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, arguments),
        ),
        null,
      );

  test(
    'opens the file where the viewer left it, with its known length',
    () async {
      final store = open(startAt: const Duration(minutes: 10));
      await store.ready;

      expect(backend.opened.single, (
        url: file.path,
        start: const Duration(minutes: 10),
        play: true,
      ));
      backend.durationController.add(const Duration(hours: 9));
      expect(store.duration, const Duration(hours: 1));

      backend.playingController.add(true);
      backend.positionController.add(Duration.zero);
      expect(store.position, const Duration(minutes: 10));
      backend.positionController.add(const Duration(minutes: 11));
      expect(store.positionSeconds, 660);
      expect(await store.currentPositionForSave(), const Duration(minutes: 11));
    },
  );

  test('a file that is gone says so', () async {
    final store = open(path: '${file.path}.gone');
    await store.ready;

    expect(store.status, VodPlaybackStatus.problem);
    expect(store.problem, VodPlaybackProblem.notFound);
    expect(backend.opened, isEmpty);
  });

  test(
    'an unreadable file says so; an error it plays through does not',
    () async {
      final store = open();
      await store.ready;
      backend.playingController.add(true);
      backend.positionController.add(const Duration(seconds: 1));
      backend.errorController.add('bad packet');
      backend.positionController.add(const Duration(seconds: 2));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(store.problem, isNull);

      backend.errorController.add('no video');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(store.problem, VodPlaybackProblem.unknown);
    },
  );

  test(
    'an index the player cannot read falls back on the file itself',
    () async {
      final index = File(file.path.replaceFirst('.ts', '.m3u8'))
        ..writeAsStringSync('#EXTM3U');
      final store = open(path: index.path, startAt: const Duration(minutes: 5));
      await store.ready;
      backend.playingController.add(true);
      backend.errorController.add('no such format');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(store.problem, isNull);
      expect(
        [for (final o in backend.opened) (o.url, o.start)],
        [
          (index.path, const Duration(minutes: 5)),
          (file.path, const Duration(minutes: 5)),
        ],
      );
    },
  );

  test(
    'an fMP4 whose clock does not start at zero reads as if it did',
    () async {
      final mp4 = File(file.path.replaceFirst('.ts', '.mp4'))
        ..writeAsBytesSync([1]);
      final store = open(path: mp4.path, startAt: const Duration(minutes: 5));
      await store.ready;
      expect(backend.opened.single.start, Duration.zero);

      backend.playingController.add(true);
      backend.positionController
        ..add(Duration.zero)
        ..add(const Duration(seconds: 66));
      expect(backend.calls.last, 'seek 366000');
      expect(store.position, const Duration(minutes: 5));

      backend.positionController.add(const Duration(seconds: 367));
      expect(store.position, const Duration(seconds: 301));
      store.seekTo(const Duration(seconds: 10));
      expect(backend.calls.last, 'seek 76000');
    },
  );

  test('plays, seeks, changes speed, and starts over at the end', () async {
    final store = open();
    await store.ready;
    backend.playingController.add(true);
    expect(store.status, VodPlaybackStatus.playing);

    store
      ..seekTo(const Duration(hours: 5))
      ..setPlaybackRate(1.5);
    expect(store.position, const Duration(minutes: 59, seconds: 59));
    expect(backend.calls, containsAll(['seek 3599000', 'rate 1.5']));

    backend.playingController.add(false);
    backend.completedController.add(true);
    expect(store.ended, isTrue);
    store.play();
    expect(store.position, Duration.zero);
    expect(backend.calls.last, 'play');
  });

  test('keeps the sound in the background like the other videos', () async {
    final store = open();
    await store.ready;
    backend.playingController.add(true);
    await pumpEventQueue();

    final show = calls.firstWhere((call) => call.method == 'show');
    expect((show.arguments as Map)['title'], 'Streamer');
    expect(calls.map((call) => call.method), contains('request'));

    await android(media.name, 'command', {'action': 'pause'});
    expect(backend.calls.last, 'pause');
    backend.playingController.add(false);
    await android(media.name, 'command', {'action': 'play'});
    expect(backend.calls.last, 'play');
    backend.playingController.add(true);

    await android(focus.name, 'change', {'state': 'lossTransient'});
    expect(backend.calls.last, 'pause');
    backend.playingController.add(false);
    await android(focus.name, 'change', {'state': 'gain'});
    expect(backend.calls.last, 'play');
  });

  test('stays silent under another player', () async {
    final store = open()..setFocused(false);
    await store.ready;
    expect(backend.opened.single.play, isFalse);
    backend.playingController.add(true);
    expect(backend.calls.last, 'pause');
  });

  test('hides its controls after a while, not when paused', () {
    fakeAsync((async) {
      final store = open();
      backend.playingController.add(true);
      async.elapse(const Duration(seconds: 6));
      expect(store.overlayVisible, isFalse);
      backend.playingController.add(false);
      async.elapse(const Duration(seconds: 6));
      expect(store.overlayVisible, isTrue);
    });
  });
}
