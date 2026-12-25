import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/new_year/new_year_clock.dart';
import 'package:onset/widgets/festive/new_year/new_year_moment.dart';
import 'package:onset/widgets/launch/festive_intro.dart';
import 'package:provider/provider.dart';

class _Film implements FestiveFilm {
  _Film(this.asset);

  @override
  final String asset;
  bool started = false;
  bool disposed = false;

  @override
  Future<Duration> start() async {
    started = true;
    return Duration.zero;
  }

  @override
  Widget get view => const ColoredBox(key: Key('film'), color: Colors.blue);

  @override
  void dispose() => disposed = true;
}

void main() {
  final clock = NewYearClock.shared;
  final films = <_Film>[];

  setUp(() {
    films.clear();
    FestiveFilm.create = (asset) {
      films.add(_Film(asset));
      return films.last;
    };
    clock.homeInFront = false;
  });
  tearDown(() {
    clock.homeInFront = null;
    Festive.clock = () => DateTime(2026, 6);
    FestiveFilm.create = FestiveFilm.new;
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    String code = 'en',
    bool on = true,
    bool still = false,
    bool reader = false,
    DateTime? at,
    VoidCallback? onTap,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final from = tester.binding.clock.now();
    Festive.clock = () => (at ?? DateTime(2026, 12, 31, 23, 59, 52)).add(
      tester.binding.clock.now().difference(from),
    );
    await tester.pumpWidget(
      Provider<SettingsStore>.value(
        value: SettingsStore()..festiveEffects = on,
        child: MaterialApp(
          locale: Locale(code),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: still, accessibleNavigation: reader),
            child: Stack(
              children: [
                child!,
                const Positioned.fill(child: NewYearMoment()),
              ],
            ),
          ),
          home: Scaffold(
            body: Row(
              children: [
                Expanded(
                  child: NewYearVideo(
                    child: GestureDetector(
                      onTap: onTap,
                      child: const ColoredBox(
                        color: Colors.black,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                if (size.aspectRatio >= 1) const SizedBox(width: 280),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> until(WidgetTester tester, double at) async {
    while (NewYearClock.now < at) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  Finder film() => find.byKey(const Key('film'));

  for (final (name, size, asset, code, words) in const [
    ('phone', Size(412, 915), 'midnight_phone', 'fr', 'Bonne année'),
    (
      'phone on its side',
      Size(915, 412),
      'midnight_wide',
      'en',
      'Happy New Year',
    ),
    ('tablet', Size(1280, 800), 'midnight_tablet', 'en', 'Happy New Year'),
  ]) {
    testWidgets('over a player on a $name: the countdown, the fireworks, the '
        'words, then nothing left, and the taps go through', (tester) async {
      var taps = 0;
      await pump(tester, size: size, code: code, onTap: () => taps++);
      expect(films, isEmpty);
      await until(tester, -3);
      expect(films.single.asset, contains(asset));
      expect(films.single.started, isFalse);
      expect(find.textContaining('2027'), findsOneWidget);
      await until(tester, 1.6);
      expect(films.single.started, isTrue);
      expect(find.text(words), findsWidgets);
      if (name == 'phone on its side') {
        expect(tester.getSize(film()).width, 915 - 280);
      }
      await tester.tapAt(const Offset(100, 200));
      expect(taps, 1);
      await until(tester, 4.4);
      await tester.pump();
      expect(film(), findsNothing);
      expect(films.single.disposed, isTrue);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('never on Home, with the setting off, under reduced motion or '
      'a screen reader, nor in picture-in-picture', (tester) async {
    Future<void> nothing() async {
      await until(tester, 5);
      expect(films, isEmpty);
      await tester.pumpWidget(const SizedBox());
    }

    clock.homeInFront = true;
    await pump(tester);
    await nothing();
    clock.homeInFront = false;
    await pump(tester, on: false);
    await nothing();
    await pump(tester, still: true);
    await nothing();
    await pump(tester, reader: true);
    await nothing();
    await pump(tester, size: const Size(320, 180));
    await nothing();
  });

  testWidgets('the app opened within the last seconds shows it, after '
      'midnight it does not', (tester) async {
    await pump(tester, at: DateTime(2026, 12, 31, 23, 59, 57));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(films, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    expect(films.single.disposed, isTrue);
    films.clear();
    await pump(tester, at: DateTime(2027, 1, 1, 0, 0, 1));
    await until(tester, 5);
    expect(films, isEmpty);
  });

  testWidgets('back on Home it fades out, in the background it stops at once', (
    tester,
  ) async {
    await pump(tester);
    await until(tester, 1);
    clock.homeInFront = true;
    await tester.pump(const Duration(milliseconds: 100));
    expect(film(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(film(), findsNothing);
    expect(films.single.disposed, isTrue);
    await tester.pumpWidget(const SizedBox());

    films.clear();
    clock.homeInFront = false;
    await pump(tester);
    await until(tester, 1);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    await tester.pump();
    expect(films.single.disposed, isTrue);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a video under another page does not frame it', (tester) async {
    const size = Size(915, 412);
    await pump(tester, size: size);
    expect(NewYearVideo.area!.width, 635);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    expect(NewYearVideo.area, isNull);
    await until(tester, 1);
    expect(tester.getSize(film()), size);
    await tester.pumpWidget(const SizedBox());
  });
}
