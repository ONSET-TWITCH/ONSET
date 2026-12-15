import 'package:flutter_test/flutter_test.dart';
import 'package:onset/utils/https_url.dart';

void main() {
  test("raid pictures come from Twitch's image host over https only", () {
    const ok = 'https://static-cdn.jtvnw.net/jtv_user_pictures/a-70x70.png';
    expect(twitchImageOrNull(ok), ok);
    expect(twitchImageOrNull(null), isNull);
    expect(twitchImageOrNull('http://static-cdn.jtvnw.net/a.png'), isNull);
    expect(twitchImageOrNull('https://evil.example.com/a.png'), isNull);
    expect(
      twitchImageOrNull('https://static-cdn.jtvnw.net.evil.com/a'),
      isNull,
    );
    expect(twitchImageOrNull('https://user@static-cdn.jtvnw.net/a'), isNull);
    expect(twitchImageOrNull('not a url'), isNull);
  });

  test("Twitch's processing placeholder is no thumbnail", () {
    const real =
        'https://static-cdn.jtvnw.net/cf_vods/d1/abc/thumb/thumb0-640x360.jpg';
    expect(thumbnailOrNull(real), real);
    expect(thumbnailOrNull(null), isNull);
    expect(thumbnailOrNull(''), isNull);
    for (final placeholder in [
      'https://vod-secure.twitch.tv/_404/404_processing_%{width}x%{height}.png',
      'https://vod-secure.twitch.tv/_404/404_processing_640x360.png',
      'https://vod-secure.twitch.tv/_404/404_processing_320x180.png',
    ]) {
      expect(thumbnailOrNull(placeholder), isNull, reason: placeholder);
    }
    expect(
      thumbnailOrNull('https://static-cdn.jtvnw.net/a.png?x=/_404/'),
      'https://static-cdn.jtvnw.net/a.png?x=/_404/',
    );
  });
}
