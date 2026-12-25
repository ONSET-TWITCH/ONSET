import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_points.dart';

class NewYearDrones {
  static const _stay = 5.6;
  static const _move = 1.7;

  List<(NewYearInk, List<Offset>)>? _forms;
  (bool, String)? _made;

  Future<void> make({required bool tablet, required String greeting}) async {
    if (_made == (tablet, greeting)) return;
    _made = (tablet, greeting);
    _forms = null;
    final size = tablet ? const Size(560, 150) : const Size(344, 112);
    final count = tablet ? 330 : 250;
    try {
      final forms = [
        (
          NewYearInk.gold,
          await newYearTextPoints(
            const ['2027'],
            size: size,
            fontSize: tablet ? 176 : 132,
            spacing: 6,
            count: count,
          ),
        ),
        (NewYearInk.lime, await _mark(size, count)),
        (
          NewYearInk.white,
          await newYearTextPoints(
            _lines(greeting),
            size: size,
            fontSize: tablet ? 74 : 55,
            spacing: 4,
            count: count,
          ),
        ),
      ];
      if (_made != (tablet, greeting)) return;
      _forms = [
        for (final (ink, points) in forms)
          if (points.isNotEmpty)
            (ink, points..sort((a, b) => a.dx.compareTo(b.dx))),
      ];
    } catch (error) {
      _made = null;
      debugPrint('New Year drones not made: $error');
    }
  }

  static List<String> _lines(String greeting) {
    final words = greeting.toUpperCase();
    final cut = words.indexOf(' ');
    return cut < 0
        ? [words]
        : [words.substring(0, cut), words.substring(cut + 1)];
  }

  static Future<List<Offset>> _mark(Size size, int count) async {
    final buffer = await rootBundle.loadBuffer(
      'assets/icons/4.0x/onset_logo_72.png',
    );
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    final ui.Image tile;
    try {
      tile = (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
    try {
      return await newYearPoints(
        size: size,
        count: count,
        keep: (r, g, b) => r + g < 200,
        draw: (canvas) => canvas.drawImageRect(
          tile,
          wholeImage(tile),
          Rect.fromCenter(
            center: size.center(Offset.zero),
            width: size.height * 1.72,
            height: size.height * 1.72,
          ),
          Paint()..filterQuality = FilterQuality.medium,
        ),
      );
    } finally {
      tile.dispose();
    }
  }

  void add(
    NewYearBatch batch, {
    required double time,
    required double low,
    required Offset centre,
    required double quay,
    required double width,
    required bool tablet,
  }) {
    final forms = _forms;
    if (forms == null || forms.isEmpty || low < 0.55) return;
    final turn = (time / _stay).floor(), since = time - turn * _stay;
    final (ink, points) = forms[turn % forms.length];
    final last = turn == 0 ? null : forms[(turn - 1) % forms.length];
    final sway = math.cos(0.42 * math.sin(time * 0.55));
    final shown = (low - 0.55) / 0.45;
    final size = tablet ? 6.4 : 4.6;
    for (var k = 0; k < points.length; k++) {
      final h = (k * 0.618) % 1, h2 = (k * 0.381) % 1;
      final to = points[k];
      final from = last == null
          ? Offset((h - 0.5) * width * 0.92, quay - centre.dy - 14 - 40 * h2)
          : last.$2[k % last.$2.length];
      final w = festiveEase((since - h * 0.55) / (_move - 0.55));
      final arc = math.sin(math.pi * w);
      final x =
          centre.dx +
          (from.dx + (to.dx - from.dx) * w + arc * 26 * math.cos(k * 2.4)) *
              (1 + (sway - 1) * w) +
          0.8 * math.sin(time * 1.7 + k);
      final y =
          centre.dy +
          from.dy +
          (to.dy - from.dy) * w +
          arc * 20 * math.sin(k * 1.9) +
          0.8 * math.cos(time * 1.3 + k * 1.7);
      final alpha =
          (time * 1.4 - h * 0.8).clamp(0.0, 1.0) *
          (0.78 + 0.22 * math.sin(time * 5 + k * 3)) *
          shown;
      final spark = (w > 0.5 || last == null ? ink : last.$1).spark;
      batch.sprite(spark, x, y, size, alpha);
      if (k % 4 == 0) {
        batch.sprite(
          spark,
          x,
          quay + (quay - y) * 0.16 + 8,
          3,
          alpha * 0.16,
          tall: 8,
        );
      }
    }
  }
}
