import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_painting.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

class FestiveThumbDecor extends StatelessWidget {
  const FestiveThumbDecor({
    super.key,
    required this.id,
    required this.radius,
    this.live = false,
  });

  static const minWidth = 120.0;

  final String id;
  final double radius;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final season = FestiveScope.of(context);
    if (season == null) return const SizedBox.shrink();
    final newYear = season == FestiveSeason.newYear;
    final loaded = newYear ? NewYearArt.loaded : FestiveArt.loaded;
    return ExcludeSemantics(
      child: ListenableBuilder(
        listenable: loaded,
        builder: (context, _) {
          final caps = newYear
              ? NewYearArt.loaded.value?.tinselShader
              : FestiveArt.loaded.value?.capsShader;
          if (caps == null) return const SizedBox.shrink();
          return LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth < minWidth
                ? const SizedBox.shrink()
                : _Decor(
                    key: ValueKey((season, id)),
                    id: id,
                    radius: radius,
                    live: live,
                    newYear: newYear,
                    width: constraints.maxWidth,
                    caps: caps,
                  ),
          );
        },
      ),
    );
  }
}

class _Decor extends StatefulWidget {
  const _Decor({
    super.key,
    required this.id,
    required this.radius,
    required this.live,
    required this.newYear,
    required this.width,
    required this.caps,
  });

  final String id;
  final double radius;
  final bool live;
  final bool newYear;
  final double width;
  final ui.ImageShader caps;

  @override
  State<_Decor> createState() => _DecorState();
}

class _DecorState extends State<_Decor> {
  static final _kept = <Object, (int, Float32List)>{};

  final _world = FestiveWorld.shared;
  final _random = math.Random();
  final _changed = _Ping();
  final _powder = <_Grain>[];
  final _sparks = <NewYearSpark>[];
  late _CapMesh _mesh;
  late int _snowfall = _world.fills;
  late final Object _keptAs = (widget.newYear, widget.id);
  bool _filling = false;
  double _filled = 0;
  bool _listening = false;
  int _flash = 0;
  bool _burnt = false;

  @override
  void initState() {
    super.initState();
    _mesh = _newMesh();
    final kept = _kept.remove(_keptAs);
    final sky = _world.sky;
    if (widget.newYear && sky.held) {
      _mesh.empty();
    } else if (kept != null && kept.$2.length == _mesh.snow.length) {
      _snowfall = kept.$1;
      _mesh.snow.setAll(0, kept.$2);
    } else if (_world.arrival > 0 || widget.newYear && sky.landing) {
      _mesh.empty();
      _filling = true;
    }
  }

  _CapMesh _newMesh() => _CapMesh(
    width: widget.width,
    radius: widget.radius,
    live: widget.live,
    newYear: widget.newYear,
    seed: widget.id.hashCode,
  );

  @override
  void didUpdateWidget(_Decor old) {
    super.didUpdateWidget(old);
    if (old.width == widget.width &&
        old.radius == widget.radius &&
        old.live == widget.live) {
      return;
    }
    _mesh.dispose();
    _mesh = _newMesh();
    _powder.clear();
    _sparks.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen(TickerMode.of(context));
  }

  void _listen(bool on) {
    if (on == _listening) return;
    _listening = on;
    on ? _world.addListener(_onTick) : _world.removeListener(_onTick);
  }

  @override
  void dispose() {
    _listen(false);
    _kept[_keptAs] = (
      _filling ? -1 : _snowfall,
      Float32List.fromList(_mesh.snow),
    );
    while (_kept.length > 80) {
      _kept.remove(_kept.keys.first);
    }
    _mesh.dispose();
    _changed.dispose();
    super.dispose();
  }

