import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_design.dart';
import 'package:onset/widgets/festive/new_year/new_year_painting.dart';
import 'package:onset/widgets/festive/new_year/new_year_shell_picture.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

class _Pose {
  const _Pose(this.x, this.y, this.z, this.rx, this.ry, this.rz, this.w);

  final double x, y, z, rx, ry, rz, w;

  _Pose to(_Pose other, double k, {double lift = 0}) {
    double mix(double a, double b) => a + (b - a) * k;
    return _Pose(
      mix(x, other.x),
      mix(y, other.y),
      mix(z, other.z) + lift * math.sin(math.pi * k),
      mix(rx, other.rx),
      mix(ry, other.ry),
      mix(rz, other.rz),
      mix(w, other.w),
    );
  }
}

class _Tile {
  _Tile({
    required this.card,
    required this.spot,
    required this.place,
    required this.art,
    required this.home,
    required this.slot,
    required this.go,
    required this.angle,
    required this.ring,
    required this.height,
    required this.phase,
    required this.late,
    required this.last,
  });

  final NewYearCard? card;
  final int spot;
  final int place;
  final int? art;
  final _Pose home;
  final Offset slot;
  final double go, angle, ring, height, phase, late, last;
  double? turn;
  double back = 0;
  late _Pose pose = home;

  bool get first => place == 0;
}

class _Piece {
  _Piece(this.box, math.Random random, NewYearFit fit)
    : go =
          0.06 +
          NewYearPlay.wave *
              0.8 *
              math.sqrt(((box.center - fit.hub).distance + 20) / fit.reach) {
    final way = box.center - fit.hub, far = way.distance + 20;
    double r() => random.nextDouble();
    push = _Pose(
      way.dx / far * (90 + 200 * r()) + (r() - 0.5) * 120,
      way.dy / far * 130 - 40 - 150 * r(),
      240 + 420 * r(),
      (r() - 0.5) * 4,
      (r() - 0.5) * 5,
      (r() - 0.5) * 1.6,
      0,
    );
  }

  final Rect box;
  final double go;
  late final _Pose push;
}

class _Powder {
  _Powder(this.x, this.y, this.vx, this.vy, this.radius, {required this.soft});

  double x, y, vx, vy;
  double life = 1;
  final double radius;
  final bool soft;
}

class NewYearPlay {
  NewYearPlay({
    required this.fit,
    required this.home,
    required this.art,
    required this.sky,
    required this.greeting,
  }) {
    final random = math.Random(2027);
    _lay(random);
    _pieces = [for (final box in home.pieces) _Piece(box, random, fit)];
    _embers = [
      for (var i = 0; i < 260; i++)
        (
          random.nextDouble() * math.pi * 2,
          random.nextDouble(),
          random.nextDouble(),
        ),
    ];
    _drawWords();
  }

  static const wave = 0.85;
  static const form = 2.35;
  static const flip = 3.95;
  static const unflip = 5.45;
  static const rest = 6.3;

  final NewYearFit fit;
  final NewYearHome home;
  final NewYearShowArt art;
  final NewYearSky sky;
  final String greeting;

  NewYearShellPicture? picture;
  double t = 0;
  double cut = rest;
  bool quick = false;
  int _cue = 0;
  late final double _coming;
  late final List<_Tile> _tiles;
  late final List<_Piece> _pieces;
  late final List<(double, double, double)> _embers;
  late final ui.Image _words;
  final _powder = <_Powder>[];
  final _dice = math.Random(3);

  static final _batch = NewYearBatch(700);

  double get _k => fit.scale;
  NewYearDesign get _design => fit.design;
  double get end => cut + (quick ? 0.95 : _coming + 0.05);
  double get gone => newYearSpan(t, cut + 0.15, cut + (quick ? 0.8 : 1.35));
  double get body => newYearSpan(t, end - 0.25, end);
  bool get over => t >= end;

  void skip() {
    if (quick || t >= cut) return;
    quick = true;
    cut = math.max(t, wave);
    for (final tile in _tiles) {
      tile.turn = null;
    }
  }

