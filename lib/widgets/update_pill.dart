import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/launch/onset_mark.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/onset_update_prompt.dart';

const _arrival = Duration(milliseconds: 2600);
const _openFor = Duration(milliseconds: 3800);
const _settleFor = Duration(seconds: 3);
const _tile = 32.0;
const _lime = Color(0xFFC8FF3D);
const _limeLight = Color(0xFFE9FFAE);

const _whiten = ColorFilter.matrix([
  2.168,
  7.295,
  0.736,
  0,
  -1083.75,
  2.168,
  7.295,
  0.736,
  0,
  -1083.75,
  2.168,
  7.295,
  0.736,
  0,
  -1083.75,
  0,
  0,
  0,
  1,
  0,
]);

class UpdatePill extends StatefulWidget {
  const UpdatePill({
    super.key,
    required this.store,
    this.compact = false,
    this.hold = false,
  });

  final UpdateOfferStore store;
  final bool compact;
  final bool hold;

  @override
  State<UpdatePill> createState() => _UpdatePillState();
}

class _UpdatePillState extends State<UpdatePill> with TickerProviderStateMixin {
  late final _arrive = AnimationController(vsync: this, duration: _arrival);
  late final _halo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  Timer? _collapse;
  Timer? _settle;
  var _open = false;
  var _buzzed = false;

  UpdateOfferStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _arrive.addListener(_onTick);
    _arrive.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      if (!reduceMotionOf(context)) unawaited(_halo.repeat(count: 2));
      _closeLater();
    });
  }

  void _onTick() {
    if (_buzzed || _arrive.value < 0.47) return;
    _buzzed = true;
    unawaited(HapticFeedback.lightImpact());
  }

  void _closeLater() {
    _collapse?.cancel();
    _collapse = Timer(_openFor, () {
      if (mounted) setState(() => _open = false);
    });
  }

  @override
  void didUpdateWidget(UpdatePill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hold && !widget.hold && !_store.announced) {
      _settle?.cancel();
      _settle = Timer(_settleFor, () {
        _settle = null;
        if (mounted) setState(() {});
      });
    }
  }

  void _announce() {
    if (_store.announced || widget.hold || widget.compact || _settle != null) {
      return;
    }
    _store.markAnnounced();
    _open = true;
    if (reduceMotionOf(context)) {
      _arrive.value = 1;
      _closeLater();
      return;
    }
    unawaited(_arrive.forward(from: 0));
  }

  @override
  void dispose() {
    _collapse?.cancel();
    _settle?.cancel();
    _arrive.dispose();
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      if (_store.current == null) return const SizedBox.shrink();
      final busy = _store.busy;
      final progress = _store.progress;
      if (!_store.announced && !widget.compact) {
        if (widget.hold || _settle != null) return const SizedBox.shrink();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(_announce);
        });
        return const SizedBox.shrink();
      }
      final l = context.l10n;
      final label = busy
          ? (progress == null
                ? null
                : l.updatePercent(percent: (progress * 100).floor()))
          : (_open && !widget.compact ? l.updatePill.toUpperCase() : null);
      void open() => unawaited(showUpdateSheet(context, _store));
      return Semantics(
        button: true,
        onTap: open,
        label: busy ? l.updateDownloading : l.updateAvailable,
        value: progress == null
            ? null
            : l.updatePercent(percent: (progress * 100).floor()),
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: AnimatedBuilder(
            animation: Listenable.merge([_arrive, _halo]),
            builder: (context, _) => _Pill(
              t: _arrive.isAnimating ? _arrive.value : 1,
              arriving: _arrive.isAnimating,
              halo: _halo.isAnimating ? _halo.value : null,
              busy: busy,
              progress: progress,
              label: label,
              word: !busy && _open && !widget.compact,
              dot: !busy && !(_open && !widget.compact),
            ),
          ),
        ),
      );
    },
  );
}

