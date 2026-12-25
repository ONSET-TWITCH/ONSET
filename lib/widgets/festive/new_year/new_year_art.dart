import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:onset/widgets/festive/festive_art.dart';

enum NewYearInk {
  gold(Color(0xFFFFBE54)),
  lime(Color(0xFFC4FF38)),
  rose(Color(0xFFFF5CA8)),
  sky(Color(0xFF68B0FF)),
  white(Color(0xFFFFEED0));

  const NewYearInk(this.color);

  final Color color;

  NewYearSprite get spark => NewYearSprite.values[index];
  NewYearSprite get glow => NewYearSprite.values[values.length + index];
}

enum NewYearSprite {
  gold,
  lime,
  rose,
  sky,
  white,
  goldGlow,
  limeGlow,
  roseGlow,
  skyGlow,
  whiteGlow,
  warm,
  smoke,
  bokeh,
  foil,
  streak,
  crystal,
}

abstract final class NewYearSprites {
  static const cell = 64.0;

  static ImageShader? _shader;

  static ImageShader get shader => _shader ??= imageShader(_draw());

  static Rect of(NewYearSprite sprite) =>
      Rect.fromLTWH(sprite.index * cell, 0, cell, cell);

  static ui.Image _draw() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    void soft(NewYearSprite sprite, List<Color> colors, List<double> stops) {
      final center = of(sprite).center;
      canvas.drawCircle(
        center,
        cell / 2,
        Paint()..shader = ui.Gradient.radial(center, cell / 2, colors, stops),
      );
    }

    for (final ink in NewYearInk.values) {
      Color at(double alpha) => ink.color.withValues(alpha: alpha);
      soft(
        ink.spark,
        [const Color(0xFFFFFFF8), at(0.95), at(0.26), at(0)],
        const [0, 0.16, 0.42, 1],
      );
      soft(ink.glow, [at(0.62), at(0.20), at(0)], const [0, 0.35, 1]);
    }
    soft(
      NewYearSprite.warm,
      const [Color(0xE6FFD68C), Color(0x59FFB04C), Color(0x00FF8C28)],
      const [0, 0.3, 1],
    );
    soft(
      NewYearSprite.smoke,
      const [Color(0x80BEB4D7), Color(0x33AAA0CD), Color(0x00968CBE)],
      const [0, 0.5, 1],
    );
    soft(
      NewYearSprite.bokeh,
      const [
        Color(0xB3FFCE78),
        Color(0x80FFC464),
        Color(0xBFFFE0A0),
        Color(0x00FFC86E),
      ],
      const [0, 0.62, 0.82, 1],
    );
    canvas.drawRect(
      of(NewYearSprite.foil).deflate(2),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final streak = of(NewYearSprite.streak);
    canvas.drawRect(
      streak,
      Paint()
        ..shader = ui.Gradient.linear(
          streak.topCenter,
          streak.bottomCenter,
          const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
          const [0, 0.5, 1],
        ),
    );
    soft(
      NewYearSprite.crystal,
      const [Color(0x8CD6E8FF), Color(0x00B4D2FF)],
      const [0, 1],
    );
    final centre = of(NewYearSprite.crystal).center;
    final ice = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(1.52);
    for (var i = 0; i < 6; i++) {
      canvas
        ..rotate(math.pi / 3)
        ..drawLine(Offset.zero, const Offset(0, -14), ice)
        ..drawLine(const Offset(0, -8.5), const Offset(-4, -12.5), ice)
        ..drawLine(const Offset(0, -8.5), const Offset(4, -12.5), ice);
    }
    canvas.restore();
    return recorder.endRecording().toImageSync(
      (cell * NewYearSprite.values.length).toInt(),
      cell.toInt(),
    );
  }
}

class NewYearBatch {
  NewYearBatch(int capacity)
    : _positions = Float32List(capacity * 8),
      _textures = Float32List(capacity * 8),
      _colors = Int32List(capacity * 4),
      _indices = Uint16List(capacity * 6) {
    for (var i = 0; i < capacity; i++) {
      final v = i * 4;
      _indices.setAll(i * 6, [v, v + 1, v + 2, v, v + 2, v + 3]);
    }
  }

  final Float32List _positions;
  final Float32List _textures;
  final Int32List _colors;
  final Uint16List _indices;
  int _n = 0;

  static int tint(Color color, double alpha) =>
      color.withValues(alpha: alpha.clamp(0.0, 1.0)).toARGB32();

  static int white(double alpha) =>
      ((alpha.clamp(0.0, 1.0) * 255).round() << 24) | 0xFFFFFF;

