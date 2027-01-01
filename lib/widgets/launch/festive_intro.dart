import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/launch/onset_mark.dart';
import 'package:onset/widgets/motion/motion.dart';

class FestiveFilm {
  FestiveFilm(this.asset) {
    _video = VideoController(_player);
    unawaited(_player.open(Media('asset:///$asset'), play: false));
  }

  static FestiveFilm Function(String asset) create = FestiveFilm.new;

  final String asset;
  final _player = Player(
    configuration: const PlayerConfiguration(bufferSize: 8 * 1024 * 1024),
  );
  late final VideoController _video;

  Future<Duration> start() async {
    await _video.waitUntilFirstFrameRendered;
    final moving = _player.stream.position.firstWhere(
      (position) => position > Duration.zero,
      orElse: () => Duration.zero,
    );
    await _player.play();
    return moving;
  }

  Widget get view => Video(
    controller: _video,
    controls: NoVideoControls,
    fit: BoxFit.cover,
    wakelock: false,
  );

  void dispose() => unawaited(_player.dispose());
}

typedef FestiveSpan = (double from, double to);

enum FestiveCut {
  christmas(
    film: 'globe',
    duration: Duration(milliseconds: 2550),
    reveal: Duration(milliseconds: 2260),
    tileSide: 97.2,
    tileIn: (1.96, 2),
    flight: (2.08, 2.42),
    ground: (2.26, 2.46),
    tileOut: (2.42, 2.54),
    wordsIn: (1, 1.1),
    wordsOut: (1.74, 1.88),
    words: (phone: 0.235, wide: 0.365),
    font: (phone: 25, wide: 30),
  ),
  newYear(
    film: 'new_year/launch',
    duration: Duration(milliseconds: 4030),
    reveal: Duration(milliseconds: 3367),
    tileSide: 97,
    tileIn: (3.017, 3.217),
    flight: (3.267, 3.717),
    ground: (3.417, 3.817),
    tileOut: (3.817, 4.017),
    wordsIn: (1.817, 2.117),
    wordsOut: (2.917, 3.167),
    words: (phone: 0.115, wide: 0.0913),
    font: (phone: 30, wide: 38),
  );

  const FestiveCut({
    required this.film,
    required this.duration,
    required this.reveal,
    required this.tileSide,
    required this.tileIn,
    required this.flight,
    required this.ground,
    required this.tileOut,
    required this.wordsIn,
    required this.wordsOut,
    required this.words,
    required this.font,
  });

  final String film;
  final Duration duration;
  final Duration reveal;
  final double tileSide;
  final FestiveSpan tileIn;
  final FestiveSpan flight;
  final FestiveSpan ground;
  final FestiveSpan tileOut;
  final FestiveSpan wordsIn;
  final FestiveSpan wordsOut;
  final ({double phone, double wide}) words;
  final ({double phone, double wide}) font;

  static FestiveCut of(FestiveSeason season) => switch (season) {
    FestiveSeason.christmas => christmas,
    FestiveSeason.newYear => newYear,
  };
}

abstract final class FestiveIntro {
  static const patience = Duration(milliseconds: 1200);

  static FestiveFilm? _prepared;

  static void prepare(Size size, FestiveSeason season) {
    final film = FestiveCut.of(season).film;
    final asset =
        'assets/festive/${film}_${size.aspectRatio >= 1 ? 'tablet' : 'phone'}.mp4';
    if (_prepared?.asset == asset) return;
    discard();
    _prepared = FestiveFilm.create(asset);
  }

  static FestiveFilm take(Size size, FestiveSeason season) {
    prepare(size, season);
    final film = _prepared!;
    _prepared = null;
    return film;
  }

  static void discard() {
    _prepared?.dispose();
    _prepared = null;
  }
}

class FestiveIntroFrame extends StatelessWidget {
  const FestiveIntroFrame({
    super.key,
    required this.t,
    required this.cut,
    required this.film,
    required this.splash,
    required this.slot,
    required this.slotIsReal,
    required this.slotRadius,
    required this.tileKey,
  });

  final double t;
  final FestiveCut cut;
  final FestiveFilm film;
  final Rect? splash;
  final Rect slot;
  final bool slotIsReal;
  final double? slotRadius;
  final Key tileKey;

  double get _at => t * cut.duration.inMilliseconds / 1000;

  double _span(FestiveSpan span, [Curve curve = Curves.linear]) =>
      curve.transform(
        ((_at - span.$1) / (span.$2 - span.$1)).clamp(0.0, 1.0).toDouble(),
      );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.aspectRatio >= 1;
    final drawn = wide ? const Size(1280, 800) : const Size(412, 915);
    final scale = math.max(
      size.width / drawn.width,
      size.height / drawn.height,
    );
    final centre = size.center(Offset.zero);
    Rect filmTile(double side) =>
        Rect.fromCenter(center: centre, width: side, height: side);

    final flight = _span(cut.flight, OnsetMotion.standard);
    final leaving = _at > cut.tileIn.$1 - 0.06;
    final tile = leaving
        ? Rect.lerp(filmTile(cut.tileSide * scale), slot, flight)!
        : Rect.lerp(
            splash ?? filmTile(OnsetMark.designSize),
            filmTile(OnsetMark.designSize * scale),
            _span((0, 0.08)),
          )!;
    final tileOpacity = leaving
        ? _span(cut.tileIn) * (slotIsReal ? 1 : 1 - _span(cut.tileOut))
        : 1 - _span((0.1, 0.16));
    final landedRadius = slotRadius == null
        ? OnsetMark.designRadius
        : slotRadius! * OnsetMark.designSize / slot.width;
    final ground = 1 - _span(cut.ground, Curves.ease);
    final greeting = _span(cut.wordsIn) * (1 - _span(cut.wordsOut));

    final frame = Stack(
      fit: StackFit.expand,
      children: [
        if (ground > 0)
          Opacity(
            opacity: ground,
            child: ColoredBox(
              color: OnsetTokens.backgroundDark,
              child: t > 0 ? film.view : null,
            ),
          ),
        if (greeting > 0)
          Positioned(
            left: 0,
            right: 0,
            top:
                centre.dy +
                (wide ? cut.words.wide : cut.words.phone) *
                    drawn.height *
                    scale,
            child: Opacity(
              opacity: greeting,
              child: Text(
                switch (cut) {
                  FestiveCut.christmas => context.l10n.festiveGreeting,
                  FestiveCut.newYear => context.l10n.newYearGreeting,
                },
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: (wide ? cut.font.wide : cut.font.phone) * scale,
                  fontWeight: cut == FestiveCut.christmas
                      ? FontWeight.w600
                      : FontWeight.w700,
                  letterSpacing: cut == FestiveCut.christmas ? 0.4 : 0,
                  shadows: cut == FestiveCut.christmas
                      ? null
                      : const [
                          Shadow(color: Color(0xBF000000), blurRadius: 18),
                        ],
                  color: Colors.white,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        if (tileOpacity > 0)
          Positioned.fromRect(
            rect: tile,
            child: FittedBox(
              key: tileKey,
              child: Opacity(
                opacity: tileOpacity,
                child: OnsetMarkTile(
                  radius:
                      OnsetMark.designRadius +
                      (landedRadius - OnsetMark.designRadius) * flight,
                  drawnSize: tile.width,
                  accentShare: flight,
                ),
              ),
            ),
          ),
      ],
    );
    return ground > 0.5
        ? AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: frame,
          )
        : frame;
  }
}
