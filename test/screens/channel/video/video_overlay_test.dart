import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/models/user.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/tablet_video_column.dart';
import 'package:onset/screens/channel/video/latency_pill.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/channel/video/video_overlay.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/vod_overlay.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/screens/vod/widgets/vod_seek_bar.dart';
import 'package:onset/theme.dart';
import 'package:provider/provider.dart';

import '../../../helpers/fake_player.dart';
import '../../../helpers/fake_rewind.dart';
import '../../../helpers/l10n.dart';
import '../../../helpers/no_mask_blur.dart';

class MockTwitchApi extends Mock implements TwitchApi {}

class MockChatStore extends Mock implements ChatStore {}

void main() {
  late MockTwitchApi api;
  late MockChatStore chat;

  setUp(() {
    api = MockTwitchApi();
    when(() => api.getUser(userLogin: any(named: 'userLogin'))).thenAnswer(
      (_) async => const UserTwitch('42', 'streamer', 'Streamer', ''),
    );
    chat = MockChatStore();
    when(() => chat.displayName).thenReturn('Streamer');
    when(() => chat.channelName).thenReturn('streamer');
    when(() => chat.isInSharedChatMode).thenReturn(false);
  });

  /// The overlay over a [width] × [height] player on a [screen].
  Future<void> pump(
    WidgetTester tester,
    FakePlayer player, {
    required Size screen,
    required Size video,
    bool dark = true,
    bool? infoBelow,
    Vod? latestBroadcast,
    LiveRewindStore? rewind,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const themes = OnsetThemes(colorSchemeSeed: OnsetTokens.accent);
    final overlay = VideoOverlay(
      videoStore: player,
      chatStore: chat,
      settingsStore: player.settingsStore,
      latestBroadcast: latestBroadcast,
      rewind: rewind,
    );
    await tester.pumpWidget(
      Provider<TwitchApi>.value(
        value: api,
        child: MaterialApp(
          theme: themes.light,
          darkTheme: themes.dark,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox.fromSize(
                size: video,
                child: ColoredBox(
                  color: Colors.black,
                  child: infoBelow == null
                      ? overlay
                      : TabletInfoBelow(shown: infoBelow, child: overlay),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Unmounts, so the uptime's shared clock stops.
  Future<void> done(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  group('phone portrait', () {
    testWidgets('has every control of the live player, without overflow', (
      tester,
    ) async {
      await tester.runAsync(loadInter);
      final player = FakePlayer(stream: fakeStream());
      for (final dark in [true, false]) {
        await pump(
          tester,
          player,
          screen: const Size(390, 844),
          video: const Size(390, 220),
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        for (final tip in [
          'Back',
          'Clip',
          'Videos',
          'Quality and settings',
          'Pause',
          'Stream uptime',
          'Viewer count',
          'Enter picture-in-picture',
          'Refresh',
          'Enter landscape mode',
          'Channel profile',
        ]) {
          expect(find.byTooltip(tip), findsOneWidget, reason: tip);
        }
        // Landscape-only controls stay out of the portrait player.
        for (final tip in [
          'Show chat overlay',
          'Hide chat overlay',
          'Full screen',
          'Hide chat',
        ]) {
          expect(find.byTooltip(tip), findsNothing, reason: tip);
        }
        expect(find.text('LIVE'), findsOneWidget);
        expect(find.text('Streamer'), findsOneWidget);
        expect(find.text('ON TEST DOTA 2 AVEC @befreesh'), findsOneWidget);
      }
      await done(tester);
    });

    testWidgets('keeps room for the latency pill, which it does not draw', (
      tester,
    ) async {
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      // Room for the pill the channel screen draws over this spot (it never
      // hides with the controls), without a second pill.
      expect(find.byType(LatencyPill), findsNothing);
      final slot = find.byKey(VideoOverlay.latencySlotKey);
      final metrics = PlayerChromeMetrics.of(tester.element(slot));
      final rect = tester.getRect(slot);
      expect(rect.right, closeTo(390 - metrics.pillEdge, 0.01));
      expect(rect.width, LatencyPill.slotWidth(tester.element(slot)));
      final settings = tester.getRect(find.byTooltip('Quality and settings'));
      expect(
        settings.right + PlayerChromeMetrics.pillGap,
        closeTo(rect.left, 0.01),
      );

      // The widest label fits in the room kept for it.
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: LatencyPill(store: FakePlayer(latency: '188.8s')),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(LatencyPill)).width,
        lessThanOrEqualTo(rect.width + 0.5),
      );
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );

      player.settingsStore.showLatency = false;
      await tester.pump();
      expect(find.byKey(VideoOverlay.latencySlotKey), findsNothing);
      await done(tester);
    });

    testWidgets('play and pause go to the player', (tester) async {
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      await tester.tap(find.byTooltip('Pause'));
      expect(player.calls, contains('pausePlay'));

      player.paused = true;
      await tester.pump();
      expect(find.byTooltip('Play'), findsOneWidget);

      await tester.tap(find.byTooltip('Refresh'));
      await tester.tap(find.byTooltip('Enter picture-in-picture'));
      expect(player.calls, containsAll(['refresh', 'togglePip']));
      await done(tester);
    });

    testWidgets('the overlay stays up while the settings sheet is open', (
      tester,
    ) async {
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      await tester.tap(find.byTooltip('Quality and settings'));
      await tester.pumpAndSettle();
      expect(player.calls, containsAll(['qualities', 'holdOverlay']));
      expect(player.calls, isNot(contains('releaseOverlay')));

      Navigator.of(tester.element(find.text('1080p60'))).pop();
      await tester.pumpAndSettle();
      expect(player.calls, contains('releaseOverlay'));
      await done(tester);
    });

    testWidgets('offline: past broadcasts, videos, refresh', (tester) async {
      final player = FakePlayer(offline: fakeOfflineChannel);
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Past broadcasts'), findsOneWidget);
      expect(find.byTooltip('Videos'), findsOneWidget);
      expect(find.byTooltip('Refresh'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.byType(LatencyPill), findsNothing);
      await done(tester);
    });

    testWidgets('offline with a past broadcast: a button to watch it', (
      tester,
    ) async {
      final player = FakePlayer(offline: fakeOfflineChannel);
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
        latestBroadcast: Vod(
          id: '1000000001',
          title: 'Last night',
          lengthSeconds: 3600,
          createdAt: DateTime.utc(2026, 11, 7),
          viewCount: 1,
          ownerId: '42',
          ownerLogin: 'streamer',
          ownerDisplayName: 'Streamer',
          type: VodType.archive,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Watch latest broadcast'), findsOneWidget);
      expect(find.text('Past broadcasts'), findsNothing);
      expect(find.byTooltip('Videos'), findsOneWidget);
      await done(tester);
    });
  });

  testWidgets('a small phone and an overlay beside the chat do not overflow', (
    tester,
  ) async {
    final settings = SettingsStore.fromJson({})
      ..fullScreen = true
      ..fullScreenChatOverlay = true;
    final player = FakePlayer(settings: settings, stream: fakeStream());
    for (final (screen, video) in [
      (const Size(320, 640), const Size(320, 180)),
      // The chat overlay takes 30 % of an 844 dp landscape phone.
      (const Size(844, 390), const Size(591, 390)),
    ]) {
      await pump(tester, player, screen: screen, video: video);
      expect(tester.takeException(), isNull, reason: '$screen');
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byTooltip('Refresh'), findsOneWidget);
    }
    await done(tester);
  });

  testWidgets('the live stats fit a small phone at double text size', (
    tester,
  ) async {
    await tester.runAsync(loadInter);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final player = FakePlayer(
      settings: SettingsStore.fromJson({}),
      stream: fakeStream(),
    );
    await pump(
      tester,
      player,
      screen: const Size(320, 568),
      video: const Size(320, 180),
    );
    expect(tester.takeException(), isNull);
    await done(tester);
  });

  group('live rewind', () {
    late MockRewindVodService service;
    late List<FakeRewindVod> vods;
    final stores = <LiveRewindStore>[];

    setUp(() {
      service = MockRewindVodService();
      vods = [];
      stores.clear();
    });

    Future<void> finish(WidgetTester tester) async {
      for (final store in stores) {
        store.dispose();
      }
      await done(tester);
    }

    LiveRewindStore rewindStore() {
      final store = LiveRewindStore(
        live: FakeRewindLive(),
        vodService: service,
        createVod: (_, startAt) {
          final vod = FakeRewindVod(startAt);
          vods.add(vod);
          return vod;
        },
      );
      stores.add(store);
      return store;
    }

    testWidgets('no rewind button while the live cannot be rewound', (
      tester,
    ) async {
      when(
        () => service.getLiveArchive('streamer'),
      ).thenAnswer((_) async => null);
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      expect(find.byTooltip('Rewind'), findsNothing);

      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
        rewind: rewindStore(),
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byTooltip('Rewind'), findsNothing);
      await finish(tester);
    });

    testWidgets('the rewind button sits in the bottom row once eligible', (
      tester,
    ) async {
      stubEligibleRewind(service);
      final player = FakePlayer(stream: fakeStream());
      final rewind = rewindStore();
      await pump(
        tester,
        player,
        screen: const Size(360, 780),
        video: const Size(360, 202),
        rewind: rewind,
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      await tester.pump(const Duration(milliseconds: 250));

      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.byTooltip('Rewind'));
      final pip = tester.getRect(find.byTooltip('Enter picture-in-picture'));
      expect(button.center.dy, closeTo(pip.center.dy, 0.01));
      expect(button.right, lessThanOrEqualTo(pip.left + 0.01));

      await tester.tap(find.byTooltip('Rewind'));
      await tester.pump();
      expect(rewind.mode, RewindMode.entering);
      expect(vods, hasLength(1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.descendant(
          of: find.byTooltip('Rewind'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Rewind'));
      await tester.pump();
      expect(vods, hasLength(1));
      await finish(tester);
    });

    testWidgets('rewound: the bar, the skips and the way back to live', (
      tester,
    ) async {
      stubEligibleRewind(service);
      final player = FakePlayer(stream: fakeStream());
      final rewind = rewindStore();
      for (final (screen, video) in [
        (const Size(360, 780), const Size(360, 202)),
        (const Size(844, 390), const Size(844, 390)),
      ]) {
        await pump(
          tester,
          player,
          screen: screen,
          video: video,
          rewind: rewind,
        );
        await tester.pump(LiveRewindStoreBase.checkDelay);
        await tester.pump(const Duration(milliseconds: 250));
        if (rewind.mode == RewindMode.live) {
          unawaited(rewind.rewind());
          await tester.pump();
          vods.last.status = VodPlaybackStatus.playing;
          await tester.pump();
        }

        expect(tester.takeException(), isNull);
        for (final tip in [
          'Rewind 10 seconds',
          'Skip ahead 10 seconds',
          'Back to live',
          'Pause',
          'Back',
        ]) {
          expect(find.byTooltip(tip), findsOneWidget, reason: tip);
        }
        for (final tip in ['Rewind', 'Clip', 'Refresh', 'Stream uptime']) {
          expect(find.byTooltip(tip), findsNothing, reason: tip);
        }
        expect(find.byType(VodSeekBar), findsOneWidget);
        final slot = tester.getSize(find.byKey(VideoOverlay.latencySlotKey));
        expect(
          slot.width,
          LatencyPill.slotWidth(
            tester.element(find.byKey(VideoOverlay.latencySlotKey)),
            large: PlayerChromeMetrics.of(
              tester.element(find.byType(VideoOverlay)),
            ).large,
            rewound: true,
          ),
        );
      }

      final vod = vods.single;
      await tester.tap(find.byTooltip('Rewind 10 seconds'));
      expect(vod.seeks.last, vod.startAt - LiveRewindStoreBase.rewindStep);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(player.calls, isNot(contains('pausePlay')));

      final chip = tester.getSize(
        find
            .descendant(
              of: find.byTooltip('Back to live'),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      expect(chip.height, greaterThanOrEqualTo(48));
      expect(chip.width, greaterThanOrEqualTo(48));
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Back to live'), findsOneWidget);
      semantics.dispose();

      await tester.tap(find.byTooltip('Back to live'));
      await tester.pump();
      expect(rewind.mode, RewindMode.returning);
      final seeks = vod.seeks.length;
      await tester.tap(find.byTooltip('Rewind 10 seconds'));
      await tester.pump();
      expect(vod.seeks, hasLength(seeks));
      expect(
        find.descendant(
          of: find.byTooltip('Back to live'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await finish(tester);
    });

    testWidgets('rewound after the broadcast ended: still the recording', (
      tester,
    ) async {
      stubEligibleRewind(service);
      final player = FakePlayer(stream: fakeStream());
      final rewind = rewindStore();
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
        rewind: rewind,
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      await tester.pump(const Duration(milliseconds: 250));
      unawaited(rewind.rewind());
      await tester.pump();
      vods.single.status = VodPlaybackStatus.playing;
      player.stream = null;
      player.offlineChannel = fakeOfflineChannel;
      await tester.pump();

      expect(find.byType(VodSeekBar), findsOneWidget);
      expect(find.byTooltip('Back to live'), findsOneWidget);
      expect(find.text('Last stream'), findsNothing);
      await finish(tester);
    });

    Future<LiveRewindStore> rewoundOn(
      WidgetTester tester, {
      Size screen = const Size(360, 780),
      Size video = const Size(360, 202),
    }) async {
      stubEligibleRewind(service);
      final rewind = rewindStore();
      await pump(
        tester,
        FakePlayer(stream: fakeStream()),
        screen: screen,
        video: video,
        rewind: rewind,
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      unawaited(rewind.rewind());
      await tester.pump();
      vods.single.status = VodPlaybackStatus.playing;
      await tester.pump();
      return rewind;
    }

    Color glyphColor(WidgetTester tester, String tooltip) {
      final glyph = find.descendant(
        of: find.byTooltip(tooltip),
        matching: find.byWidgetPredicate(
          (widget) => widget is PlayerGlyph || widget is VideoGlyph,
        ),
      );
      return switch (tester.widget(glyph)) {
        final PlayerGlyph glyph => glyph.color,
        final VideoGlyph glyph => glyph.color,
        _ => throw StateError(tooltip),
      };
    }

    testWidgets('on the way back the controls look off, the chip keeps size', (
      tester,
    ) async {
      final rewind = await rewoundOn(tester);
      Size chip() => tester.getSize(
        find
            .descendant(
              of: find.byTooltip('Back to live'),
              matching: find.byType(Material),
            )
            .first,
      );
      final before = chip();
      for (final tip in [
        'Rewind 10 seconds',
        'Pause',
        'Skip ahead 10 seconds',
      ]) {
        expect(glyphColor(tester, tip).a, 1, reason: tip);
      }

      await tester.tap(find.byTooltip('Back to live'));
      await tester.pump();
      expect(rewind.mode, RewindMode.returning);

      expect(chip(), before);
      for (final tip in [
        'Rewind 10 seconds',
        'Pause',
        'Skip ahead 10 seconds',
      ]) {
        expect(glyphColor(tester, tip).a, closeTo(0.4, 0.01), reason: tip);
      }
      await tester.tap(find.byTooltip('Quality and settings'));
      await tester.pumpAndSettle();
      expect(find.byType(VodSettingsSheet), findsNothing);
      await finish(tester);
    });

    testWidgets('scrubbing fades the skips and play out from under the time', (
      tester,
    ) async {
      await rewoundOn(tester);
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.byTooltip('Pause'),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity;
      expect(opacity(), 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(VodSeekBar)),
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(opacity(), 0);

      await gesture.up();
      await tester.pump();
      expect(opacity(), 1);
      await finish(tester);
    });

    testWidgets('a small phone drops the name rather than cutting it', (
      tester,
    ) async {
      await tester.runAsync(loadInter);
      await rewoundOn(
        tester,
        screen: const Size(320, 700),
        video: const Size(320, 180),
      );

      expect(tester.takeException(), isNull);
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.text('Streamer'),
      )) {
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      await finish(tester);
    });

    testWidgets('the live edge ticking moves only the bar', (tester) async {
      final rewind = await rewoundOn(tester);
      final stack = find
          .descendant(
            of: find.byType(VideoOverlay),
            matching: find.byType(Stack),
          )
          .first;
      final overlay = tester.widget(stack);
      final edge = tester.widget<VodSeekBar>(find.byType(VodSeekBar)).duration;

      await tester.pump(const Duration(seconds: 2));

      expect(
        tester.widget<VodSeekBar>(find.byType(VodSeekBar)).duration,
        greaterThan(edge),
      );
      expect(tester.widget(stack), same(overlay));
      rewind.returnToLive();
      await finish(tester);
    });
  });

  group('live rewind settings', () {
    testWidgets('rewound, the settings act on the recording', (tester) async {
      final service = MockRewindVodService();
      stubEligibleRewind(service);
      final vods = <FakeRewindVod>[];
      final rewind = LiveRewindStore(
        live: FakeRewindLive(),
        vodService: service,
        createVod: (_, startAt) {
          final vod = FakeRewindVod(startAt);
          vods.add(vod);
          return vod;
        },
      );
      final settings = SettingsStore.fromJson({})..showLatency = false;
      final player = FakePlayer(settings: settings, stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
        rewind: rewind,
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      unawaited(rewind.rewind());
      await tester.pump();
      vods.single.status = VodPlaybackStatus.playing;
      await tester.pump();

      expect(find.byKey(VideoOverlay.latencySlotKey), findsOneWidget);
      await tester.tap(find.byTooltip('Quality and settings'));
      await tester.pumpAndSettle();
      expect(find.byType(VodSettingsSheet), findsOneWidget);
      await tester.tap(find.text('720p60').last);
      await tester.pumpAndSettle();
      expect(vods.single.picked.last, '720p60');
      expect(
        player.calls.where((call) => call.startsWith('quality ')),
        isEmpty,
      );
      rewind.dispose();
      await done(tester);
    });

    testWidgets('the recording\'s sheet closes when the recording goes', (
      tester,
    ) async {
      final service = MockRewindVodService();
      stubEligibleRewind(service);
      final vods = <FakeRewindVod>[];
      final rewind = LiveRewindStore(
        live: FakeRewindLive(),
        vodService: service,
        createVod: (_, startAt) {
          final vod = FakeRewindVod(startAt);
          vods.add(vod);
          return vod;
        },
      );
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
        rewind: rewind,
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      unawaited(rewind.rewind());
      await tester.pump();
      vods.single.status = VodPlaybackStatus.playing;
      await tester.pump();
      await tester.tap(find.byTooltip('Quality and settings'));
      await tester.pumpAndSettle();
      expect(find.byType(VodSettingsSheet), findsOneWidget);

      rewind.dropToLive();
      await tester.pumpAndSettle();

      expect(find.byType(VodSettingsSheet), findsNothing);
      expect(find.byType(VideoOverlay), findsOneWidget);
      rewind.dispose();
      await done(tester);
    });
  });

  group('phone landscape full screen', () {
    testWidgets('adds the chat overlay toggle and full screen', (tester) async {
      final settings = SettingsStore.fromJson({})
        ..fullScreen = true
        ..fullScreenChatOverlay = true;
      final player = FakePlayer(settings: settings, stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(844, 390),
        video: const Size(844, 390),
      );
      expect(tester.takeException(), isNull);
      for (final tip in [
        'Hide chat overlay',
        'Exit full screen',
        'Exit landscape mode',
        'Enter picture-in-picture',
        'Refresh',
        'Quality and settings',
      ]) {
        expect(find.byTooltip(tip), findsOneWidget, reason: tip);
      }
      // Only a tablet's side chat has its own hide control.
      expect(find.byTooltip('Hide chat'), findsNothing);

      await tester.tap(find.byTooltip('Hide chat overlay'));
      await tester.pump();
      expect(settings.fullScreenChatOverlay, isFalse);
      expect(find.byTooltip('Show chat overlay'), findsOneWidget);
      await done(tester);
    });
  });

  group('the category stays one double tap away in landscape', () {
    /// The category's text, and whether a double tap opens its streams.
    bool linked(WidgetTester tester, String text) {
      final detector = tester.widget<GestureDetector>(
        find
            .ancestor(
              of: find.text(text),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      return detector.onDoubleTap != null;
    }

    for (final (label, screen, video, fullScreen) in [
      (
        'phone beside its chat',
        const Size(844, 390),
        const Size(591, 390),
        false,
      ),
      ('phone full screen', const Size(844, 390), const Size(844, 390), true),
      (
        'tablet full screen',
        const Size(1280, 854),
        const Size(1280, 854),
        true,
      ),
      (
        'tablet beside its chat',
        const Size(1280, 854),
        const Size(880, 495),
        false,
      ),
    ]) {
      testWidgets(label, (tester) async {
        final settings = SettingsStore.fromJson({})..fullScreen = fullScreen;
        final player = FakePlayer(settings: settings, stream: fakeStream());
        await pump(tester, player, screen: screen, video: video);
        expect(tester.takeException(), isNull);
        expect(find.text('Dota 2'), findsOneWidget);
        expect(linked(tester, 'Dota 2'), isTrue);
        await done(tester);
      });
    }

    testWidgets('offline too', (tester) async {
      final player = FakePlayer(offline: fakeOfflineChannel);
      await pump(
        tester,
        player,
        screen: const Size(844, 390),
        video: const Size(844, 390),
      );
      expect(find.text('Dota 2'), findsOneWidget);
      expect(linked(tester, 'Dota 2'), isTrue);
      await done(tester);
    });

    testWidgets('not in portrait: the info under the video has it', (
      tester,
    ) async {
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(390, 844),
        video: const Size(390, 220),
      );
      expect(find.text('Dota 2'), findsNothing);
      await done(tester);
    });
  });

  group('tablet', () {
    testWidgets('beside the chat: the category, and "Hide chat"', (
      tester,
    ) async {
      final settings = SettingsStore.fromJson({})..fullScreen = false;
      final player = FakePlayer(settings: settings, stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(1280, 854),
        video: const Size(880, 495),
      );
      expect(tester.takeException(), isNull);
      // The category stands under the name; the title is below the video.
      expect(find.text('Dota 2'), findsOneWidget);
      expect(find.text('ON TEST DOTA 2 AVEC @befreesh'), findsNothing);

      await tester.tap(find.byTooltip('Hide chat'));
      await tester.pump();
      expect(settings.fullScreen, isTrue);
      expect(settings.fullScreenChatOverlay, isFalse);

      // And back to the side chat.
      await tester.tap(find.byTooltip('Show chat'));
      await tester.pump();
      expect(settings.fullScreen, isFalse);
      await done(tester);
    });

    testWidgets('beside the chat with no room for the info area: the title', (
      tester,
    ) async {
      final settings = SettingsStore.fromJson({})..fullScreen = false;
      final player = FakePlayer(settings: settings, stream: fakeStream());
      // The info area under the video has the title while it shows.
      await pump(
        tester,
        player,
        screen: const Size(1280, 600),
        video: const Size(704, 396),
        infoBelow: true,
      );
      expect(find.text('ON TEST DOTA 2 AVEC @befreesh'), findsNothing);

      // A narrower chat leaves it no room: the video takes the column and
      // its controls carry the title, with the category and the profile.
      await pump(
        tester,
        player,
        screen: const Size(1280, 600),
        video: const Size(1024, 600),
        infoBelow: false,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('ON TEST DOTA 2 AVEC @befreesh'), findsOneWidget);
      expect(find.text('Dota 2'), findsOneWidget);
      expect(find.byTooltip('Channel profile'), findsOneWidget);
      expect(find.byTooltip('Hide chat'), findsOneWidget);
      await done(tester);
    });

    testWidgets('in portrait the channel is under the video, not over it', (
      tester,
    ) async {
      final player = FakePlayer(stream: fakeStream());
      await pump(
        tester,
        player,
        screen: const Size(854, 1280),
        video: const Size(854, 480),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Channel profile'), findsNothing);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);
      await done(tester);
    });
  });

  testWidgets('the shown control glyphs draw no mask blur over the video', (
    tester,
  ) async {
    for (final (screen, video, fullScreen) in [
      (const Size(1280, 800), const Size(1280, 800), true),
      (const Size(1280, 800), const Size(880, 495), false),
      (const Size(390, 844), const Size(390, 220), false),
      (const Size(844, 390), const Size(844, 390), true),
      (const Size(844, 390), const Size(591, 390), false),
    ]) {
      final settings = SettingsStore.fromJson({})..fullScreen = fullScreen;
      final player = FakePlayer(settings: settings, stream: fakeStream());
      await pump(tester, player, screen: screen, video: video);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(ShaderMask), findsNothing);
      final overlay = tester.renderObject(find.byType(VideoOverlay));
      expect(overlay, paints..drawImageRect(), reason: '$screen');
      expect(overlay, paints..everything(noMaskBlur), reason: '$screen');
      await done(tester);
    }
  });
}