  void _onTick() {
    if (_snowfall != _world.fills) {
      _snowfall = _world.fills;
      _filling = true;
      _filled = 0;
    }
    final dt = _world.step;
    if (widget.newYear) return _onNewYearTick(dt);
    if (_filling) _filling = _mesh.fill(dt * 0.7);
    if (_powder.isNotEmpty) {
      for (final g in _powder) {
        g.life -= dt * 1.25;
        g.vy += 210 * dt;
        g.vx *= 1 - 1.6 * dt;
        g.x += g.vx * dt;
        g.y += g.vy * dt;
      }
      _powder.removeWhere((g) => g.life <= 0);
    } else if (!_filling && !widget.live) {
      return;
    }
    _changed.ping();
  }

  void _onNewYearTick(double dt) {
    final sky = _world.sky;
    if (sky.held) {
      if (_mesh.empty()) _changed.ping();
      return;
    }
    if (_filling) {
      _filled += dt;
      _filling = _mesh.fill(dt * 2.6, since: _filled);
    }
    final fuse = widget.live && sky.dressed.value ? _fuse(sky.time) : null;
    if (fuse != null) {
      sky.spray(fuse, 2, 30, 120, 1.7, into: _sparks);
    }
    final sparks = NewYearSpark.fly(_sparks, dt);
    final flash = ((sky.left + sky.right) * 12).round();
    if (!_filling && !sparks && fuse == null && !_burnt && flash == _flash) {
      return;
    }
    _flash = flash;
    _burnt = sparks || fuse != null;
    _changed.ping();
  }

  Offset? _fuse(double time) => NewYearFuse.at(
    context.size ?? Size.zero,
    widget.radius,
    seed: widget.id.hashCode % 5,
    time: time,
  )?.$1;

  void _brush(PointerMoveEvent event) {
    final p = event.localPosition, d = event.delta;
    if (p.dy > 30 || d.dx.abs() <= d.dy.abs()) return;
    final speed = (d.dx * 60).clamp(-700.0, 700.0);
    final steps = math.max(1, (d.dx.abs() / 8).ceil());
    var brushed = false;
    for (var s = 1; s <= steps; s++) {
      final x = p.dx - d.dx + d.dx * s / steps;
      brushed |= _mesh.brush(x, (at, taken) {
        if (!_world.running) return;
        if (widget.newYear) {
          _world.sky.shed(_toScreen(Offset(at, 0)), taken, speed);
          return;
        }
        if (_powder.length >= 200) return;
        for (var q = 0; q < 3; q++) {
          if (_random.nextDouble() >= taken * 1.3) continue;
          _powder.add(
            _Grain(
              x: at + _random.nextDouble() * 3,
              y: -_random.nextDouble() * 7,
              vx:
                  speed * (0.12 + _random.nextDouble() * 0.3) +
                  (_random.nextDouble() - 0.5) * 70,
              vy: -30 - _random.nextDouble() * 95,
              radius: 0.9 + _random.nextDouble() * 2.6,
            ),
          );
        }
      });
    }
    if (!brushed) return;
    _filling = false;
    _changed.ping();
  }

  Offset _toScreen(Offset point) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null || !box.attached ? point : box.localToGlobal(point);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerMove: _brush,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: widget.newYear
              ? _TinselPainter(
                  repaint: _changed,
                  sky: _world.sky,
                  mesh: _mesh,
                  sparks: _sparks,
                  caps: widget.caps,
                  radius: widget.radius,
                  live: widget.live,
                  seed: widget.id.hashCode % 5,
                )
              : _DecorPainter(
                  repaint: _changed,
                  world: _world,
                  mesh: _mesh,
                  powder: _powder,
                  caps: widget.caps,
                  seed: widget.id.hashCode % 97,
                  centre: () => _toScreen(Offset(widget.width / 2, 0)).dx,
                ),
        ),
      ),
    );
  }
}

class _Ping extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _Grain {
  _Grain({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
  });

  double x, y, vx, vy;
  double life = 1;
  final double radius;
}

