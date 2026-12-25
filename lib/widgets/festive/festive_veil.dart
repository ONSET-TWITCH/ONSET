import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

abstract final class FestiveVeil {
  static ui.Image? _image;
  static (double, double, bool, Color)? _key;

  static void paint(
    Canvas canvas,
    Size size, {
    required double header,
    required bool tablet,
    required Color color,
    double alpha = 1,
  }) {
    if (alpha <= 0) return;
    final h = header + 14;
    final key = (size.width, h, tablet, color);
    if (_key != key) {
      _image?.dispose();
      _key = key;
      _image = _draw(size, header, h, tablet, color);
    }
    canvas.drawImageRect(
      _image!,
      Rect.fromLTWH(0, 0, size.width / 4, h / 4),
      Rect.fromLTWH(0, 0, size.width, h),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, alpha)
        ..filterQuality = FilterQuality.low,
    );
  }

  static ui.Image _draw(
    Size size,
    double header,
    double h,
    bool tablet,
    Color color,
  ) {
    final recorder = ui.PictureRecorder();
    final reach = (tablet ? 360.0 : 316.0) / 4;
    final area = Rect.fromLTWH(0, 0, size.width / 4, h / 4);
    Canvas(recorder)
      ..saveLayer(null, Paint())
      ..drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, (header - 62) / 4),
            Offset(0, h / 4),
            [
              color.withValues(alpha: 0),
              color.withValues(alpha: 0.859),
              color.withValues(alpha: 0.839),
              color.withValues(alpha: 0),
            ],
            const [0, 0.36, 0.82, 1],
          ),
      )
      ..drawRect(
        area,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(reach, 0),
            const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
            const [0, 0.72, 1],
          ),
      )
      ..restore();
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      math.max(1, (size.width / 4).ceil()),
      math.max(1, (h / 4).ceil()),
    );
    picture.dispose();
    return image;
  }
}