  void _lay(math.Random random) {
    final slots = [for (final slot in _design.slots) fit.place(slot)];
    final cards = home.cards;
    final homes = cards.isEmpty ? 5 : cards.length;
    final counts = List.filled(homes, 0);
    for (var i = 0; i < slots.length; i++) {
      counts[i % homes]++;
    }
    var other = 0;
    double r() => random.nextDouble();
    _tiles = [
      for (final (i, slot) in slots.indexed)
        () {
          final k = i % homes, place = i ~/ homes;
          final card = cards.isEmpty ? null : cards[k];
          final at = card == null
              ? Offset(fit.size.width * (k + 0.5) / homes, fit.size.height + 60)
              : card.box.center;
          return _Tile(
            card: card,
            spot: k,
            place: place,
            art: card == null
                ? null
                : place == 0
                ? k
                : (k +
                          1 +
                          (cards.length > 1
                              ? other++ % (cards.length - 1)
                              : 0)) %
                      cards.length,
            home: _Pose(
              at.dx,
              at.dy,
              0,
              0,
              0,
              0,
              card?.box.width ?? _design.flying * _k,
            ),
            slot: slot,
            go:
                0.08 +
                wave * 0.8 * math.sqrt((at - fit.hub).distance / fit.reach) +
                place * 0.045,
            angle: i * 2.39996,
            ring: 0.72 + 0.5 * r(),
            height: i * 0.618 % 1,
            phase: r() * math.pi * 2,
            late: slot.dx / fit.size.width * 0.7 + 0.3 * r(),
            last: (counts[k] - 1 - place) * 0.035 + k * 0.05,
          );
        }(),
    ];
    _coming = _tiles.map((tile) => tile.last).reduce(math.max) + 0.8;
  }

