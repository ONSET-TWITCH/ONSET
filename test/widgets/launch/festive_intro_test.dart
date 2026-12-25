import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_world.dart';
import 'package:onset/widgets/launch/festive_intro.dart';
import 'package:onset/widgets/launch/launch_intro.dart';
import 'package:onset/widgets/launch/onset_mark.dart';
import 'package:provider/provider.dart';

class _Film implements FestiveFilm {
  _Film(this.asset);

  @override
  final String asset;
  final _started = Completer<Duration>();
  bool disposed = false;

  void show() => _started.complete(Duration.zero);
  void fail() => _started.completeError(StateError('codec'));

  @override
  Future<Duration> start() => _started.future;

  @override
  Widget get view => const ColoredBox(key: Key('film'), color: Colors.blue);

  @override
  void dispose() => disposed = true;
}

void main() {
  final films = <_Film>[];
  final world = FestiveWorld.shared;
  final slot = GlobalKey();

  setUp(() {
    films.clear();
    world.reset();
    Festive.clock = () => DateTime(2026, 12, 24, 20);
    FestiveFilm.create = (asset) {
      films.add(_Film(asset));
      return films.last;
    };
  });
  tearDown(() {
    world.reset();
    Festive.clock = () => DateTime(2026, 6);
    FestiveFilm.create = FestiveFilm.new;
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    SettingsStore? settings,
    bool holdOnName = false,
    MediaQueryData Function(MediaQueryData)? media,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<SettingsStore>.value(
        value: settings ?? SettingsStore(),
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          navigatorObservers: [LaunchIntro.navigatorObserver],
          builder: (context, child) => MediaQuery(
            data: (media ?? (m) => m)(MediaQuery.of(context)),
            child: LaunchIntro(
              play: true,
              holdOnName: holdOnName,
              slotKey: slot,
              child: child!,
            ),
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 16, top: 38),
                child: OnsetMarkTile(key: slot, size: 28, radius: 8),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder film() => find.byKey(const Key('film'));
  Finder overlay() => find.byKey(LaunchIntro.overlayKey);
  Finder tile() => find.byKey(LaunchIntro.tileKey);

  Future<void> start(WidgetTester tester) async {
    films.single.show();
    await tester.pump();
    await tester.pump();
  }

  for (final (name, size, asset) in const [
    ('phone', Size(390, 844), 'globe_phone'),
    ('tablet', Size(1280, 800), 'globe_tablet'),
    ('tablet held upright', Size(800, 1280), 'globe_phone'),
  ]) {
    testWidgets('the film plays for a $name, once its first frame is there', (
      tester,
    ) async {
      await pump(tester, size: size);
      expect(films.single.asset, contains(asset));
      expect(film(), findsNothing);
      expect(tester.getCenter(tile()), size.center(Offset.zero));
      await start(tester);
      expect(film(), findsOneWidget);
      expect(
        tester.getRect(film()).size.width,
        greaterThanOrEqualTo(size.width),
      );
      expect(
        tester.getRect(film()).size.height,
        greaterThanOrEqualTo(size.height),
      );
      await tester.pump(FestiveCut.christmas.duration);
      await tester.pump();
      expect(overlay(), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (code, text) in const [
    ('en', 'Happy holidays'),
    ('fr', 'Joyeuses fêtes'),
  ]) {
    testWidgets('the film greets in the language of the app ($code)', (
      tester,
    ) async {
      await pump(tester, locale: Locale(code));
      await start(tester);
      expect(find.text(text), findsNothing);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.text(text), findsOneWidget);
      await tester.pump(FestiveCut.christmas.duration);
      await tester.pump();
    });
  }

  for (final (name, size, asset, code, text) in const [
    ('phone', Size(412, 915), 'new_year/launch_phone', 'fr', 'Bonne année'),
    (
      'tablet',
      Size(1280, 800),
      'new_year/launch_tablet',
      'en',
      'Happy New Year',
    ),
  ]) {
    testWidgets('the New Year film on a $name: its own words and times, then '
        'the home', (tester) async {
      Festive.clock = () => DateTime(2027, 1, 1, 9);
      await pump(tester, size: size, locale: Locale(code));
      expect(films.single.asset, contains(asset));
      await start(tester);
      expect(world.newYear, isTrue);
      expect(world.sky.held, isTrue);
      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text(text), findsOneWidget);
      expect(world.sky.held, isTrue);
      await tester.pump(
        FestiveCut.newYear.reveal - const Duration(milliseconds: 2400),
      );
      await tester.pump(const Duration(milliseconds: 20));
      expect(world.sky.held, isFalse);
      await tester.pump(const Duration(milliseconds: 420));
      expect(tester.getCenter(tile()), tester.getCenter(find.byKey(slot)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(overlay(), findsNothing);
      expect(films.single.disposed, isTrue);
    });
  }

  testWidgets('the relay: the home scene takes over at the time of the film, '
      'the tile lands on the header', (tester) async {
    await pump(tester);
    await start(tester);
    expect(world.arrival, 1);
    await tester.pump(
      FestiveCut.christmas.reveal - const Duration(milliseconds: 60),
    );
    expect(world.landing, isFalse);
    await tester.pump(const Duration(milliseconds: 70));
    expect(world.landing, isTrue);
    expect(
      world.time,
      closeTo(FestiveCut.christmas.reveal.inMilliseconds / 1000, 0.05),
    );
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getCenter(tile()), tester.getCenter(find.byKey(slot)));
    await tester.pump(const Duration(milliseconds: 130));
    await tester.pump();
    expect(overlay(), findsNothing);
  });

  group('the base intro plays', () {
    Future<void> isBase(WidgetTester tester) async {
      expect(film(), findsNothing);
      expect(overlay(), findsOneWidget);
      await tester.pump(LaunchIntro.duration);
      await tester.pump(const Duration(milliseconds: 100));
      expect(overlay(), findsNothing);
      expect(world.arrival, 0);
    }

    testWidgets('when the film is late', (tester) async {
      await pump(tester);
      await tester.pump(FestiveIntro.patience);
      await tester.pump();
      expect(films.single.disposed, isTrue);
      await isBase(tester);
    });

    testWidgets('when the film cannot be read', (tester) async {
      await pump(tester);
      films.single.fail();
      await tester.pump();
      await tester.pump();
      expect(films.single.disposed, isTrue);
      await isBase(tester);
    });

    testWidgets('when the film cannot even be opened', (tester) async {
      FestiveFilm.create = (_) => throw StateError('disk full');
      await pump(tester);
      expect(tester.takeException(), isNull);
      await isBase(tester);
    });

    testWidgets('out of season, on a first run or with the setting off', (
      tester,
    ) async {
      Festive.clock = () => DateTime(2027, 2);
      await pump(tester);
      expect(films, isEmpty);
      await isBase(tester);
      await tester.pumpWidget(const SizedBox());

      Festive.clock = () => DateTime(2026, 12, 24);
      await pump(tester, holdOnName: true);
      expect(films, isEmpty);
      await tester.pump(LaunchIntro.duration);
      await tester.pumpWidget(const SizedBox());

      await pump(tester, settings: SettingsStore()..festiveEffects = false);
      expect(films, isEmpty);
      await isBase(tester);
    });

    testWidgets('never under reduced motion or a screen reader', (
      tester,
    ) async {
      await pump(tester, media: (m) => m.copyWith(disableAnimations: true));
      expect(films, isEmpty);
      expect(overlay(), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, media: (m) => m.copyWith(accessibleNavigation: true));
      expect(films, isEmpty);
      expect(overlay(), findsNothing);
    });
  });

  group('the film is released', () {
    testWidgets('at the end', (tester) async {
      await pump(tester);
      await start(tester);
      expect(films.single.disposed, isFalse);
      await tester.pump(FestiveCut.christmas.duration);
      await tester.pump();
      expect(films.single.disposed, isTrue);
    });

    testWidgets('by a tap, with the home settled', (tester) async {
      await pump(tester);
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tapAt(const Offset(200, 500));
      await tester.pump();
      expect(overlay(), findsNothing);
      expect(films.single.disposed, isTrue);
      expect(world.arrival, 0);
    });

    testWidgets('by the background and by a page opening', (tester) async {
      await pump(tester);
      await start(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(films.single.disposed, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(const SizedBox());

      films.clear();
      await pump(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await tester.pump();
      expect(films.single.disposed, isTrue);
      await tester.pumpAndSettle();
      await tester.pump(FestiveIntro.patience);
    });
  });

  testWidgets('a film prepared before the first frame is the one played, or '
      'released when no intro plays', (tester) async {
    FestiveIntro.prepare(const Size(390, 844), FestiveSeason.christmas);
    await pump(tester);
    expect(films, hasLength(1));
    await start(tester);
    expect(film(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    films.clear();
    FestiveIntro.prepare(const Size(390, 844), FestiveSeason.christmas);
    await pump(tester, media: (m) => m.copyWith(disableAnimations: true));
    expect(films.single.disposed, isTrue);
  });

  testWidgets('a film prepared before the screen is known gives way to the '
      'right one', (tester) async {
    FestiveIntro.prepare(Size.zero, FestiveSeason.christmas);
    await pump(tester, size: const Size(1280, 800));
    expect(films, hasLength(2));
    expect(films.first.disposed, isTrue);
    expect(films.last.asset, contains('tablet'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(FestiveIntro.patience);
  });
}
