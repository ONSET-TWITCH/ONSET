import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_art.dart';
import 'package:onset/widgets/festive/festive_list.dart';
import 'package:onset/widgets/festive/festive_scene.dart';
import 'package:onset/widgets/festive/festive_thumb.dart';
import 'package:onset/widgets/festive/festive_world.dart';

final _world = FestiveWorld.shared;
const _shot = Key('shot');

Widget _app(Widget child, {bool on = true, bool dark = true}) => MaterialApp(
  theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
  home: Scaffold(
    body: FestiveScope(
      season: on ? FestiveSeason.christmas : null,
      child: Stack(
        children: [
          if (on)
            const Positioned.fill(
              child: FestiveScene(
                active: true,
                night: true,
                header: 128,
                tabs: true,
                town: true,
              ),
            ),
          Positioned.fill(child: child),
        ],
      ),
    ),
  ),
);

Widget _card({
  required String id,
  VoidCallback? onTap,
  bool live = true,
  double width = 320,
}) => Center(
  child: RepaintBoundary(
    key: _shot,
    child: ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: SizedBox(
          width: width,
          height: width * 9 / 16,
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0xFF101010)),
                FestiveThumbDecor(id: id, radius: 14, live: live),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final data = await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  });
  return data!;
}

int _white(Uint8List rgba) {
  var n = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    if (rgba[i] > 150 && rgba[i + 1] > 150 && rgba[i + 2] > 150) n++;
  }
  return n;
}

Finder get _decor => find.descendant(
  of: find.byType(FestiveThumbDecor),
  matching: find.byType(CustomPaint),
);