  void _drawWords() {
    final size = _design.font * _k;
    TextPainter write(Paint? paint, List<Shadow>? shadows) => TextPainter(
      text: TextSpan(
        text: greeting,
        style: TextStyle(
          fontFamily: OnsetTokens.displayFamily,
          fontSize: size,
          height: 1,
          fontWeight: FontWeight.w800,
          foreground: paint,
          color: paint == null ? const Color(0xFFFFE9BE) : null,
          shadows: shadows,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final under = write(null, [
      Shadow(color: const Color(0xE6060414), blurRadius: 16 * _k),
    ]);
    const margin = Offset(40, 30);
    final over = write(
      Paint()
        ..shader = ui.Gradient.linear(
          margin,
          margin + Offset(0, size),
          const [Color(0xFFFFFFFF), Color(0xFFFFE3A6), Color(0xFFFFB648)],
          const [0.15, 0.55, 0.92],
        ),
      null,
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(2);
    under
      ..paint(canvas, margin)
      ..paint(canvas, margin);
    over.paint(canvas, margin);
    final drawn = recorder.endRecording();
    _words = drawn.toImageSync(
      ((under.width + margin.dx * 2) * 2).ceil(),
      ((under.height + margin.dy * 2) * 2).ceil(),
    );
    drawn.dispose();
    under.dispose();
    over.dispose();
  }

  void dispose() {
    picture?.dispose();
    picture = null;
    _words.dispose();
  }

  static final _score = <(double, void Function(NewYearPlay play))>[
    (0, (p) => p.sky.burstAt(p.fit.hub, NewYearBurstKind.peony, 1.7)),
    (0.75, (p) => p._fire(0.16, 1, NewYearBurstKind.palm, 1.25)),
    (1.15, (p) => p._fire(0.86, 0.75, NewYearBurstKind.peony, 1.3)),
    (1.6, (p) => p._fire(0.30, 0.5, NewYearBurstKind.ring, 1.2)),
    (2.05, (p) => p._fire(0.72, 1.3, NewYearBurstKind.willow, 1.2)),
    (2.75, (p) => p._fire(0.08, 1.1, NewYearBurstKind.peony, 1.1)),
    (3.1, (p) => p._fire(0.93, 1.2, NewYearBurstKind.palm, 1.2)),
    (
      flip - 0.55,
      (p) => p
        .._fire(0.5, 0.55, NewYearBurstKind.willow, 2.1)
        .._fire(0.16, 1, NewYearBurstKind.willow, 1.7)
        .._fire(0.84, 1, NewYearBurstKind.willow, 1.7),
    ),
    (
      flip + 0.25,
      (p) => p
        .._fire(0.10, 1.55, NewYearBurstKind.peony, 1.7)
        .._fire(0.90, 1.55, NewYearBurstKind.peony, 1.7),
    ),
    (flip + 0.75, (p) => p._fire(0.36, 0.5, NewYearBurstKind.ring, 1.7)),
    (flip + 1.2, (p) => p._fire(0.70, 0.7, NewYearBurstKind.palm, 1.7)),
  ];

  void _fire(double across, double high, NewYearBurstKind kind, double scale) {
    final x = across * fit.size.width;
    sky.rise(
      Offset(x + (across - 0.5) * 40, fit.quay),
      Offset(x, high * _design.fires * fit.size.height),
      0.62,
      kind,
      scale,
    );
  }

  void advance(double dt) {
    t += quick && t < wave ? dt * 2 : dt;
    while (_cue < _score.length && t >= _score[_cue].$1) {
      final fire = _score[_cue++].$2;
      if (!quick) fire(this);
    }
    if (t < wave) _raisePowder();
    for (final p in _powder) {
      p
        ..life -= dt * 1.35
        ..vx *= 1 - 1.9 * dt
        ..vy = p.vy * (1 - 1.9 * dt) + 60 * dt
        ..x += p.vx * dt
        ..y += p.vy * dt;
    }
    _powder.removeWhere((p) => p.life <= 0);
    for (final tile in _tiles) {
      tile.pose = _poseOf(tile);
    }
  }

  void _raisePowder() {
    final front = fit.front(t, wave);
    for (final card in home.cards) {
      for (var i = 0; i < 9 && _powder.length < 260; i++) {
        final at = Offset(
          card.box.left + _dice.nextDouble() * card.box.width,
          card.box.top,
        );
        final way = at - fit.hub;
        if ((way.distance - front).abs() >= 26) continue;
        final v = 120 + 260 * _dice.nextDouble();
        _powder.add(
          _Powder(
            at.dx,
            at.dy - 4,
            math.cos(way.direction) * v,
            math.sin(way.direction) * v - 90 * _dice.nextDouble(),
            3 + 5 * _dice.nextDouble(),
            soft: _dice.nextDouble() < 0.35,
          ),
        );
      }
    }
  }

  static const _full = math.pi * 2;

  _Pose _orbit(_Tile q, double t) {
    final area = Rect.fromPoints(
      fit.place(_design.vortex.topLeft),
      fit.place(_design.vortex.bottomRight),
    );
    final a = q.angle - 3.1 * t;
    final r =
        area.width / 2 * q.ring * (1 + 0.12 * math.sin(t * 1.3 + q.phase));
    final y = ui.lerpDouble(area.bottom, area.top, (q.height + t * 0.16) % 1)!;
    return _Pose(
      area.center.dx + math.cos(a) * r,
      y + math.sin(a) * r * 0.16,
      math.sin(a) * r,
      0.16 * math.sin(t * 2 + q.phase),
      math.pi / 2 - a,
      0.22 * math.sin(t * 1.7 + q.phase * 2),
      _design.flying * _k,
    );
  }

  _Pose _slot(_Tile q, double t) {
    final yaw = 0.20 * math.sin((t - 3.1) * 1.25);
    final u = q.slot.dx / fit.size.width, x = q.slot.dx - fit.size.width / 2;
    double turned(double from, double spread) =>
        newYearInOut((t - from - u * spread) / 0.6) * math.pi;
    final over = turned(flip, 0.42) + turned(unflip, 0.3);
    final base =
        ((math.pi / 2 - q.angle + 3.1 * (form + 0.4)) / _full).ceil() * _full;
    return _Pose(
      fit.size.width / 2 + x * math.cos(yaw),
      q.slot.dy + 1.6 * math.sin(t * 1.9 + q.slot.dx * 0.02),
      -x * math.sin(yaw) + 34 * _k * math.sin(over),
      0.05 * math.sin(t * 1.4),
      base + yaw + over,
      0,
      (_design.pixel.width - 2) * _k,
    );
  }

  _Pose _away(_Tile q, double t) {
    final u = newYearSpan(t, q.go, q.go + 0.95);
    if (u <= 0) return q.home;
    var pose = _orbit(q, t);
    final f = form + q.late * 0.55, v = newYearSpan(t, f, f + 0.85);
    if (v > 0) pose = pose.to(_slot(q, t), newYearInOut(v), lift: 70 * _k);
    return u < 1 ? q.home.to(pose, festiveEase(u), lift: 150 * _k) : pose;
  }

  _Pose _poseOf(_Tile q) {
    final start = cut + (quick ? q.last * 0.5 : q.last);
    final v = newYearSpan(t, start, start + (quick ? 0.55 : 0.8));
    q.back = newYearInOut(v);
    final pose = _away(q, t);
    if (v <= 0) return pose;
    final turn = q.turn ??=
        (_away(q, start).ry / _full).round() * _full +
        (quick || q.place % 3 != 0 ? 0 : _full);
    final h = q.home;
    return pose.to(_Pose(h.x, h.y, 0, 0, turn, 0, h.w), q.back, lift: 110 * _k);
  }

  ({double nx, double ny, double nz, double x, double y, double k}) _turn(
    NewYearBatch batch,
    Rect source,
    _Pose p,
    double width,
    double height,
    int color, {
    bool mirrored = false,
  }) {
    final depth = _design.depth * _k;
    final eye = Offset(fit.size.width / 2, fit.size.height * 0.42);
    final k = depth / math.max(60, depth - p.z);
    final cx = math.cos(p.rx), sx = math.sin(p.rx);
    final cy = math.cos(p.ry), sy = math.sin(p.ry);
    final cz = math.cos(p.rz), sz = math.sin(p.rz);
    final x = eye.dx + (p.x - eye.dx) * k, y = eye.dy + (p.y - eye.dy) * k;
    final hw = (mirrored ? -width : width) / 2 * k, hh = height / 2 * k;
    final ax = (cz * cy - sz * sx * sy) * hw,
        ay = (sz * cy + cz * sx * sy) * hw;
    final bx = -sz * cx * hh, by = cz * cx * hh;
    if (color >>> 24 != 0) {
      batch.quad(
        source,
        x - ax - bx,
        y - ay - by,
        x + ax - bx,
        y + ay - by,
        x + ax + bx,
        y + ay + by,
        x - ax + bx,
        y - ay + by,
        color,
      );
    }
    return (nx: sy, ny: -sx * cy, nz: cx * cy, x: x, y: y, k: k);
  }

  static int _dim(double light, double alpha) {
    final v = (light.clamp(0.0, 1.0) * 255).round();
    return ((alpha.clamp(0.0, 1.0) * 255).round() << 24) |
        (v << 16) |
        (v << 8) |
        v;
  }

  void paint(Canvas canvas) {
    final size = fit.size;
    final opening = t < wave;
    if (opening) {
      canvas
        ..save()
        ..clipPath(
          Path()..addOval(
            Rect.fromCircle(center: fit.hub, radius: fit.front(t, wave)),
          ),
        );
    }
    final fading = festiveEase(gone);
    if (fading < 1) {
      if (fading > 0) {
        canvas.saveLayer(
          Offset.zero & size,
          Paint()..color = Color.fromRGBO(0, 0, 0, 1 - fading),
        );
      }
      _paintDecor(canvas);
      if (fading > 0) canvas.restore();
    }
    _paintWords(canvas);
    _paintTiles(canvas);
    _paintPieces(canvas);
    if (opening) {
      canvas.restore();
      _paintRing(canvas);
    }
    _paintPowder(canvas);
  }

  void _paintDecor(Canvas canvas) {
    final size = fit.size, quay = fit.quay;
    final batch = NewYearPainting.batch;
    NewYearPainting.sky(canvas, size, sky.time);
    final centre = Offset(size.width / 2, quay);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          centre,
          size.width * 0.8,
          const [Color(0x42FF9646), Color(0x1FA046A0), Color(0x003C1E78)],
          const [0, 0.5, 1],
        ),
    );
    NewYearPainting.fires(sky);
    batch.draw(canvas, blend: BlendMode.plus);

    final zoom = ui.lerpDouble(1.16, 1, newYearOut(t / 2.4))!;
    final drop = 90 * (1 - newYearOut(t / 1.7)) + 190 * festiveEase(gone);
    canvas
      ..save()
      ..translate(centre.dx * (1 - zoom), quay * (1 - zoom) + drop * _k)
      ..scale(zoom)
      ..drawImageRect(
        art.hero,
        wholeImage(art.hero),
        fit.heroBox,
        Paint()..filterQuality = FilterQuality.medium,
      );
    NewYearPainting.tinted(canvas, fit.heroBox, sky, art.left, art.right, 0.36);
    final radius = _design.wheelRadius * fit.heroScale;
    NewYearPainting.wheel(
      fit.hero(_design.wheel),
      radius,
      radius / 74,
      1,
      sky.time,
    );
    for (final b in sky.bursts) {
      final flash = math.exp(-b.time * 2.2) * b.power;
      if (flash < 0.03) continue;
      final r = b.radius * 1.5;
      batch.sprite(
        b.ink.glow,
        b.x,
        quay + 6 + (quay - b.y) * 0.12 + r * 0.75,
        r * 0.5,
        flash * 0.5,
        tall: r * 0.75,
      );
    }
    batch.draw(canvas, blend: BlendMode.plus);
    _paintReflections(canvas);
    canvas.restore();
  }

  void _paintReflections(Canvas canvas) {
    final picture = this.picture;
    if (picture == null) return;
    final quay = fit.quay;
    for (final q in _tiles) {
      final p = q.pose;
      final v =
          (1 - p.z.abs() / (260 * _k)).clamp(0.0, 1.0) *
          (1 - q.back) *
          newYearSpan(t, q.go + 0.5, q.go + 1.2);
      if (v < 0.05 || p.y > quay) continue;
      final nz = math.cos(p.rx) * math.cos(p.ry);
      final front = nz > 0;
      final source = _sideOf(q, front: front);
      final w = p.w * nz.abs(), h = p.w * 0.5625 * 0.5;
      final y = quay + 8 + (quay - p.y) * 0.44;
      for (var i = 0; i < 4; i++) {
        final top = y + h * i / 4;
        final x =
            p.x +
            3.4 * math.sin(top * 0.21 + t * 3.1) +
            1.6 * math.sin(top * 0.53 - t * 4.3);
        _batch.box(
          Rect.fromLTRB(
            source.left,
            source.top + source.height * (1 - i / 4),
            source.right,
            source.top + source.height * (1 - (i + 1) / 4),
          ),
          Rect.fromLTWH(x - w / 2, top, w, h / 4 + 0.4),
          NewYearBatch.white(
            v *
                (front ? 0.42 : 0.55) *
                (0.75 + 0.25 * math.sin(top * 0.9 + t * 6)),
          ),
        );
      }
    }
    _batch.draw(canvas, shader: picture.tilesShader, blend: BlendMode.plus);
  }

  Rect _sideOf(_Tile q, {required bool front}) {
    final art = q.art;
    return front && art != null
        ? NewYearShellPicture.picture(art)
        : NewYearShellPicture.plaque;
  }

  double _lift(_Tile q) {
    if (q.card == null) return 1;
    if (!q.first) return 1 - newYearSpan(_tiles[q.spot].back, 0.72, 0.9);
    return q.back > 0
        ? 1 - newYearSpan(q.back, 0.72, 0.97)
        : newYearSpan(t, q.go, q.go + 0.35);
  }

  void _paintTiles(Canvas canvas) {
    final picture = this.picture;
    if (picture == null) return;
    for (final q in _tiles) {
      final card = q.card, lift = _lift(q);
      if (card == null || !q.first || lift >= 1) continue;
      final p = q.pose, zoom = p.w / card.box.width;
      final off = card.seen.center - card.box.center;
      _turn(
        _batch,
        picture.source(card.seen),
        _Pose(
          p.x + off.dx * zoom,
          p.y + off.dy * zoom,
          p.z,
          p.rx,
          p.ry,
          p.rz,
          p.w,
        ),
        card.seen.width * zoom,
        card.seen.height * zoom,
        NewYearBatch.white(1 - newYearSpan(body, 0.5, 1)),
      );
    }
    _batch.draw(canvas, shader: picture.bodyShader);

    final drawn = [
      for (final q in _tiles)
        if (_lift(q) > 0 && (q.first || t >= q.go && q.back < 1)) q,
    ]..sort((a, b) => a.pose.z.compareTo(b.pose.z));
    final glow = ((sky.left + sky.right) * 0.5).clamp(0.0, 1.0);
    final shine = <(double, double, double)>[];
    final lights = <(_Pose, int)>[];
    for (final q in drawn) {
      final p = q.pose, lift = _lift(q);
      final facing = math.cos(p.rx) * math.cos(p.ry);
      if (facing.abs() < 0.012) continue;
      final front = facing > 0;
      final shade = front ? (1 - facing) * 0.62 : (1 + facing) * 0.5;
      final height = p.w * 0.5625;
      final side = _turn(
        _batch,
        _sideOf(q, front: front),
        p,
        p.w,
        height,
        _dim(1 - shade, lift),
        mirrored: !front,
      );
      final gleam = math
          .pow(
            (side.nx * -0.35 + side.ny * -0.5 + facing.abs() * 0.79)
                .abs()
                .clamp(0.0, 1.0),
            26,
          )
          .toDouble();
      final light = (gleam * (front ? 0.20 : 0.55) + glow * 0.22) * lift;
      if (light > 0.02) {
        lights.add((p, NewYearBatch.tint(const Color(0xFFFFECC4), light)));
      }
      if (!front && gleam > 0.55) {
        shine.add((side.x, side.y, 15 * side.k * _k * (gleam - 0.55) * 2.2));
      }
    }
    _batch.draw(canvas, shader: picture.tilesShader);
    for (final (p, color) in lights) {
      _turn(_batch, NewYearShellPicture.blank, p, p.w, p.w * 0.5625, color);
    }
    _batch.draw(canvas, shader: picture.tilesShader, blend: BlendMode.plus);
    for (final (x, y, r) in shine) {
      final alpha = (r / (15 * _k * 2.2) * 2).clamp(0.0, 1.0);
      final color = NewYearBatch.tint(const Color(0xFFFFF6DC), alpha);
      _batch
        ..sprite(NewYearSprite.white, x, y, r, alpha)
        ..streak(x - r * 1.5, y, x + r * 1.5, y, 0.9, color)
        ..streak(x, y - r * 1.1, x, y + r * 1.1, 0.9, color);
    }
    _batch.draw(canvas, blend: BlendMode.plus);
  }

  void _paintPieces(Canvas canvas) {
    final picture = this.picture;
    if (picture == null) return;
    final leaving = 1 - newYearSpan(body, 0.5, 1);
    for (final (i, b) in _pieces.indexed) {
      final n = i / _pieces.length;
      final at = cut + (quick ? 0.1 + 0.15 * n : 0.15 + 0.38 * n);
      final back = newYearOut((t - at) / (quick ? 0.5 : 0.68));
      final u = newYearSpan(t, b.go, b.go + 0.8);
      final m = u * (0.35 + 0.65 * u) * (1 - back);
      final alpha = (1 - newYearSpan(m, 0.30, 0.95)) * leaving;
      if (alpha <= 0.01) continue;
      final push = b.push, centre = b.box.center;
      _turn(
        _batch,
        picture.source(b.box),
        _Pose(
          centre.dx + push.x * m,
          centre.dy + push.y * m,
          push.z * m,
          push.rx * m,
          push.ry * m,
          push.rz * m,
          b.box.width,
        ),
        b.box.width,
        b.box.height,
        NewYearBatch.white(alpha),
      );
    }
    _batch.draw(canvas, shader: picture.bodyShader);
  }

  void _paintWords(Canvas canvas) {
    final shown = newYearSpan(t, flip - 0.1, flip + 0.75);
    final alpha = 1 - newYearSpan(t, cut - 0.15, cut + 0.2);
    if (shown <= 0 || alpha <= 0 || quick && cut < flip) return;
    final size = _design.font * _k;
    final box = Rect.fromCenter(
      center: fit.place(_design.words) - Offset(0, size * 0.36),
      width: _words.width / 2,
      height: _words.height / 2,
    );
    final edge = box.left + 32 + (box.width - 64) * shown;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(box.left, box.top, edge, box.bottom))
      ..drawImageRect(
        _words,
        wholeImage(_words),
        box,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, alpha),
      )
      ..restore();
    if (shown >= 1) return;
    final y = box.center.dy + size * 0.3 * math.sin(shown * 44);
    _batch
      ..sprite(NewYearSprite.warm, edge, y, 26 * _k, 1)
      ..sprite(NewYearSprite.gold, edge, y, 13 * _k, 1);
    final spark = NewYearBatch.tint(const Color(0xFFFFE7B0), 1);
    for (var i = 0; i < 16; i++) {
      final a = _dice.nextDouble() * _full;
      final r = (7 + 26 * _dice.nextDouble()) * _k;
      final dx = math.cos(a) * r, dy = math.sin(a) * r;
      _batch.streak(edge + dx * 0.5, y + dy * 0.5, edge + dx, y + dy, 1, spark);
    }
    _batch.draw(canvas, blend: BlendMode.plus);
  }

