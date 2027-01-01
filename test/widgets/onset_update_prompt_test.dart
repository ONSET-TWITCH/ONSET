import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/onset_update_service.dart';
import 'package:onset/models/onset_release.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/widgets/onset_update_prompt.dart';
import 'package:provider/provider.dart';

class _MockUpdater extends Mock implements OnsetUpdater {}

class _Screen extends StatefulWidget {
  const _Screen();

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> with OnsetUpdateChecks {
  static var free = true;
  static var notice = UpdateNotice.offer;

  @override
  UpdateNotice get updateNotice => notice;

  @override
  bool get canOfferUpdateNow => free;

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: offerPendingUpdate, child: const Text('home'));
}

const _mb = 1024 * 1024;

const _release = OnsetRelease(
  build: 2023,
  tag: 'build-2023',
  notes: 'Faster chat\nFix PiP',
  apkAssetId: 1,
  shaAssetId: 2,
  apkSize: 10 * _mb,
);

void main() {
  late _MockUpdater updater;
  late Completer<void> resumed;

  setUpAll(() => registerFallbackValue(_release));

  setUp(() {
    _ScreenState.free = true;
    _ScreenState.notice = UpdateNotice.offer;
    updater = _MockUpdater();
    when(() => updater.enabled).thenReturn(true);
    when(() => updater.canInstall()).thenAnswer((_) async => true);
    when(() => updater.postpone(any())).thenAnswer((_) async {});
    when(() => updater.openInstallSettings()).thenAnswer((_) async {});
    when(() => updater.removeInstalledDownloads()).thenAnswer((_) async {});
  });

  void downloadDoes(
    Future<void> Function(
      void Function(int, int)? onProgress,
      CancelToken? cancelToken,
      void Function()? onInstall,
    )
    body,
  ) {
    when(
      () => updater.downloadAndInstall(
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        onInstall: any(named: 'onInstall'),
      ),
    ).thenAnswer(
      (invocation) => body(
        invocation.namedArguments[#onProgress] as void Function(int, int)?,
        invocation.namedArguments[#cancelToken] as CancelToken?,
        invocation.namedArguments[#onInstall] as void Function()?,
      ),
    );
  }

  Future<void> pumpOffer(
    WidgetTester tester, {
    OnsetRelease release = _release,
  }) async {
    // Made inside the test: a future from setUp completes outside fake async.
    resumed = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => offerUpdate(
                context,
                updater,
                UpdateAvailable(release, 2020),
                waitForResume: () => resumed.future,
              ),
              child: const Text('offer'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('offer'));
    await tester.pumpAndSettle();
  }

  Finder updateButton() => find.text('UPDATE');
  Finder stopRing() => find.bySemanticsLabel('Stop the download');

  testWidgets('the sheet shows the builds, the size and the notes', (
    tester,
  ) async {
    await pumpOffer(tester);

    expect(find.text('ONSET'), findsOneWidget);
    expect(find.text('Low-latency Twitch'), findsOneWidget);
    expect(find.text('INSTALLED'), findsOneWidget);
    expect(find.text('2020'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('2023'), findsOneWidget);
    expect(find.text('SIZE'), findsOneWidget);
    expect(find.text('10.0 MB'), findsOneWidget);
    expect(
      find.textContaining('Faster chat', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('Fix PiP', findRichText: true), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(updateButton(), findsOneWidget);
  });

  testWidgets('the whole of Markdown notes, formatted', (tester) async {
    await pumpOffer(
      tester,
      release: const OnsetRelease(
        build: 2045,
        tag: 'build-2045',
        notes:
            'Moderating from chat is quicker.\r\n\r\n### New\r\n\r\n'
            '- **Swipe to moderate:** swipe a message.\r\n',
        apkAssetId: 1,
        shaAssetId: 2,
        apkSize: 10 * _mb,
      ),
    );

    expect(
      find.textContaining('Moderating from chat', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('New', findRichText: true), findsWidgets);
    expect(find.textContaining('###', findRichText: true), findsNothing);
    expect(
      find.textContaining('Swipe to moderate', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('**', findRichText: true), findsNothing);
  });

  testWidgets('"Later" postpones the build', (tester) async {
    await pumpOffer(tester);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    verify(() => updater.postpone(_release)).called(1);
    expect(find.text('Low-latency Twitch'), findsNothing);
  });

  testWidgets('"Update" shows the progress in the sheet, then installs', (
    tester,
  ) async {
    final finish = Completer<void>();
    downloadDoes((onProgress, _, _) {
      onProgress!(5 * _mb, 10 * _mb);
      return finish.future;
    });
    await pumpOffer(tester);

    await tester.tap(updateButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('50%'), findsOneWidget);
    expect(find.text('5.0 / 10.0 MB'), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 0.5);
    expect(stopRing(), findsOneWidget);
    expect(updateButton(), findsNothing);

    finish.complete();
    await tester.pumpAndSettle();
    expect(updateButton(), findsOneWidget);
    expect(find.text('50%'), findsNothing);
    verifyNever(() => updater.postpone(any()));
  });

  testWidgets('the ring and the percentage follow the download', (
    tester,
  ) async {
    final finish = Completer<void>();
    late void Function(int, int) progress;
    downloadDoes((onProgress, _, _) {
      progress = onProgress!;
      progress(1 * _mb, 10 * _mb);
      return finish.future;
    });
    await pumpOffer(tester);
    await tester.tap(updateButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('10%'), findsOneWidget);

    progress(7 * _mb, 10 * _mb);
    await tester.pump();
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('7.0 / 10.0 MB'), findsOneWidget);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      0.7,
    );

    finish.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('closing after "Update" does not postpone', (tester) async {
    downloadDoes((_, _, _) async => throw const UpdateDownloadException());
    await pumpOffer(tester);
    await tester.tap(updateButton());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    verifyNever(() => updater.postpone(any()));
  });

  testWidgets('a permission check that fails says so', (tester) async {
    when(() => updater.canInstall()).thenThrow(StateError('plugin'));
    await pumpOffer(tester);
    await tester.tap(updateButton());
    await tester.pumpAndSettle();

    expect(find.text('Android couldn’t install the update.'), findsOneWidget);
    expect(updateButton(), findsOneWidget);
  });

  testWidgets('"Later" while it downloads keeps the download going', (
    tester,
  ) async {
    final finish = Completer<void>();
    CancelToken? token;
    downloadDoes((onProgress, cancelToken, _) {
      token = cancelToken;
      onProgress!(5 * _mb, 10 * _mb);
      return finish.future;
    });
    await pumpOffer(tester);
    await tester.tap(updateButton());
    await tester.pump();

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    expect(find.text('Low-latency Twitch'), findsNothing);
    expect(token!.isCancelled, isFalse);
    verifyNever(() => updater.postpone(any()));
    finish.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('waits on the system installer once downloaded', (tester) async {
    final finish = Completer<void>();
    CancelToken? token;
    downloadDoes((onProgress, cancelToken, onInstall) {
      token = cancelToken;
      onProgress!(10 * _mb, 10 * _mb);
      onInstall!();
      return finish.future;
    });
    await pumpOffer(tester);

    await tester.tap(updateButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Installing update…'), findsOneWidget);
    expect(stopRing(), findsNothing);
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(token!.isCancelled, isFalse);

    finish.complete();
    await tester.pumpAndSettle();
    expect(find.text('Installing update…'), findsNothing);
  });

  testWidgets('the ring stops the download quietly', (tester) async {
    downloadDoes((_, cancelToken, _) async {
      await cancelToken!.whenCancel;
      throw const UpdateCancelledException();
    });
    await pumpOffer(tester);
    await tester.tap(updateButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(stopRing());
    await tester.pumpAndSettle();

    expect(updateButton(), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (error, message) in [
    (
      const UpdateIntegrityException(),
      'The download was corrupted. Try again.',
    ),
    (const UpdateDownloadException(), 'Couldn’t download the update.'),
    (const UpdateInstallException(), 'Android couldn’t install the update.'),
    (StateError('boom'), 'Couldn’t download the update.'),
  ]) {
    testWidgets('${error.runtimeType} says "$message"', (tester) async {
      downloadDoes((_, _, _) async => throw error);
      await pumpOffer(tester);

      await tester.tap(updateButton());
      await tester.pumpAndSettle();

      expect(updateButton(), findsOneWidget);
      expect(find.text(message), findsOneWidget);
    });
  }

  group('without the install permission', () {
    setUp(() {
      var allowed = false;
      when(() => updater.canInstall()).thenAnswer((_) async => allowed);
      when(() => updater.openInstallSettings()).thenAnswer((_) async {
        allowed = true;
      });
      downloadDoes((_, _, _) async {});
    });

    testWidgets('explains, opens the settings, then goes on', (tester) async {
      await pumpOffer(tester);
      await tester.tap(updateButton());
      await tester.pumpAndSettle();

      expect(find.text('Allow updates'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      verify(() => updater.openInstallSettings()).called(1);
      verifyNever(
        () => updater.downloadAndInstall(
          any(),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
          onInstall: any(named: 'onInstall'),
        ),
      );

      resumed.complete();
      await tester.pumpAndSettle();
      verify(
        () => updater.downloadAndInstall(
          any(),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
          onInstall: any(named: 'onInstall'),
        ),
      ).called(1);
    });

    testWidgets('still refused when back: says so', (tester) async {
      when(() => updater.openInstallSettings()).thenAnswer((_) async {});
      await pumpOffer(tester);
      await tester.tap(updateButton());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      resumed.complete();
      await tester.pumpAndSettle();

      expect(
        find.text('ONSET isn’t allowed to install updates.'),
        findsOneWidget,
      );
    });
  });

  group('OnsetUpdateChecks', () {
    Future<void> pumpWatcher(WidgetTester tester, {OnsetUpdater? provided}) =>
        tester.pumpWidget(
          MaterialApp(
            home: provided == null
                ? const _Screen()
                : Provider<OnsetUpdater>.value(
                    value: provided,
                    child: const _Screen(),
                  ),
          ),
        );

    testWidgets('checks after the first frame and offers the update', (
      tester,
    ) async {
      when(
        () => updater.check(),
      ).thenAnswer((_) async => const UpdateAvailable(_release, 2020));

      await pumpWatcher(tester, provided: updater);
      await tester.pumpAndSettle();

      verify(() => updater.check()).called(1);
      verify(() => updater.removeInstalledDownloads()).called(1);
      expect(find.text('Low-latency Twitch'), findsOneWidget);
    });

    testWidgets('a badge only: the update waits, no sheet opens', (
      tester,
    ) async {
      _ScreenState.notice = UpdateNotice.badge;
      when(
        () => updater.check(ignorePostponed: true),
      ).thenAnswer((_) async => const UpdateAvailable(_release, 2020));
      final offers = UpdateOfferStore(updater);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<OnsetUpdater>.value(value: updater),
            Provider<UpdateOfferStore>.value(value: offers),
          ],
          child: const MaterialApp(home: _Screen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      expect(offers.current?.release.build, 2023);
      expect(find.text('Low-latency Twitch'), findsNothing);
    });

    testWidgets('turned off: nothing is asked', (tester) async {
      _ScreenState.notice = UpdateNotice.off;
      await pumpWatcher(tester, provided: updater);
      await tester.pumpAndSettle();
      verifyNever(() => updater.check());
    });

    testWidgets('checks again when the app comes back', (tester) async {
      when(() => updater.check()).thenAnswer((_) async => const UpToDate());
      await pumpWatcher(tester, provided: updater);
      await tester.pumpAndSettle();

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      verify(() => updater.check()).called(2);
      expect(find.text('Low-latency Twitch'), findsNothing);
    });

    testWidgets('a check that throws does not stop the next one', (
      tester,
    ) async {
      when(() => updater.check()).thenThrow(StateError('prefs'));
      await pumpWatcher(tester, provided: updater);
      await tester.pumpAndSettle();

      when(
        () => updater.check(),
      ).thenAnswer((_) async => const UpdateAvailable(_release, 2020));
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Low-latency Twitch'), findsOneWidget);
    });

    testWidgets('busy: keeps the offer for later, then shows it once', (
      tester,
    ) async {
      when(
        () => updater.check(),
      ).thenAnswer((_) async => const UpdateAvailable(_release, 2020));
      final store = UpdateOfferStore(updater);
      _ScreenState.free = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [
              Provider<OnsetUpdater>.value(value: updater),
              Provider<UpdateOfferStore>.value(value: store),
            ],
            child: const _Screen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Low-latency Twitch'), findsNothing);
      expect(store.current?.release.build, 2023);
      expect(store.sheetShown, isFalse);

      _ScreenState.free = true;
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      expect(find.text('Low-latency Twitch'), findsOneWidget);
      expect(store.sheetShown, isTrue);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      expect(find.text('Low-latency Twitch'), findsNothing);
    });

    testWidgets('does nothing when updates are off or missing', (tester) async {
      when(() => updater.enabled).thenReturn(false);
      await pumpWatcher(tester, provided: updater);
      await tester.pumpAndSettle();
      verifyNever(() => updater.check(force: any(named: 'force')));
      // Leftover APKs go even in builds that no longer look for updates.
      verify(() => updater.removeInstalledDownloads()).called(1);

      await pumpWatcher(tester);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });
}
