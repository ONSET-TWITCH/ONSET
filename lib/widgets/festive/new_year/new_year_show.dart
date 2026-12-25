import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/festive/new_year/new_year_art.dart';
import 'package:onset/widgets/festive/new_year/new_year_clock.dart';
import 'package:onset/widgets/festive/new_year/new_year_countdown.dart';
import 'package:onset/widgets/festive/new_year/new_year_design.dart';
import 'package:onset/widgets/festive/new_year/new_year_play.dart';
import 'package:onset/widgets/festive/new_year/new_year_scene.dart';
import 'package:onset/widgets/festive/new_year/new_year_shell_picture.dart';
import 'package:onset/widgets/festive/new_year/new_year_sky.dart';
import 'package:onset/widgets/festive/new_year/new_year_words.dart';
import 'package:provider/provider.dart';

enum NewYearPhase { idle, counting, opening, playing }

class NewYearBody extends StatelessWidget {
  const NewYearBody({super.key, required this.child});

  final Widget child;

  static final _boundary = GlobalKey();
  static final _shown = ValueNotifier(1.0);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _shown,
    builder: (context, shown, child) => Opacity(opacity: shown, child: child),
    child: RepaintBoundary(key: _boundary, child: child),
  );
}

class NewYearShow extends StatefulWidget {
  const NewYearShow({
    super.key,
    required this.inFront,
    required this.top,
    required this.bottom,
    required this.balloons,
    required this.onOver,
    required this.child,
  });

  final bool inFront;
  final double top;
  final double bottom;
  final bool balloons;
  final VoidCallback onOver;
  final Widget child;

  static final phase = ValueNotifier(NewYearPhase.idle);
  static FestiveSeason? _kept;
  static bool _failed = false;
  static VoidCallback? _onBack;

  static bool get stopsPreviews =>
      phase.value.index >= NewYearPhase.opening.index;

  static FestiveSeason? seasonIn(BuildContext context) => switch (phase.value) {
    NewYearPhase.counting || NewYearPhase.opening => _kept,
    _ => Festive.seasonIn(context),
  };

  static void back() => _onBack?.call();

  static bool _open(BuildContext context) =>
      !_failed &&
      Festive.allowedIn(context) &&
      !MediaQuery.accessibleNavigationOf(context) &&
      MediaQuery.sizeOf(context).shortestSide >= NewYearClock.smallest &&
      context.read<SettingsStore>().newYearSeen != Festive.newYear;

  static bool awaitedIn(BuildContext context) =>
      phase.value != NewYearPhase.idle ||
      _open(context) &&
          Festive.seasonAt(Festive.clock()) == FestiveSeason.newYear;

  @override
  State<NewYearShow> createState() => _NewYearShowState();
}

