import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/video_collection.dart';

Map<String, Object?> _node(Object? thumbnail) => {
  'id': 'abc',
  'title': 'Best of',
  'thumbnailURL': thumbnail,
  'items': {
    'totalCount': 2,
    'edges': [
      {
        'node': {'id': '42'},
      },
    ],
  },
};

void main() {
  test('a collection keeps its https thumbnail', () {
    const url =
        'https://static-cdn.jtvnw.net/cf_vods/d1/abc/thumb/thumb0-300x300.jpg';
    expect(VideoCollection.tryParse(_node(url))?.thumbnailUrl, url);
  });

  test('a processing placeholder thumbnail is no thumbnail', () {
    for (final placeholder in [
      'https://vod-secure.twitch.tv/_404/404_processing_%{width}x%{height}.png',
      'https://vod-secure.twitch.tv/_404/404_processing_300x300.png',
    ]) {
      final collection = VideoCollection.tryParse(_node(placeholder));
      expect(collection?.firstVideoId, '42');
      expect(collection?.thumbnailUrl, isNull, reason: placeholder);
    }
  });
}
