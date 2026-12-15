import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/overlay_common.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';

import '../../../helpers/no_mask_blur.dart';

void main() {
  Future<void> pumpGlyph(
    WidgetTester tester, {
    required PlayerGlyphKind kind,
    bool shadow = true,
    double size = 20,
  }) async {
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Center(
        child: PlayerGlyph(
          kind,
          color: const Color(0xFFFFFFFF),
          size: size,
          shadow: shadow,
        ),
      ),
    );
  }

  RenderBox painterOf(WidgetTester tester) => tester.renderObject(
    find.descendant(
      of: find.byType(PlayerGlyph),
      matching: find.byType(CustomPaint),
    ),
  );

  testWidgets('a shadowed glyph draws its shadow as one image, never a blur', (
    tester,
  ) async {
    for (final kind in PlayerGlyphKind.values) {
      await pumpGlyph(tester, kind: kind);
      expect(painterOf(tester), paints..drawImageRect(), reason: kind.name);
      expect(
        painterOf(tester),
        paints..everything(noMaskBlur),
        reason: kind.name,
      );
    }
  });

  testWidgets('the shadow image is made once and reused by every paint', (
    tester,
  ) async {
    await pumpGlyph(tester, kind: PlayerGlyphKind.settings);
    ui.Image? first;
    expect(
      painterOf(tester),
      paints..something((method, arguments) {
        if (method != #drawImageRect) return false;
        first = arguments.first as ui.Image;
        return true;
      }),
    );
    await pumpGlyph(tester, kind: PlayerGlyphKind.back);
    await pumpGlyph(tester, kind: PlayerGlyphKind.settings);
    expect(painterOf(tester), paints..drawImageRect(image: first));
  });

  Future<(ui.Image, Rect, Uint8List)> shadowOf(WidgetTester tester) async {
    await pumpGlyph(tester, kind: PlayerGlyphKind.back, size: 24);
    late ui.Image image;
    late Rect destination;
    expect(
      painterOf(tester),
      paints..something((method, arguments) {
        if (method != #drawImageRect) return false;
        image = arguments[0] as ui.Image;
        destination = arguments[2] as Rect;
        return true;
      }),
    );
    final bytes = (await tester.runAsync(
      () => image.toByteData(),
    ))!.buffer.asUint8List();
    return (image, destination, bytes);
  }

  testWidgets('the shadow image holds the blurred glyph, one pixel lower', (
    tester,
  ) async {
    final (image, destination, bytes) = await shadowOf(tester);
    expect(image.width / destination.width, closeTo(2.5, 0.05));
    expect(destination.contains(Offset.zero), isTrue);
    expect(destination.contains(const Offset(24, 24)), isTrue);

    int alphaAt(double x, double y) {
      final px = ((x - destination.left) * 2.5).round();
      final py = ((y - destination.top) * 2.5).round();
      return bytes[(py * image.width + px) * 4 + 3];
    }

    var peak = 0;
    for (var i = 3; i < bytes.length; i += 4) {
      if (bytes[i] > peak) peak = bytes[i];
    }
    final shadowAlpha = (kPlayerChromeShadow.first.color.a * 255).round();
    var weight = 0;
    var moment = 0.0;
    for (var py = 0; py < image.height; py++) {
      for (var px = 0; px < image.width; px++) {
        final alpha = bytes[(py * image.width + px) * 4 + 3];
        weight += alpha;
        moment += alpha * (destination.top + (py + 0.5) / 2.5);
      }
    }
    expect(peak, greaterThan(0));
    expect(peak, lessThan(shadowAlpha * 0.9));
    expect(alphaAt(12, 17.6), greaterThan(0));
    expect(moment / weight, closeTo(12.75, 0.1));
    expect(alphaAt(2, 2), 0);
  });

  testWidgets('the shadow image looks like the blur it replaces', (
    tester,
  ) async {
    final (image, destination, _) = await shadowOf(tester);
    Future<Uint8List> render(void Function(Canvas canvas) paint) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..scale(2.5)
        ..translate(8.2, 8.2);
      paint(canvas);
      final picture = recorder.endRecording();
      final rendered = await picture.toImage(100, 100);
      picture.dispose();
      final bytes = await rendered.toByteData();
      rendered.dispose();
      return bytes!.buffer.asUint8List();
    }

    final (cached, blurred) = (await tester.runAsync(
      () async => (
        await render(
          (canvas) => canvas.drawImageRect(
            image,
            Rect.fromLTWH(
              0,
              0,
              image.width.toDouble(),
              image.height.toDouble(),
            ),
            destination,
            Paint()..filterQuality = FilterQuality.low,
          ),
        ),
        await render(
          (canvas) => canvas
            ..translate(0, 1)
            ..drawPath(
              Path()
                ..moveTo(6, 9)
                ..lineTo(12, 15)
                ..lineTo(18, 9),
              Paint()
                ..color = kPlayerChromeShadow.first.color
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.8
                ..strokeJoin = StrokeJoin.round
                ..strokeCap = StrokeCap.round
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2)
                ..isAntiAlias = true,
            ),
        ),
      ),
    ))!;
    var worst = 0;
    var inked = 0;
    for (var i = 0; i < blurred.length; i++) {
      final difference = (cached[i] - blurred[i]).abs();
      if (difference > worst) worst = difference;
      if (i % 4 == 3 && blurred[i] > 0) inked++;
    }
    expect(inked, greaterThan(400));
    expect(worst, lessThanOrEqualTo(3));
  });

  testWidgets('a glyph without a shadow draws no image', (tester) async {
    await pumpGlyph(tester, kind: PlayerGlyphKind.back, shadow: false);
    expect(painterOf(tester), isNot(paints..drawImageRect()));
    expect(painterOf(tester), paints..everything(noMaskBlur));
  });
}
