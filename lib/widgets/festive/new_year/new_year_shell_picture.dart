import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:onset/widgets/festive/festive_art.dart';

class NewYearCard {
  const NewYearCard({required this.box, required this.seen});

  final Rect box;
  final Rect seen;
}

class NewYearHome {
  NewYearHome({required this.cards, required this.pieces});

  static const _most = 12;
  static const _mostPieces = 60;
  static const _wide = 16 / 9;
  static const _chip = 48.0;

  final List<NewYearCard> cards;
  final List<Rect> pieces;

  static NewYearHome find(
    RenderRepaintBoundary body,
    Offset origin,
    Rect area,
  ) {
    final pictures = <Rect>[], pieces = <Rect>[];
    final limit = area.width * 0.9;
    void visit(RenderObject object) {
      if (object case RenderOffstage(offstage: true)) return;
      if (object case RenderOpacity(opacity: 0)) return;
      if (object case final RenderAnimatedOpacityMixin fading
          when fading.opacity.value == 0) {
        return;
      }
      if (object is RenderBox &&
          object.hasSize &&
          (object is RenderImage ||
              object is RenderParagraph ||
              object is RenderDecoratedBox)) {
        final box = MatrixUtils.transformRect(
          object.getTransformTo(body),
          Offset.zero & object.size,
        ).shift(origin);
        if (!box.isFinite || box.isEmpty || !box.overlaps(area)) return;
        final ratio = box.width / box.height;
        if (object is RenderDecoratedBox) {
          if (box.height < _chip && box.width < limit) {
            pieces.add(box);
            return;
          }
        } else if (object is RenderImage &&
            object.image != null &&
            box.width >= 90 &&
            ratio > 1.4 &&
            ratio < 2.2) {
          pictures.add(box);
        } else if (box.height < 90 && box.width < limit) {
          pieces.add(box);
        }
      }
      object.visitChildren(visit);
    }

    visit(body);
    final cards = <NewYearCard>[];
    for (final box in pictures) {
      final seen = box.intersect(area);
      if (seen.width * seen.height < box.width * box.height * 0.5) continue;
      if (cards.any((card) => card.box.overlaps(box.deflate(4)))) continue;
      cards.add(NewYearCard(box: box, seen: seen));
      if (cards.length == _most) break;
    }
    return NewYearHome(
      cards: cards,
      pieces: [
        for (final piece in pieces)
          if (area.contains(piece.center) &&
              !cards.any((card) => card.box.overlaps(piece.deflate(1))))
            piece,
      ].take(_mostPieces).toList(),
    );
  }

  static Rect wideOf(Rect seen) {
    final width = math.min(seen.width, seen.height * _wide);
    return Rect.fromLTWH(seen.left, seen.top, width, width / _wide);
  }
}

class NewYearShellPicture {
  NewYearShellPicture._(this.body, this.tiles, this.ratio, this.origin);

  factory NewYearShellPicture.take(
    RenderRepaintBoundary boundary,
    Offset origin,
    NewYearHome home,
    ui.Image plaque, {
    required double ratio,
  }) {
    final body = boundary.toImageSync(pixelRatio: ratio);
    return NewYearShellPicture._(
      body,
      _compose(body, home, plaque, ratio, origin),
      ratio,
      origin,
    );
  }

  static const cell = Size(224, 126);
  static const _columns = 4;
  static const _room = 230.0;
  static const _line = 132.0;

  final ui.Image body;
  final ui.Image tiles;
  final double ratio;
  final Offset origin;

  late final bodyShader = imageShader(body);
  late final tilesShader = imageShader(tiles);

  static Rect _at(int i) =>
      Offset(i % _columns * _room + 3, i ~/ _columns * _line + 3) & cell;

  static final blank = _at(0);
  static final plaque = _at(1);
  static Rect picture(int card) => _at(card + 2);

  Rect source(Rect area) {
    final at = area.shift(-origin);
    return Rect.fromLTRB(
      at.left * ratio,
      at.top * ratio,
      at.right * ratio,
      at.bottom * ratio,
    );
  }

  static ui.Image _compose(
    ui.Image body,
    NewYearHome home,
    ui.Image plate,
    double ratio,
    Offset origin,
  ) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    const corner = Radius.circular(17);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(blank, corner),
        Paint()..color = const Color(0xFFFFFFFF),
      )
      ..drawImageRect(plate, wholeImage(plate), plaque, paint);
    for (final (i, card) in home.cards.indexed) {
      final at = picture(i);
      final box = NewYearHome.wideOf(card.seen).shift(-origin);
      final source = Rect.fromLTRB(
        box.left * ratio,
        box.top * ratio,
        box.right * ratio,
        box.bottom * ratio,
      );
      canvas
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(at.deflate(1), corner))
        ..drawRect(at, Paint()..color = const Color(0xFF15121F))
        ..drawImageRect(body, source, at, paint)
        ..drawImageRect(
          body,
          source,
          at,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..blendMode = BlendMode.plus
            ..color = const Color(0xD1000000),
        )
        ..restore()
        ..drawRRect(
          RRect.fromRectAndRadius(at.deflate(2.5), const Radius.circular(15)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = const Color(0xB8FFFFFF),
        );
    }
    final rows = (home.cards.length + 2 + _columns - 1) ~/ _columns;
    final drawn = recorder.endRecording();
    final image = drawn.toImageSync(
      (_columns * _room).ceil(),
      (rows * _line).ceil(),
    );
    drawn.dispose();
    return image;
  }

  void dispose() {
    body.dispose();
    tiles.dispose();
  }
}

class NewYearShowArt {
  NewYearShowArt._(List<ui.Image> images)
    : hero = images[0],
      left = images[1],
      right = images[2],
      plaque = images[3];

  final ui.Image hero;
  final ui.Image left;
  final ui.Image right;
  final ui.Image plaque;

  static Future<NewYearShowArt> load({required bool wide}) async {
    final kind = wide ? 'tablet' : 'phone';
    return NewYearShowArt._(
      await Future.wait([
        festiveImage('new_year/hero_$kind', light: true),
        festiveImage('new_year/hero_${kind}_left'),
        festiveImage('new_year/hero_${kind}_right'),
        festiveImage('new_year/plaque'),
      ]),
    );
  }

  void dispose() {
    for (final image in [hero, left, right, plaque]) {
      image.dispose();
    }
  }
}