double _seg(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

double _keys(double t, List<(double, double)> keys) {
  if (t <= keys.first.$1) return keys.first.$2;
  for (var i = 1; i < keys.length; i++) {
    final (t1, v1) = keys[i];
    if (t <= t1) {
      final (t0, v0) = keys[i - 1];
      return lerpDouble(v0, v1, Curves.easeInOut.transform(_seg(t, t0, t1)))!;
    }
  }
  return keys.last.$2;
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.t,
    required this.arriving,
    required this.halo,
    required this.busy,
    required this.progress,
    required this.label,
    required this.word,
    required this.dot,
  });

  final double t;
  final bool arriving;
  final double? halo;
  final bool busy;
  final double? progress;
  final String? label;
  final bool word;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final ground = Curves.easeOut.transform(_seg(t, 0.58, 0.7));
    final glint = _seg(t, 0.8, 0.95);
    final haloValue = halo;
    final text = label;
    return Container(
      height: 40,
      padding: EdgeInsetsDirectional.only(start: 4, end: text == null ? 4 : 14),
      decoration: BoxDecoration(
        color: const Color(0xD118181A).withValues(alpha: 0.82 * ground),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14 * ground),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5 * ground),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          if (haloValue != null)
            BoxShadow(
              color: _lime.withValues(alpha: 0.75 * (1 - haloValue)),
              spreadRadius: 18 * haloValue,
            ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 9,
            children: [
              _Tile(
                t: t,
                arriving: arriving,
                busy: busy,
                progress: progress,
                dot: dot,
              ),
              if (text != null)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: word && !busy
                        ? _Word(t: t, arriving: arriving, text: text)
                        : Text(
                            text,
                            style: OnsetType.tabular(
                              const TextStyle(
                                fontFamily: OnsetTokens.bodyFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF5F5F5),
                              ),
                            ),
                          ),
                  ),
                ),
            ],
          ),
          if (arriving && glint > 0 && glint < 1)
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Align(
                    alignment: Alignment(lerpDouble(-1.6, 1.6, glint)!, 0),
                    child: Transform(
                      transform: Matrix4.skewX(-0.35),
                      child: Container(
                        width: 30,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.6),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.t,
    required this.arriving,
    required this.busy,
    required this.progress,
    required this.dot,
  });

  final double t;
  final bool arriving;
  final bool busy;
  final double? progress;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final logo = busy ? 22.0 : _tile;
    final pop = _keys(t, const [
      (0.46, 1),
      (0.49, 1.2),
      (0.53, 0.97),
      (0.56, 1),
    ]);
    final shown = !arriving || t >= 0.46;
    final wipe = arriving ? _seg(t, 0.64, 0.73) : 1.0;
    return SizedBox.square(
      dimension: _tile,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (arriving) ...[
            _Glow(t: t),
            Positioned.fill(child: CustomPaint(painter: _StreaksPainter(t))),
            _Capsule(t: t),
            Positioned.fill(child: CustomPaint(painter: _BurstPainter(t))),
          ],
          if (busy)
            SizedBox.square(
              dimension: _tile,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2.5,
                strokeCap: StrokeCap.round,
                color: _lime,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          if (shown)
            Transform.scale(
              scale: arriving ? pop : 1,
              child: SizedBox.square(
                dimension: logo,
                child: Stack(
                  children: [
                    if (wipe < 1)
                      ColorFiltered(
                        colorFilter: _whiten,
                        child: ExcludeSemantics(
                          child: OnsetMarkTile(size: logo, radius: 8),
                        ),
                      ),
                    ClipPath(
                      clipper: _Wipe(wipe),
                      child: ExcludeSemantics(
                        child: OnsetMarkTile(size: logo, radius: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (dot)
            PositionedDirectional(
              end: -2,
              top: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _lime,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF18181A), width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final opacity = _keys(t, const [(0.44, 0), (0.52, 1), (1, 0)]);
    final scale = _keys(t, const [(0.44, 0.4), (0.52, 1.1), (1, 1.4)]);
    if (opacity <= 0) return const SizedBox.shrink();
    return Positioned(
      left: -30,
      top: -30,
      width: 92,
      height: 92,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x80C8FF3D),
                    Color(0x1FC8FF3D),
                    Color(0x00C8FF3D),
                  ],
                  stops: [0, 0.45, 0.7],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    if (t < 0.17 || t >= 0.47) return const SizedBox.shrink();
    final sx = _keys(t, const [
      (0.17, 0.12),
      (0.24, 0.14),
      (0.29, 0.2),
      (0.34, 0.13),
      (0.37, 0.75),
      (0.41, 0.94),
      (0.44, 1.04),
      (0.46, 1),
    ]);
    final sy = _keys(t, const [
      (0.17, 0.04),
      (0.24, 0.95),
      (0.29, 0.45),
      (0.34, 0.62),
      (0.37, 0.2),
      (0.41, 1.1),
      (0.44, 0.96),
      (0.46, 1),
    ]);
    final dy = _keys(t, const [(0.24, 0), (0.29, -15), (0.34, 0)]);
    final radius = _keys(t, const [(0.37, 16), (0.44, 8)]);
    return Positioned.fill(
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(sx, sy, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const [
                  BoxShadow(color: Color(0xCCFFFFFF), blurRadius: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StreaksPainter extends CustomPainter {
  _StreaksPainter(this.t);

  final double t;

  static final _streaks = () {
    final random = math.Random(7);
    return [
      for (var k = 0; k < 16; k++)
        (
          angle: (k * 360 / 16 + random.nextDouble() * 20 - 10) * math.pi / 180,
          reach: 70 + random.nextDouble() * 60,
          delay: random.nextDouble() * 180 / _arrival.inMilliseconds,
          swirl:
              (random.nextBool() ? 1 : -1) *
              (15 + random.nextDouble() * 25) *
              math.pi /
              180,
          light: random.nextDouble() < 0.3,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final streak in _streaks) {
      final p = _seg(t - streak.delay, 0, 0.18);
      if (p <= 0 || p >= 1) continue;
      final opacity = p < 0.22 ? p / 0.22 : (p > 0.75 ? (1 - p) / 0.25 : 1.0);
      final eased = Curves.easeIn.transform(p);
      final distance = lerpDouble(streak.reach, 2, eased)!;
      final length = 13 * lerpDouble(2.2, 0.2, eased)!;
      final angle = streak.angle + streak.swirl * eased - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final start = center + direction * distance;
      final end = center + direction * (distance + length);
      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = (streak.light ? _limeLight : _lime).withValues(
            alpha: opacity.clamp(0.0, 1.0),
          )
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_StreaksPainter oldDelegate) => oldDelegate.t != t;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 0.465 || t > 0.58) return;
    final p = _seg(t, 0.465, 0.58);
    final opacity = p < 0.22 ? p / 0.22 : 1 - (p - 0.22) / 0.78;
    final center = size.center(Offset.zero);
    for (var i = 0; i < 12; i++) {
      final long = i.isEven;
      final angle = (15 + i * 30) * math.pi / 180 - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final distance = lerpDouble(16, long ? 30 : 24, p)!;
      final length = 8 * lerpDouble(0.3, long ? 1.2 : 0.7, p)!;
      canvas.drawLine(
        center + direction * distance,
        center + direction * (distance + length),
        Paint()
          ..color = _lime.withValues(alpha: opacity.clamp(0.0, 1.0))
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) => oldDelegate.t != t;
}

class _Wipe extends CustomClipper<Path> {
  _Wipe(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    if (progress >= 1) return Path()..addRect(Offset.zero & size);
    final lean = size.height * 0.4;
    final x = lerpDouble(0, size.width + lean, progress)!;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(x, 0)
      ..lineTo(x - lean, size.height)
      ..lineTo(-lean, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_Wipe oldClipper) => oldClipper.progress != progress;
}

class _Word extends StatelessWidget {
  const _Word({required this.t, required this.arriving, required this.text});

  final double t;
  final bool arriving;
  final String text;

  static const _style = TextStyle(
    fontFamily: OnsetTokens.bodyFamily,
    fontSize: 17,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
    letterSpacing: -0.4,
    height: 1,
  );

  @override
  Widget build(BuildContext context) {
    final lime = Text(
      text,
      maxLines: 1,
      style: _style.copyWith(
        color: _lime,
        shadows: const [
          Shadow(color: Color(0xFF7FA300), offset: Offset(1, 1)),
          Shadow(color: Color(0xFF4F6600), offset: Offset(2, 2)),
        ],
      ),
    );
    if (!arriving) return lime;
    final wipe = _seg(t, 0.65, 0.76);
    return Stack(
      children: [
        for (var i = 0; i < 4; i++)
          _Slice(
            index: i,
            progress: Curves.easeOutCubic.transform(
              _seg(t - i * 35 / _arrival.inMilliseconds, 0.51, 0.6),
            ),
            child: Text(
              text,
              maxLines: 1,
              style: _style.copyWith(color: Colors.white),
            ),
          ),
        if (wipe > 0) ClipPath(clipper: _Wipe(wipe), child: lime),
      ],
    );
  }
}

class _Slice extends StatelessWidget {
  const _Slice({
    required this.index,
    required this.progress,
    required this.child,
  });

  final int index;
  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: _Band(index),
    child: Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(-22 * (1 - progress), 0),
        child: child,
      ),
    ),
  );
}

class _Band extends CustomClipper<Rect> {
  _Band(this.index);

  final int index;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    -40,
    size.height * index / 4,
    size.width + 80,
    size.height / 4 + (index == 3 ? 4 : 0.5),
  );

  @override
  bool shouldReclip(_Band oldClipper) => oldClipper.index != index;
}
