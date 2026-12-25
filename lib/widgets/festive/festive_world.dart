import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

double festiveEase(double x) {
  final v = x.clamp(0.0, 1.0);
  return v * v * (3 - 2 * v);
}

class FestiveSleigh {
  double progress = 0;
  double x = 0;
  double y = 0;
  double angle = 0;
  double speed = 0;
}

class FestiveSpark {
  FestiveSpark({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.fade,
    required this.phase,
  });

  double x, y, vx, vy;
  double life = 1;
  final double radius, fade, phase;
}

class FestiveLayout {
  const FestiveLayout({
    required this.size,
    required this.top,
    required this.tablet,
  });

  final Size size;
  final double top;
  final bool tablet;

  double get chrome => top + (tablet ? 118 : 100);
  double get auroraTop => chrome - (tablet ? 206 : 174);
  double get auroraHeight => tablet ? 306 : 244;
  double get auroraAlpha => tablet ? 0.95 : 0.92;
  Offset get moon => tablet
      ? Offset(size.width - 264, chrome - 30)
      : Offset(size.width - 56, chrome - 21);
  double get moonRadius => tablet ? 30 : 17;
  double get villageWidth => math.max(tablet ? 1280 : 1090, size.width);
  double get villageHeight => villageWidth * 340 / 1280;
  double get villageDrop => tablet ? 128 : 92;
  double get villageDim => tablet ? 0.36 : 0.34;
  double get sleighWidth => tablet ? 390 : 246;
  double get sleighTime => tablet ? 6.2 : 5;
  double get sleighFrom => chrome + (tablet ? 72 : 86);
  double get sleighTo => chrome - (tablet ? 20 : 58);
  double get sleighArc => tablet ? 26 : 34;

  @override
  bool operator ==(Object other) =>
      other is FestiveLayout &&
      other.size == size &&
      other.top == top &&
      other.tablet == tablet;

  @override
  int get hashCode => Object.hash(size, top, tablet);
}

class FestiveWorld extends ChangeNotifier {
  static final shared = FestiveWorld();

  static const frame = Duration(microseconds: 1000000 ~/ 30);
  static const sleighDelay = Duration(milliseconds: 900);

  final _random = math.Random();
  final _holds = <Object>{};
  Timer? _timer;
  double _untilSleigh = -1;
  bool _greeted = false;

  double time = 0;
  double step = 0;
  double arrival = 0;
  bool landing = false;
  double wind = 0;
  double gust = 0;
  double scroll = 0;
  double drift = 0;
  double lit = 0;
  double _scrollTo = 0;
  double _litTo = 0;
  bool _staged = false;
  bool _town = true;
  int snowfall = 0;
  FestiveSleigh? sleigh;
  final sparks = <FestiveSpark>[];

  FestiveLayout? layout;

  final sky = NewYearSky();
  FestiveSeason _season = FestiveSeason.christmas;
  bool _awaiting = false;

  bool get newYear => _season == FestiveSeason.newYear;
  int get fills => snowfall + sky.refills;

