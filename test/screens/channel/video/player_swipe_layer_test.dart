import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/pinch_to_fill.dart';
import 'package:onset/screens/channel/video/player_controller.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel/video/player_swipe.dart';
import 'package:onset/screens/channel/video/player_swipe_layer.dart';
import 'package:onset/screens/home/shell/onset_shell.dart';
import 'package:onset/services/screen_levels.dart';

class _Sound implements PlayerSound {
  final calls = <String>[];

  @override
  bool muted = false;

  @override
  double volume = 1;

  @override
  void setVolume(double volume) {
    this.volume = volume;
    muted = false;
    calls.add('volume $volume');
  }

  @override
  void toggleMute() {
    muted = !muted;
    calls.add('mute $muted');
  }
}

StreamTwitch _stream(String id) =>
    StreamTwitch(id, 'c$id', 'C$id', '1', 'Game', 'Title', 10, '', '');

const _left = Offset(150, 200);
const _middle = Offset(450, 200);
const _right = Offset(750, 200);

void main() {
  const channel = MethodChannel('onset/screen-levels');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  late List<(String, Object?)> calls;
  late ScreenLevels levels;
  late _Sound sound;
  late List<String> events;
  late List<StreamTwitch> live;
  late int childBuilds;

  setUp(() {
    calls = [];
    events = [];
    sound = _Sound();
    live = [_stream('1'), _stream('2'), _stream('3')];
    childBuilds = 0;
  });

  void answer(Map<String, Object?>? get) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'get') return get;
      calls.add((call.method, call.arguments));
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  Future<void> pump(
    WidgetTester tester, {
    PlayerSound? Function()? player,
    ValueNotifier<bool>? pinching,
  }) async {
    tester.view.physicalSize = const Size(900, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    levels = ScreenLevels();
    addTearDown(levels.dispose);
    final layer = PlayerSwipeLayer(
      levels: levels,
      sound: player ?? () => sound,
      channelBeside: ({required next}) => channelBeside('c1', live, next: next),
      onChannel: (stream) => events.add('open ${stream.userLogin}'),
      child: GestureDetector(
        onTap: () => events.add('tap'),
        onLongPress: () => events.add('long press'),
        child: Builder(
          builder: (context) {
            childBuilds++;
            return const ColoredBox(color: Color(0xFF000000));
          },
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [OnsetShell.routeObserver],
        home: GestureDetector(
          onPanStart: (_) => events.add('pan'),
          onPanUpdate: (_) {},
          child: pinching == null
              ? layer
              : PinchToFill(
                  onPinch: (fill) => events.add('pinch $fill'),
                  pinching: pinching,
                  child: layer,
                ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<TestGesture> drag(
    WidgetTester tester,
    Offset from,
    Offset by, {
    int steps = 20,
  }) async {
    final finger = await tester.startGesture(from);
    await tester.pump();
    for (var i = 0; i < steps; i++) {
      await finger.moveBy(by / steps.toDouble());
      await tester.pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  Finder glyph(PlayerGlyphKind kind) => find.byWidgetPredicate(
    (widget) => widget is PlayerGlyph && widget.kind == kind,
  );

  double opacity(WidgetTester tester) =>
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

  testWidgets('up on the right raises the system volume, with its level', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    final finger = await drag(tester, _right, const Offset(0, -110));

    expect(calls.map((call) => call.$1).toSet(), {'setVolume'});
    expect(calls.last.$2, greaterThan(0.75));
    expect(glyph(PlayerGlyphKind.volume), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      calls.last.$2,
    );
    expect(opacity(tester), 1);

    await finger.up();
    await tester.pumpAndSettle();
    expect(opacity(tester), 0);
    expect(events, isEmpty);
    expect(sound.calls, isEmpty);
  });

  testWidgets('down on the left lowers the brightness, never past zero', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.2});
    await pump(tester);
    final finger = await drag(tester, _left, const Offset(0, 150));
    expect(calls.map((call) => call.$1).toSet(), {'setBrightness'});
    expect(calls.last.$2, 0);
    expect(glyph(PlayerGlyphKind.brightness), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expect(events, isEmpty);
  });

  testWidgets('raising the volume of a muted player gives its sound back', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    sound.muted = true;
    await pump(tester);
    await (await drag(tester, _right, const Offset(0, 60))).up();
    expect(sound.muted, isTrue);
    await (await drag(tester, _right, const Offset(0, -60))).up();
    expect(sound.calls, ['mute false']);
  });

  testWidgets("without the channel: the player's own volume, by steps", (
    tester,
  ) async {
    await pump(tester);
    await (await drag(tester, _right, const Offset(0, 100), steps: 100)).up();
    expect(sound.volume, lessThan(0.8));
    expect(sound.calls.length, lessThan(10));
    expect(events, isEmpty);
  });

  testWidgets('without the channel: the left side is left as it was', (
    tester,
  ) async {
    await pump(tester);
    await (await drag(tester, _left, const Offset(0, 100))).up();
    expect(events, ['pan']);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('no sound to move: the right side is left as it was', (
    tester,
  ) async {
    await pump(tester, player: () => null);
    await (await drag(tester, _right, const Offset(0, 100))).up();
    expect(events, ['pan']);
  });

  testWidgets('down in the middle, straight or slanted, is left alone', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    await (await drag(tester, _middle, const Offset(0, 120))).up();
    await (await drag(tester, _middle, const Offset(80, 100))).up();
    expect(events, ['pan', 'pan']);
    expect(calls, isEmpty);
  });

  testWidgets('left opens the next channel, right the previous one', (
    tester,
  ) async {
    await pump(tester);
    var finger = await drag(tester, _middle, const Offset(-60, 0));
    expect(find.text('C2'), findsOneWidget);
    expect(opacity(tester), 0.7);
    await finger.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(opacity(tester), 1);
    expect(events, isEmpty);
    await finger.up();
    expect(events, ['open c2']);

    finger = await drag(tester, _middle, const Offset(120, 0));
    expect(find.text('C3'), findsOneWidget);
    await finger.up();
    expect(events, ['open c2', 'open c3']);
  });

  testWidgets('a swipe taken back opens nothing', (tester) async {
    await pump(tester);
    final finger = await drag(tester, _middle, const Offset(-120, 0));
    await finger.moveBy(const Offset(100, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await finger.up();
    await tester.pumpAndSettle();
    expect(events, isEmpty);
    expect(opacity(tester), 0);
  });

  testWidgets('sideways without another channel is left alone', (tester) async {
    live = [_stream('1')];
    await pump(tester);
    await (await drag(tester, _middle, const Offset(-120, 0))).up();
    expect(events, ['pan']);
  });

  testWidgets('a swipe from the edges is left alone', (tester) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    await (await drag(
      tester,
      const Offset(10, 200),
      const Offset(120, 0),
    )).up();
    await (await drag(
      tester,
      const Offset(890, 200),
      const Offset(-120, 0),
    )).up();
    await (await drag(
      tester,
      const Offset(750, 10),
      const Offset(0, 120),
    )).up();
    expect(events, ['pan', 'pan', 'pan']);
    expect(calls, isEmpty);
  });

  testWidgets('a tap and a long press still get through', (tester) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    await tester.tapAt(_right);
    await tester.tapAt(_middle);
    await tester.longPressAt(_left);
    expect(events, ['tap', 'tap', 'long press']);
    expect(calls, isEmpty);
  });

  testWidgets('a pinch pinches and changes no level', (tester) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    final pinching = ValueNotifier(false);
    addTearDown(pinching.dispose);
    await pump(tester, pinching: pinching);
    final first = await tester.startGesture(const Offset(700, 150), pointer: 7);
    final second = await tester.startGesture(
      const Offset(700, 250),
      pointer: 8,
    );
    for (var i = 0; i < 10; i++) {
      await second.moveBy(const Offset(0, 8));
      await first.moveBy(const Offset(0, -8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    expect(events, contains('pinch true'));
    expect(calls, isEmpty);
  });

  testWidgets('a second finger ends a swipe without opening a channel', (
    tester,
  ) async {
    await pump(tester);
    final first = await drag(tester, _middle, const Offset(-120, 0));
    final second = await tester.startGesture(_right, pointer: 9);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(events, isNot(contains('open c2')));
    expect(opacity(tester), 0);
  });

  testWidgets('a swipe never builds the player again, nor calls per pixel', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    final builds = childBuilds;
    await (await drag(tester, _right, const Offset(0, -20), steps: 80)).up();
    expect(childBuilds, builds);
    expect(calls.length, lessThan(12));
  });

  testWidgets('a page over the player gives the brightness back', (
    tester,
  ) async {
    answer({'volume': 0.5, 'brightness': 0.5});
    await pump(tester);
    await tester.dragFrom(_left, const Offset(0, 100));
    await tester.pump();
    calls.clear();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(MaterialPageRoute<void>(builder: (_) => const SizedBox())),
    );
    await tester.pumpAndSettle();
    expect(calls, [('releaseBrightness', null)]);
  });
}
