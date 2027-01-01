import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/pip_drag.dart';
import 'package:onset/screens/channel/video/player_controller.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel/video/player_swipe.dart';
import 'package:onset/screens/home/shell/onset_shell.dart';
import 'package:onset/services/screen_levels.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/common_utils.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';

typedef _Hint = ({
  PlayerSwipe swipe,
  double level,
  StreamTwitch? channel,
  bool next,
  bool ready,
  bool shown,
});

class PlayerSwipeLayer extends StatefulWidget {
  const PlayerSwipeLayer({
    super.key,
    required this.levels,
    required this.sound,
    this.channelBeside,
    this.onChannel,
    required this.child,
  });

  final ScreenLevels levels;
  final PlayerSound? Function() sound;
  final StreamTwitch? Function({required bool next})? channelBeside;
  final ValueChanged<StreamTwitch>? onChannel;
  final Widget child;

  @override
  State<PlayerSwipeLayer> createState() => _PlayerSwipeLayerState();
}

class _PlayerSwipeLayerState extends State<PlayerSwipeLayer> {
  final _hint = ValueNotifier<_Hint?>(null);
  var _moved = 0.0;
  var _level = 0.0;

  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    unawaited(widget.levels.read());
    OnsetShell.routeObserver.addListener(_onRoutes);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _onRoutes() {
    final route = _route;
    if (route != null && OnsetShell.routeObserver.covers(route)) {
      widget.levels.releaseBrightness();
    }
  }

  @override
  void dispose() {
    OnsetShell.routeObserver.removeListener(_onRoutes);
    _hint.dispose();
    super.dispose();
  }

  bool _accepts(PointerDownEvent event) {
    if (startsNearAnyEdge(
      event.position,
      MediaQueryData.fromView(View.of(context)),
    )) {
      return false;
    }
    unawaited(widget.levels.read());
    return true;
  }

  PlayerSwipe? _decide(Offset start, Offset moved) {
    final swipe = playerSwipeFor(
      x: start.dx,
      width: context.size!.width,
      moved: moved,
    );
    final possible = switch (swipe) {
      null => false,
      PlayerSwipe.channel =>
        widget.channelBeside?.call(next: moved.dx < 0) != null,
      PlayerSwipe.volume =>
        widget.levels.volume != null || widget.sound() != null,
      PlayerSwipe.brightness => widget.levels.brightness != null,
    };
    return possible ? swipe : null;
  }

  void _start(PlayerSwipe swipe, Offset moved) {
    _moved = moved.dx;
    _level = switch (swipe) {
      PlayerSwipe.channel => 0,
      PlayerSwipe.volume => widget.levels.volume ?? _soundLevel,
      PlayerSwipe.brightness => widget.levels.brightness ?? 0,
    };
    final next = _moved < 0;
    _hint.value = (
      swipe: swipe,
      level: _level,
      channel: swipe == PlayerSwipe.channel
          ? widget.channelBeside?.call(next: next)
          : null,
      next: next,
      ready: false,
      shown: true,
    );
  }

  double get _soundLevel {
    final sound = widget.sound();
    return sound == null || sound.muted ? 0 : sound.volume;
  }

  void _update(Offset delta) {
    final hint = _hint.value!;
    if (hint.swipe == PlayerSwipe.channel) {
      _moveChannel(hint, delta.dx);
    } else {
      _moveLevel(hint, delta.dy);
    }
  }

  void _moveChannel(_Hint hint, double dx) {
    _moved += dx;
    final next = _moved == 0 ? hint.next : _moved < 0;
    final ready = _moved.abs() >= kPipTriggerDistance;
    if (ready != hint.ready) {
      ready ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    }
    _hint.value = (
      swipe: hint.swipe,
      level: 0,
      channel: next == hint.next
          ? hint.channel
          : widget.channelBeside?.call(next: next),
      next: next,
      ready: ready,
      shown: true,
    );
  }

  void _moveLevel(_Hint hint, double dy) {
    final travel = math.min(context.size!.height * 0.75, 320);
    _level = (_level - dy / travel).clamp(0.0, 1.0);
    final levels = widget.levels;
    final volume = hint.swipe == PlayerSwipe.volume;
    final native = !volume || levels.volume != null;
    final steps = native ? 100 : 20;
    final level = (_level * steps).round() / steps;
    if (level == hint.level) return;
    final sound = widget.sound();
    if (!volume) {
      levels.setBrightness(level);
    } else if (native) {
      if (level > hint.level && (sound?.muted ?? false)) sound!.toggleMute();
      levels.setVolume(level);
    } else {
      sound?.setVolume(level);
    }
    _hint.value = (
      swipe: hint.swipe,
      level: level,
      channel: null,
      next: false,
      ready: true,
      shown: true,
    );
  }

  void _end(Velocity velocity) {
    final hint = _hint.value!;
    final channel = hint.channel;
    final dx = velocity.pixelsPerSecond.dx;
    if (channel != null &&
        pipDragCommits(
          distance: _moved.abs(),
          velocity: hint.next ? -dx : dx,
        )) {
      widget.onChannel?.call(channel);
      return;
    }
    _hide();
  }