  void _paintRing(Canvas canvas) {
    final size = fit.size, hub = fit.hub, r = fit.front(t, wave);
    final dark = 0.62 * (1 - newYearSpan(t, 0, 0.5));
    if (dark > 0.01) {
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(Rect.fromCircle(center: hub, radius: r)),
        Paint()..color = Color.fromRGBO(5, 7, 24, dark),
      );
    }
    final a = 1 - newYearSpan(t, wave * 0.55, wave);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.plus;
    for (final (width, color, alpha) in const [
      (46.0, Color(0xFFFF963C), 0.10),
      (20.0, Color(0xFFFFBE60), 0.26),
      (5.0, Color(0xFFFFE8B4), 0.75),
      (1.6, Color(0xFFFFFFFA), 1.0),
    ]) {
      canvas.drawCircle(
        hub,
        r,
        paint
          ..strokeWidth = width
          ..color = color.withValues(alpha: alpha * a),
      );
    }
    final flash = math.exp(-t * 7) * 0.75;
    if (flash > 0.02) {
      _batch.sprite(
        NewYearSprite.goldGlow,
        hub.dx,
        hub.dy,
        (170 + 500 * t) * _k,
        flash,
      );
    }
    final k = newYearOut(t / 0.9), ember = 1 - newYearSpan(t, 0.25, 0.9);
    for (final (angle, far, seed) in _embers) {
      final reach = (30 + 520 * far) * k * (_design.isWide ? 1.6 : 1) * _k;
      _batch.sprite(
        NewYearSprite.gold,
        hub.dx + math.cos(angle) * reach,
        hub.dy + math.sin(angle) * reach + 60 * t * t,
        3 + 5 * seed,
        ember,
      );
    }
    _batch.draw(canvas, blend: BlendMode.plus);
  }

  void _paintPowder(Canvas canvas) {
    for (final p in _powder) {
      _batch.sprite(
        p.soft ? NewYearSprite.smoke : NewYearSprite.crystal,
        p.x,
        p.y,
        p.soft ? p.radius * 5 * (2 - p.life) : p.radius,
        (p.soft ? 0.35 : 0.9) * p.life,
      );
    }
    _batch.draw(canvas);
  }
}
