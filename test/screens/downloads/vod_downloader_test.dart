import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/base_api_client.dart' as api;
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/hls_media_playlist.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/vod_downloader.dart';

import '../../fixtures/vod_playlists.dart';
import '../../helpers/fake_vod_host.dart';

void main() {
  late Directory folder;
  late FakeVodHost host;
  late VodDownload state;
  late List<int> saved;
  late CancelToken cancel;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('vod_downloader');
    addTearDown(() => folder.delete(recursive: true));
    host = FakeVodHost()..answerUsher();
    cancel = CancelToken();
    saved = [];
    state = VodDownload(
      vod: Vod(
        id: '1000000001',
        title: 'Morning stream',
        lengthSeconds: 50,
        createdAt: DateTime.utc(2026, 12, 20),
        viewCount: 5,
        ownerId: '42',
        ownerLogin: 'streamer',
        ownerDisplayName: 'Streamer',
      ),
      quality: '160p',
      addedAt: 1,
    );
  });

  var receiving = 0;

  Future<void> run({bool fresh = false}) {
    receiving = 0;
    return VodDownloader(host.service).run(
      folder,
      current: () => state,
      save: (next) {
        state = next;
        saved.add(next.parts);
      },
      onBytes: (bytes) => receiving += bytes,
      cancel: cancel,
      fresh: fresh,
    );
  }

  File video() => File('${folder.path}/${state.fileName}');

  test('joins the segments in order, a few at a time, and cleans up', () async {
    await run();

    expect(await video().readAsBytes(), await joined(vodMediaParts));
    expect(state.parts, 6);
    expect(state.totalParts, 6);
    expect(state.bytes, await video().length());
    expect(state.vod.lengthSeconds, 58);
    expect(receiving, 0);
    expect(host.mostAtOnce, inInclusiveRange(2, 3));
    expect(folder.listSync(), hasLength(2));
    expect(host.usherUrls.single.own, isTrue);
  });

  test(
    'indexes the file so that each segment starts where it should',
    () async {
      await run();

      final index = await File('${folder.path}/video.m3u8').readAsLines();
      final parts = await readHlsParts(Stream.fromIterable(index)).toList();
      expect(index.first, '#EXTM3U');
      expect(index.last, '#EXT-X-ENDLIST');
      expect(
        index.where((line) => line == '#EXT-X-DISCONTINUITY'),
        hasLength(1),
      );
      expect(parts.last.discontinuity, isTrue);
      expect([for (final part in parts) part.uri], List.filled(6, 'video.ts'));
      expect(
        [for (final part in parts) part.seconds],
        [10, 10, 10, 10, 10, 7.5],
      );
      final bytes = await video().readAsBytes();
      var name = 0;
      for (final line in index.where(
        (l) => l.startsWith('#EXT-X-BYTERANGE:'),
      )) {
        final [size, at] = [
          for (final number in line.split(':').last.split('@'))
            int.parse(number),
        ];
        expect(
          bytes.sublist(at, at + size),
          FakeVodHost.bytesOf(vodMediaParts[name++]),
        );
      }
      expect(name, 6);
    },
  );

  test('fMP4 goes to an mp4 file, its init segment first', () async {
    host.playlist = vodMp4Playlist;
    await run();

    expect(state.fileName, 'video.mp4');
    expect(
      await video().readAsBytes(),
      await joined(['init-0.mp4', '0.mp4', '1.mp4', 'init-1.mp4', '2.mp4']),
    );
  });

  test(
    'goes on from the last whole segment, a half-written one dropped',
    () async {
      final indexFile = File('${folder.path}/video.m3u8');
      await run();
      final index = await indexFile.readAsString();
      final whole = await joined(vodMediaParts.take(2));
      final cut = 'video.ts'.allMatches(index).elementAt(1).end + 1;
      await File('${folder.path}/video.ts').writeAsBytes([...whole, 7, 7, 7]);
      await indexFile.writeAsString('${index.substring(0, cut)}#EXTI');
      state = state.copyWith(
        parts: 2,
        totalParts: 6,
        bytes: whole.length,
        indexBytes: cut,
      );
      host.asked.clear();

      await run();

      expect(host.asked, unorderedEquals(vodMediaParts.skip(2)));
      expect(await indexFile.readAsString(), index);
      expect(await video().readAsBytes(), await joined(vodMediaParts));
    },
  );

  test('a file shorter than what was noted starts over', () async {
    await File('${folder.path}/video.ts').writeAsBytes([1, 2]);
    state = state.copyWith(parts: 3, totalParts: 6, bytes: 5000);

    await run();

    expect(await video().readAsBytes(), await joined(vodMediaParts));
  });

  test(
    'a refused segment keeps what is done and asks for a new playlist',
    () async {
      host.onPart = (name) => name == '4.ts' ? FakeVodHost.status(403) : null;
      Object? error;
      try {
        await run();
      } catch (e) {
        error = e;
      }

      expect(error, isA<DioException>());
      expect(vodDownloadMayRetry(error!), isTrue);
      expect(vodDownloadProblemOf(error), VodDownloadProblem.unavailable);
      expect(state.parts, 4);
      expect(
        folder.listSync().whereType<File>().map((f) => f.path),
        hasLength(3),
      );

      host.onPart = null;
      await run(fresh: true);

      expect(host.usherUrls.last.fresh, isTrue);
      expect(await video().readAsBytes(), await joined(vodMediaParts));
    },
  );

  test('stops when cancelled, with whole segments only', () async {
    host.onPart = (name) {
      if (name == '3-muted.ts') cancel.cancel();
      return null;
    };
    await expectLater(run(), throwsA(isA<DioException>()));

    expect(state.parts, lessThan(6));
    expect(
      (await video().readAsBytes()).take(state.bytes),
      await joined(vodMediaParts.take(state.parts)),
    );
  });

  test('refuses a broadcast still recording', () async {
    host.playlist = vodMediaPlaylist.replaceFirst('#EXT-X-ENDLIST', '');

    await expectLater(run(), throwsA(isA<VodStillRecordingException>()));
    expect(host.asked, isEmpty);
    expect(
      vodDownloadProblemOf(const VodStillRecordingException()),
      VodDownloadProblem.recording,
    );
  });

  test('a quality Twitch no longer has is unavailable', () async {
    host.master = vodMasterPlaylist.replaceAll('NAME="160p"', 'NAME="144p"');

    await expectLater(run(), throwsA(isA<VodUnavailableException>()));
  });

  test('says what went wrong', () {
    expect(vodDownloadProblemOf(diskFull()), VodDownloadProblem.storageFull);
    expect(vodDownloadMayRetry(diskFull()), isFalse);
    expect(
      vodDownloadProblemOf(const FileSystemException('denied')),
      VodDownloadProblem.storage,
    );
    expect(
      vodDownloadProblemOf(
        const VodUnavailableException(VodPlaybackProblem.subscriberOnly),
      ),
      VodDownloadProblem.subscriberOnly,
    );
    for (final error in <Object>[
      const api.NetworkException('offline'),
      const SocketException('offline'),
      TimeoutException('slow'),
      const FormatException('Not a playlist'),
    ]) {
      expect(vodDownloadProblemOf(error), VodDownloadProblem.network);
      expect(vodDownloadMayRetry(error), isTrue);
    }
  });
}
