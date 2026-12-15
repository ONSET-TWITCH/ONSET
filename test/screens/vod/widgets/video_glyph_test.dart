import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';

import '../../../helpers/no_mask_blur.dart';

void main() {
  testWidgets('a shadowed glyph draws its shadow as one image, never a blur', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final kind in VideoGlyphKind.values) {
      await tester.pumpWidget(
        Center(
          child: VideoGlyph(kind, color: const Color(0xFFFFFFFF), shadow: true),
        ),
      );
      final painter = tester.renderObject(
        find.descendant(
          of: find.byType(VideoGlyph),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(painter, paints..drawImageRect(), reason: kind.name);
      expect(painter, paints..everything(noMaskBlur), reason: kind.name);
    }
  });
}
