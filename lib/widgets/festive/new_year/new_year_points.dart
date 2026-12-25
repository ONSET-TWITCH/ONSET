import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:onset/theme.dart';

Future<List<Offset>> newYearPoints({
  required Size size,
  required int count,
  required void Function(Canvas canvas) draw,
  bool Function(int r, int g, int b)? keep,
}) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final picture = recorder.endRecording();
  final width = size.width.ceil(), height = size.height.ceil();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final bytes = await image.toByteData();
  image.dispose();
  if (bytes == null) return const [];
  final pixels = Uint8List.sublistView(bytes);

  List<Offset> grid(double pitch) => [
    for (var row = 0; pitch / 2 + row * pitch * 0.866 < height; row++)
      for (var x = pitch / 2 + row % 2 * pitch / 2; x < width; x += pitch)
        if (_inside(
          pixels,
          (((pitch / 2 + row * pitch * 0.866).floor()) * width + x.floor()) * 4,
          keep,
        ))
          Offset(
            x - size.width / 2,
            pitch / 2 + row * pitch * 0.866 - size.height / 2,
          ),
  ];

  var tight = 3.0, loose = 30.0;
  for (var i = 0; i < 12; i++) {
    final middle = (tight + loose) / 2;
    grid(middle).length > count ? tight = middle : loose = middle;
  }
  final points = grid(loose), drawn = points.length;
  if (drawn == 0) return const [];
  final random = math.Random(12);
  while (points.length < count) {
    points.add(
      points[random.nextInt(drawn)] +
          Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5) * loose,
    );
  }
  return points;
}

bool _inside(
  Uint8List pixels,
  int at,
  bool Function(int r, int g, int b)? keep,
) =>
    pixels[at + 3] > 125 &&
    (keep == null || keep(pixels[at], pixels[at + 1], pixels[at + 2]));

Future<List<Offset>> newYearTextPoints(
  List<String> lines, {
  required Size size,
  required double fontSize,
  required int count,
  double spacing = 0,
}) => newYearPoints(
  size: size,
  count: count,
  draw: (canvas) {
    for (final (i, line) in lines.indexed) {
      final painter = TextPainter(
        text: TextSpan(
          text: line,
          style: TextStyle(
            fontFamily: OnsetTokens.displayFamily,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            letterSpacing: spacing,
            color: const Color(0xFFFFFFFF),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter
        ..paint(
          canvas,
          Offset(
            (size.width - painter.width) / 2,
            size.height * (i + 0.5) / lines.length - painter.height / 2,
          ),
        )
        ..dispose();
    }
  },
);
