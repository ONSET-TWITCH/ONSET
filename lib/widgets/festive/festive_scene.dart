import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_veil.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_drones.dart';
import 'package:onset/widgets/festive/new_year/new_year_scene.dart';

class FestiveScene extends StatefulWidget {
  const FestiveScene({
    super.key,
    required this.active,
    required this.night,
    required this.header,
    required this.tabs,
    required this.town,
    this.season = FestiveSeason.christmas,
    this.awaiting = false,
  });

  final FestiveSeason season;
  final bool awaiting;
  final bool active;
  final bool night;
  final bool town;
  final double header;
  final bool tabs;

  @override
  State<FestiveScene> createState() => _FestiveSceneState();
}

class _FestiveSceneState extends State<FestiveScene> {
  static const _slowFrame = Duration(milliseconds: 24);
  static const _sample = 90;

  final _world = FestiveWorld.shared;
  final _flakes = FestiveFlakes();
  final _drones = NewYearDrones();
  late final AppLifecycleListener _lifecycle;
  int _frames = 0;
  int _slow = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _world.hold(#background, held: false),
      onInactive: () => _world.hold(#background, held: true),
      onHide: () => _world.hold(#background, held: true),
    );
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stage();
  }

  @override
  void didUpdateWidget(FestiveScene old) {
    super.didUpdateWidget(old);
    _stage();
  }

  void _stage() {
    switch (widget.season) {
      case FestiveSeason.christmas:
        FestiveArt.load();
      case FestiveSeason.newYear:
        NewYearArt.load();
        if (widget.town) {
          _drones.make(
            tablet: isLargeScreenSize(MediaQuery.sizeOf(context)),
            greeting: context.l10n.newYearGreeting,
          );
        }
    }
    _world.stage(
      on: widget.active,
      town: widget.town,
      season: widget.season,
      awaiting: widget.awaiting,
    );
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _lifecycle.dispose();
    _world
      ..hold(#background, held: false)
      ..stage(on: false);
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!_world.running) return;
    for (final timing in timings) {
      _frames++;
      if (timing.rasterDuration > _slowFrame) _slow++;
    }
    if (_frames < _sample) return;
    if (_slow > _frames * 0.4) _world.freeze();
    _frames = 0;
    _slow = 0;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final tablet = isLargeScreenSize(MediaQuery.sizeOf(context));
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: switch (widget.season) {
              FestiveSeason.christmas => _ScenePainter(
                world: _world,
                flakes: _flakes,
                night: widget.night,
                header: widget.header,
                tabs: widget.tabs,
                top: top,
                tablet: tablet,
              ),
              FestiveSeason.newYear => NewYearScenePainter(
                world: _world,
                drones: _drones,
                night: widget.night,
                header: widget.header,
                tabs: widget.tabs,
                town: widget.town,
                top: top,
                tablet: tablet,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class FestiveFlakes {
  final _random = math.Random(7);
  FestiveLayout? _layout;
  double _time = 0;
  int far = 0;
  int count = 0;

  Float32List depth = Float32List(0);
  Float32List x = Float32List(0);
  Float32List y = Float32List(0);
  Float32List radius = Float32List(0);
  Float32List _speed = Float32List(0);
  Float32List _sway = Float32List(0);
  Float32List _phase = Float32List(0);
  Float32List turn = Float32List(0);
  Float32List _vx = Float32List(0);
  Float32List _vy = Float32List(0);
  Uint8List kind = Uint8List(0);

  void fit(FestiveLayout layout, double time) {
    if (layout == _layout) return;
    final sized = _layout?.size == layout.size;
    _layout = layout;
    if (sized) return;
    _time = time;
    final size = layout.size;
    count = (size.width * size.height / (layout.tablet ? 4900 : 3600))
        .round()
        .clamp(60, 260);
    depth = Float32List(count);
    x = Float32List(count);
    y = Float32List(count);
    radius = Float32List(count);
    _speed = Float32List(count);
    _sway = Float32List(count);
    _phase = Float32List(count);
    turn = Float32List(count);
    _vx = Float32List(count);
    _vy = Float32List(count);
    kind = Uint8List(count);
    far = 0;
    double r() => _random.nextDouble();
    for (var i = 0; i < count; i++) {
      final u = i / count;
      final z = math.pow(u, 1.6).toDouble();
      final near = u > 0.955, star = u > 0.72 && !near;
      if (z < 0.28) far = i + 1;
      depth[i] = z;
      kind[i] = near ? 2 : (star ? 1 : 0);
      x[i] = r() * size.width;
      y[i] = r() * size.height;
      radius[i] = near
          ? 11 + r() * 13
          : star
          ? 3 + 3.6 * z
          : 0.8 + 1.7 * z;
      _speed[i] = near ? 70 + r() * 30 : 14 + 40 * z;
      _phase[i] = r() * 9;
      _sway[i] = 0.4 + r() * 0.9;
      turn[i] = r() * math.pi * 2;
    }
  }

  void follow(FestiveWorld world) {
    final layout = _layout;
    if (layout == null) return;
    final dt = (world.time - _time).clamp(0.0, 0.1);
    final scrolled = world.drift;
    _time = world.time;
    world.drift = 0;
    if (dt == 0 && scrolled == 0) return;
    final w = layout.size.width, h = layout.size.height;
    final sleigh = world.sleigh;
    final reach = layout.sleighWidth * 0.55;
    for (var i = 0; i < count; i++) {
      final z = depth[i];
      if (sleigh != null) {
        final dx = x[i] - sleigh.x, dy = y[i] - sleigh.y;
        final d = dx * dx + dy * dy;
        if (d < reach * reach) {
          final m = (1 - math.sqrt(d) / reach) * dt;
          _vx[i] += (sleigh.speed * 0.9 - dy * 3) * m;
          _vy[i] += (dx * 3 - 60) * m;
        }
      }
      _vx[i] *= 1 - 1.2 * dt;
      _vy[i] *= 1 - 1.2 * dt;
      turn[i] += _sway[i] * dt * 0.7;
      x[i] +=
          (world.wind * (0.4 + z) +
              9 * math.sin(world.time * _sway[i] + _phase[i]) +
              _vx[i]) *
          dt;
      y[i] +=
          (_speed[i] * (1 + 1.6 * world.gust) + _vy[i]) * dt -
          scrolled * (0.06 + 0.5 * z);
      final m = radius[i] + 4, span = h + 2 * m;
      if (y[i] > h + m) x[i] = _random.nextDouble() * w;
      if (y[i] > h + m || y[i] < -m) y[i] = (y[i] + m) % span - m;
      if (x[i] > w + m) x[i] = -m;
      if (x[i] < -m) x[i] = w + m;
    }
  }
}

class _Batch {
  _Batch(int capacity)
    : _transforms = Float32List(capacity * 4),
      _rects = Float32List(capacity * 4),
      _colors = Int32List(capacity);

  final Float32List _transforms;
  final Float32List _rects;
  final Int32List _colors;
  int _n = 0;

  void add(
    FestiveSprite sprite,
    double x,
    double y,
    double radius,
    double alpha, {
    double turn = 0,
    Color tint = const Color(0xFFFFFFFF),
  }) {
    if (alpha <= 0.004 || _n >= _colors.length) return;
    const half = FestiveSprites.cell / 2;
    final s = radius / half;
    final c = math.cos(turn) * s, q = math.sin(turn) * s;
    final i = _n * 4;
    _transforms
      ..[i] = c
      ..[i + 1] = q
      ..[i + 2] = x - c * half + q * half
      ..[i + 3] = y - q * half - c * half;
    final rect = FestiveSprites.of(sprite);
    _rects
      ..[i] = rect.left
      ..[i + 1] = rect.top
      ..[i + 2] = rect.right
      ..[i + 3] = rect.bottom;
    _colors[_n++] = tint.withValues(alpha: alpha.clamp(0.0, 1.0)).toARGB32();
  }

  void draw(Canvas canvas, [BlendMode blend = BlendMode.srcOver]) {
    if (_n == 0) return;
    canvas.drawRawAtlas(
      FestiveSprites.atlas,
      Float32List.sublistView(_transforms, 0, _n * 4),
      Float32List.sublistView(_rects, 0, _n * 4),
      Int32List.sublistView(_colors, 0, _n),
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = blend
        ..filterQuality = FilterQuality.low,
    );
    _n = 0;
  }
}

double _wave(double x, double t) =>
    0.5 + 0.5 * math.sin(x + 1.7 * math.sin(x * 0.37 + t) + t * 0.6);

class _Curtain {
  _Curtain(int columns)
    : columns = columns + 1,
      _positions = Float32List((columns + 1) * 4),
      _textures = Float32List((columns + 1) * 4),
      _colors = Int32List((columns + 1) * 2),
      _indices = Uint16List(columns * 6) {
    for (var i = 0; i < columns; i++) {
      _indices.setAll(i * 6, [
        i * 2,
        i * 2 + 1,
        i * 2 + 2,
        i * 2 + 1,
        i * 2 + 3,
        i * 2 + 2,
      ]);
    }
  }

  final int columns;
  final Float32List _positions;
  final Float32List _textures;
  final Int32List _colors;
  final Uint16List _indices;

  void draw(
    Canvas canvas, {
    required int row,
    required double t,
    required Rect area,
    required bool tablet,
    required double alpha,
  }) {
    final h = area.height;
    for (var i = 0; i < columns; i++) {
      final u = i / (columns - 1);
      final k = (tablet ? 2.4 : 1.0) * u;
      final foot =
          h * (row == 1 ? 0.58 : 0.84) +
          h * 0.10 * math.sin(k * 4.2 + t * 0.16 + row * 2) +
          h * 0.05 * math.sin(k * 9.5 - t * 0.23 + row);
      final glow =
          _wave(k * 7 + row * 3, t * 0.32) *
          (0.35 +
              0.65 *
                  _wave(k * 31 + row, -t * 0.55) *
                  _wave(k * 57 + row * 5, t * 0.8));
      final height =
          h *
          (row == 1 ? 0.5 : 0.74) *
          (0.55 + 0.45 * _wave(k * 11 + 2, t * 0.4));
      final edge = math.sin(math.pi * (0.06 + u * 0.88));
      final color = Color.fromRGBO(
        255,
        255,
        255,
        (glow * (row == 1 ? 0.85 : 1.15) * edge * alpha).clamp(0.0, 1.0),
      ).toARGB32();
      final x = area.left + u * area.width, y = area.top + foot;
      _positions
        ..[i * 4] = x
        ..[i * 4 + 1] = y - height
        ..[i * 4 + 2] = x
        ..[i * 4 + 3] = y;
      final tx = row * 4 + 2.0;
      _textures
        ..[i * 4] = tx
        ..[i * 4 + 1] = 0.5
        ..[i * 4 + 2] = tx
        ..[i * 4 + 3] = 127.5;
      _colors
        ..[i * 2] = color
        ..[i * 2 + 1] = color;
    }
    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      _positions,
      textureCoordinates: _textures,
      colors: _colors,
      indices: _indices,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = FestiveSprites.curtainsShader,
    );
    vertices.dispose();
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.world,
    required this.flakes,
    required this.night,
    required this.header,
    required this.tabs,
    required this.top,
    required this.tablet,
  }) : super(repaint: Listenable.merge([world, FestiveArt.loaded]));

  final FestiveWorld world;
  final FestiveFlakes flakes;
  final bool night;
  final double header;
  final bool tabs;
  final double top;
  final bool tablet;

  static final _batch = _Batch(700);
  static final _curtains = <bool, _Curtain>{};
  static const _dayFlake = Color(0xFF9DB6DC);

  static List<(double, double, double, double)>? _stars;
  static Size _starsSize = Size.zero;

  static List<(double, double, double, double)> _starsFor(
    Size size,
    bool tablet,
  ) {
    if (_stars case final stars? when _starsSize == size) return stars;
    _starsSize = size;
    final random = math.Random(7);
    return _stars = [
      for (var i = 0; i < (tablet ? 230 : 120); i++)
        (
          random.nextDouble() * size.width,
          math.pow(random.nextDouble(), 1.5) * size.height * 0.8,
          0.45 + random.nextDouble() * 0.75,
          random.nextDouble(),
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final layout = FestiveLayout(size: size, top: top, tablet: tablet);
    world.layout = layout;
    flakes
      ..fit(layout, world.time)
      ..follow(world);
    if (night) _sky(canvas, size, layout);
    _snow(canvas, 0, flakes.far, layout);
    if (night) _town(canvas, size, layout);
    _snow(canvas, flakes.far, flakes.count, layout);
    if (night) _veil(canvas, size, 1 - world.arrival);
    if (tabs || !tablet) _ride(canvas, layout);
    if (night && (world.sleigh != null || world.sparks.isNotEmpty)) {
      _veil(canvas, size, 0.3);
    }
  }

  void _sky(Canvas canvas, Size size, FestiveLayout layout) {
    final t = world.time;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [
            Color(0xFF0A1534),
            Color(0xFF081027),
            Color(0xFF070B18),
            Color(0xFF0A1226),
          ],
          const [0, 0.24, 0.55, 1],
        ),
    );
    for (final (i, (x, y, r, seed)) in _starsFor(size, tablet).indexed) {
      final twinkles = i % 9 == 0;
      _batch.add(
        FestiveSprite.dot,
        x,
        y,
        (twinkles ? r + 0.4 : r) * 2,
        twinkles
            ? 0.25 + 0.55 * _wave(seed * 63, t * 1.3 + seed * 9)
            : 0.12 + 0.5 * seed * seed,
      );
    }
    _batch.draw(canvas, BlendMode.plus);
    final moon = FestiveArt.loaded.value?.moon;
    final rise = 1 - world.arrival;
    if (moon != null && rise > 0) {
      final c = layout.moon, r = layout.moonRadius;
      canvas
        ..drawCircle(
          c,
          r * 4.2,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(
              c,
              r * 4.2,
              [
                Color.fromRGBO(150, 180, 255, 0.20 * rise),
                const Color(0x006E96FF),
              ],
              const [0.19, 1],
            ),
        )
        ..drawImageRect(
          moon,
          wholeImage(moon),
          Rect.fromCircle(center: c, radius: r),
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, rise)
            ..filterQuality = FilterQuality.medium,
        );
    }
    final curtain = _curtains[tablet] ??= _Curtain(tablet ? 150 : 76);
    final area = Rect.fromLTWH(
      0,
      layout.auroraTop - world.scroll.clamp(0, 4000) * 0.10,
      size.width,
      layout.auroraHeight,
    );
    if (area.bottom < 0) return;
    for (final row in const [0, 1]) {
      curtain.draw(
        canvas,
        row: row,
        t: t,
        area: area,
        tablet: tablet,
        alpha: layout.auroraAlpha * (tablet && !tabs ? 0.35 : 1),
      );
    }
  }

  double get _lit =>
      math.max(festiveEase(world.arrival), festiveEase(world.lit));

  void _town(Canvas canvas, Size size, FestiveLayout layout) {
    final art = FestiveArt.loaded.value;
    if (art == null) return;
    final t = world.time, lit = _lit;
    final w = layout.villageWidth, h = layout.villageHeight;
    final k = w / 1280;
    final left = (size.width - w) / 2;
    final y = size.height - h + layout.villageDrop * (1 - lit) + 6;
    final glow = ui.lerpDouble(layout.villageDim, 1, lit)!;
    final box = Rect.fromLTWH(left, y, w, h);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(
        art.shade,
        wholeImage(art.shade),
        box,
        Paint()..filterQuality = FilterQuality.low,
      )
      ..drawImageRect(
        art.village,
        wholeImage(art.village),
        box,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, glow)
          ..filterQuality = FilterQuality.low,
      );
    for (final (i, (cx, cy)) in _chimneys.indexed) {
      for (var j = 0; j < 5; j++) {
        final u = (t * 0.11 + j / 5 + i * 0.37) % 1;
        final drift = 6 * u + 16 * u * u + 3 * math.sin(u * 7 + i);
        _batch.add(
          FestiveSprite.smoke,
          left + (cx + drift) * k,
          y + (cy - u * 66) * k,
          (3 + 14 * u) * k,
          glow * 1.1 * math.sin(math.pi * math.min(1, u * 1.02)) * (1 - u),
        );
      }
    }
    _batch.draw(canvas);
    for (final (i, (lx, ly)) in _lights.indexed) {
      final x = left + lx * k;
      if (x < -20 || x > size.width + 20) continue;
      final a = _wave(i * 5.1, t * 1.5 + i);
      _batch.add(
        FestiveSprite.warm,
        x,
        y + ly * k,
        10 * k * (0.7 + 0.5 * a),
        glow * (0.12 + 0.5 * a * a),
      );
    }
    _batch.draw(canvas, BlendMode.plus);
    canvas.restore();
  }

  void _snow(Canvas canvas, int from, int to, FestiveLayout layout) {
    final calm = ui.lerpDouble(0.55, 1, _lit)!;
    for (var i = from; i < to; i++) {
      final z = flakes.depth[i], y = flakes.y[i];
      final kind = flakes.kind[i];
      final quiet = ui.lerpDouble(
        0.9,
        calm,
        ((y - header) / 40).clamp(0.0, 1.0),
      )!;
      _batch.add(
        switch (kind) {
          0 => FestiveSprite.dot,
          1 => FestiveSprite.star,
          _ => FestiveSprite.bokeh,
        },
        flakes.x[i],
        y,
        flakes.radius[i],
        (kind == 2 ? 0.10 : 0.30 + 0.5 * z) * quiet,
        turn: kind == 1 ? flakes.turn[i] : 0,
        tint: night ? const Color(0xFFFFFFFF) : _dayFlake,
      );
    }
    _batch.draw(canvas);
  }

  void _veil(Canvas canvas, Size size, double alpha) {
    if (!tabs) return;
    FestiveVeil.paint(
      canvas,
      size,
      header: header,
      tablet: tablet,
      color: const Color(0xFF070C1C),
      alpha: alpha,
    );
  }

  void _ride(Canvas canvas, FestiveLayout layout) {
    final t = world.time;
    final sleigh = world.sleigh;
    final image = FestiveArt.loaded.value?.sleigh;
    if (sleigh != null && image != null) {
      final w = layout.sleighWidth, h = w * 304 / 760;
      final frame = (t * 15).floor() % 12;
      final cell = Size(image.width / 3, image.height / 4);
      final r = w * 0.085 * (1 + 0.12 * math.sin(t * 9));
      canvas
        ..save()
        ..translate(sleigh.x, sleigh.y)
        ..rotate(sleigh.angle * 0.8)
        ..drawImageRect(
          image,
          Offset(frame % 3 * cell.width, frame ~/ 3 * cell.height) & cell,
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Paint()..filterQuality = FilterQuality.medium,
        );
      _batch
        ..add(FestiveSprite.red, w * 0.428, -h * 0.135, r, 0.9)
        ..add(FestiveSprite.warm, -w * 0.15, h * 0.03, r * 0.7, 0.9)
        ..draw(canvas, BlendMode.plus);
      canvas.restore();
    }
    if (world.sparks.isEmpty) return;
    for (final s in world.sparks) {
      _batch.add(
        FestiveSprite.gold,
        s.x,
        s.y,
        s.radius * (0.7 + 0.6 * s.life) * 1.7,
        (s.life * 1.6).clamp(0.0, 1.0) *
            (0.45 + 0.55 * math.sin(s.phase + t * 7).abs()),
      );
    }
    _batch.draw(canvas, night ? BlendMode.plus : BlendMode.srcOver);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.night != night ||
      old.header != header ||
      old.tabs != tabs ||
      old.top != top ||
      old.tablet != tablet;

  static const _chimneys = [
    (179.0, 184.0),
    (376.0, 192.0),
    (501.0, 210.0),
    (804.0, 190.0),
    (960.0, 195.0),
    (1150.0, 192.0),
    (44.0, 168.0),
  ];

  static const _lights = [
    (1126.0, 236.0),
    (152.0, 226.0),
    (769.0, 230.0),
    (1275.0, 214.0),
    (352.0, 234.0),
    (491.0, 250.0),
    (942.0, 233.0),
    (1107.0, 274.0),
    (133.0, 263.0),
    (171.0, 262.0),
    (752.0, 268.0),
    (1107.0, 264.0),
    (133.0, 254.0),
    (640.0, 54.0),
    (171.0, 252.0),
    (752.0, 258.0),
    (507.0, 282.0),
    (507.0, 274.0),
    (696.0, 232.0),
    (786.0, 259.0),
    (926.0, 256.0),
    (1254.0, 231.0),
    (368.0, 258.0),
    (714.0, 236.0),
    (588.0, 214.0),
    (566.0, 242.0),
    (26.0, 224.0),
    (937.0, 282.0),
    (492.0, 280.0),
    (1127.0, 272.0),
    (692.0, 214.0),
    (763.0, 288.0),
    (1066.0, 233.0),
    (942.0, 261.0),
    (384.0, 238.0),
    (818.0, 266.0),
    (354.0, 264.0),
    (769.0, 264.0),
    (1273.0, 244.0),
    (150.0, 258.0),
    (212.0, 232.0),
    (150.0, 280.0),
    (1277.0, 268.0),
    (891.0, 237.0),
    (56.0, 232.0),
    (617.0, 230.0),
    (177.0, 288.0),
    (738.0, 228.0),
    (653.0, 250.0),
    (656.0, 292.0),
    (644.0, 196.0),
    (358.0, 288.0),
    (514.0, 245.0),
    (681.0, 260.0),
    (560.0, 262.0),
    (652.0, 229.0),
    (705.0, 290.0),
    (638.0, 186.0),
    (692.0, 253.0),
    (678.0, 239.0),
    (644.0, 219.0),
    (41.0, 256.0),
    (646.0, 267.0),
    (537.0, 294.0),
  ];
}
