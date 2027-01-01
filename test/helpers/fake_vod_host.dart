import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';

import '../fixtures/vod_playlists.dart';

class MockVods extends Mock implements TwitchVodService {}

class FakeVodHost implements HttpClientAdapter {
  FakeVodHost({this.playlist = vodMediaPlaylist});

  String playlist;
  String master = vodMasterPlaylist;

  final asked = <String>[];
  final usherUrls = <({bool fresh, bool anonymous, bool own})>[];
  var running = 0;
  var mostAtOnce = 0;

  FutureOr<ResponseBody?> Function(String name)? onPart;
  FutureOr<ResponseBody?> Function()? onMaster;

  final vods = MockVods();

  late final service = VodDownloadService(
    Dio()..httpClientAdapter = this,
    vods,
  );

  void answerUsher() {
    when(
      () => vods.getVodUsherUrl(
        vodId: any(named: 'vodId'),
        forceFreshToken: any(named: 'forceFreshToken'),
        anonymous: any(named: 'anonymous'),
        ownAccessOnly: any(named: 'ownAccessOnly'),
      ),
    ).thenAnswer((call) async {
      usherUrls.add((
        fresh: call.namedArguments[#forceFreshToken] as bool,
        anonymous: call.namedArguments[#anonymous] as bool,
        own: call.namedArguments[#ownAccessOnly] as bool,
      ));
      return 'https://usher.ttvnw.net/vod/1.m3u8?token=secret';
    });
  }

  static List<int> bytesOf(String name) => utf8.encode('<$name>' * 40);

  static ResponseBody status(int code) => ResponseBody.fromString('', code);

  static ResponseBody ok(List<int> bytes) => ResponseBody(
    Stream.fromIterable([
      Uint8List.fromList(bytes.sublist(0, bytes.length ~/ 2)),
      Uint8List.fromList(bytes.sublist(bytes.length ~/ 2)),
    ]),
    200,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    if (uri.host == 'usher.ttvnw.net') {
      return await onMaster?.call() ?? ok(utf8.encode(master));
    }
    final name = uri.pathSegments.last;
    if (name.endsWith('.m3u8')) return ok(utf8.encode(playlist));
    if (name.endsWith('.jpg')) return ok([1, 2, 3]);
    asked.add(name);
    running++;
    if (running > mostAtOnce) mostAtOnce = running;
    try {
      final special = await onPart?.call(name);
      if (special != null) return special;
      await Future<void>.delayed(
        Duration(milliseconds: asked.length.isEven ? 1 : 6),
      );
      return ok(bytesOf(name));
    } finally {
      running--;
    }
  }

  @override
  void close({bool force = false}) {}
}

Future<List<int>> joined(Iterable<String> names) async => [
  for (final name in names) ...FakeVodHost.bytesOf(name),
];

FileSystemException diskFull() => const FileSystemException(
  'writeFrom failed',
  '',
  OSError('No space left on device', 28),
);
