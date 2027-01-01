import 'package:flutter/foundation.dart';

@immutable
class HlsPart {
  const HlsPart(
    this.uri, {
    this.seconds = 0,
    this.isInit = false,
    this.discontinuity = false,
  });

  final String uri;
  final double seconds;
  final bool isInit;
  final bool discontinuity;
}

@immutable
class HlsOutline {
  const HlsOutline({
    required this.parts,
    required this.seconds,
    required this.ended,
    required this.fragmentedMp4,
    required this.supported,
  });

  final int parts;
  final int seconds;
  final bool ended;
  final bool fragmentedMp4;
  final bool supported;
}

final _uri = RegExp('URI="([^"]+)"');

Stream<HlsPart> readHlsParts(Stream<String> lines) async* {
  String? init;
  var seconds = 0.0;
  var discontinuity = false;
  await for (final raw in lines) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-MAP:')) {
      final uri = _uri.firstMatch(line)?.group(1);
      if (uri == null || uri == init) continue;
      init = uri;
      yield HlsPart(uri, isInit: true);
    } else if (line == '#EXT-X-DISCONTINUITY') {
      discontinuity = true;
    } else if (line.startsWith('#EXTINF:')) {
      seconds = double.tryParse(line.substring(8).split(',').first) ?? 0;
    } else if (line.isNotEmpty && !line.startsWith('#')) {
      yield HlsPart(
        line.replaceFirst('-unmuted.', '-muted.'),
        seconds: seconds,
        discontinuity: discontinuity,
      );
      seconds = 0;
      discontinuity = false;
    }
  }
}

Future<HlsOutline> readHlsOutline(Stream<String> lines) async {
  var first = true;
  var ended = false;
  var supported = true;
  Stream<String> watched() async* {
    await for (final line in lines) {
      if (first && line.trim() != '#EXTM3U') {
        throw const FormatException('Not a playlist');
      }
      first = false;
      if (line.startsWith('#EXT-X-ENDLIST')) ended = true;
      if (line.startsWith('#EXT-X-BYTERANGE') ||
          (line.startsWith('#EXT-X-KEY') && !line.contains('METHOD=NONE'))) {
        supported = false;
      }
      yield line;
    }
  }

  var parts = 0;
  var seconds = 0.0;
  var fragmentedMp4 = false;
  await for (final part in readHlsParts(watched())) {
    parts++;
    seconds += part.seconds;
    fragmentedMp4 = fragmentedMp4 || part.isInit;
  }
  if (first) throw const FormatException('Not a playlist');
  return HlsOutline(
    parts: parts,
    seconds: seconds.round(),
    ended: ended,
    fragmentedMp4: fragmentedMp4,
    supported: supported,
  );
}
