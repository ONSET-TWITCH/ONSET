import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/player_media.dart';
import 'package:onset/screens/vod/vod_overlay.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/screens/vod/widgets/vod_seek_bar.dart';
import 'package:onset/services/screen_levels.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_vod_controller.dart';

final _vod = Vod(
  id: '1000000001',
  title: 'Morning stream',
  lengthSeconds: 3600,
  createdAt: DateTime.utc(2026, 10, 12),
  viewCount: 5,
  ownerId: '42',
  ownerLogin: '',
  ownerDisplayName: 'Streamer',
);

String _clipLink(Duration _) => 'https://clips.twitch.tv/Slug';

void main() {
  late FakeVodController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    controller = FakeVodController();
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1600, 900),
    VoidCallback? onCycleChatMode,
    SettingsStore? settings,
    bool isLandscape = false,
    PlayerMedia? media,
    bool skipButtons = true,
    bool? looping,
    VoidCallback? onToggleLoop,
    bool lockable = false,
    ScreenLevels? levels,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: size.width,
            height: size.height,
            child: VodOverlay(
              controller: controller,
              media: media ?? PlayerMedia.vod(_vod, L10n.english),
              settings: settings ?? SettingsStore.fromJson({}),
              skipButtons: skipButtons,
              looping: looping,
              onToggleLoop: onToggleLoop,
              onCycleChatMode: onCycleChatMode,
              isLandscape: isLandscape,
              lockable: lockable,
              levels: levels,
            ),
          ),
        ),
      ),
    );
  }

  test('share links carry the time in the Twitch format', () {
    expect(
      vodShareLink(_vod, const Duration(hours: 1, minutes: 2, seconds: 3)),
      'https://www.twitch.tv/videos/1000000001?t=1h2m3s',
    );
    expect(
      vodShareLink(_vod, Duration.zero),
      'https://www.twitch.tv/videos/1000000001',
    );
  });

  test('playback rates read like the official app', () {
    expect(formatPlaybackRate(1.25, L10n.english), '1.25×');
    expect(formatPlaybackRate(1.5, L10n.english), '1.5×');
    expect(formatPlaybackRate(2, L10n.english), '2×');
    expect(formatPlaybackRate(0.75, L10n.english), '0.75×');
    // French writes its decimal comma and a no-break space.
    final french = lookupAppLocalizations(const Locale('fr'));
    expect(formatPlaybackRate(1.25, french), '1,25\u00a0×');
    expect(formatPlaybackRate(2, french), '2\u00a0×');
  });

  testWidgets('shows the title and the elapsed time', (tester) async {
    await pump(tester);

    expect(find.text('Morning stream'), findsOneWidget);
    expect(find.text('10:00 / 1:00:00'), findsOneWidget);
  });

  testWidgets('centre buttons play and skip', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Play'));
    await tester.tap(find.byTooltip('Rewind 10 seconds'));
    await tester.tap(find.byTooltip('Skip ahead 10 seconds'));

    expect(controller.calls, ['togglePlay', 'seekBy -10', 'seekBy 10']);
  });

  testWidgets('ended shows a replay button', (tester) async {
    controller.status = VodPlaybackStatus.ended;
    await pump(tester);

    expect(find.byTooltip('Replay'), findsOneWidget);
  });

  group('landscape swipes', () {
    testWidgets('up and down on the sides set the levels, nothing else moves', (
      tester,
    ) async {
      const channel = MethodChannel('onset/screen-levels');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'get') calls.add(call.method);
        return {'volume': 0.5, 'brightness': 0.5};
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final levels = ScreenLevels();
      addTearDown(levels.dispose);
      controller.overlayVisible = false;
      await pump(tester, isLandscape: true, levels: levels);
      await tester.pump();

      await tester.dragFrom(const Offset(1400, 600), const Offset(0, -150));
      await tester.pump();
      expect(calls.toSet(), {'setVolume'});
      calls.clear();
      await tester.dragFrom(const Offset(200, 300), const Offset(0, 150));
      await tester.pump();
      expect(calls.toSet(), {'setBrightness'});
      calls.clear();
      await tester.dragFrom(const Offset(800, 300), const Offset(0, 150));
      await tester.dragFrom(const Offset(800, 300), const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(controller.calls, isEmpty);
    });

    testWidgets('the double tap, the hold and the seek bar still work', (
      tester,
    ) async {
      final levels = ScreenLevels();
      addTearDown(levels.dispose);
      controller.status = VodPlaybackStatus.playing;
      await pump(tester, isLandscape: true, levels: levels);
      await tester.pump();

      await tester.tapAt(const Offset(100, 450));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(100, 450));
      await tester.pump();
      expect(controller.calls, contains('seekBy -10'));
      await tester.pump(const Duration(seconds: 1));

      final finger = await tester.startGesture(const Offset(100, 450));
      await tester.pump(const Duration(milliseconds: 600));
      expect(controller.calls, contains('rate 2.0'));
      await finger.up();
      await tester.pump();
      expect(controller.playbackRate, 1);

      controller.calls.clear();
      await tester.drag(find.byType(VodSeekBar), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(controller.calls, ['showOverlay', startsWith('seekTo')]);
    });
  });

  testWidgets('double tap on the sides skips with a badge', (tester) async {
    controller.overlayVisible = false;
    await pump(tester);

    await tester.tapAt(const Offset(100, 450));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(100, 450));
    await tester.pump();
    expect(controller.calls, contains('seekBy -10'));
    expect(find.text('−10 s'), findsOneWidget);

    await tester.tapAt(const Offset(1500, 450));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(1500, 450));
    await tester.pump();
    expect(controller.calls, contains('seekBy 10'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('+10 s'), findsNothing);
  });

  group('other media (clips)', () {
    const clipMedia = PlayerMedia(
      title: 'breakup advice',
      ownerId: '1',
      ownerLogin: 'xqc',
      ownerDisplayName: 'xQc',
      shareLabel: 'Copy clip link',
      shareLink: _clipLink,
    );

    testWidgets('without skip buttons, a side double tap plays/pauses', (
      tester,
    ) async {
      controller.overlayVisible = false;
      await pump(tester, media: clipMedia, skipButtons: false);

      expect(find.text('breakup advice'), findsOneWidget);
      expect(find.byTooltip('Rewind 10 seconds'), findsNothing);
      expect(find.byTooltip('Skip ahead 10 seconds'), findsNothing);

      await tester.tapAt(const Offset(100, 450));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(100, 450));
      await tester.pump();
      expect(controller.calls, isNot(contains('seekBy -10')));
      expect(controller.calls, contains('togglePlay'));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the loop button shows its state and toggles', (tester) async {
      var toggles = 0;
      await pump(
        tester,
        media: clipMedia,
        skipButtons: false,
        looping: false,
        onToggleLoop: () => toggles++,
      );

      await tester.tap(find.byTooltip('Loop'));
      expect(toggles, 1);

      await pump(
        tester,
        media: clipMedia,
        skipButtons: false,
        looping: true,
        onToggleLoop: () {},
      );
      expect(find.byTooltip('Stop looping'), findsOneWidget);
    });

    testWidgets('a VOD has no loop button', (tester) async {
      await pump(tester);
      expect(find.byTooltip('Loop'), findsNothing);
    });

    testWidgets('settings copy the media link', (tester) async {
      final clipboard = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, media: clipMedia, skipButtons: false);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Copy clip link'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Copy clip link'));
      await tester.pumpAndSettle();

      expect(clipboard, ['https://clips.twitch.tv/Slug']);
    });
  });

  testWidgets('a single tap goes to the controller', (tester) async {
    controller.overlayVisible = false;
    await pump(tester);

    await tester.tapAt(const Offset(800, 450));
    await tester.pump(const Duration(milliseconds: 400));

    expect(controller.calls, ['tap']);
  });

  testWidgets('the speed chip appears off 1x', (tester) async {
    await pump(tester);
    expect(find.text('1.5×'), findsNothing);

    controller.setPlaybackRate(1.5);
    await tester.pump();

    expect(find.text('1.5×'), findsOneWidget);
  });

  testWidgets('settings set speed and quality and copy the link', (
    tester,
  ) async {
    final clipboard = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    await pump(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('1.25×'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('1.25×'));
    await tester.pumpAndSettle();
    expect(controller.calls, contains('rate 1.25'));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('720p60'));
    await tester.pumpAndSettle();
    expect(controller.calls, contains('quality 720p60'));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Copy link at current time'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Copy link at current time'));
    await tester.pumpAndSettle();
    expect(clipboard, ['https://www.twitch.tv/videos/1000000001?t=10m0s']);
  });

  group('go to time', () {
    Future<void> openDialog(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Go to time'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Go to time'));
      await tester.pumpAndSettle();
    }

    testWidgets('jumps to the typed time', (tester) async {
      await pump(tester);
      await openDialog(tester);
      await tester.enterText(find.byType(TextField), '0:12:34');
      await tester.pump();
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(controller.calls, contains('seekTo 754'));
      expect(find.text('Go to time'), findsNothing);
    });

    testWidgets('refuses a time past the end or unreadable', (tester) async {
      await pump(tester);
      await openDialog(tester);
      await tester.enterText(find.byType(TextField), '2:00:00');
      await tester.pump();
      expect(
        find.text('Enter a time between 0:00 and 1:00:00.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Go'));
      await tester.pump();
      expect(controller.calls.where((c) => c.startsWith('seekTo')), isEmpty);
      await tester.enterText(find.byType(TextField), 'soon');
      await tester.pump();
      expect(
        find.text('Enter a time between 0:00 and 1:00:00.'),
        findsOneWidget,
      );
    });

    testWidgets('clips have no go to time', (tester) async {
      await pump(
        tester,
        media: const PlayerMedia(
          title: 'clip',
          ownerId: '42',
          ownerLogin: 'streamer',
          ownerDisplayName: 'Streamer',
          shareLabel: 'Copy link',
          shareLink: _clipLink,
        ),
      );
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Go to time', skipOffstage: false), findsNothing);
    });
  });

  group('small screens', () {
    const phone = Size(360, 203);

    testWidgets('a long video at 1.5x fits a 360 wide player', (tester) async {
      controller
        ..duration = const Duration(hours: 4)
        ..position = const Duration(hours: 1, minutes: 23, seconds: 45);
      controller.setPlaybackRate(1.5);
      await pump(tester, size: phone);

      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Full screen'), findsOneWidget);
    });

    testWidgets('the play button is not covered by the seek bar', (
      tester,
    ) async {
      await pump(tester, size: phone);
      final play = tester.getRect(find.byTooltip('Play'));

      await tester.tapAt(play.bottomCenter - const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tapAt(play.topCenter + const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 400));

      expect(controller.calls, ['togglePlay', 'togglePlay']);
    });

    testWidgets('a tap on the gradient band reaches the video', (tester) async {
      await pump(tester, size: phone);

      // The top band, right of the title, where no button is.
      await tester.tapAt(const Offset(250, 30));
      await tester.pump(const Duration(milliseconds: 400));

      expect(controller.calls, contains('tap'));
    });
  });

  testWidgets('in landscape the middle double tap cycles the chat mode', (
    tester,
  ) async {
    var cycles = 0;
    controller.overlayVisible = false;
    await pump(tester, onCycleChatMode: () => cycles++);

    // The middle third, above the centre buttons.
    await tester.tapAt(const Offset(800, 250));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(800, 250));
    await tester.pump();

    expect(cycles, 1);
    expect(controller.calls, isNot(contains('togglePlay')));
    await tester.pump(const Duration(seconds: 1));
  });

  group('control sizes', () {
    final archive = Vod(
      id: '1000000001',
      title: 'Morning stream',
      lengthSeconds: 3600,
      createdAt: DateTime.utc(2026, 10, 12),
      viewCount: 5,
      ownerId: '42',
      ownerLogin: '',
      ownerDisplayName: 'Streamer',
      type: VodType.archive,
    );

    testWidgets('a tablet player names the kind of video', (tester) async {
      await pump(
        tester,
        size: const Size(1280, 720),
        media: PlayerMedia.vod(archive, L10n.english),
      );

      expect(find.text('Past broadcast'), findsOneWidget);
      // A tablet: a 68 dp play disc.
      expect(tester.getSize(find.byTooltip('Play')).width, 68);
    });

    testWidgets('a phone player keeps the 56 dp disc, no kind pill', (
      tester,
    ) async {
      await pump(
        tester,
        size: const Size(390, 219),
        media: PlayerMedia.vod(archive, L10n.english),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Past broadcast'), findsNothing);
      expect(tester.getSize(find.byTooltip('Play')).width, 56);
      expect(tester.getSize(find.byTooltip('Rewind 10 seconds')).width, 44);
    });

    testWidgets('a short player shrinks the centre', (tester) async {
      await pump(tester, size: const Size(320, 180));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byTooltip('Play')).width, 40);
    });

    testWidgets('a 160 dp player keeps play clear of the seek bar', (
      tester,
    ) async {
      await pump(tester, size: const Size(320, 160));
      final play = tester.getRect(find.byTooltip('Play'));

      await tester.tapAt(play.bottomCenter - const Offset(0, 2));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tapAt(play.topCenter + const Offset(0, 2));
      await tester.pump(const Duration(milliseconds: 400));

      expect(controller.calls, ['togglePlay', 'togglePlay']);
    });

    testWidgets('in landscape the button shows the way out', (tester) async {
      await pump(tester, isLandscape: true);

      final glyph = tester.widget<VideoGlyph>(
        find.descendant(
          of: find.byTooltip('Exit full screen'),
          matching: find.byType(VideoGlyph),
        ),
      );
      expect(glyph.kind, VideoGlyphKind.exitFullscreen);
    });

    testWidgets('the skip badge only fades under reduce motion', (
      tester,
    ) async {
      controller.overlayVisible = false;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester);

      await tester.tapAt(const Offset(100, 450));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(100, 450));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      final scales = tester
          .widgetList<Transform>(
            find.ancestor(
              of: find.text('−10 s'),
              matching: find.byType(Transform),
            ),
          )
          .map((t) => t.transform.getMaxScaleOnAxis());
      expect(scales, everyElement(1.0));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the sheet shows the time the link carries', (tester) async {
      await pump(tester);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Normal'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('?t=10m0s'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('?t=10m0s'), findsOneWidget);
    });
  });

  group('hold for double speed', () {
    testWidgets('holding the video plays at 2× until released', (tester) async {
      controller.status = VodPlaybackStatus.playing;
      controller.setPlaybackRate(1.5);
      await pump(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(VodOverlay)) + const Offset(0, -150),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expect(controller.playbackRate, 2.0);
      expect(find.byKey(const ValueKey('hold-speed-badge')), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.playbackRate, 1.5);
      expect(find.byKey(const ValueKey('hold-speed-badge')), findsNothing);
    });

    testWidgets('holding a paused video changes nothing', (tester) async {
      await pump(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(VodOverlay)) + const Offset(0, -150),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.calls.where((c) => c.startsWith('rate')), isEmpty);
    });
  });

  group('screen lock', () {
    testWidgets('only a lockable player offers the lock', (tester) async {
      await pump(tester);
      expect(find.byTooltip('Lock screen'), findsNothing);
      await pump(tester, lockable: true);
      expect(find.byTooltip('Lock screen'), findsOneWidget);
    });

    testWidgets('locking hides the controls and ignores taps until unlocked', (
      tester,
    ) async {
      await pump(tester, lockable: true);
      await tester.tap(find.byTooltip('Lock screen'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Settings'), findsNothing);
      controller.calls.clear();

      await tester.tapAt(tester.getCenter(find.byType(VodOverlay)));
      await tester.pumpAndSettle();
      expect(controller.calls, isNot(contains('tap')));
      expect(find.byTooltip('Unlock screen'), findsOneWidget);

      await tester.tap(find.byTooltip('Unlock screen'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Settings'), findsOneWidget);
      expect(find.byTooltip('Unlock screen'), findsNothing);
    });

    testWidgets('a held lock does not speed the video up', (tester) async {
      controller.status = VodPlaybackStatus.playing;
      await pump(tester, lockable: true);
      await tester.tap(find.byTooltip('Lock screen'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(VodOverlay)) + const Offset(0, -150),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pump(const Duration(seconds: 5));
      expect(controller.playbackRate, 1.0);
    });
  });
}
