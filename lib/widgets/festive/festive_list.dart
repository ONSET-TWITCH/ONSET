import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/announce.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_painting.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';
import 'package:onset/widgets/motion/haptics.dart';

double _tailOf(BuildContext context, FestiveSeason? season) {
  final large = isLargeScreenSize(MediaQuery.sizeOf(context));
  return switch (season) {
    null => 0,
    FestiveSeason.christmas => large ? 250 : 292,
    FestiveSeason.newYear => large ? 430 : 400,
  };
}

class FestiveTail extends StatelessWidget {
  const FestiveTail({super.key});

  @override
  Widget build(BuildContext context) {
    final season = FestiveScope.of(context);
    final night = Theme.of(context).brightness == Brightness.dark;
    final room = SizedBox(height: night ? _tailOf(context, season) : 0);
    return SliverToBoxAdapter(
      child: season == FestiveSeason.newYear && night
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (tap) {
                Haptics.selection();
                FestiveWorld.shared.sky.light(tap.globalPosition);
              },
              child: room,
            )
          : room,
    );
  }
}

class FestiveScroll extends StatelessWidget {
  const FestiveScroll({super.key, required this.town, required this.child});

  final bool town;
  final Widget child;

  void _follow(BuildContext context, ScrollMetrics metrics, double by) {
    if (metrics.axis != Axis.vertical || !metrics.hasContentDimensions) return;
    final world = FestiveWorld.shared
      ..scrolled(math.max(0, metrics.pixels), by: by);
    if (!town) return;
    final season = context
        .getInheritedWidgetOfExactType<FestiveScope>()
        ?.season;
    if (season == null) return;
    final tail = _tailOf(context, season) * 1.1;
    world.light(((tail - metrics.extentAfter) / tail).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          _follow(context, n.metrics, 0);
          return false;
        },
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) {
            _follow(context, n.metrics, n.scrollDelta ?? 0);
            return false;
          },
          child: child,
        ),
      );
}

class FestiveRefresh extends StatefulWidget {
  const FestiveRefresh({
    super.key,
    required this.edgeOffset,
    required this.onRefresh,
    required this.child,
  });

  final double edgeOffset;
  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<FestiveRefresh> createState() => _FestiveRefreshState();
}

