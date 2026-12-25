import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/multistream/multistream_layout.dart';

const screens = {
  'phone portrait': Size(390, 720),
  'phone landscape': Size(844, 390),
  'small phone landscape': Size(640, 360),
  'foldable': Size(720, 760),
  'tablet portrait': Size(800, 1200),
  'tablet landscape': Size(1280, 800),
  'wide tablet landscape': Size(1366, 1024),
};

void main() {
  void expectClean(List<Rect> tiles, Size area, String reason) {
    final bounds = (Offset.zero & area).inflate(0.01);
    for (final (index, tile) in tiles.indexed) {
      expect(bounds.expandToInclude(tile), bounds, reason: '$reason #$index');
      expect(tile.width / tile.height, closeTo(16 / 9, 0.001), reason: reason);
      for (final other in tiles.skip(index + 1)) {
        expect(tile.deflate(0.01).overlaps(other), isFalse, reason: reason);
      }
    }
  }

  for (final MapEntry(key: name, value: area) in screens.entries) {
    for (var count = 1; count <= 4; count++) {
      test('$name, $count: nothing overlaps nor leaves the screen', () {
        expectClean(gridTiles(area, count), area, 'grid');
        for (var main = 0; main < count; main++) {
          final tiles = spotlightTiles(area, count, main);
          expectClean(tiles, area, 'spotlight on $main');
          for (final tile in tiles) {
            expect(tiles[main].width, greaterThanOrEqualTo(tile.width));
          }
        }
      });
    }
  }

  test('streams stack on an upright phone, as large as the screen allows', () {
    final two = gridTiles(screens['phone portrait']!, 2);
    expect(two.first.width, 390);
    expect(two.last.top, two.first.bottom);

    final four = gridTiles(screens['phone portrait']!, 4);
    expect(four.map((tile) => tile.left).toSet(), hasLength(1));
    expect(four.first.width, 320);
  });

  test('four streams make two rows of two on a screen on its side', () {
    for (final screen in ['phone landscape', 'tablet landscape']) {
      final tiles = gridTiles(screens[screen]!, 4);
      expect(tiles[1].top, tiles[0].top);
      expect(tiles[2].top, tiles[0].bottom);
    }
    expect(gridTiles(screens['tablet landscape']!, 4).first.width, 640);
  });

  test('a row that is not full is centred', () {
    final tiles = gridTiles(screens['phone landscape']!, 3);
    expect(tiles.last.center.dx, closeTo(422, 0.01));
  });

  test('the large stream takes most of a screen on its side', () {
    final area = screens['phone landscape']!;
    final tiles = spotlightTiles(area, 4, 2);
    expect(tiles[2].width, closeTo(633, 0.01));
    expect(tiles[0].width, closeTo(211, 0.01));
    expect(tiles[0].left, tiles[2].right);
  });

  test('enlarging is only offered where it shows', () {
    bool offered(String screen, int count) =>
        canEnlarge(screens[screen]!, count);

    for (final screen in ['phone landscape', 'tablet landscape']) {
      expect(offered(screen, 1), isFalse);
      for (final count in [2, 3, 4]) {
        expect(offered(screen, count), isTrue, reason: '$screen $count');
      }
    }
    for (final count in [1, 2, 3]) {
      expect(offered('phone portrait', count), isFalse);
    }
    expect(offered('phone portrait', 4), isTrue);
    expect(offered('tablet portrait', 4), isTrue);
  });
}
