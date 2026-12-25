import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/models/onset_release.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/widgets/update_pill.dart';

class _MockUpdater extends Mock implements OnsetUpdater {}

const _mb = 1024 * 1024;

const _release = OnsetRelease(
  build: 2070,
  tag: 'build-2070',
  notes: 'Faster chat',
  apkAssetId: 1,
  shaAssetId: 2,
  apkSize: 10 * _mb,
);

void main() {
  late _MockUpdater updater;
  late UpdateOfferStore store;

  setUpAll(() => registerFallbackValue(_release));

  setUp(() {
    updater = _MockUpdater();
    when(() => updater.postpone(any())).thenAnswer((_) async {});
    when(() => updater.canInstall()).thenAnswer((_) async => true);
    store = UpdateOfferStore(updater);
  });

  Future<void> pumpPill(
    WidgetTester tester, {
    bool compact = false,
    bool hold = false,
    bool reduceMotion = false,
  }) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: Scaffold(
              body: Center(
                child: UpdatePill(store: store, compact: compact, hold: hold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('nothing without an update', (tester) async {
    await pumpPill(tester);
    await tester.pump();
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('arrives with the logo animation, then folds to the logo', (
    tester,
  ) async {
    store.offer(const UpdateAvailable(_release, 2066));
    await pumpPill(tester);
    await tester.pump();
    expect(store.announced, isTrue);

    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('UPDATE'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('UPDATE'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('UPDATE'), findsNothing);
    expect(find.bySemanticsLabel('Update available'), findsOneWidget);
  });

  testWidgets('arrives once: another screen shows the folded logo', (
    tester,
  ) async {
    store
      ..offer(const UpdateAvailable(_release, 2066))
      ..markAnnounced();
    await pumpPill(tester);
    await tester.pump();
    expect(find.text('UPDATE'), findsNothing);
    expect(find.bySemanticsLabel('Update available'), findsOneWidget);
  });

  testWidgets('reduced motion: there at once, no animation', (tester) async {
    store.offer(const UpdateAvailable(_release, 2066));
    await pumpPill(tester, reduceMotion: true);
    await tester.pump();
    await tester.pump();
    expect(find.text('UPDATE'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('UPDATE'), findsNothing);
  });

  testWidgets('held: waits, then 3 s more, then arrives', (tester) async {
    store.offer(const UpdateAvailable(_release, 2066));
    await pumpPill(tester, hold: true);
    await tester.pump();
    expect(store.announced, isFalse);
    expect(find.byType(GestureDetector), findsNothing);

    await pumpPill(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(store.announced, isFalse);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(store.announced, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('compact: the logo only, the arrival kept for later', (
    tester,
  ) async {
    store.offer(const UpdateAvailable(_release, 2066));
    await pumpPill(tester, compact: true);
    await tester.pump();
    await tester.pump();
    expect(store.announced, isFalse);
    expect(find.text('UPDATE'), findsNothing);
    expect(find.bySemanticsLabel('Update available'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    await pumpPill(tester);
    await tester.pump();
    await tester.pump();
    expect(store.announced, isTrue);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('downloading: the ring and the percentage', (tester) async {
    final finish = Completer<void>();
    when(
      () => updater.downloadAndInstall(
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        onInstall: any(named: 'onInstall'),
      ),
    ).thenAnswer((invocation) {
      (invocation.namedArguments[#onProgress] as void Function(int, int))(
        42 * _mb,
        100 * _mb,
      );
      return finish.future;
    });
    store
      ..offer(const UpdateAvailable(_release, 2066))
      ..markAnnounced();
    unawaited(store.download());
    await pumpPill(tester);
    await tester.pump();

    expect(find.text('42%'), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 0.42);
    expect(find.bySemanticsLabel('Downloading update…'), findsOneWidget);

    finish.complete();
    await tester.pumpAndSettle();
    expect(find.text('42%'), findsNothing);
  });

  testWidgets('a tap opens the update sheet, also while it downloads', (
    tester,
  ) async {
    final finish = Completer<void>();
    when(
      () => updater.downloadAndInstall(
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        onInstall: any(named: 'onInstall'),
      ),
    ).thenAnswer((_) => finish.future);
    store
      ..offer(const UpdateAvailable(_release, 2066))
      ..markAnnounced();
    await pumpPill(tester);
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Update available'));
    await tester.pumpAndSettle();
    expect(find.text('Low-latency Twitch'), findsOneWidget);
    await tester.tap(find.text('UPDATE'));
    await tester.pump();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Downloading update…'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Stop the download'), findsOneWidget);
    verifyNever(() => updater.postpone(any()));

    finish.complete();
    await tester.pumpAndSettle();
  });
}
