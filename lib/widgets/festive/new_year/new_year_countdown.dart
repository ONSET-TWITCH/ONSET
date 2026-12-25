import 'dart:math' as math;
import 'dart:ui';

import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_clock.dart';
import 'package:onset/widgets/festive/new_year/new_year_design.dart';
import 'package:onset/widgets/festive/new_year/new_year_points.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

class _Flake {
  _Flake(math.Random random, Size size)
    : x = random.nextDouble() * size.width,
      y = random.nextDouble() * size.height,
      depth = math.pow(random.nextDouble(), 1.4).toDouble(),
      phase = random.nextDouble() * math.pi * 2,
      sway = 0.5 + random.nextDouble(),
      delay = random.nextDouble();

  final double x, y, depth, phase, sway, delay;
}

class NewYearCountdown {
  NewYearCountdown(this.fit)
    : _flakes = List.generate(
        fit.design.isWide ? 900 : 520,
        (_) => _random(fit),
      );

  static final _dice = math.Random(12);
  static _Flake _random(NewYearFit fit) => _Flake(_dice, fit.size);

  final NewYearFit fit;
  final List<_Flake> _flakes;
  final _batch = NewYearBatch(1820);
  List<List<Offset>>? _digits;

  Future<void> write() async {
    final side = (fit.design.isWide ? 560 : 370) * fit.scale;
    final digits = await Future.wait([
      for (final digit in ['3', '2', '1'])
        newYearTextPoints(
          [digit],
          size: Size(side, side * 1.1),
          fontSize: side,
          count: _flakes.length,
        ),
    ]);
    if (digits.any((points) => points.length < _flakes.length)) return;
    _digits = [
      for (final points in digits) points..shuffle(math.Random(points.length)),
    ];
  }

  void paint(Canvas canvas, double t) {
    final size = fit.size;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Color.fromRGBO(
          5,
          7,
          24,
          0.62 * festiveEase(newYearSpan(t, -3.5, -2.9)),
        ),
    );
    final digits = _digits;
    if (digits == null) return;
    final wide = fit.design.isWide, k = fit.scale, hub = fit.hub;
    final clock =
        (t < -3.7
            ? t
            : -3.7 +
                  0.275 *
                      (1 -
                          math.pow(
                            1 - ((t + 3.7) / 0.55).clamp(0.0, 1.0),
                            2,
                          ))) +
        NewYearClock.count;
    final n = t < -3.05 ? -1 : math.min(2, (t + 3.05).floor());
    final u = n < 0 ? 0.0 : t + 3.05 - n;
    final beat = n < 0
        ? 0.0
        : math.exp(-math.max(0, u - 0.2) * 6) * newYearSpan(u, 0.1, 0.2);
    final zoom = 1 + 0.06 * beat;
    final crush = math.pow(newYearSpan(t, -0.26, 0), 2).toDouble();
    if (n >= 0) {
      _batch
        ..sprite(
          n == 2 ? NewYearSprite.goldGlow : NewYearSprite.skyGlow,
          hub.dx,
          hub.dy,
          (wide ? 430 : 270) * k * (1 + 0.15 * beat),
          (0.34 + 0.3 * beat) * (n > 0 ? 1 : newYearOut(u / 0.42)),
        )
        ..draw(canvas, blend: BlendMode.plus);
    }
    final fall = size.height + 30, dot = (wide ? 7.6 : 6) * k;
    for (final (i, f) in _flakes.indexed) {
      final light = i % 4 == 0;
      if (n < 0 && !light) continue;
      final fx = f.x + 16 * math.sin(clock * f.sway + f.phase);
      final fy = (f.y + clock * (26 + 60 * f.depth)) % fall - 15;
      final small = 2.2 + 3.6 * f.depth, faint = 0.35 + 0.6 * f.depth;
      if (n < 0) {
        _batch.sprite(NewYearSprite.crystal, fx, fy, small * 1.25, faint);
        continue;
      }
      final e = newYearOut((u - f.delay * 0.14) / 0.36);
      final to = digits[n][i], from = n > 0 ? digits[n - 1][i] : null;
      final swing = math.sin(math.pi * e) * (wide ? 90 : 60) * k;
      final x =
          lerpDouble(
            from == null ? fx : hub.dx + from.dx,
            hub.dx + to.dx * zoom,
            e,
          )! +
          math.cos(f.phase) * swing;
      final y =
          lerpDouble(
            from == null ? fy : hub.dy + from.dy,
            hub.dy + to.dy * zoom,
            e,
          )! +
          math.sin(f.phase) * swing;
      final big = dot * (0.8 + 0.4 * f.delay);
      final r = lerpDouble(from == null ? small : big, big, e)!;
      final alpha = lerpDouble(
        from == null ? (light ? faint : 0) : 0.95,
        0.95,
        e,
      )!;
      final gold = n == 2 ? e : 0.0;
      final ax = lerpDouble(x, hub.dx, crush)!;
      final ay = lerpDouble(y, hub.dy, crush)!;
      final ar = r * (1 - 0.4 * crush);
      _batch
        ..sprite(
          i % 3 == 0 ? NewYearSprite.crystal : NewYearSprite.sky,
          ax,
          ay,
          i % 3 == 0 ? ar * 1.25 : ar,
          alpha * (1 - gold),
        )
        ..sprite(NewYearSprite.gold, ax, ay, ar * 1.1, alpha * gold);
    }
    _batch.draw(canvas);
  }
}