void main() {
  setUp(_world.reset);
  tearDown(_world.reset);

  Future<void> pump(WidgetTester tester, Widget app) async {
    await tester.runAsync(FestiveArt.load);
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 40));
  }

  test('Christmas until midnight, New Year three days, then nothing', () {
    for (final (at, season) in [
      (DateTime(2026, 11, 30, 23, 59), null),
      (DateTime(2026, 12), FestiveSeason.christmas),
      (DateTime(2026, 12, 31, 23, 59, 59), FestiveSeason.christmas),
      (DateTime(2027), FestiveSeason.newYear),
      (DateTime(2027, 1, 3, 23, 59, 59), FestiveSeason.newYear),
      (DateTime(2027, 1, 4), null),
      (DateTime(2027, 12, 24), FestiveSeason.christmas),
      (DateTime(2028), null),
    ]) {
      expect(Festive.seasonAt(at), season, reason: '$at');
    }
  });

  testWidgets('snow and lights are only at home', (tester) async {
    await pump(tester, _app(_card(id: 'a'), on: false));
    expect(_decor, findsNothing);
    await tester.pumpWidget(MaterialApp(home: _card(id: 'a')));
    expect(_decor, findsNothing);
    await tester.pumpWidget(_app(_card(id: 'a')));
    expect(_decor, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('thumbnail', () {
    testWidgets('snow lies on the top edge and leaves the tap', (tester) async {
      var taps = 0;
      await pump(tester, _app(_card(id: 'b', onTap: () => taps++)));
      expect(_white(await _pixels(tester)), greaterThan(800));
      await tester.tap(find.byType(GestureDetector));
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('snow is brushed off sideways, then falls again', (
      tester,
    ) async {
      await pump(tester, _app(_card(id: 'c', live: false)));
      final full = _white(await _pixels(tester));
      final corner = tester.getTopLeft(find.byType(FestiveThumbDecor));
      final finger = await tester.startGesture(corner + const Offset(4, 6));
      for (var x = 10.0; x <= 330; x += 8) {
        await finger.moveTo(corner + Offset(x, 6));
      }
      await finger.up();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      for (var i = 0; i < 40; i++) {
        await tester.pump(FestiveWorld.frame);
      }
      expect(_white(await _pixels(tester)), lessThan(full / 4));
      _world.celebrate();
      for (var i = 0; i < 80; i++) {
        await tester.pump(FestiveWorld.frame);
      }
      expect(_white(await _pixels(tester)), closeTo(full, full * 0.1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('snow falls on a card that loaded during the launch film', (
      tester,
    ) async {
      for (final at in [2.26, null]) {
        _world
          ..reset()
          ..approach(FestiveSeason.christmas);
        await pump(tester, _app(_card(id: 'film$at', live: false)));
        final bare = _white(await _pixels(tester));
        _world.land(at: at);
        for (var i = 0; i < 90; i++) {
          await tester.pump(FestiveWorld.frame);
        }
        expect(_white(await _pixels(tester)), greaterThan(bare + 500));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('snow stays when the finger scrolls', (tester) async {
      await pump(
        tester,
        _app(
          ListView(
            children: [
              _card(id: 'd', live: false),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final full = _white(await _pixels(tester));
      final before = tester.getTopLeft(find.byType(FestiveThumbDecor));
      await tester.timedDragFrom(
        before + const Offset(100, 12),
        const Offset(3, -120),
        const Duration(milliseconds: 200),
      );
      await tester.pump(FestiveWorld.frame);
      final after = tester.getTopLeft(find.byType(FestiveThumbDecor));
      expect(after.dy, lessThan(before.dy - 60));
      expect(_white(await _pixels(tester)), closeTo(full, full * 0.05));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('lights glow on a live only', (tester) async {
      for (final live in [true, false]) {
        await pump(tester, _app(_card(id: 'e$live', live: live)));
        final one = await _pixels(tester);
        for (var i = 0; i < 20; i++) {
          await tester.pump(FestiveWorld.frame);
        }
        final two = await _pixels(tester);
        expect(one, live ? isNot(orderedEquals(two)) : orderedEquals(two));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('snow is off small pictures', (tester) async {
      await pump(tester, _app(_card(id: 'f', width: 100)));
      expect(_decor, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('pull to refresh', () {
    Widget list(Future<void> Function() onRefresh) => _app(
      FestiveRefresh(
        edgeOffset: 128,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [for (var i = 0; i < 30; i++) Text('row $i')],
        ),
      ),
    );

    Future<void> beats(WidgetTester tester, int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(FestiveWorld.frame);
      }
    }

    testWidgets('a refresh runs once, then snow falls and the sleigh passes', (
      tester,
    ) async {
      var calls = 0;
      await pump(tester, list(() async => calls++));
      _world.sleigh = null;
      final top = tester.getTopLeft(find.text('row 0')).dy;
      await tester.timedDrag(
        find.text('row 3'),
        const Offset(0, 420),
        const Duration(milliseconds: 400),
      );
      await beats(tester, 12);
      expect(calls, 1);
      expect(tester.getTopLeft(find.text('row 0')).dy, greaterThan(top + 60));
      expect(_world.snowfall, 0);
      await beats(tester, 40);
      expect(_world.snowfall, 1);
      expect(_world.sleigh, isNotNull);
      expect(tester.getTopLeft(find.text('row 0')).dy, closeTo(top, 0.5));
      expect(calls, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the globe stays open between the release and the refresh', (
      tester,
    ) async {
      await pump(tester, list(() async {}));
      final top = tester.getTopLeft(find.text('row 0')).dy;
      await tester.timedDrag(
        find.text('row 3'),
        const Offset(0, 420),
        const Duration(milliseconds: 400),
      );
      for (var i = 0; i < 12; i++) {
        expect(tester.getTopLeft(find.text('row 0')).dy, greaterThan(top + 90));
        await tester.pump(FestiveWorld.frame);
      }
      await beats(tester, 60);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a pull that starts lower in the list opens nothing', (
      tester,
    ) async {
      var calls = 0;
      await pump(tester, list(() async => calls++));
      final top = tester.getTopLeft(find.text('row 0')).dy;
      Scrollable.of(tester.element(find.text('row 3'))).position.jumpTo(60);
      await tester.pump();
      await tester.timedDrag(
        find.text('row 7'),
        const Offset(0, 420),
        const Duration(milliseconds: 400),
      );
      expect(tester.getTopLeft(find.text('row 0')).dy, closeTo(top, 0.5));
      await beats(tester, 30);
      expect(calls, 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a refresh needs a full pull', (tester) async {
      var calls = 0;
      await pump(tester, list(() async => calls++));
      final top = tester.getTopLeft(find.text('row 0')).dy;
      await tester.timedDrag(
        find.text('row 3'),
        const Offset(0, 40),
        const Duration(milliseconds: 200),
      );
      await beats(tester, 30);
      expect(calls, 0);
      expect(tester.getTopLeft(find.text('row 0')).dy, closeTo(top, 0.5));
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('the village lights up at the end of the list', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget list({required bool on, bool dark = true}) => _app(
      FestiveScroll(
        town: true,
        child: CustomScrollView(
          controller: controller,
          slivers: const [
            SliverToBoxAdapter(child: SizedBox(height: 3000)),
            FestiveTail(),
          ],
        ),
      ),
      on: on,
      dark: dark,
    );
    await tester.pumpWidget(list(on: false));
    expect(controller.position.maxScrollExtent, 3000 - 600);
    await tester.pumpWidget(list(on: true, dark: false));
    await tester.pumpAndSettle();
    expect(controller.position.maxScrollExtent, 3000 - 600);
    await tester.pumpWidget(list(on: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.position.maxScrollExtent, greaterThan(2400 + 200));
    expect(_world.lit, lessThan(0.05));
    controller.jumpTo(controller.position.maxScrollExtent);
    for (var i = 0; i < 40; i++) {
      await tester.pump(FestiveWorld.frame);
    }
    expect(_world.lit, greaterThan(0.95));
    await tester.pumpWidget(const SizedBox());
  });

  test('a slow device gets the New Year theme in place, never half landed', () {
    final world = FestiveWorld()
      ..freeze()
      ..stage(on: true, season: FestiveSeason.newYear, awaiting: true);
    expect(world.sky.held, isTrue);
    world.stage(on: true, season: FestiveSeason.newYear);
    expect(world.sky.presence, 1);
    expect(world.sky.dressed.value, isTrue);
    world
      ..stage(on: false)
      ..stage(on: true, season: FestiveSeason.newYear);
    expect(world.sky.presence, 1);
    expect(world.sky.landing, isFalse);
    expect(world.sky.dressed.value, isTrue);
  });

  testWidgets('a slow device keeps the picture and stops the clock', (
    tester,
  ) async {
    await pump(tester, _app(const SizedBox()));
    _world
      ..arrival = 1
      ..landing = true
      ..fly();
    await tester.pump(FestiveWorld.frame);
    expect(_world.sleigh, isNotNull);
    void frames(int count, Duration raster) =>
        tester.binding.platformDispatcher.onReportTimings!([
          for (var i = 0; i < count; i++)
            ui.FrameTiming(
              vsyncStart: 0,
              buildStart: 0,
              buildFinish: 2000,
              rasterStart: 2000,
              rasterFinish: 2000 + raster.inMicroseconds,
              rasterFinishWallTime: 2000,
            ),
        ]);
    frames(120, const Duration(milliseconds: 9));
    expect(_world.running, isTrue);
    frames(120, const Duration(milliseconds: 40));
    expect(_world.running, isFalse);
    expect(_world.sleigh, isNull);
    expect(_world.arrival, 0);
    _world.celebrate();
    expect(_world.sleigh, isNull);
    expect(find.byType(FestiveScene), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