  void _hide() {
    final hint = _hint.value;
    if (hint == null) return;
    _hint.value = (
      swipe: hint.swipe,
      level: hint.level,
      channel: hint.channel,
      next: hint.next,
      ready: hint.ready,
      shown: false,
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: {
          _PlayerSwipeRecognizer:
              GestureRecognizerFactoryWithHandlers<_PlayerSwipeRecognizer>(
                () => _PlayerSwipeRecognizer(
                  accepts: _accepts,
                  decide: _decide,
                  onStart: _start,
                  onUpdate: _update,
                  onEnd: _end,
                  onCancel: _hide,
                ),
                (recognizer) => recognizer.gestureSettings =
                    MediaQuery.maybeGestureSettingsOf(context),
              ),
        },
        child: widget.child,
      ),
      Positioned(
        top: 56,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: Center(
                child: ValueListenableBuilder(
                  valueListenable: _hint,
                  builder: (context, hint, _) => hint == null
                      ? const SizedBox.shrink()
                      : AnimatedOpacity(
                          opacity: !hint.shown
                              ? 0
                              : hint.swipe == PlayerSwipe.channel && !hint.ready
                              ? 0.7
                              : 1,
                          duration: motionDuration(
                            context,
                            const Duration(milliseconds: 200),
                          ),
                          child: _SwipePill(hint),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _SwipePill extends StatelessWidget {
  const _SwipePill(this.hint);

  final _Hint hint;

  @override
  Widget build(BuildContext context) {
    final channel = hint.channel;
    return Container(
      constraints: const BoxConstraints(minHeight: 30, maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x8C000000),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0x24FFFFFF),
          width: OnsetTokens.hairlineWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (hint.swipe != PlayerSwipe.channel) ...[
            PlayerGlyph(
              hint.swipe == PlayerSwipe.brightness
                  ? PlayerGlyphKind.brightness
                  : hint.level == 0
                  ? PlayerGlyphKind.muted
                  : PlayerGlyphKind.volume,
              color: OnsetTokens.textPrimaryDark,
              size: 16,
            ),
            SizedBox(
              width: 96,
              child: LinearProgressIndicator(
                value: hint.level,
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
                color: OnsetTokens.textPrimaryDark,
                backgroundColor: const Color(0x40FFFFFF),
              ),
            ),
          ] else if (channel != null) ...[
            if (!hint.next) const _Chevron(quarterTurns: 1),
            Flexible(
              child: Text(
                getReadableName(channel.userName, channel.userLogin),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  color: OnsetTokens.textPrimaryDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
            if (hint.next) const _Chevron(quarterTurns: 3),
          ],
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron({required this.quarterTurns});

  final int quarterTurns;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: quarterTurns,
    child: const PlayerGlyph(
      PlayerGlyphKind.back,
      color: OnsetTokens.textPrimaryDark,
      size: 16,
    ),
  );
}

class _PlayerSwipeRecognizer extends OneSequenceGestureRecognizer {
  _PlayerSwipeRecognizer({
    required this.accepts,
    required this.decide,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
  }) : super(
         supportedDevices: const {
           PointerDeviceKind.touch,
           PointerDeviceKind.stylus,
         },
       );

  final bool Function(PointerDownEvent event) accepts;
  final PlayerSwipe? Function(Offset start, Offset moved) decide;
  final void Function(PlayerSwipe swipe, Offset moved) onStart;
  final ValueChanged<Offset> onUpdate;
  final ValueChanged<Velocity> onEnd;
  final VoidCallback onCancel;

  final _down = <int>{};
  int? _pointer;
  var _swiping = false;
  var _start = Offset.zero;
  var _moved = Offset.zero;
  var _path = 0.0;
  VelocityTracker? _velocity;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    final alone = _down.isEmpty;
    _down.add(event.pointer);
    if (!alone || !accepts(event)) {
      _giveUp();
      return;
    }
    _pointer = event.pointer;
    _start = event.localPosition;
    _moved = Offset.zero;
    _path = 0;
    _velocity = VelocityTracker.withKind(event.kind);
  }

  @override
  void handleEvent(PointerEvent event) {
    final current = event.pointer == _pointer;
    if (event is PointerMoveEvent) {
      if (current) _move(event);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _down.remove(event.pointer);
      stopTrackingPointer(event.pointer);
      if (!current) return;
      if (_swiping && event is PointerUpEvent) {
        _swiping = false;
        onEnd(_velocity!.getVelocity());
      }
      _giveUp();
    }
  }

  void _move(PointerMoveEvent event) {
    _velocity!.addPosition(event.timeStamp, event.position);
    if (_swiping) {
      onUpdate(event.localDelta);
      return;
    }
    _moved += event.localDelta;
    _path += event.delta.distance;
    if (_path < math.min(kTouchSlop, gestureSettings?.panSlop ?? kTouchSlop)) {
      return;
    }
    final swipe = decide(_start, _moved);
    if (swipe == null) {
      _giveUp();
      return;
    }
    resolve(GestureDisposition.accepted);
    if (_pointer == null) return;
    _swiping = true;
    onStart(swipe, _moved);
  }

  void _giveUp() {
    _pointer = null;
    resolve(GestureDisposition.rejected);
    if (!_swiping) return;
    _swiping = false;
    onCancel();
  }

  @override
  void rejectGesture(int pointer) {
    if (pointer == _pointer) _giveUp();
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => '$runtimeType';
}