  bool get running => _timer != null;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _sync();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    _sync();
  }

  void stage({
    required bool on,
    bool town = true,
    FestiveSeason season = FestiveSeason.christmas,
    bool awaiting = false,
  }) {
    _staged = on;
    _town = town;
    _awaiting = awaiting;
    final entered = _enter(season);
    if (newYear) _raise(entered);
    _sync();
  }

  bool _enter(FestiveSeason season) {
    if (season == _season) return false;
    _season = season;
    arrival = 0;
    landing = false;
    sleigh = null;
    sparks.clear();
    return true;
  }

  void _raise(bool entered) {
    if (_awaiting) {
      if (!sky.held) sky.hold();
      return;
    }
    if (_holds.contains(#intro)) return;
    if (_holds.contains(#slow)) {
      if (sky.held) _settle();
      return;
    }
    if (!_staged) {
      if (sky.held) _settle();
    } else if (entered) {
      sky
        ..hold()
        ..land();
    } else {
      sky.land(rise: false);
    }
  }

  void _settle() {
    step = 2;
    sky.settle();
    notifyListeners();
  }

  void perform(double dt, {required bool seen}) {
    step = dt;
    time += dt;
    sky.advance(dt);
    if (seen) notifyListeners();
  }

  void hold(Object by, {required bool held}) {
    held ? _holds.add(by) : _holds.remove(by);
    _sync();
  }

  void _sync() {
    final run = _staged && hasListeners && _holds.isEmpty;
    if (run == running) return;
    if (run) {
      _timer = Timer.periodic(
        frame,
        (_) => advance(frame.inMicroseconds / 1e6),
      );
      if (!_greeted) {
        _greeted = true;
        _callSleigh();
      }
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _callSleigh() => _untilSleigh = sleighDelay.inMilliseconds / 1000;

  void approach(FestiveSeason season) {
    _enter(season);
    if (newYear) sky.hold();
    arrival = newYear ? 0 : 1;
    landing = false;
    _greeted = true;
    scroll = _scrollTo = 0;
    sleigh = null;
    sparks.clear();
    hold(#intro, held: true);
  }

  void land({double? at}) {
    hold(#intro, held: false);
    if (newYear && !_awaiting) sky.land();
    if (arrival == 0 || landing) return;
    time = at ?? time;
    landing = at != null;
    if (!landing) arrival = 0;
    _callSleigh();
    snowfall++;
  }

  void celebrate() {
    if (newYear) return sky.celebrate();
    gust = 1;
    snowfall++;
    fly();
  }

  void fly() {
    if (!running || layout == null || sleigh != null) return;
    sleigh = FestiveSleigh();
  }

  void freeze() {
    if (newYear) {
      _settle();
    } else {
      advance(2);
      sleigh = null;
      sparks.clear();
      notifyListeners();
    }
    hold(#slow, held: true);
  }

  void scrolled(double offset, {double by = 0}) {
    _scrollTo = offset;
    drift += by;
  }

  void light(double amount) => _litTo = amount;

  @visibleForTesting
  void reset() {
    _holds.clear();
    _staged = false;
    _sync();
    snowfall = 0;
    arrival = 0;
    landing = false;
    _greeted = false;
    _untilSleigh = -1;
    time = 0;
    gust = 0;
    scroll = _scrollTo = drift = 0;
    lit = _litTo = 0;
    sleigh = null;
    sparks.clear();
    layout = null;
    _season = FestiveSeason.christmas;
    _awaiting = false;
    sky.settle();
  }

  void advance(double dt) {
    step = dt;
    time += dt;
    if (landing) {
      arrival = math.max(0, arrival - dt / 0.9);
      if (arrival == 0) landing = false;
    }
    scroll += (_scrollTo - scroll) * math.min(1, dt * 12);
    lit += ((_town ? _litTo : 0) - lit) * math.min(1, dt * 8);
    if (newYear) {
      sky
        ..low = festiveEase(lit)
        ..advance(dt, scrolled: drift);
      drift = 0;
      notifyListeners();
      return;
    }
    if (_untilSleigh > 0) {
      _untilSleigh -= dt;
      if (_untilSleigh <= 0) fly();
    }
    gust *= math.pow(0.35, dt);
    wind = 9 * math.sin(time * 0.23) + 6 * math.sin(time * 0.61 + 1);
    _moveSleigh(dt);
    for (final s in sparks) {
      s.life -= dt * s.fade;
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vx *= 1 - 1.1 * dt;
      s.vy += (24 - s.vy) * dt;
    }
    sparks.removeWhere((s) => s.life <= 0);
    notifyListeners();
  }

  void _moveSleigh(double dt) {
    final s = sleigh, l = layout;
    if (s == null || l == null) return;
    s.progress += dt / l.sleighTime;
    if (s.progress >= 1) {
      sleigh = null;
      return;
    }
    final w = l.sleighWidth;
    double x(double u) =>
        lerpDouble(-w * 1.05, l.size.width + w * 0.15, u)! + w / 2;
    double y(double u) =>
        lerpDouble(l.sleighFrom, l.sleighTo, u)! -
        math.sin(u * math.pi) * l.sleighArc;
    final u = s.progress;
    s
      ..x = x(u)
      ..y = y(u) + 3 * math.sin(time * 5.2)
      ..angle = math
          .atan2(y(u + 0.01) - y(u - 0.01), x(u + 0.01) - x(u - 0.01))
          .clamp(-0.3, 0.3)
      ..speed = (x(u + 0.01) - x(u - 0.01)) / 0.02 / l.sleighTime;
    double r() => _random.nextDouble();
    for (var i = 0; i < (l.tablet ? 5 : 3); i++) {
      sparks.add(
        FestiveSpark(
          x: s.x - w * (0.40 - r() * 0.30),
          y: s.y + w * (0.10 + r() * 0.05),
          vx: s.speed * (0.10 + 0.30 * r()),
          vy: -8 + r() * 30,
          radius: (1.4 + r() * 3.4) * (l.tablet ? 1.35 : 1),
          fade: 0.34 + r() * 0.5,
          phase: r() * 9,
        ),
      );
    }
  }
}
