import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_clock.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';

class NewYearWords extends StatelessWidget {
  const NewYearWords({super.key, required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: Text(
      context.l10n.newYearGreeting,
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontFamily: OnsetTokens.displayFamily,
        fontSize: size,
        height: 1,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        decoration: TextDecoration.none,
        shadows: const [Shadow(color: Color(0xBF000000), blurRadius: 18)],
      ),
    ),
  );
}

class NewYearPill extends StatelessWidget {
  const NewYearPill({super.key, required this.at, required this.gone});

  static const height = 40.0;

  final double at;
  final double gone;

  @override
  Widget build(BuildContext context) {
    final shown =
        festiveEase(newYearSpan(at, -NewYearClock.count, 0.35 - 6)) *
        (1 - gone);
    if (shown <= 0) return const SizedBox.shrink();
    final seconds = math.max(1, (-at).ceil());
    final words = context.l10n.newYearCountdown(seconds: seconds);
    final number = '$seconds';
    final cut = words.lastIndexOf(number);
    const style = TextStyle(
      fontFamily: OnsetTokens.bodyFamily,
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: Colors.white,
      decoration: TextDecoration.none,
    );
    return Transform.translate(
      offset: Offset(0, -26 * (1 - shown)),
      child: Opacity(
        opacity: shown,
        child: Center(
          child: Container(
            height: height,
            padding: const EdgeInsets.only(left: 13, right: 16),
            decoration: BoxDecoration(
              color: const Color(0xE00A0A0C),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: const Color(0x73C8FF3D)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 9,
              children: [
                SizedBox.square(
                  dimension: 16,
                  child: CustomPaint(
                    painter: _RingPainter(
                      (-at / NewYearClock.count).clamp(0.0, 1.0),
                    ),
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: words.substring(0, math.max(0, cut))),
                      TextSpan(
                        text: number,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: OnsetTokens.accent,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  textScaler: TextScaler.noScaling,
                  style: style,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.left);

  final double left;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x29FFFFFF);
    final box = Offset.zero & size;
    canvas
      ..drawArc(box, 0, math.pi * 2, false, paint)
      ..drawArc(
        box,
        -math.pi / 2,
        math.pi * 2 * left,
        false,
        paint..color = OnsetTokens.accent,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.left != left;
}