class _NewYearShowState extends State<NewYearShow>
    with SingleTickerProviderStateMixin {
  static const _pause = Duration(milliseconds: 900);
  static const _again = Duration(milliseconds: 250);
  static const _tries = 16;
  static const _dimmed = -3.2;

  final _clock = NewYearClock.shared;
  final _world = FestiveWorld.shared;
  final _frame = ValueNotifier(-NewYearClock.count);
  final _hint = ValueNotifier(false);
  final _blocks = ValueNotifier(false);
  final _dark = ValueNotifier(false);
  late final Ticker _ticker;
  late final SettingsStore _settings;

  Size _size = Size.zero;
  Duration _last = Duration.zero;
  double _from = 0;
  Timer? _arrival;
  int _tried = 0;
  int _found = 0;
  bool _asked = false;
  Future<NewYearShowArt>? _loading;
  bool _wide = false;
  NewYearShowArt? _art;
  NewYearCountdown? _countdown;
  NewYearPlay? _play;

  NewYearPhase get _phase => NewYearShow.phase.value;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _settings = context.read<SettingsStore>();
    _clock.addListener(_follow);
    NewYearShow._failed = false;
    NewYearShow._onBack = _skip;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final turned = size != _size && _size != Size.zero;
    _size = size;
    _followSoon(turned: turned);
  }

  @override
  void didUpdateWidget(NewYearShow old) {
    super.didUpdateWidget(old);
    _followSoon();
  }

  @override
  void dispose() {
    _clock.removeListener(_follow);
    if (NewYearShow._onBack == _skip) NewYearShow._onBack = null;
    _arrival?.cancel();
    _clear();
    _ticker.dispose();
    _frame.dispose();
    _hint.dispose();
    _blocks.dispose();
    _dark.dispose();
    super.dispose();
  }

  void _followSoon({bool turned = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (turned) {
        _phase == NewYearPhase.idle ? _arrival?.cancel() : _finish(seen: _far);
        _arrival = null;
      }
      _follow();
    });
  }

  void _follow() {
    final ready = widget.inFront && !_clock.away && NewYearShow._open(context);
    if (_phase != NewYearPhase.idle) {
      final leaves = !widget.inFront || _clock.away;
      final off = !Festive.allowedIn(context);
      if (leaves || off) _finish(seen: _far);
      return;
    }
    if (ready && _clock.near && NewYearClock.now < 0) return _count();
    if (ready && Festive.seasonAt(Festive.clock()) == FestiveSeason.newYear) {
      if (_arrival != null) return;
      _tried = _found = 0;
      unawaited(_load());
      _arrival = Timer(_pause, _arrive);
      return;
    }
    _arrival?.cancel();
    _arrival = null;
  }

  bool get _far => (_play?.t ?? 0) >= NewYearPlay.form;

  Future<void> _load() async {
    final wide = NewYearDesign.of(_size).isWide;
    if (_loading != null && wide == _wide) return;
    _art?.dispose();
    _art = null;
    _wide = wide;
    final loading = _loading = NewYearShowArt.load(wide: wide);
    try {
      final art = await loading;
      if (_loading == loading && mounted) {
        _art = art;
      } else {
        art.dispose();
      }
    } catch (error) {
      debugPrint('No midnight show: $error');
      if (_loading == loading) _loading = null;
    }
  }

  void _count() {
    _arrival?.cancel();
    _arrival = null;
    _from = NewYearClock.now;
    _frame.value = _from;
    final countdown = _countdown = NewYearCountdown(NewYearFit(_size));
    unawaited(countdown.write());
    unawaited(NewYearArt.load());
    unawaited(_load());
    _begin(NewYearPhase.counting);
  }

  void _arrive() {
    _arrival = null;
    final found = _find()?.cards.length ?? 0;
    final settled = found > 0 && found == _found;
    _found = found;
    if (++_tried < _tries && (_art == null || !settled)) {
      _arrival = Timer(_again, _arrive);
      return;
    }
    if (_art == null) return _fail();
    _from = 0;
    _frame.value = 0;
    _begin(NewYearPhase.opening);
  }

  void _begin(NewYearPhase phase) {
    NewYearShow._kept = Festive.seasonIn(context);
    _asked = false;
    _last = Duration.zero;
    _blocks.value = phase == NewYearPhase.opening;
    setState(() => NewYearShow.phase.value = phase);
    _ticker.start();
  }

  RenderRepaintBoundary? get _body {
    final body = NewYearBody._boundary.currentContext?.findRenderObject();
    return body is RenderRepaintBoundary && body.hasSize ? body : null;
  }

  (Offset, Rect) _areaOf(RenderRepaintBoundary body) => (
    body.localToGlobal(Offset.zero, ancestor: context.findRenderObject()),
    Rect.fromLTRB(0, widget.top, _size.width, _size.height),
  );

  NewYearHome? _find() {
    final body = _body;
    if (body == null) return null;
    final (origin, area) = _areaOf(body);
    return NewYearHome.find(body, origin, area);
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = elapsed;
    final play = _play;
    if (play == null) {
      final at = _from + elapsed.inMicroseconds / 1e6;
      if (_from < 0) _frame.value = at < 0 ? at : -0.0001;
      _blocks.value = at >= 0;
      if (at >= _dimmed && _from < 0) _dark.value = true;
      if (at < 0 || _asked) return;
      if (_art == null) {
        if (at > 3) _fail();
        return;
      }
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _raise());
      return;
    }
    play.advance(dt);
    _world.perform(dt, seen: play.gone > 0);
    _hint.value = !play.quick && play.t > 0.95 && play.t < 3.3;
    if (_phase == NewYearPhase.opening && play.t >= NewYearPlay.wave) {
      _dark.value = true;
      setState(() => NewYearShow.phase.value = NewYearPhase.playing);
      WidgetsBinding.instance.addPostFrameCallback((_) => _swap());
    }
    if (NewYearBody._shown.value < 1) NewYearBody._shown.value = play.body;
    _frame.value = play.t;
    if (play.over) _finish(seen: true);
  }

  NewYearShellPicture? _picture(NewYearHome home) {
    final body = _body, art = _art;
    if (body == null || art == null) return null;
    final (origin, _) = _areaOf(body);
    return NewYearShellPicture.take(
      body,
      origin,
      home,
      art.plaque,
      ratio: MediaQuery.devicePixelRatioOf(
        context,
      ).clamp(1.0, NewYearDesign.of(_size).isWide ? 1.5 : 2.0),
    );
  }

  void _raise() {
    if (!mounted || _phase == NewYearPhase.idle || _play != null) return;
    final greeting = context.l10n.newYearGreeting;
    try {
      final home = _find()!;
      final sky = _world.sky
        ..fit(
          FestiveLayout(
            size: _size,
            top: MediaQuery.paddingOf(context).top,
            tablet: isLargeScreenSize(_size),
          ),
        )
        ..hold()
        ..scripted = true;
      _play = NewYearPlay(
        fit: NewYearFit(_size),
        home: home,
        art: _art!,
        sky: sky,
        greeting: greeting,
      )..picture = _picture(home);
    } catch (error, stack) {
      debugPrint('No midnight show: $error\n$stack');
      _fail();
      return;
    }
    _countdown = null;
    _blocks.value = true;
    _settings.newYearSeen = Festive.newYear;
    _world.hold(#show, held: true);
    _frame.value = 0;
    setState(() => NewYearShow.phase.value = NewYearPhase.opening);
  }

  void _swap() {
    final play = _play;
    if (!mounted || play == null) return;
    try {
      final before = play.picture;
      play.picture = _picture(play.home);
      _afterFrame(() => before?.dispose());
      NewYearBody._shown.value = 0;
    } catch (error) {
      debugPrint('Home not drawn again: $error');
    }
  }

  void _afterFrame(VoidCallback action, {int frames = 2}) {
    WidgetsBinding.instance
      ..addPostFrameCallback(
        (_) => frames > 1 ? _afterFrame(action, frames: frames - 1) : action(),
      )
      ..ensureVisualUpdate();
  }

  void _skip() => _play?.skip();

  void _fail() {
    NewYearShow._failed = true;
    _finish(seen: false);
  }

  void _finish({required bool seen}) {
    if (seen) {
      _settings.newYearSeen = Festive.newYear;
    } else if (_play != null) {
      _settings.newYearSeen = 0;
    }
    _clear();
    setState(() {});
    if (widget.inFront) widget.onOver();
  }

  void _clear() {
    _arrival?.cancel();
    _arrival = null;
    _ticker.stop();
    final play = _play, art = _art;
    _play = null;
    _art = null;
    _loading = null;
    _countdown = null;
    _hint.value = false;
    _blocks.value = false;
    _dark.value = false;
    _world.sky.scripted = false;
    if (play != null || art != null) {
      _afterFrame(() {
        play?.dispose();
        art?.dispose();
      });
    }
    NewYearBody._shown.value = 1;
    NewYearShow.phase.value = NewYearPhase.idle;
    _world.hold(#show, held: false);
  }

  @override
  Widget build(BuildContext context) {
    final season = NewYearShow.seasonIn(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (season == FestiveSeason.newYear)
          NewYearFront(
            key: const ValueKey('new-year-front'),
            balloons: widget.balloons,
          ),
        if (_phase != NewYearPhase.idle)
          _Overlay(key: const ValueKey('new-year-show'), show: this),
      ],
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({super.key, required this.show});

  final _NewYearShowState show;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final fit = NewYearFit(show._size);
    final counting = show._phase == NewYearPhase.counting;
    final overlay = ValueListenableBuilder(
      valueListenable: show._blocks,
      builder: (context, blocks, child) =>
          IgnorePointer(ignoring: !blocks, child: child),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: show._skip,
        child: ExcludeSemantics(
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: CustomPaint(painter: _Painter(show))),
              if (counting)
                Positioned(
                  left: 0,
                  right: 0,
                  top: math.min(
                    fit.place(Offset(0, fit.design.pill)).dy,
                    show.widget.bottom - 50,
                  ),
                  child: ValueListenableBuilder(
                    valueListenable: show._frame,
                    builder: (context, at, _) => NewYearPill(
                      at: at,
                      gone: newYearSpan(at, -3.25, -2.95),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 26 + bottom,
                child: ValueListenableBuilder(
                  valueListenable: show._hint,
                  builder: (context, shown, child) => AnimatedOpacity(
                    opacity: shown ? 1 : 0,
                    duration: const Duration(milliseconds: 350),
                    child: child,
                  ),
                  child: const _Hint(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return ValueListenableBuilder(
      valueListenable: show._dark,
      builder: (context, dark, child) => dark
          ? AnnotatedRegion<SystemUiOverlayStyle>(
              value: Theme.of(context).systemOverlayStyle.copyWith(
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              ),
              child: child!,
            )
          : child!,
      child: overlay,
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xC70A0A0C),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Text(
          context.l10n.newYearSkip,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            fontFamily: OnsetTokens.bodyFamily,
            fontSize: 14,
            height: 1.28,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF4F5F6),
            decoration: TextDecoration.none,
          ),
        ),
      ),
    ),
  );
}

class _Painter extends CustomPainter {
  _Painter(this.show) : super(repaint: show._frame);

  final _NewYearShowState show;

  @override
  void paint(Canvas canvas, Size size) {
    final play = show._play;
    if (play != null) {
      canvas.clipRect(Offset.zero & size);
      return play.paint(canvas);
    }
    show._countdown?.paint(canvas, show._frame.value);
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