class _FestiveRefreshState extends State<FestiveRefresh>
    with TickerProviderStateMixin {
  static const _open = 104.0;
  static const _shaken = Duration(milliseconds: 900);

  late final _pull = AnimationController.unbounded(vsync: this);
  late final _shake = AnimationController(vsync: this, duration: _shaken);
  bool _pulling = false;

  @override
  void dispose() {
    _pull.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _settle(double to) => _pull.animateTo(
    to,
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  bool _onScroll(ScrollNotification n) {
    if (!_pulling || n.depth != 0 || n.metrics.axis != Axis.vertical) {
      return false;
    }
    final double by;
    switch (n) {
      case OverscrollNotification(:final overscroll, :final dragDetails?)
          when overscroll < 0:
        by = dragDetails.primaryDelta ?? -overscroll;
      case ScrollUpdateNotification(:final scrollDelta?, dragDetails: _?)
          when n.metrics.pixels < 0 || (_pull.value > 0 && scrollDelta > 0):
        by = -scrollDelta;
      default:
        return false;
    }
    _pull.value = (_pull.value + by * 0.5).clamp(0.0, 126.0);
    return false;
  }

  void _onStatus(RefreshIndicatorStatus? status) {
    switch (status) {
      case RefreshIndicatorStatus.drag:
        _pulling = true;
      case RefreshIndicatorStatus.snap:
        _pulling = false;
        _settle(_open);
      case RefreshIndicatorStatus.canceled:
        _pulling = false;
        _settle(0);
      default:
    }
  }

  Future<void> _refresh() async {
    announce(
      context,
      MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    );
    _shake.repeat();
    try {
      await Future.wait([widget.onRefresh(), Future<void>.delayed(_shaken)]);
    } finally {
      if (mounted) {
        _shake.stop();
        _settle(0);
        FestiveWorld.shared.celebrate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: _refresh,
          onStatusChange: _onStatus,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: AnimatedBuilder(
              animation: _pull,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _pull.value),
                child: child,
              ),
              child: widget.child,
            ),
          ),
        ),
        Positioned(
          top: widget.edgeOffset,
          left: 0,
          right: 0,
          height: 126,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: FestiveScope.of(context) == FestiveSeason.newYear
                    ? _RocketPainter(pull: _pull, shake: _shake)
                    : _GlobePainter(pull: _pull, shake: _shake),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RocketPainter extends CustomPainter {
  _RocketPainter({required this.pull, required this.shake})
    : super(repaint: Listenable.merge([pull, shake, NewYearArt.loaded]));

  final Animation<double> pull;
  final AnimationController shake;

  @override
  void paint(Canvas canvas, Size size) {
    final rocket = NewYearArt.loaded.value?.rocket;
    final p = pull.value;
    if (rocket == null || p < 1) return;
    final k = (p / 100).clamp(0.0, 1.0);
    final t = shake.isAnimating
        ? (shake.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6
        : 0.0;
    final lift = t > 0.34 ? math.pow((t - 0.34) / 0.42, 2.1) * 300 : 0.0;
    final h = 100 * ui.lerpDouble(0.55, 1, festiveEase(k))!, w = h * 300 / 540;
    final trembling = t > 0 ? (1 - newYearSpan(t, 0.3, 0.4)) * 1.4 : 0.0;
    final x = size.width / 2 + trembling * math.sin(t * 70);
    final y = p / 2 - lift;
    final shown = festiveEase(k * 1.6);
    Offset at(double u, double v) =>
        Offset(x + (u / 300 - 0.467) * w, y + (v / 540 - 0.40) * h);
    canvas.drawImageRect(
      rocket,
      wholeImage(rocket),
      at(0, 0) & Size(w, h),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, shown)
        ..filterQuality = FilterQuality.medium,
    );
    final flying = t > 0.34;
    final tip = flying
        ? at(140, 330)
        : Offset.lerp(at(130, 387), at(140, 318), t > 0 ? 1 : k)!;
    final glow = flying ? 26.0 : 7 + 7 * k + 3 * math.sin((t + p) * 40);
    final batch = NewYearPainting.batch;
    if (flying) {
      batch.streak(
        tip.dx,
        tip.dy,
        tip.dx,
        tip.dy + 90,
        9,
        NewYearBatch.tint(const Color(0xFFFFE2A0), shown),
        NewYearBatch.tint(const Color(0xFFFF8C28), 0),
      );
    }
    batch
      ..sprite(NewYearSprite.gold, tip.dx, tip.dy, glow, shown)
      ..draw(canvas, blend: BlendMode.plus);
  }

  @override
  bool shouldRepaint(_RocketPainter old) => false;
}

class _GlobePainter extends CustomPainter {
  _GlobePainter({required this.pull, required this.shake})
    : super(repaint: Listenable.merge([pull, shake, FestiveArt.loaded]));

  final Animation<double> pull;
  final AnimationController shake;

  static final _bits = () {
    final random = math.Random(3);
    return [
      for (var i = 0; i < 70; i++)
        (
          random.nextDouble() * math.pi * 2,
          math.sqrt(random.nextDouble()) * 37,
          random.nextDouble(),
          0.5 + random.nextDouble(),
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final art = FestiveArt.loaded.value;
    final p = pull.value;
    if (art == null || p < 1) return;
    final k = (p / 100).clamp(0.0, 1.0);
    final shaking = shake.isAnimating;
    final t = shaking
        ? (shake.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6
        : p / 60;
    final scale = 0.35 + 0.51 * festiveEase(k);
    canvas
      ..save()
      ..translate(size.width / 2, p / 2)
      ..rotate(shaking ? math.sin(t * 34) * 0.16 * math.exp(-t * 1.1) : 0)
      ..scale(scale)
      ..translate(-60, -70);
    const box = Rect.fromLTWH(0, 0, 120, 139.2);
    final paint = Paint()
      ..color = Color.fromRGBO(0, 0, 0, festiveEase(k * 1.5))
      ..filterQuality = FilterQuality.medium;
    void layer(ui.Image image) => canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      box,
      paint,
    );
    layer(art.globeBack);
    final flake = Paint()..color = Color.fromRGBO(240, 246, 255, 0.85 * k);
    final storm = shaking ? 1.0 : 0.15 + k * 0.35;
    for (final (a, r, y0, s) in _bits) {
      final angle = a + t * (shaking ? 9 : 1.2) * s;
      final fall = (y0 + t * 0.12 * s * (1 + 2 * storm)) % 1;
      final x = 60 + math.cos(angle) * r;
      final y =
          26 + ((fall + 0.22 * math.sin(angle * 1.3) * storm + 1) % 1) * 54;
      if ((Offset(x, y) - const Offset(60, 60)).distance > 44) continue;
      canvas.drawCircle(Offset(x, y), 0.6 + s * 0.8, flake);
    }
    layer(art.globeFront);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlobePainter old) => false;
}
