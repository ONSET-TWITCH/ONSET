import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/launch/onset_mark.dart';
import 'package:onset/widgets/launch/onset_vector_mark.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Color accent, {
    double share = 1,
    double size = 52,
    Brightness brightness = Brightness.dark,
  }) {
    final themes = OnsetThemes(colorSchemeSeed: accent);
    return tester.pumpWidget(
      Theme(
        data: brightness == Brightness.dark ? themes.dark : themes.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: OnsetMarkTile(size: size, accentShare: share),
          ),
        ),
      ),
    );
  }

  Finder vector() => find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is OnsetVectorMark,
  );

  Color tile(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(OnsetMarkTile),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration)
          .color!;

  for (final brightness in Brightness.values) {
    testWidgets('ONSET’s own lime keeps the app icon, ${brightness.name}', (
      tester,
    ) async {
      await pump(tester, OnsetTokens.accent, brightness: brightness);
      expect(vector(), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(tile(tester), OnsetMark.ground);
    });

    testWidgets('another accent colours it, ${brightness.name}', (
      tester,
    ) async {
      await pump(tester, const Color(0xFF9146FF), brightness: brightness);
      final accent = Theme.of(
        tester.element(find.byType(OnsetMarkTile)),
      ).extension<OnsetColors>()!.accent;
      expect(vector(), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(tile(tester), accent);
    });
  }

  testWidgets('the launch starts on the icon and lands on the accent', (
    tester,
  ) async {
    await pump(tester, const Color(0xFF2255FF), share: 0);
    expect(vector(), findsNothing);
    await pump(tester, const Color(0xFF2255FF), share: 0.5);
    expect(vector(), findsOneWidget);
    expect(tile(tester), isNot(OnsetMark.ground));
  });

  test('the ink reads on any colour', () {
    for (final color in [
      Colors.white,
      Colors.black,
      Colors.blue.shade900,
      Colors.yellow,
      Colors.red,
      OnsetMark.ground,
    ]) {
      final ink = OnsetVectorMark.inkOn(color);
      final (a, b) = (color.computeLuminance(), ink.computeLuminance());
      final contrast = ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
      expect(contrast, greaterThan(4.4), reason: '$color');
    }
  });

  testWidgets('drawn in lime, it is the app icon', (tester) async {
    await tester.runAsync(() async {
      const side = 144;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawRect(
          const Rect.fromLTWH(0, 0, side * 1.0, side * 1.0),
          Paint()..color = OnsetMark.ground,
        );
      const OnsetVectorMark(
        color: OnsetMark.ground,
        drawnSize: 72,
      ).paint(canvas, const Size(side * 1.0, side * 1.0));
      final drawn = await recorder.endRecording().toImage(side, side);
      final icon = await decodeImageFromList(
        (await DefaultAssetBundle.of(
          tester.binding.rootElement!,
        ).load('assets/icons/2.0x/onset_logo_72.png')).buffer.asUint8List(),
      );
      final a = (await drawn.toByteData())!;
      final b = (await icon.toByteData())!;
      expect(icon.width, side);
      var far = 0;
      for (var i = 0; i < a.lengthInBytes; i += 4) {
        if ((a.getUint8(i + 1) - b.getUint8(i + 1)).abs() > 90) far++;
      }
      expect(far / (side * side), lessThan(0.02));
    });
  });
}