  bool get _full => _n * 4 >= _colors.length;

  void quad(
    Rect source,
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
    int color, [
    int? end,
  ]) {
    if (_full) return;
    final p = _n * 8, c = _n * 4;
    _positions
      ..[p] = x0
      ..[p + 1] = y0
      ..[p + 2] = x1
      ..[p + 3] = y1
      ..[p + 4] = x2
      ..[p + 5] = y2
      ..[p + 6] = x3
      ..[p + 7] = y3;
    _textures
      ..[p] = source.left
      ..[p + 1] = source.top
      ..[p + 2] = source.right
      ..[p + 3] = source.top
      ..[p + 4] = source.right
      ..[p + 5] = source.bottom
      ..[p + 6] = source.left
      ..[p + 7] = source.bottom;
    _colors
      ..[c] = color
      ..[c + 1] = end ?? color
      ..[c + 2] = end ?? color
      ..[c + 3] = color;
    _n++;
  }

  void box(Rect source, Rect at, int color) => quad(
    source,
    at.left,
    at.top,
    at.right,
    at.top,
    at.right,
    at.bottom,
    at.left,
    at.bottom,
    color,
  );

  void sprite(
    NewYearSprite sprite,
    double x,
    double y,
    double radius,
    double alpha, {
    double? tall,
  }) {
    if (alpha <= 0.004) return;
    final h = tall ?? radius;
    box(
      NewYearSprites.of(sprite),
      Rect.fromLTRB(x - radius, y - h, x + radius, y + h),
      white(alpha),
    );
  }

  static final _foil = NewYearSprites.of(NewYearSprite.foil).deflate(1);
  static final _streak = Rect.fromLTWH(
    NewYearSprites.of(NewYearSprite.streak).left + 16,
    0,
    32,
    NewYearSprites.cell,
  );

  void foil(
    double x,
    double y,
    double width,
    double height,
    double turn,
    int color,
  ) {
    final c = math.cos(turn), s = math.sin(turn);
    final ax = c * width / 2, ay = s * width / 2;
    final bx = -s * height / 2, by = c * height / 2;
    quad(
      _foil,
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

  void streak(
    double x0,
    double y0,
    double x1,
    double y1,
    double width,
    int from, [
    int? to,
  ]) {
    final dx = x1 - x0, dy = y1 - y0;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length < 0.01) return;
    final nx = -dy / length * width, ny = dx / length * width;
    quad(
      _streak,
      x0 - nx,
      y0 - ny,
      x1 - nx,
      y1 - ny,
      x1 + nx,
      y1 + ny,
      x0 + nx,
      y0 + ny,
      from,
      to,
    );
  }

  void draw(
    Canvas canvas, {
    ImageShader? shader,
    BlendMode blend = BlendMode.srcOver,
  }) {
    if (_n == 0) return;
    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_positions, 0, _n * 8),
      textureCoordinates: Float32List.sublistView(_textures, 0, _n * 8),
      colors: Int32List.sublistView(_colors, 0, _n * 4),
      indices: Uint16List.sublistView(_indices, 0, _n * 6),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..blendMode = blend
        ..shader = shader ?? NewYearSprites.shader,
    );
    vertices.dispose();
    _n = 0;
  }
}

class NewYearArt {
  NewYearArt._(List<ui.Image> images)
    : tinsel = images[0],
      balls = images[1],
      city = images[2],
      cityLeft = images[3],
      cityRight = images[4],
      hats = images[5],
      rocket = images[6],
      shade = images[7];

  static const _names = [
    'new_year/tinsel',
    'new_year/balls',
    'new_year/city',
    'new_year/city_left',
    'new_year/city_right',
    'new_year/hats',
    'new_year/rocket',
    'new_year/shade',
  ];

  final ui.Image tinsel;
  final ui.Image balls;
  final ui.Image city;
  final ui.Image cityLeft;
  final ui.Image cityRight;
  final ui.Image hats;
  final ui.Image rocket;
  final ui.Image shade;

  late final tinselShader = imageShader(tinsel);
  late final ballsShader = imageShader(balls);

  static final _loaded = ValueNotifier<NewYearArt?>(null);
  static Future<void>? _loading;

  static ValueListenable<NewYearArt?> get loaded => _loaded;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      _loaded.value = NewYearArt._(
        await Future.wait([
          for (final name in _names)
            festiveImage(name, light: name == 'new_year/city'),
        ]),
      );
    } catch (error) {
      _loading = null;
      debugPrint('New Year art not loaded: $error');
    }
  }
}