class _CapMesh {
  _CapMesh({
    required this.width,
    required this.radius,
    required this.live,
    required this.newYear,
    required int seed,
  }) : scale = math.max(
         width < 180
             ? 0.72
             : width < 230
             ? 0.85
             : width > 600
             ? 1.15
             : 1,
         width / (_tile - 4),
       ) {
    final fine = radius * 2.5 + 1.5;
    final xs = <double>[];
    for (var x = 0.0; x < width;) {
      xs.add(x);
      final m = math.min(x, width - x);
      x += m < fine || width - x - 4 < fine ? 1.5 : 4;
    }
    xs.add(width);
    _xs = Float32List.fromList(xs);
    snow = Float32List(xs.length)..fillRange(0, xs.length, 1);
    final room = math.max(0.0, _tile - width / scale - 2);
    _phase = ((seed % 1000) / 1000 * room / 28).floorToDouble() * 28 + 9;
    _phase = math.min(_phase, room);
    final first = ((_phase / 28).ceil() * 28 - _phase) * scale;
    final cells = ((width - first + 2) / (28 * scale)).floor();
    _from = first;
    _to = first + cells * 28 * scale;
  }

  static const _tile = 672.0;
  static const _up = 20.0;
  static const _height = 52.0;

  final double width;
  final double radius;
  final bool live;
  final bool newYear;
  final double scale;
  late final Float32List _xs;
  late final Float32List snow;
  late double _phase;
  late final double _from;
  late final double _to;
  List<ui.Vertices>? _rows;

  bool empty() {
    if (snow.every((depth) => depth == 0)) return false;
    snow.fillRange(0, snow.length, 0);
    dispose();
    return true;
  }

  bool fill(double by, {double since = 1}) {
    var left = false;
    for (var i = 0; i < snow.length; i++) {
      if (snow[i] >= 1) continue;
      left = true;
      if (since < (i ~/ 3 * 0.618) % 1 * 0.9) continue;
      snow[i] = math.min(1, snow[i] + by);
    }
    if (left) dispose();
    return left;
  }

  bool brush(double x, void Function(double x, double taken) taken) {
    var changed = false;
    for (var i = 0; i < _xs.length; i++) {
      final d = (_xs[i] - x).abs();
      if (d > 15) continue;
      final f = (1.25 - d / 13).clamp(0.0, 1.0);
      final was = snow[i], now = was * (1 - f);
      if (was - now < 0.01) continue;
      snow[i] = now;
      changed = true;
      taken(_xs[i], was - now);
    }
    if (changed) dispose();
    return changed;
  }

  void dispose() {
    _rows?.forEach((row) => row.dispose());
    _rows = null;
  }

  int get _count => newYear ? 3 : (live ? 5 : 1);

  List<ui.Vertices> get rows =>
      _rows ??= [for (var row = 0; row < _count; row++) _build(row)];

  double _corner(double m) {
    if (m >= radius) return 0;
    final d = radius - m;
    return radius - math.sqrt(math.max(0, radius * radius - d * d));
  }

  ui.Vertices _build(int row) {
    final n = _xs.length, strips = live && !newYear ? 2 : 1;
    final positions = Float32List(n * 4 * strips);
    final textures = Float32List(n * 4 * strips);
    final indices = Uint16List((n - 1) * 6 * strips);
    final colors = newYear ? Int32List(n * 2 * strips) : null;
    for (var s = 0; s < strips; s++) {
      final top = newYear
          ? row * 104.0 + (live ? 0 : 312)
          : (live ? row * 104.0 : 1040.0) + (s == 1 ? 520 : 0);
      for (var i = 0; i < n; i++) {
        final x = s == 0 ? _xs[i] : _xs[i].clamp(_from, math.max(_from, _to));
        final m = math.min(x, width - x).toDouble();
        final shown = festiveEase(snow[i]) * (m / 3).clamp(0.0, 1.0);
        colors?.fillRange(i * 2, i * 2 + 2, NewYearBatch.white(shown));
        final thick = s == 1 || newYear
            ? 1.0
            : math.sqrt(((m - 1.5) / (radius * 1.5)).clamp(0.0, 1.0)) * snow[i];
        final y =
            _up * scale * (s == 1 ? -1 : -thick) +
            _corner(m) -
            (newYear ? 5 * (1 - shown) : 0);
        final at = (s * n + i) * 4;
        positions
          ..[at] = x.toDouble()
          ..[at + 1] = y
          ..[at + 2] = x.toDouble()
          ..[at + 3] = y + _height * scale * thick;
        final u = (x / scale + _phase) * 2;
        textures
          ..[at] = u
          ..[at + 1] = top + 0.5
          ..[at + 2] = u
          ..[at + 3] = top + 103.5;
        if (i == n - 1) continue;
        final v = (s * n + i) * 2;
        indices.setAll((s * (n - 1) + i) * 6, [
          v,
          v + 1,
          v + 2,
          v + 1,
          v + 3,
          v + 2,
        ]);
      }
    }
    return ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: textures,
      colors: colors,
      indices: indices,
    );
  }
}

