import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_veil.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_drones.dart';
import 'package:onset/widgets/festive/new_year/new_year_painting.dart';
import 'package:onset/widgets/motion/haptics.dart';

class NewYearScenePainter extends CustomPainter {
  NewYearScenePainter({
    required this.world,
    required this.drones,
    required this.night,
    required this.header,
    required this.tabs,
    required this.town,
    required this.top,
    required this.tablet,
  }) : super(repaint: Listenable.merge([world, NewYearArt.loaded]));

  final FestiveWorld world;
  final NewYearDrones drones;
  final bool night;
  final double header;
  final bool tabs;
  final bool town;
  final double top;
  final bool tablet;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final layout = FestiveLayout(size: size, top: top, tablet: tablet);
    final sky = world.sky..fit(layout);
    final batch = NewYearPainting.batch, art = NewYearArt.loaded.value;
    world.layout = layout;
    if (night) {
      NewYearPainting.sky(canvas, size, sky.time);
      NewYearPainting.fires(sky);
      batch.draw(canvas, blend: BlendMode.plus);
      if (art != null) {
        final tail = tablet ? 430.0 : 400.0;
        final quay = NewYearPainting.city(
          canvas,
          layout,
          sky,
          art,
          lit: sky.low,
        );
        if (town && !sky.held) {
          drones.add(
            batch,
            time: sky.droneTime,
            low: sky.low,
            centre: Offset(
              size.width / 2,
              size.height - tail + 74 + (1 - world.lit) * tail * 1.1,
            ),
            quay: quay,
            width: size.width,
            tablet: tablet,
          );
        }
        batch.draw(canvas, blend: BlendMode.plus);
      }
    }
    if (!sky.held) {
      NewYearPainting.confetti(
        sky,
        sky.presence * ui.lerpDouble(0.8, 1, sky.low)!,
      );
      batch.draw(canvas);
    }
    if (night && tabs) {
      FestiveVeil.paint(
        canvas,
        size,
        header: header,
        tablet: tablet,
        color: const Color(0xFF0C0922),
      );
    }
    if (art != null && tabs) {
      NewYearPainting.balloons(canvas, sky, art, rising: false);
    }
  }

  @override
  bool shouldRepaint(NewYearScenePainter old) =>
      old.night != night ||
      old.header != header ||
      old.tabs != tabs ||
      old.town != town ||
      old.top != top ||
      old.tablet != tablet;
}

class NewYearFront extends StatefulWidget {
  const NewYearFront({super.key, required this.balloons});

  final bool balloons;

  @override
  State<NewYearFront> createState() => _NewYearFrontState();
}

class _NewYearFrontState extends State<NewYearFront> {
  final _world = FestiveWorld.shared;
  final _changed = ValueNotifier(0);
  bool _drawn = false;
  Offset? _down;

  @override
  void initState() {
    super.initState();
    _world.addListener(_onTick);
  }

  @override
  void dispose() {
    _world.removeListener(_onTick);
    _changed.dispose();
    super.dispose();
  }

  void _onTick() {
    final busy = _world.sky.busy;
    if (busy || _drawn) _changed.value++;
    _drawn = busy;
  }

  void _onUp(PointerUpEvent event) {
    final down = _down;
    _down = null;
    if (down == null || (event.localPosition - down).distance > 12) return;
    final balloon = _world.sky.balloonAt(event.localPosition);
    if (balloon == null || !_world.running) return;
    Haptics.selection();
    _world.sky.pop(balloon);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: widget.balloons
        ? HitTestBehavior.translucent
        : HitTestBehavior.deferToChild,
    onPointerDown: (event) => _down = event.localPosition,
    onPointerUp: _onUp,
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _FrontPainter(_world, _changed),
          ),
        ),
      ),
    ),
  );
}

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.world, Listenable repaint) : super(repaint: repaint);

  final FestiveWorld world;

  @override
  void paint(Canvas canvas, Size size) =>
      NewYearPainting.front(canvas, world.sky);

  @override
  bool shouldRepaint(_FrontPainter old) => false;
}

class NewYearHat extends StatelessWidget {
  const NewYearHat({
    super.key,
    required this.seed,
    required this.size,
    required this.child,
  });

  final int seed;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (FestiveScope.of(context) != FestiveSeason.newYear) return child;
    final width = size * 0.84;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: size * 0.40 - width / 2,
          top: size * 0.14 - width * 1.12,
          width: width,
          height: width * 1.23,
          child: IgnorePointer(
            child: ValueListenableBuilder(
              valueListenable: FestiveWorld.shared.sky.dressed,
              builder: (context, dressed, child) => AnimatedScale(
                scale: dressed ? 1 : 0,
                alignment: const Alignment(0, 0.84),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutBack,
                child: child,
              ),
              child: Transform.rotate(
                angle: -0.24,
                alignment: const Alignment(0, 0.84),
                child: CustomPaint(painter: _HatPainter(seed % 3)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HatPainter extends CustomPainter {
  _HatPainter(this.kind) : super(repaint: NewYearArt.loaded);

  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    final hats = NewYearArt.loaded.value?.hats;
    if (hats == null) return;
    final cell = Size(hats.width / 3, hats.height.toDouble());
    canvas.drawImageRect(
      hats,
      Offset(kind * cell.width, 0) & cell,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_HatPainter old) => old.kind != kind;
}
