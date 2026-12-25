import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';

double newYearSpan(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

double newYearOut(double x) =>
    1 - math.pow(1 - x.clamp(0.0, 1.0), 3).toDouble();

double newYearWave(double x, double t) =>
    0.5 + 0.5 * math.sin(x + 1.7 * math.sin(x * 0.37 + t) + t * 0.6);

extension NewYearLayout on FestiveLayout {
  bool get _roomy => tablet && size.width >= 1000;
  double get balloonHeight => _roomy
      ? 70
      : tablet
      ? 40
      : math.min(38, (size.width - 254) / 3.14);
  double get balloonStart => tablet ? 200 : 128;
  double get burstRadius => tablet ? 128 : 82;

  Offset balloon(int i) => Offset(
    size.width -
        (_roomy ? 270 : 22 + balloonHeight * 1.57) +
        (i - 1.5) * balloonHeight * 0.78,
    _roomy ? chrome : chrome - (tablet ? 24 : 28),
  );
}

enum NewYearBurstKind {
  peony(sparks: 74, life: 1.55, slow: 3.4, fall: 9, tail: 0.13),
  willow(sparks: 62, life: 2.9, slow: 2.1, fall: 17, tail: 0.42),
  ring(sparks: 58, life: 1.6, slow: 3.4, fall: 9, tail: 0.13),
  palm(sparks: 13, life: 2.1, slow: 2.4, fall: 26, tail: 0.34);

  const NewYearBurstKind({
    required this.sparks,
    required this.life,
    required this.slow,
    required this.fall,
    required this.tail,
  });

  final int sparks;
  final double life, slow, fall, tail;
}

class NewYearRocket {
  NewYearRocket({
    required this.from,
    required this.to,
    required this.flight,
    required this.kind,
    required this.scale,
  });

  final Offset from;
  final Offset to;
  final double flight;
  final NewYearBurstKind kind;
  final double scale;
  double lift = 0;
  double time = 0;
}

class NewYearBurst {
  NewYearBurst({
    required this.x,
    required this.y,
    required this.radius,
    required this.ink,
    required this.kind,
    required this.sparks,
    required this.power,
  });

  final double x, radius, power;
  final NewYearInk ink;
  final NewYearBurstKind kind;
  final Float32List sparks;
  double y;
  double time = 0;
}

class NewYearFoil {
  NewYearFoil(math.Random random, this.depth)
    : colors = _papers[_picks[random.nextInt(_picks.length)]],
      width = (2.4 + 2.2 * random.nextDouble()) * (0.55 + 0.62 * depth) * 1.25,
      height = (4 + 4.4 * random.nextDouble()) * (0.55 + 0.62 * depth) * 1.25,
      turn = random.nextDouble() * math.pi * 2,
      spin =
          (1.6 + 3.2 * random.nextDouble()) *
          (random.nextDouble() < 0.5 ? 1 : -1),
      phase = random.nextDouble() * math.pi * 2,
      sway = 0.5 + random.nextDouble();

  static const _picks = [0, 0, 0, 0, 1, 1, 2, 2, 3, 4];
  static const _papers = [
    [
      Color(0xFF7A4A0E),
      Color(0xFFD9962B),
      Color(0xFFFFD27A),
      Color(0xFFFFF6DC),
    ],
    [
      Color(0xFF8A6A3A),
      Color(0xFFE2C08A),
      Color(0xFFFBE6BE),
      Color(0xFFFFFFFF),
    ],
    [
      Color(0xFF4B6A0C),
      Color(0xFF9CCB22),
      Color(0xFFD2FF5C),
      Color(0xFFF8FFDF),
    ],
    [
      Color(0xFF7E8290),
      Color(0xFFC3C8D4),
      Color(0xFFF1F3F8),
      Color(0xFFFFFFFF),
    ],
    [
      Color(0xFF7E1E4C),
      Color(0xFFD2497F),
      Color(0xFFFF8DBB),
      Color(0xFFFFE6F0),
    ],
  ];

  final double depth;
  final List<Color> colors;
  final double width, height, spin, phase, sway;
  double turn;
  double x = 0, y = 0, vx = 0, vy = 0;
  double life = 1;
  bool falling = false;

  void add(NewYearBatch batch, double alpha) {
    if (alpha <= 0.004) return;
    final c = math.cos(turn);
    final shine = c > 0.9
        ? 3
        : c > 0.25
        ? 2
        : c > -0.35
        ? 1
        : 0;
    batch.foil(
      x,
      y,
      width,
      height * math.max(0.12, c.abs()),
      phase + turn * 0.35,
      NewYearBatch.tint(colors[shine], alpha),
    );
  }
}

class NewYearFlake extends NewYearFoil {
  NewYearFlake(super.random, super.depth, {required this.near});

  final bool near;
}

class NewYearSpark {
  NewYearSpark({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.fade,
  });

  double x, y, vx, vy;
  double life = 1;
  final double fade;

  static bool fly(List<NewYearSpark> sparks, double dt) {
    if (sparks.isEmpty) return false;
    for (final s in sparks) {
      s
        ..life -= dt * s.fade
        ..vy += 150 * dt
        ..vx *= 1 - 1.4 * dt
        ..x += s.vx * dt
        ..y += s.vy * dt;
    }
    sparks.removeWhere((s) => s.life <= 0);
    return true;
  }

  void add(NewYearBatch batch) {
    final color = NewYearBatch.tint(
      life > 0.6 ? const Color(0xFFFFF6DE) : const Color(0xFFFFB347),
      life * 1.4,
    );
    batch.streak(x, y, x - vx * 0.03, y - vy * 0.03, 1.4, color);
  }
}

class NewYearBalloon {
  double x = 0, y = 0, vx = 0, vy = 0;
  double popped = 0;
}

class NewYearSky {
  final random = math.Random(27);
  final rockets = <NewYearRocket>[];
  final bursts = <NewYearBurst>[];
  final foils = <NewYearFoil>[];
  final sparks = <NewYearSpark>[];
  final flakes = <NewYearFlake>[];
  final balloons = List.generate(4, (_) => NewYearBalloon());
  final _plan = <(double, double, NewYearBurstKind?, double)>[];

  FestiveLayout? _layout;
  double time = 0;
  double step = 0;
  double presence = 1;
  double left = 0, right = 0;
  double low = 0;
  double droneTime = 0;
  int refills = 0;
  NewYearInk ink = NewYearInk.gold;
  bool held = false;
  bool landing = false;
  bool scripted = false;
  double _next = 1.1;

  FestiveLayout? get layout => _layout;

  final dressed = ValueNotifier(false);

  void _dress() {
    final now = !held && (!landing || time > 1.9);
    if (now == dressed.value) return;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      dressed.value = now;
      return;
    }
    scheduler.addPostFrameCallback((_) => _dress());
  }

  bool get busy => foils.isNotEmpty || sparks.isNotEmpty || (landing && !held);

  double _r() => random.nextDouble();

  void fit(FestiveLayout layout) {
    if (layout == _layout) return;
    final sized = _layout?.size == layout.size;
    _layout = layout;
    if (sized) return;
    final count = layout.tablet ? 130 : 66;
    flakes
      ..clear()
      ..addAll([
        for (var i = 0; i < count; i++)
          NewYearFlake(
              random,
              math.pow(i / count, 1.3).toDouble(),
              near: i > count * 0.95,
            )
            ..x = _r() * layout.size.width
            ..y = _r() * layout.size.height,
      ]);
  }

  void hold() {
    held = true;
    landing = false;
    presence = 1;
    time = 0;
    droneTime = 0;
    clear();
    for (final b in balloons) {
      b
        ..x = 0
        ..y = 0
        ..vx = 0
        ..vy = 0
        ..popped = 0;
    }
    _dress();
  }

  void clear() {
    rockets.clear();
    bursts.clear();
    foils.clear();
    sparks.clear();
    _plan.clear();
    left = right = 0;
  }

  void land({bool rise = true}) {
    if (!held) return;
    held = false;
    landing = true;
    presence = rise ? 0 : 1;
    time = 0;
    _next = 5.4;
    refills++;
    _rain(tablet: 230, phone: 130, reach: 0.55, speed: 300);
    volley(after: 1.5);
  }

  void settle() {
    if (held) refills++;
    held = false;
    landing = false;
    presence = 1;
    clear();
    _dress();
  }

  void _rain({
    required int tablet,
    required int phone,
    required double reach,
    required double speed,
  }) {
    final layout = _layout;
    if (layout == null) return;
    for (var i = 0; i < (layout.tablet ? tablet : phone); i++) {
      foils.add(
        NewYearFoil(random, 0.3 + 0.7 * _r())
          ..x = _r() * layout.size.width
          ..y = -10 - _r() * layout.size.height * reach
          ..vx = (_r() - 0.5) * 40
          ..vy = speed + 160 * _r()
          ..falling = true,
      );
    }
  }

  void volley({double after = 0.1}) {
    final layout = _layout;
    if (layout == null) return;
    for (var i = 0; i < (layout.tablet ? 9 : 7); i++) {
      _plan.add((
        time + after + (i < 3 ? 0 : 0.42 * (i - 2)),
        i < 3 ? const [0.5, 0.18, 0.84][i] : 0.1 + 0.8 * _r(),
        i < 3 ? NewYearBurstKind.willow : null,
        i < 3 ? 1.15 : 1,
      ));
    }
  }

  void celebrate() {
    final layout = _layout;
    if (layout == null) return;
    burstAt(
      Offset(layout.size.width / 2, layout.chrome * 0.5),
      NewYearBurstKind.willow,
      1.35,
    );
    refills++;
    _rain(tablet: 150, phone: 80, reach: 0.4, speed: 280);
    volley(after: 0.7);
  }

  void burstAt(Offset at, NewYearBurstKind kind, double scale) => _burst(
    NewYearRocket(from: at, to: at, flight: 0, kind: kind, scale: scale),
  );

  void rise(
    Offset from,
    Offset to,
    double flight,
    NewYearBurstKind kind,
    double scale,
  ) => rockets.add(
    NewYearRocket(from: from, to: to, flight: flight, kind: kind, scale: scale),
  );

  void light(Offset at) {
    if (!held) burstAt(at, _anyKind(), 1);
  }

  void shoot(double across, {NewYearBurstKind? kind, double scale = 1}) {
    final layout = _layout;
    if (layout == null) return;
    final size = layout.size, atEnd = low > 0.6;
    final tail = layout.tablet ? 430.0 : 400.0;
    final top = atEnd ? size.height - tail + 26 : 24.0;
    final bottom = atEnd ? size.height - tail * 0.7 : layout.chrome - 34;
    final u = atEnd
        ? across
        : lerpDouble(layout.tablet ? 0.3 : 0.42, 1, across.clamp(0.0, 1.0))!;
    final to = Offset(u * size.width, lerpDouble(top, bottom, _r())!);
    rockets.add(
      NewYearRocket(
        from: Offset(
          to.dx + (_r() - 0.5) * 70,
          size.height * (atEnd ? 0.94 : 0.8),
        ),
        to: to,
        flight: 0.62 + 0.2 * _r(),
        kind: kind ?? _anyKind(),
        scale: scale,
      ),
    );
  }

  NewYearBurstKind _anyKind() => const [
    NewYearBurstKind.peony,
    NewYearBurstKind.willow,
    NewYearBurstKind.ring,
    NewYearBurstKind.palm,
    NewYearBurstKind.peony,
  ][random.nextInt(5)];

  void _burst(NewYearRocket rocket) {
    final layout = _layout;
    if (layout == null) return;
    final kind = rocket.kind;
    final radius = layout.burstRadius * (0.8 + 0.5 * _r()) * rocket.scale;
    final tilt = _r() * math.pi * 2, squash = 0.35 + 0.4 * _r();
    final sparks = Float32List(kind.sparks * 4);
    for (var i = 0; i < kind.sparks; i++) {
      final double dx, dy, reach;
      if (kind == NewYearBurstKind.ring && i < 40) {
        final a = i / 40 * math.pi * 2;
        final x = math.cos(a), y = math.sin(a) * squash;
        dx = x * math.cos(tilt) - y * math.sin(tilt);
        dy = x * math.sin(tilt) + y * math.cos(tilt);
        reach = 1;
      } else if (kind == NewYearBurstKind.palm) {
        final a = i / kind.sparks * math.pi * 2 + _r() * 0.3;
        dx = math.cos(a);
        dy = math.sin(a) * 0.9 - 0.25;
        reach = 0.8 + 0.3 * _r();
      } else {
        final z = 2 * _r() - 1, a = _r() * math.pi * 2;
        final q =
            math.sqrt(1 - z * z) * (kind == NewYearBurstKind.ring ? 0.42 : 1);
        dx = math.cos(a) * q;
        dy = math.sin(a) * q;
        reach = 0.86 + 0.28 * _r();
      }
      sparks
        ..[i * 4] = dx * reach * radius
        ..[i * 4 + 1] = dy * reach * radius
        ..[i * 4 + 2] = i < 40 ? 1 : 0
        ..[i * 4 + 3] = _r();
    }
    ink = kind == NewYearBurstKind.willow || kind == NewYearBurstKind.palm
        ? NewYearInk.gold
        : const [
            NewYearInk.gold,
            NewYearInk.lime,
            NewYearInk.gold,
            NewYearInk.rose,
            NewYearInk.sky,
            NewYearInk.gold,
          ][random.nextInt(6)];
    final at = rocket.to;
    bursts.add(
      NewYearBurst(
        x: at.dx,
        y: at.dy + rocket.lift,
        radius: radius,
        ink: ink,
        kind: kind,
        sparks: sparks,
        power: (radius / layout.burstRadius).clamp(0.7, 1.3),
      ),
    );
    for (final (i, b) in balloons.indexed) {
      final p = layout.balloon(i);
      final dx = p.dx - at.dx, dy = p.dy - at.dy;
      final d = math.sqrt(dx * dx + dy * dy) + 30;
      if (d >= radius * 2.4) continue;
      b
        ..vx += dx / d * 5200 / d
        ..vy += dy / d * 5200 / d;
    }
  }

  int? balloonAt(Offset point) {
    final layout = _layout;
    if (layout == null || !dressed.value || landing) {
      return null;
    }
    for (var i = 0; i < balloons.length; i++) {
      final d = point - layout.balloon(i);
      if (balloons[i].popped == 0 &&
          d.dx.abs() < layout.balloonHeight * 0.4 &&
          d.dy.abs() < layout.balloonHeight * 0.6) {
        return i;
      }
    }
    return null;
  }

  void pop(int i) {
    final layout = _layout;
    if (layout == null || balloons[i].popped > 0) return;
    balloons[i].popped = 0.001;
    final at = layout.balloon(i);
    for (var k = 0; k < 34; k++) {
      final a = _r() * math.pi * 2, v = 60 + 230 * _r();
      foils.add(
        NewYearFoil(random, 0.25 + 0.5 * _r())
          ..x = at.dx
          ..y = at.dy
          ..vx = math.cos(a) * v
          ..vy = math.sin(a) * v - 60
          ..life = 1.3,
      );
    }
    spray(at, 22, 120, 200, 2.6);
    for (final (j, b) in balloons.indexed) {
      if (j != i) b.vx += (j < i ? -1 : 1) * 130 / (j - i).abs();
    }
  }

  void spray(
    Offset at,
    int count,
    double slowest,
    double spread,
    double fade, {
    double down = 0,
    List<NewYearSpark>? into,
  }) {
    for (var k = 0; k < count; k++) {
      final a = _r() * math.pi * 2, v = slowest + spread * _r();
      (into ?? sparks).add(
        NewYearSpark(
          x: at.dx,
          y: at.dy,
          vx: math.cos(a) * v,
          vy: math.sin(a) * v + down,
          fade: fade + 2 * _r(),
        ),
      );
    }
  }

  void shed(Offset at, double taken, double speed) {
    if (foils.length >= 420) return;
    for (var q = 0; q < 3; q++) {
      if (_r() >= taken * 1.2) continue;
      foils.add(
        NewYearFoil(random, 0.25 + 0.5 * _r())
          ..x = at.dx + _r() * 3
          ..y = at.dy - _r() * 9 + 3
          ..vx = speed * (0.15 + _r() * 0.4) + (_r() - 0.5) * 90
          ..vy = -50 - _r() * 170
          ..life = 1.5,
      );
    }
  }

  void advance(double dt, {double scrolled = 0}) {
    final layout = _layout;
    step = dt;
    time += dt;
    if (layout == null) return;
    if (landing) {
      if (presence < 1) presence = festiveEase(newYearSpan(time, 0.5, 2.6));
      if (time > 3.3) {
        landing = false;
        presence = 1;
      }
    }
    _dress();
    if (low > 0.55) {
      droneTime += dt;
    } else {
      droneTime = 0;
    }
    _launch();
    _burn(dt, layout, scrolled);
    _float(dt, scrolled);
    NewYearSpark.fly(sparks, dt);
    _fall(dt, layout);
    _drift(dt, layout, scrolled);
  }

  void _launch() {
    _plan.removeWhere((p) {
      final (at, across, kind, scale) = p;
      if (time < at) return false;
      shoot(across, kind: kind, scale: scale);
      return true;
    });
    if (held || scripted || time <= _next) return;
    if (low > 0.6) {
      final s = _r();
      shoot(s < 0.5 ? s * 0.3 : 1.15 - s * 0.3);
      _next = time + 1.4 + 1.8 * _r();
      return;
    }
    shoot(0.08 + 0.84 * _r());
    if (_r() < 0.3) shoot(0.08 + 0.84 * _r());
    _next = time + 1.7 + 2.3 * _r();
  }

  void _burn(double dt, FestiveLayout layout, double scrolled) {
    rockets.removeWhere((s) {
      s
        ..time += dt
        ..lift -= scrolled * 0.25;
      if (s.time < s.flight) return false;
      _burst(s);
      return true;
    });
    var l = 0.0, r = 0.0;
    for (final b in bursts) {
      b
        ..time += dt
        ..y -= scrolled * 0.25;
      final flash =
          b.power *
          math.exp(-b.time * 3.1) *
          (1 + 0.25 * math.sin(b.time * 40) * math.exp(-b.time * 2));
      final u = (b.x / layout.size.width).clamp(0.0, 1.0);
      l += flash * (1 - u * 0.8);
      r += flash * (0.2 + u * 0.8);
    }
    bursts.removeWhere((b) => b.time >= b.kind.life);
    left = l < 0.01 ? 0 : math.min(1.3, l);
    right = r < 0.01 ? 0 : math.min(1.3, r);
  }

  void _float(double dt, double scrolled) {
    for (final b in balloons) {
      if (b.popped > 0) {
        b.popped += dt;
        if (b.popped > 1.9) b.popped = 0;
      }
      b
        ..vy -= scrolled * 0.9
        ..vx += (-46 * b.x - 3.4 * b.vx) * dt
        ..vy += (-46 * b.y - 3.4 * b.vy) * dt
        ..x += b.vx * dt
        ..y = (b.y + b.vy * dt).clamp(-26.0, 26.0);
    }
  }

  void _fall(double dt, FestiveLayout layout) {
    if (foils.isEmpty) return;
    for (final f in foils) {
      f.turn += f.spin * dt * 3.4;
      if (f.falling) {
        f.vy += (190 - f.vy) * dt * 0.8;
        f.vx += 60 * math.sin(time * 3 + f.phase) * dt;
      } else {
        f
          ..life -= dt
          ..vy += 330 * dt
          ..vy *= 1 - 1.1 * dt
          ..vx *= 1 - 1.5 * dt;
      }
      f
        ..x += f.vx * dt
        ..y += f.vy * dt;
    }
    foils.removeWhere((f) => f.life <= 0 || f.y > layout.size.height + 12);
  }

  void _drift(double dt, FestiveLayout layout, double scrolled) {
    final w = layout.size.width, h = layout.size.height;
    final wind = 8 * math.sin(time * 0.23) + 6 * math.sin(time * 0.61 + 1);
    const m = 14.0;
    final span = h + 2 * m;
    for (final f in flakes) {
      f
        ..turn += f.spin * dt
        ..x +=
            (wind * (0.4 + f.depth) + 15 * math.sin(time * f.sway + f.phase)) *
            dt
        ..y +=
            (f.near ? 95 : 20 + 34 * f.depth) *
                (1 + 0.35 * math.sin(f.turn)) *
                dt -
            scrolled * (0.06 + 0.5 * f.depth);
      if (f.y > h + m) f.x = _r() * w;
      if (f.y > h + m || f.y < -m) f.y = (f.y + m) % span - m;
      if (f.x > w + m) f.x = -m;
      if (f.x < -m) f.x = w + m;
    }
  }
}
