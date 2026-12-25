import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

abstract final class NewYearPainting {
  static final batch = NewYearBatch(2600);

  static const _inks = [
    NewYearInk.gold,
    NewYearInk.lime,
    NewYearInk.white,
    NewYearInk.rose,
  ];

  static Size _skySize = Size.zero;
  static final _stars = <(double, double, double, double, double?)>[];

  static void sky(Canvas canvas, Size size, double time) {
    if (_skySize != size) _sow(size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [
            Color(0xFF120C33),
            Color(0xFF0D0A27),
            Color(0xFF0A081B),
            Color(0xFF170D26),
          ],
          const [0, 0.2, 0.55, 1],
        ),
    );
    for (final (x, y, r, light, seed) in _stars) {
      batch.sprite(
        NewYearSprite.white,
        x,
        y,
        r * 2.4,
        seed == null
            ? light
            : 0.2 + 0.5 * newYearWave(seed * 7, time * 1.3 + seed),
      );
    }
  }

  static void _sow(Size size) {
    _skySize = size;
    _stars.clear();
    final random = math.Random(8);
    final count = (size.width * size.height / 5200).round().clamp(60, 190);
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final y = math.pow(random.nextDouble(), 1.4) * size.height * 0.85;
      final a = random.nextDouble();
      final r = 0.4 + random.nextDouble() * 0.7;
      _stars.add(
        i % 8 == 0
            ? (x, y, r + 0.5, 0, random.nextDouble() * 9)
            : (x, y, r, 0.10 + 0.45 * a * a, null),
      );
    }
  }

  static void fires(NewYearSky sky) {
    for (final s in sky.rockets) {
      if (s.flight < 0.01) continue;
      final u = (s.time / s.flight).clamp(0.0, 1.0);
      Offset at(double v) {
        final k = 1 - (1 - v) * (1 - v);
        return Offset(
          ui.lerpDouble(s.from.dx, s.to.dx, k)! + 4 * math.sin(v * 9),
          ui.lerpDouble(s.from.dy, s.to.dy, k)! + s.lift,
        );
      }

      var head = at(u);
      batch.sprite(NewYearSprite.gold, head.dx, head.dy, 7, 0.9);
      const n = 5;
      double fade(int i) => 0.8 * (1 - i / n) * (1 - 0.3 * u);
      for (var i = 0; i < n; i++) {
        final next = at(math.max(0, u - (i + 1) * 0.054));
        batch.streak(
          head.dx,
          head.dy,
          next.dx,
          next.dy,
          2.2 - i * 0.3,
          NewYearBatch.tint(
            i == 0 ? const Color(0xFFFFF3D6) : const Color(0xFFFFB457),
            fade(i),
          ),
          NewYearBatch.tint(const Color(0xFFFFB457), fade(i + 1)),
        );
        head = next;
      }
    }
    for (final b in sky.bursts) {
      _burst(b, sky.scripted ? 0.5 : 0.85);
    }
  }

  static void _burst(NewYearBurst b, double glare) {
    final kind = b.kind, t = b.time, slow = kind.slow;
    final flash = math.exp(-t * 5) * b.power;
    if (flash > 0.02) {
      batch
        ..sprite(b.ink.glow, b.x, b.y, b.radius * 3.1, flash * glare)
        ..sprite(NewYearSprite.white, b.x, b.y, b.radius * 0.5 * flash, flash);
    }
    final smoke =
        newYearSpan(t, 0.1, 0.5) * (1 - newYearSpan(t, 0.8, kind.life));
    if (smoke > 0.02) {
      batch.sprite(
        NewYearSprite.smoke,
        b.x + t * 9,
        b.y + t * 5,
        b.radius * (0.8 + t * 0.28),
        0.16 * smoke,
      );
    }
    final reach = 1 - math.exp(-slow * t);
    final drop = kind.fall * t * t;
    final before = math.max(0.0, t - kind.tail);
    final reachBefore = 1 - math.exp(-slow * before);
    final dropBefore = kind.fall * before * before;
    final palm = kind == NewYearBurstKind.palm;
    final width = palm ? 2.4 : 1.5;
    for (var i = 0; i < kind.sparks; i++) {
      final seed = b.sparks[i * 4 + 3];
      final life = kind.life * (0.68 + 0.32 * seed);
      if (t > life) continue;
      final u = t / life;
      final twinkle = u > 0.5
          ? 0.35 + 0.95 * math.sin(t * 21 + seed * 50).abs()
          : 1.0;
      final alpha = ((1 - u * u) * twinkle).clamp(0.0, 1.0);
      final ink = kind == NewYearBurstKind.ring && b.sparks[i * 4 + 2] == 0
          ? NewYearInk.lime
          : b.ink;
      final dx = b.sparks[i * 4], dy = b.sparks[i * 4 + 1];
      final x = b.x + dx * reach, y = b.y + dy * reach + drop;
      final radius = (palm ? 6.5 : 4.2) * (1 - 0.3 * u);
      batch
        ..streak(
          x,
          y,
          b.x + dx * reachBefore,
          b.y + dy * reachBefore + dropBefore,
          width,
          NewYearBatch.tint(ink.color, 0.85 * alpha),
          NewYearBatch.tint(ink.color, 0.05 * alpha),
        )
        ..sprite(ink.spark, x, y, radius, alpha);
    }
  }

  static double city(
    Canvas canvas,
    FestiveLayout layout,
    NewYearSky sky,
    NewYearArt art, {
    required double lit,
  }) {
    final size = layout.size, time = sky.time;
    final w = layout.villageWidth, h = layout.villageHeight;
    final box = Rect.fromLTWH(
      (size.width - w) / 2,
      size.height -
          h +
          layout.villageDrop * (1 - lit) +
          4 +
          (1 - sky.presence) * h * 0.9,
      w,
      h,
    );
    final glow = ui.lerpDouble(0.42, 1, lit)!;
    final quay = box.top + h * 0.74;
    if (sky.presence <= 0) return quay;
    final paint = Paint()..filterQuality = FilterQuality.low;
    canvas
      ..drawImageRect(art.shade, wholeImage(art.shade), box, paint)
      ..drawImageRect(
        art.city,
        wholeImage(art.city),
        box,
        paint..color = Color.fromRGBO(0, 0, 0, glow),
      );
    tinted(
      canvas,
      box,
      sky,
      art.cityLeft,
      art.cityRight,
      0.40 * ui.lerpDouble(0.6, 1, lit)!,
    );
    batch.sprite(
      NewYearSprite.goldGlow,
      box.center.dx,
      box.top + h * 0.62,
      w * 0.5,
      0.34 * glow,
      tall: w * 0.21,
    );
    for (var i = 0; i < 34; i++) {
      final q = newYearWave(i * 7.3, time * 1.7 + i);
      batch.sprite(
        NewYearSprite.warm,
        box.left + (i * 0.618 % 1) * w,
        box.top + (0.745 + 0.23 * (i * 0.37 % 1)) * h,
        (5 + 12 * (i * 0.73 % 1)) * w / 1090,
        glow * 0.34 * q * q,
        tall: 1.3,
      );
    }
    final radius = w * 0.068, k = w / 1090;
    wheel(Offset(box.center.dx, box.top + h * 0.361), radius, k, glow, time);
    for (var i = 0; i < 5; i++) {
      batch.sprite(
        _inks[((time * 0.9).floor() + i) % 4].glow,
        box.center.dx,
        quay + (i * 0.045 + 0.02) * h,
        radius * (1.1 - 0.16 * i),
        glow * (0.16 + 0.06 * math.sin(time * 3 + i * 2)),
        tall: 5 * k,
      );
    }
    return quay;
  }

  static void tinted(
    Canvas canvas,
    Rect box,
    NewYearSky sky,
    ui.Image left,
    ui.Image right,
    double strength,
  ) {
    for (final (image, flash) in [(left, sky.left), (right, sky.right)]) {
      if (flash <= 0.01) continue;
      canvas.drawImageRect(
        image,
        wholeImage(image),
        box,
        Paint()
          ..blendMode = BlendMode.plus
          ..filterQuality = FilterQuality.low
          ..color = Color.fromRGBO(0, 0, 0, (flash * strength).clamp(0.0, 1.0))
          ..colorFilter = ColorFilter.mode(sky.ink.color, BlendMode.modulate),
      );
    }
  }

  static void wheel(
    Offset hub,
    double radius,
    double scale,
    double alpha,
    double time,
  ) {
    final turn = time * 0.16, mode = (time / 5).floor() % 3;
    const full = math.pi * 2;
    int colour(double u, double angle) => switch (mode) {
      0 => ((angle / full * 2 + u * 1.4 - time * 0.55) * 2).floor(),
      1 => (u * 3 - time * 1.4).floor(),
      _ => (angle / full * 6 + time * 0.9).floor(),
    };
    double glow(double u, double angle) =>
        0.45 +
        0.55 * newYearWave(mode == 1 ? u * 9 : angle * 3 + u * 5, -time * 2.4);
    void dot(double x, double y, double r, NewYearInk ink, double a) =>
        batch.sprite(ink.spark, x, y, r, alpha * a);

    batch.sprite(
      NewYearSprite.goldGlow,
      hub.dx,
      hub.dy,
      radius * 1.7,
      alpha * 0.30,
    );
    final spoke = NewYearBatch.tint(const Color(0xFFE2D6FF), 0.35 * alpha);
    for (var i = 0; i < 16; i++) {
      final angle = turn + i / 16 * full;
      final dx = math.cos(angle) * radius, dy = math.sin(angle) * radius;
      batch.streak(
        hub.dx,
        hub.dy,
        hub.dx + dx,
        hub.dy + dy,
        0.9 * scale,
        spoke,
      );
      for (var j = 1; j < 9; j++) {
        final u = j / 9;
        dot(
          hub.dx + dx * u,
          hub.dy + dy * u,
          2.6 * scale,
          _inks[colour(u, angle - turn) & 3],
          glow(u, angle),
        );
      }
    }
    for (var i = 0; i < 72; i++) {
      final angle = turn + i / 72 * full;
      final dx = math.cos(angle) * radius, dy = math.sin(angle) * radius;
      dot(
        hub.dx + dx,
        hub.dy + dy,
        3 * scale,
        _inks[colour(1, angle - turn) & 3],
        0.5 + 0.5 * glow(1, angle),
      );
      if (i.isOdd) {
        dot(
          hub.dx + dx * 0.92,
          hub.dy + dy * 0.92,
          2 * scale,
          NewYearInk.white,
          0.45,
        );
      }
    }
    final cabin = NewYearBatch.tint(const Color(0xFFFFE2A0), alpha * 0.9);
    for (var i = 0; i < 16; i++) {
      final angle = turn + (i + 0.5) / 16 * full;
      batch.foil(
        hub.dx + math.cos(angle) * radius * 1.04,
        hub.dy + math.sin(angle) * radius * 1.04 + 3 * scale,
        4.4 * scale,
        2.6 * scale,
        0,
        cabin,
      );
    }
    dot(hub.dx, hub.dy, 9 * scale, NewYearInk.white, 0.9);
  }

  static void confetti(NewYearSky sky, double strength) {
    for (final f in sky.flakes) {
      if (f.near) {
        batch.sprite(
          NewYearSprite.bokeh,
          f.x,
          f.y,
          f.height * 1.6,
          0.13 * strength,
        );
      } else {
        f.add(batch, (0.42 + 0.5 * f.depth) * strength);
      }
    }
  }

  static void balloons(
    Canvas canvas,
    NewYearSky sky,
    NewYearArt art, {
    required bool rising,
  }) {
    final layout = sky.layout;
    if (layout == null || sky.held) return;
    final t = sky.time, size = layout.size;
    final cell = Size(art.balls.width / 4, art.balls.height / 3);
    final placed = <(int, double, double, double, double)>[];
    for (final (i, b) in sky.balloons.indexed) {
      final k = sky.landing
          ? newYearSpan(t, 0.25 + i * 0.13, 2.75 + i * 0.13)
          : 1.0;
      if (k <= 0 || (k < 1) != rising) continue;
      final back = b.popped > 0 ? newYearSpan(b.popped, 1.1, 1.9) : 1.0;
      if (back <= 0) continue;
      final m = festiveEase(newYearSpan(k, 0.38, 1));
      final slot = layout.balloon(i);
      final h =
          ui.lerpDouble(layout.balloonStart, layout.balloonHeight, m)! *
          (back < 1 ? 1 - math.pow(1 - back, 3) * math.cos(back * 9) : 1);
      final x =
          ui.lerpDouble(
            size.width * (0.5 + (i - 1.5) * (layout.tablet ? 0.16 : 0.235)),
            slot.dx + b.x,
            m,
          )! +
          (1 - m) * 9 * math.sin(t * 2 + i);
      final y =
          ui.lerpDouble(
            size.height + layout.balloonStart,
            slot.dy + b.y,
            1 - math.pow(1 - k, 2.1).toDouble(),
          )! +
          2.2 * math.sin(t * 1.25 + i * 1.3);
      final turn =
          0.05 * math.sin(t * 0.9 + i * 2) +
          b.vx * 0.0016 +
          (1 - m) * 0.10 * math.sin(t * 2.3 + i);
      placed.add((i, x, y, h, turn));
      final string = NewYearBatch.tint(const Color(0xFFE8C07A), 0.55);
      var px = x, py = y + h * 0.5;
      for (var s = 1; s <= 5; s++) {
        final u = s / 5;
        final nx =
            x +
            (4 * math.sin(t * 0.7 + i) - b.vx * 0.06) * u +
            4 * math.sin(u * 5 + t + i) * u * (1 - u);
        final ny = y + h * (0.5 + 1.05 * u);
        batch.streak(px, py, nx, ny, 0.8, string);
        px = nx;
        py = ny;
      }
    }
    if (placed.isEmpty) return;
    batch.draw(canvas);
    for (final (row, flash) in [(0, 1.0), (1, sky.left), (2, sky.right)]) {
      if (flash <= 0.02) continue;
      for (final (i, x, y, h, turn) in placed) {
        final high = h * 1.389 / 2, wide = high * cell.width / cell.height;
        final c = math.cos(turn), s = math.sin(turn);
        final ax = c * wide, ay = s * wide, bx = -s * high, by = c * high;
        batch.quad(
          Offset(i * cell.width, row * cell.height) & cell,
          x - ax - bx,
          y - ay - by,
          x + ax - bx,
          y + ay - by,
          x + ax + bx,
          y + ay + by,
          x - ax + bx,
          y - ay + by,
          NewYearBatch.white(flash),
        );
      }
      batch.draw(
        canvas,
        shader: art.ballsShader,
        blend: row == 0 ? BlendMode.srcOver : BlendMode.plus,
      );
    }
  }

  static void front(Canvas canvas, NewYearSky sky) {
    final art = NewYearArt.loaded.value;
    for (final f in sky.foils) {
      f.add(batch, f.life * 2);
    }
    batch.draw(canvas);
    if (art != null) balloons(canvas, sky, art, rising: true);
    for (final s in sky.sparks) {
      s.add(batch);
    }
    batch.draw(canvas, blend: BlendMode.plus);
  }
}

