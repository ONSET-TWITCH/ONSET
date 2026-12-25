import 'dart:math' as math;
import 'dart:ui';

import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

double newYearInOut(double x) {
  final u = x.clamp(0.0, 1.0);
  return u < 0.5 ? 4 * u * u * u : 1 - math.pow(2 - 2 * u, 3).toDouble() / 2;
}

enum NewYearDesign {
  tall(
    size: Size(412, 915),
    hub: 330,
    hero: Rect.fromLTWH(0, 385, 412, 530),
    quay: 640,
    wheel: Offset(206, 545.9),
    wheelRadius: 67.2,
    digits: Offset(39, 62),
    pixel: Size(52, 30),
    gap: 22,
    row: 24,
    vortex: Rect.fromLTRB(56, 80, 356, 560),
    flying: 92,
    words: Offset(206, 436),
    font: 34,
    pill: 776,
    depth: 820,
    fires: 0.26,
  ),
  wide(
    size: Size(1280, 800),
    hub: 372,
    hero: Rect.fromLTWH(0, 270, 1280, 530),
    quay: 545,
    wheel: Offset(640, 408.6),
    wheelRadius: 100,
    digits: Offset(112, 34),
    pixel: Size(79, 45),
    gap: 36,
    row: 0,
    vortex: Rect.fromLTRB(310, 60, 970, 520),
    flying: 150,
    words: Offset(640, 318),
    font: 46,
    pill: 736,
    depth: 1300,
    fires: 0.30,
  );

  const NewYearDesign({
    required this.size,
    required this.hub,
    required this.hero,
    required this.quay,
    required this.wheel,
    required this.wheelRadius,
    required this.digits,
    required this.pixel,
    required this.gap,
    required this.row,
    required this.vortex,
    required this.flying,
    required this.words,
    required this.font,
    required this.pill,
    required this.depth,
    required this.fires,
  });

  final Size size;
  final double hub;
  final Rect hero;
  final double quay;
  final Offset wheel;
  final double wheelRadius;
  final Offset digits;
  final Size pixel;
  final double gap;
  final double row;
  final Rect vortex;
  final double flying;
  final Offset words;
  final double font;
  final double pill;
  final double depth;
  final double fires;

  bool get isWide => this == wide;

  static NewYearDesign of(Size size) => size.aspectRatio >= 1 ? wide : tall;

  static const _glyphs = {
    '2': ['111', '001', '111', '100', '111'],
    '0': ['111', '101', '101', '101', '111'],
    '7': ['111', '001', '001', '001', '001'],
  };

  List<Offset> get slots => [
    for (final (i, digit) in '2027'.split('').indexed)
      for (final (y, line) in _glyphs[digit]!.indexed)
        for (var x = 0; x < 3; x++)
          if (line[x] == '1')
            digits +
                Offset(
                  (isWide ? i : i % 2) * (pixel.width * 3 + gap) +
                      (x + 0.5) * pixel.width,
                  (isWide ? 0 : i ~/ 2) * (pixel.height * 5 + row) +
                      (y + 0.5) * pixel.height,
                ),
  ];
}

class NewYearFit {
  NewYearFit(this.size) : design = NewYearDesign.of(size) {
    scale = math.min(
      size.width / design.size.width,
      size.height / design.size.height,
    );
    origin = Offset(
      (size.width - design.size.width * scale) / 2,
      (size.height - design.size.height * scale) / 2,
    );
    final below = design.hero.bottom - design.quay;
    heroScale = [
      scale,
      size.width / design.size.width,
      (size.height - quay) / below,
    ].reduce(math.max);
  }

  final Size size;
  final NewYearDesign design;
  late final double scale;
  late final Offset origin;
  late final double heroScale;

  double get quay => origin.dy + design.quay * scale;
  Offset get hub => Offset(size.width / 2, origin.dy + design.hub * scale);
  double get reach =>
      Offset(size.width / 2, math.max(hub.dy, size.height - hub.dy)).distance +
      30;

  Offset hero(Offset at) => Offset(
    size.width / 2 + (at.dx - design.size.width / 2) * heroScale,
    quay + (at.dy - design.quay) * heroScale,
  );

  Rect get heroBox =>
      hero(design.hero.topLeft) & (design.hero.size * heroScale);

  Offset place(Offset at) => origin + at * scale;

  double front(double t, double wave) => reach * newYearOut(t / wave) * 1.02;
}