class _TinselPainter extends CustomPainter {
  _TinselPainter({
    required Listenable repaint,
    required this.sky,
    required this.mesh,
    required this.sparks,
    required this.caps,
    required this.radius,
    required this.live,
    required this.seed,
  }) : super(repaint: repaint);

  final NewYearSky sky;
  final _CapMesh mesh;
  final List<NewYearSpark> sparks;
  final ui.ImageShader caps;
  final double radius;
  final bool live;
  final int seed;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..shader = caps;
    for (final (row, light) in [1.0, sky.left, sky.right].indexed) {
      if (light <= 0.01) continue;
      paint
        ..blendMode = row == 0 ? BlendMode.srcOver : BlendMode.plus
        ..color = Color.fromRGBO(0, 0, 0, (light * 1.25).clamp(0.0, 1.0));
      canvas.drawVertices(mesh.rows[row], BlendMode.modulate, paint);
    }
    if (!live || !sky.dressed.value) return;
    NewYearFuse.paint(canvas, size, radius, seed: seed, time: sky.time);
    final batch = NewYearPainting.batch;
    for (final spark in sparks) {
      spark.add(batch);
    }
    batch.draw(canvas, blend: BlendMode.plus);
  }

  @override
  bool shouldRepaint(_TinselPainter old) =>
      old.mesh != mesh || old.caps != caps || old.seed != seed;
}

class _DecorPainter extends CustomPainter {
  _DecorPainter({
    required Listenable repaint,
    required this.world,
    required this.mesh,
    required this.powder,
    required this.caps,
    required this.seed,
    required this.centre,
  }) : super(repaint: repaint);

  final FestiveWorld world;
  final _CapMesh mesh;
  final List<_Grain> powder;
  final ui.ImageShader caps;
  final int seed;
  final double Function() centre;

  @override
  bool hitTest(Offset position) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = mesh.rows;
    final paint = Paint()..shader = caps;
    canvas.drawVertices(rows.first, BlendMode.srcOver, paint);
    paint.blendMode = BlendMode.plus;
    final sleigh = world.sleigh;
    final near = sleigh == null || rows.length == 1
        ? 0.0
        : math.exp(-math.pow((centre() - sleigh.x) / (mesh.width / 2 + 60), 2));
    for (var q = 1; q < rows.length; q++) {
      final a = math.pow(
        0.5 + 0.5 * math.sin(world.time * 1.25 + q * math.pi / 2 + seed * 1.1),
        1.5,
      );
      paint.color = Color.fromRGBO(
        0,
        0,
        0,
        (0.22 + 0.58 * a + 0.42 * near).clamp(0.0, 1.0),
      );
      canvas.drawVertices(rows[q], BlendMode.srcOver, paint);
    }
    if (powder.isEmpty) return;
    final grain = Paint();
    for (final g in powder) {
      grain.color = Color.fromRGBO(
        235,
        243,
        255,
        (g.life * 1.5).clamp(0.0, 1.0) * 0.9,
      );
      canvas.drawCircle(Offset(g.x, g.y), g.radius, grain);
    }
  }

  @override
  bool shouldRepaint(_DecorPainter old) =>
      old.mesh != mesh || old.caps != caps || old.seed != seed;
}