abstract final class NewYearFuse {
  static const _turn = 2.6;

  static Offset _on(double at, Size size, double r) {
    final w = size.width, h = size.height, bend = math.pi * r / 2;
    final sides = [w - 2 * r, bend, h - 2 * r, bend];
    final around = 2 * (sides[0] + sides[1] + sides[2] + sides[3]);
    var s = at % around, side = 0;
    while (s > sides[side % 4]) {
      s -= sides[side++ % 4];
    }
    final c = math.cos(s / r) * r, k = math.sin(s / r) * r;
    return switch (side % 8) {
      0 => Offset(r + s, 0),
      1 => Offset(w - r + k, r - c),
      2 => Offset(w, r + s),
      3 => Offset(w - r + c, h - r + k),
      4 => Offset(w - r - s, h),
      5 => Offset(r - k, h - r + c),
      6 => Offset(0, h - r - s),
      _ => Offset(r - c, r - k),
    };
  }

  static (Offset, double, double)? at(
    Size size,
    double radius, {
    required int seed,
    required double time,
  }) {
    if (size.width < 4 * radius || size.height < 2 * radius) return null;
    final around = 2 * (size.width + size.height) - (8 - 2 * math.pi) * radius;
    final double along, strength;
    if (size.width > 300) {
      along = time * around / (size.width > 460 ? 6.5 : 5.2);
      strength = 1;
    } else {
      final turn = time / _turn, whole = turn.floor();
      if ((whole + seed) % 5 != 0) return null;
      along = (turn - whole) * around;
      strength = 1 - newYearSpan(turn - whole, 0.9, 1);
    }
    return (_on(along, size, radius), along, strength);
  }

  static void paint(
    Canvas canvas,
    Size size,
    double radius, {
    required int seed,
    required double time,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..blendMode = BlendMode.plus
        ..color = const Color(0x4DFFBE5C),
    );
    final fuse = at(size, radius, seed: seed, time: time);
    if (fuse == null) return;
    final (head, along, strength) = fuse;
    final batch = NewYearPainting.batch;
    final trail = size.width > 200 ? 170 : 90;
    const steps = 22;
    var from = head;
    for (var i = 1; i <= steps; i++) {
      final to = _on(along - trail * i / steps, size, radius);
      final k = 1 - i / steps;
      batch.streak(
        from.dx,
        from.dy,
        to.dx,
        to.dy,
        0.9 + 1.6 * k,
        NewYearBatch.tint(
          i < 5 ? const Color(0xFFFFF0C8) : const Color(0xFFFFAE42),
          strength * k * k * 0.9,
        ),
      );
      from = to;
    }
    final glow = 17 + 3 * math.sin(time * 47);
    batch
      ..sprite(NewYearSprite.warm, head.dx, head.dy, glow * 1.5, strength)
      ..sprite(NewYearSprite.gold, head.dx, head.dy, glow * 0.7, strength);
  }
}
