import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:onset/utils/common_utils.dart';

class FestiveArt {
  FestiveArt._({
    required this.caps,
    required this.sleigh,
    required this.village,
    required this.shade,
    required this.moon,
    required this.globeBack,
    required this.globeFront,
  });

  final ui.Image caps;
  final ui.Image sleigh;
  final ui.Image village;
  final ui.Image shade;
  final ui.Image moon;
  final ui.Image globeBack;
  final ui.Image globeFront;

  late final capsShader = imageShader(caps);

  static final _loaded = ValueNotifier<FestiveArt?>(null);
  static Future<void>? _loading;

  static ValueListenable<FestiveArt?> get loaded => _loaded;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      final images = await Future.wait([
        for (final name in const [
          'caps',
          'sleigh',
          'village',
          'shade',
          'moon',
          'globe_back',
          'globe_front',
        ])
          festiveImage(name, light: const ['sleigh', 'village'].contains(name)),
      ]);
      _loaded.value = FestiveArt._(
        caps: images[0],
        sleigh: images[1],
        village: images[2],
        shade: images[3],
        moon: images[4],
        globeBack: images[5],
        globeFront: images[6],
      );
    } catch (error) {
      _loading = null;
      debugPrint('Festive art not loaded: $error');
    }
  }
}

ImageShader imageShader(ui.Image image) => ImageShader(
  image,
  TileMode.clamp,
  TileMode.clamp,
  Matrix4.identity().storage,
  filterQuality: FilterQuality.medium,
);

Rect wholeImage(ui.Image image) =>
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

Future<ui.Image> festiveImage(String name, {bool light = false}) async {
  final buffer = await rootBundle.loadBuffer('assets/festive/$name.webp');
  final half = light && isLowRamDevice();
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) => half
        ? ui.TargetImageSize(width: width ~/ 2, height: height ~/ 2)
        : const ui.TargetImageSize(),
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

enum FestiveSprite { dot, star, bokeh, gold, warm, red, smoke }

abstract final class FestiveSprites {
  static const cell = 64.0;

  static Rect of(FestiveSprite sprite) =>
      Rect.fromLTWH(sprite.index * cell, 0, cell, cell);

  static ui.Image? _atlas;

  static ui.Image get atlas => _atlas ??= _drawAtlas();

  static final curtainsShader = ImageShader(
    _drawCurtains(),
    TileMode.clamp,
    TileMode.clamp,
    Matrix4.identity().storage,
    filterQuality: FilterQuality.low,
  );

  static ui.Image _drawAtlas() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    void soft(FestiveSprite sprite, List<Color> colors, List<double> stops) {
      final center = of(sprite).center;
      canvas.drawCircle(
        center,
        cell / 2,
        Paint()..shader = ui.Gradient.radial(center, cell / 2, colors, stops),
      );
    }

    soft(
      FestiveSprite.dot,
      const [Color(0xFFEBF3FF), Color(0xBFE1EDFF), Color(0x00D2E4FF)],
      const [0, 0.35, 1],
    );
    soft(
      FestiveSprite.bokeh,
      const [
        Color(0xBFC8DCFF),
        Color(0x8CC8DCFF),
        Color(0xB3D2E4FF),
        Color(0x00C8DCFF),
      ],
      const [0, 0.62, 0.82, 1],
    );
    soft(
      FestiveSprite.gold,
      const [
        Color(0xFFFFFAE1),
        Color(0xF2FFD678),
        Color(0x47FFA032),
        Color(0x00FF8214),
      ],
      const [0, 0.18, 0.5, 1],
    );
    soft(
      FestiveSprite.warm,
      const [Color(0xE6FFCD78), Color(0x59FFAA46), Color(0x00FF8C28)],
      const [0, 0.3, 1],
    );
    soft(
      FestiveSprite.red,
      const [
        Color(0xF2FF7864),
        Color(0x99FF281E),
        Color(0x24FF1414),
        Color(0x00FF0000),
      ],
      const [0, 0.16, 0.5, 1],
    );
    soft(
      FestiveSprite.smoke,
      const [Color(0x8096A5CD), Color(0x388C9BC8), Color(0x008296C8)],
      const [0, 0.5, 1],
    );
    final star = of(FestiveSprite.star).center;
    final arm = Paint()
      ..color = const Color(0xF2EEF5FF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.4;
    for (var i = 0; i < 6; i++) {
      canvas
        ..save()
        ..translate(star.dx, star.dy)
        ..rotate(i * math.pi / 3)
        ..drawPath(
          Path()
            ..lineTo(0, -27)
            ..moveTo(0, -15)
            ..lineTo(-7.4, -23)
            ..moveTo(0, -15)
            ..lineTo(7.4, -23),
          arm,
        )
        ..restore();
    }
    return recorder.endRecording().toImageSync(
      (cell * FestiveSprite.values.length).toInt(),
      cell.toInt(),
    );
  }

  static ui.Image _drawCurtains() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (x, foot, middle, head) in const [
      (0.0, Color(0xFFBEFF3C), Color(0xFF28E196), Color(0xFF3C5AE6)),
      (4.0, Color(0xFF3CF0BE), Color(0xFF2896EB), Color(0xFF8C46E6)),
    ]) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 4, 128),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(0, 128),
            [
              head.withValues(alpha: 0),
              head.withValues(alpha: 0.20),
              middle.withValues(alpha: 0.55),
              foot,
              foot.withValues(alpha: 0.55),
              foot.withValues(alpha: 0),
            ],
            const [0, 0.34, 0.66, 0.90, 0.95, 1],
          ),
      );
    }
    return recorder.endRecording().toImageSync(8, 128);
  }
}
