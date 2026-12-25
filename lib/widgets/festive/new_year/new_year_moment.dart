import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_clock.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';
import 'package:onset/widgets/festive/new_year/new_year_words.dart';
import 'package:onset/widgets/launch/festive_intro.dart';

class NewYearVideo extends StatefulWidget {
  const NewYearVideo({super.key, required this.child});

  final Widget child;

  static final _shown = <_NewYearVideoState>[];

  static Rect? get area {
    for (final video in _shown.reversed) {
      final box = video.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      if (!TickerMode.getNotifier(video.context).value) continue;
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return null;
  }

  @override
  State<NewYearVideo> createState() => _NewYearVideoState();
}

class _NewYearVideoState extends State<NewYearVideo> {
  @override
  void initState() {
    super.initState();
    NewYearVideo._shown.add(this);
  }

  @override
  void dispose() {
    NewYearVideo._shown.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class NewYearMoment extends StatefulWidget {
  const NewYearMoment({super.key});

  @override
  State<NewYearMoment> createState() => _NewYearMomentState();
}

class _NewYearMomentState extends State<NewYearMoment>
    with SingleTickerProviderStateMixin {
  static const _lead = -0.6;
  static const _fade = 0.3;

  final _clock = NewYearClock.shared;
  final _at = ValueNotifier(0.0);
  late final Ticker _ticker;
  double _from = 0;
  FestiveFilm? _film;
  Widget? _view;
  bool _rolling = false;
  double _until = NewYearClock.moment;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _clock
      ..start()
      ..addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context);
    _follow();
  }

  @override
  void dispose() {
    _clock
      ..removeListener(_follow)
      ..stop();
    _ticker.dispose();
    _film?.dispose();
    _at.dispose();
    super.dispose();
  }

  bool get _wanted =>
      _clock.near &&
      _clock.homeInFront == false &&
      Festive.allowedIn(context) &&
      !MediaQuery.accessibleNavigationOf(context) &&
      MediaQuery.sizeOf(context).shortestSide >= NewYearClock.smallest;

  void _follow() {
    final wanted = _wanted, shown = _ticker.isActive;
    if (shown && !wanted) {
      _clock.near && !_clock.away && _clock.homeInFront == true
          ? _until = math.min(_until, _at.value + _fade)
          : _stop();
      return;
    }
    final now = NewYearClock.now;
    if (shown || !wanted || now > _lead) return;
    _from = now;
    _until = NewYearClock.moment;
    _rolling = false;
    final film = _film = FestiveFilm.create(_asset);
    _view = ColorFiltered(colorFilter: _glow, child: film.view);
    _at.value = now;
    _ticker.start();
    _rebuild();
  }

  String get _asset {
    final size = MediaQuery.sizeOf(context);
    final kind = isLargeScreenSize(size)
        ? 'tablet'
        : size.aspectRatio >= 1
        ? 'wide'
        : 'phone';
    return 'assets/festive/new_year/midnight_$kind.mp4';
  }

  void _onTick(Duration elapsed) {
    final at = _from + elapsed.inMicroseconds / 1e6;
    if (at >= _until) return _stop();
    _at.value = at;
    if (_rolling || at < _lead) return;
    _rolling = true;
    unawaited(
      _film?.start().catchError((Object error) {
        debugPrint('No midnight film: $error');
        return Duration.zero;
      }),
    );
  }

  void _stop() {
    final film = _film;
    if (film == null) return;
    _film = null;
    _view = null;
    _ticker.stop();
    _rebuild();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => film.dispose())
      ..ensureVisualUpdate();
  }

  void _rebuild() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      setState(() {});
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  static const _glow = ColorFilter.matrix([
    ...[1, 0, 0, 0, 0],
    ...[0, 1, 0, 0, 0],
    ...[0, 0, 1, 0, 0],
    ...[0.72, 0.72, 0.56, 0, 0],
  ]);

  @override
  Widget build(BuildContext context) {
    final view = _view;
    if (view == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final large = isLargeScreenSize(size);
            final wide = size.aspectRatio >= 1;
            final area = wide && !large
                ? NewYearVideo.area ?? Offset.zero & size
                : Offset.zero & size;
            final (words, pill, font) = switch ((large, wide)) {
              (true, _) => (505 / 800, 736 / 800, 38.0),
              (_, true) => (246 / 360, 296 / 360, 26.0),
              _ => (660 / 915, 378 / 915, 30.0),
            };
            return Stack(
              children: [
                Positioned.fromRect(
                  rect: area,
                  child: ClipRect(
                    child: ValueListenableBuilder(
                      valueListenable: _at,
                      child: RepaintBoundary(child: view),
                      builder: (context, at, view) => Opacity(
                        opacity: 1 - newYearSpan(at, _until - _fade, _until),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (!wide && !large && at > 0.1 && at < 3.3)
                              _Scrim(
                                top: 336 / 915 * size.height,
                                opacity:
                                    festiveEase(newYearSpan(at, 0.1, 0.5)) *
                                    (1 - newYearSpan(at, 2.7, 3.3)),
                              ),
                            Opacity(
                              opacity: at > _lead && at < 3.6 ? 1 : 0,
                              child: view,
                            ),
                            if (at > 0.7 && at < 2.9)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: words * area.height - font,
                                child: NewYearWords(
                                  size: font,
                                  opacity:
                                      festiveEase(newYearSpan(at, 0.7, 1)) *
                                      (1 - newYearSpan(at, 2.5, 2.9)),
                                ),
                              ),
                            if (at < 0)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: pill * area.height,
                                child: NewYearPill(
                                  at: at,
                                  gone: newYearSpan(at, -0.12, 0),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim({required this.top, required this.opacity});

  final double top;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    Color ink(double alpha) => Color.fromRGBO(5, 6, 10, alpha * opacity);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ink(0), ink(0.62), ink(0.62), ink(0.2)],
            stops: const [0, 0.26, 0.72, 1],
          ),
        ),
      ),
    );
  }
}
