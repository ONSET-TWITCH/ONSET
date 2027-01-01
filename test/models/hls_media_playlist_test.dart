import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/hls_media_playlist.dart';
import 'package:onset/models/hls_variant.dart';

import '../fixtures/vod_playlists.dart';

Stream<String> _lines(String text) =>
    Stream.fromIterable(const LineSplitter().convert(text));

void main() {
  test(
    'lists the segments in order, a muted one by the file that opens',
    () async {
      final parts = await readHlsParts(_lines(vodMediaPlaylist)).toList();

      expect([for (final part in parts) part.uri], vodMediaParts);
      expect(parts.last.seconds, 7.5);
      expect(parts.where((part) => part.discontinuity), [parts.last]);
      expect(parts.every((part) => !part.isInit), isTrue);
    },
  );

  test('sums up a finished playlist', () async {
    final outline = await readHlsOutline(_lines(vodMediaPlaylist));

    expect(outline.parts, 6);
    expect(outline.seconds, 58);
    expect(outline.ended, isTrue);
    expect(outline.fragmentedMp4, isFalse);
    expect(outline.supported, isTrue);
  });

  test('a playlist without its end is still being recorded', () async {
    final outline = await readHlsOutline(
      _lines(vodMediaPlaylist.replaceFirst('#EXT-X-ENDLIST', '')),
    );

    expect(outline.ended, isFalse);
  });

  test(
    'fMP4: the init segment comes first, once each time it changes',
    () async {
      final parts = await readHlsParts(_lines(vodMp4Playlist)).toList();

      expect(
        [for (final part in parts) part.uri],
        ['init-0.mp4', '0.mp4', '1.mp4', 'init-1.mp4', '2.mp4'],
      );
      final outline = await readHlsOutline(_lines(vodMp4Playlist));
      expect(outline.fragmentedMp4, isTrue);
      expect(outline.parts, 5);
      expect(outline.seconds, 24);
    },
  );

  test('encrypted segments and byte ranges are not supported', () async {
    for (final tag in [
      '#EXT-X-KEY:METHOD=AES-128,URI="https://k.example/1"',
      '#EXT-X-BYTERANGE:100@0',
    ]) {
      final outline = await readHlsOutline(
        _lines('#EXTM3U\n$tag\n#EXTINF:1,\n0.ts\n#EXT-X-ENDLIST'),
      );
      expect(outline.supported, isFalse, reason: tag);
    }
  });

  test('a login page of a hotspot is no playlist', () {
    expect(
      readHlsOutline(_lines('<html>\n<body>Welcome</body>')),
      throwsFormatException,
    );
    expect(readHlsOutline(_lines('')), throwsFormatException);
  });

  test('the master playlist gives each quality its bandwidth', () {
    final variants = HlsVariant.parseMasterPlaylist(vodMasterPlaylist);

    expect(
      [for (final v in variants) (v.name, v.bandwidth)],
      [('1080p60', 8000000), ('160p', 290828), ('Audio Only', 216888)],
    );
  });
}
