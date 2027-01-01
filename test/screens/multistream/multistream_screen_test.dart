import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/multistream/multistream_screen.dart';
import 'package:onset/screens/multistream/stores/multistream_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/playback_focus.dart';
import 'package:onset/widgets/new_feature_pill.dart';
import 'package:provider/provider.dart';

import '../../helpers/l10n.dart';

class MockPlayer extends Mock implements IvsVideoStore {}

StreamTwitch stream(String id) => StreamTwitch(
  id,
  'login$id',
  'Name$id',
  '1',
  'Game$id',
  'Title',
  10,
  '',
  '',
);

class _Video extends StatefulWidget {
  const _Video({super.key});

  static var created = 0;

  @override
  State<_Video> createState() => _VideoState();
}

class _VideoState extends State<_Video> {
  @override
  void initState() {
    super.initState();
    _Video.created++;
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.black);
}

const _phone = Size(390, 844);
const _phoneOnItsSide = Size(844, 390);
const _tablet = Size(800, 1280);
const _tabletOnItsSide = Size(1280, 800);

void main() {
  late Map<String, MockPlayer> players;
  late Future<List<StreamTwitch>> Function() followed;

  setUp(() {
    _Video.created = 0;
    players = {};
    followed = () async => [stream('1'), stream('2'), stream('3')];
  });

  Future<MultistreamStore> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    final store = MultistreamStore(
      focus: PlaybackFocus(),
      createPlayer: (stream) {
        final player = MockPlayer();
        when(() => player.paused).thenReturn(false);
        when(player.handleAppBackground).thenAnswer((_) async {});
        players[stream.userId] = player;
        return player;
      },
    )..add(stream('1'));
    await pumpLocalized(
      tester,
      MultistreamScreen(
        store: store,
        loadFollowed: () => followed(),
        videoFor: (player) => _Video(
          key: ValueKey(
            'video-${players.keys.firstWhere((k) => identical(players[k], player))}',
          ),
        ),
      ),
      size: size,
      locale: locale,
    );
    return store;
  }

  Rect video(WidgetTester tester, String id) =>
      tester.getRect(find.byKey(ValueKey('video-$id')));

  List<String> platformCalls(WidgetTester tester) {
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'SystemChrome.setEnabledSystemUIMode':
          calls.add('bars hidden');
        case 'SystemChrome.setEnabledSystemUIOverlays':
          calls.add('bars shown');
        case 'SystemChrome.setPreferredOrientations':
          calls.add('turn ${call.arguments}');
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return calls;
  }

  double opacityAbove(WidgetTester tester, Finder finder) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)).first,
      )
      .opacity;

  testWidgets('one stream shows, with its sound', (tester) async {
    await pump(tester);

    expect(find.text('Multistream'), findsOneWidget);
    expect(find.byKey(const ValueKey('video-1')), findsOneWidget);
    expect(find.text('Name1'), findsOneWidget);
    expect(find.bySemanticsLabel('Name1, with sound'), findsOneWidget);
  });

  testWidgets('adding one of the followed live channels', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Add a stream'));
    await tester.pumpAndSettle();
    expect(find.text('Name1'), findsOneWidget);
    await tester.tap(find.text('Name2'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('video-2')), findsOneWidget);
    expect(find.bySemanticsLabel('Listen to Name2'), findsOneWidget);
  });

  testWidgets('tapping a silent stream gives it the sound', (tester) async {
    final store = await pump(tester);
    store.add(stream('2'));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('video-2')));
    await tester.pump();

    expect(store.audible, 1);
    expect(find.bySemanticsLabel('Name2, with sound'), findsOneWidget);
  });

  testWidgets('a stream can be removed', (tester) async {
    final store = await pump(tester);
    store.add(stream('2'));
    await tester.pump();

    await tester.tap(find.byTooltip('Remove Name2'));
    await tester.pump();

    expect(store.tiles, hasLength(1));
    expect(find.byKey(const ValueKey('video-2')), findsNothing);
  });

  testWidgets('four streams stack on an upright phone', (tester) async {
    final store = await pump(tester);
    for (final id in ['2', '3', '4']) {
      store.add(stream(id));
    }
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byKey(const ValueKey('video-1')));
    final second = tester.getRect(find.byKey(const ValueKey('video-2')));
    final third = tester.getRect(find.byKey(const ValueKey('video-3')));
    expect(second.top, first.bottom + 2);
    expect(third.left, first.left);
    expect(first.width, greaterThan(300));
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Add a stream'), findsNothing);
  });

  testWidgets('two streams sit side by side in landscape', (tester) async {
    final store = await pump(tester, size: const Size(844, 390));
    store.add(stream('2'));
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byKey(const ValueKey('video-1')));
    final second = tester.getRect(find.byKey(const ValueKey('video-2')));
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.left));
    expect(tester.takeException(), isNull);
  });

  for (final (name, size) in [
    ('phone', _phone),
    ('phone on its side', _phoneOnItsSide),
    ('tablet', _tablet),
    ('tablet on its side', _tabletOnItsSide),
  ]) {
    for (final locale in [en, fr]) {
      testWidgets('$name, $locale: one to four streams, all sizes', (
        tester,
      ) async {
        final store = await pump(tester, size: size, locale: locale);
        expect(tester.takeException(), isNull);
        for (final id in ['2', '3', '4']) {
          store.add(stream(id));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final enlarge = find.byIcon(Icons.view_sidebar_rounded);
          if (enlarge.evaluate().isEmpty) continue;
          await tester.tap(enlarge);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byIcon(Icons.grid_view_rounded));
          await tester.pumpAndSettle();
        }
        expect(_Video.created, 4);
      });
    }
  }

  testWidgets('alone, a stream leaves room to add another', (tester) async {
    await pump(tester, size: _phoneOnItsSide);

    final add = find.text('Add a stream');
    expect(add, findsOneWidget);
    expect(video(tester, '1').width, greaterThan(500));
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name2'));
    await tester.pumpAndSettle();

    expect(find.text('Add a stream'), findsNothing);
    expect(find.byKey(const ValueKey('video-2')), findsOneWidget);
  });

  testWidgets('the stream with sound can be the large one', (tester) async {
    final store = await pump(tester, size: _tabletOnItsSide);
    store
      ..add(stream('2'))
      ..add(stream('3'));
    await tester.pumpAndSettle();
    expect(video(tester, '1').width, video(tester, '2').width);

    await tester.tap(find.byTooltip('Enlarge the stream with sound'));
    await tester.pumpAndSettle();
    final large = video(tester, '1').width;
    expect(large, greaterThan(video(tester, '2').width * 1.9));

    await tester.tap(find.byKey(const ValueKey('video-2')));
    await tester.pumpAndSettle();
    expect(store.audible, 1);
    expect(video(tester, '2').width, large);
    expect(video(tester, '1').width, lessThan(large / 1.9));
    expect(_Video.created, 3);

    await tester.tap(find.byTooltip('Same size for all'));
    await tester.pumpAndSettle();
    expect(video(tester, '1').width, video(tester, '2').width);
  });

  testWidgets('no system bars on a screen on its side, back when leaving', (
    tester,
  ) async {
    final calls = platformCalls(tester);

    await pump(tester, size: _phoneOnItsSide);
    expect(calls, ['bars hidden']);
    expect(find.text('Multistream'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    expect(calls, ['bars hidden', 'bars shown']);
  });

  testWidgets('the buttons fade out, and a tap brings them back', (
    tester,
  ) async {
    final store = await pump(tester, size: _phoneOnItsSide);
    store.add(stream('2'));
    await tester.pumpAndSettle();
    final remove = find.byTooltip('Remove Name1');
    final back = find.byType(BackButton);
    expect(opacityAbove(tester, remove), 1);
    expect(opacityAbove(tester, back), 1);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(opacityAbove(tester, remove), 0);
    expect(opacityAbove(tester, back), 0);
    expect(opacityAbove(tester, find.text('Name1')), 0);

    await tester.tapAt(tester.getCenter(remove));
    await tester.pumpAndSettle();
    expect(store.tiles, hasLength(2));
    expect(opacityAbove(tester, remove), 1);

    await tester.tapAt(video(tester, '1').center);
    await tester.pumpAndSettle();
    expect(opacityAbove(tester, remove), 0);
  });

  testWidgets('an upright screen always keeps its bar', (tester) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(opacityAbove(tester, find.byType(BackButton)), 1);
    expect(find.byTooltip('Add a stream'), findsOneWidget);
  });

  testWidgets('a screen reader keeps every button', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, size: _phoneOnItsSide);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(opacityAbove(tester, find.byTooltip('Remove Name1')), 1);
    expect(opacityAbove(tester, find.byType(BackButton)), 1);
  });

  for (final (system, features) in const [
    ('Android', FakeAccessibilityFeatures(disableAnimations: true)),
    ('iOS', FakeAccessibilityFeatures(reduceMotion: true)),
  ]) {
    testWidgets('no movement when $system asks for none', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final store = await pump(tester, size: _tabletOnItsSide);
      store.add(stream('2'));
      await tester.pump();
      await tester.pump();

      expect(video(tester, '1').width, video(tester, '2').width);
    });
  }

  testWidgets('with no stream left, the way out stays', (tester) async {
    await pump(tester, size: _phoneOnItsSide);
    await tester.tap(find.byTooltip('Remove Name1'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(opacityAbove(tester, find.byType(BackButton)), 1);
    expect(find.text('Add a stream'), findsOneWidget);
  });

  testWidgets('a tap beside the streams brings the buttons back', (
    tester,
  ) async {
    final store = await pump(tester, size: _phoneOnItsSide);
    store.add(stream('2'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(opacityAbove(tester, find.byType(BackButton)), 0);

    await tester.tapAt(const Offset(20, 380));
    await tester.pumpAndSettle();

    expect(opacityAbove(tester, find.byType(BackButton)), 1);
    expect(store.audible, 0);
  });

  testWidgets('removing a stream keeps the buttons for the next one', (
    tester,
  ) async {
    final store = await pump(tester, size: _phoneOnItsSide);
    store
      ..add(stream('2'))
      ..add(stream('3'));
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('Remove Name3'));
    await tester.pump(const Duration(seconds: 3));

    expect(opacityAbove(tester, find.byTooltip('Remove Name2')), 1);
  });

  testWidgets('turning the device keeps the players and the large one', (
    tester,
  ) async {
    final calls = platformCalls(tester);
    final store = await pump(tester, size: _tabletOnItsSide);
    store
      ..add(stream('2'))
      ..add(stream('3'))
      ..add(stream('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Enlarge the stream with sound'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = _tablet;
    await tester.pumpAndSettle();
    expect(find.text('Multistream'), findsOneWidget);
    expect(
      video(tester, '1').width,
      greaterThan(video(tester, '2').width * 1.4),
    );

    tester.view.physicalSize = _tabletOnItsSide;
    await tester.pumpAndSettle();
    expect(calls.where((call) => call.startsWith('bars')), [
      'bars hidden',
      'bars shown',
      'bars hidden',
    ]);
    expect(_Video.created, 4);
  });

  testWidgets('the rotate button works without automatic rotation', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMessageHandler('onset/orientation', (_) async => null)
      ..setMockMethodCallHandler(
        const MethodChannel('native_device_orientation'),
        (call) async => 'PortraitUp',
      )
      ..setMockMethodCallHandler(
        const MethodChannel('native_device_orientation_events'),
        (call) async => null,
      );
    addTearDown(() {
      messenger
        ..setMockMessageHandler('onset/orientation', null)
        ..setMockMessageHandler('native_device_orientation', null)
        ..setMockMessageHandler('native_device_orientation_events', null);
    });
    final calls = platformCalls(tester);
    await pump(tester);
    await tester.tap(find.byTooltip('Enter landscape mode'));
    await tester.pump();
    expect(calls.last, 'turn [DeviceOrientation.landscapeLeft]');

    tester.view.physicalSize = _phoneOnItsSide;
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Exit landscape mode'));
    await tester.pump();
    expect(calls.skip(calls.length - 2), [
      'turn [DeviceOrientation.portraitUp]',
      'turn []',
    ]);
  });

  testWidgets('in the floating window, only the stream with sound shows', (
    tester,
  ) async {
    final store = await pump(tester, size: _phoneOnItsSide);
    store.add(stream('2'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(240, 135);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(video(tester, '1').width, greaterThan(230));
    expect(find.byKey(const ValueKey('video-2')), findsNothing);
    expect(opacityAbove(tester, find.byType(BackButton)), 0);

    store.remove(1);
    await tester.pumpAndSettle();
    expect(find.text('Add a stream'), findsNothing);

    tester.view.physicalSize = _phoneOnItsSide;
    await tester.pumpAndSettle();
    expect(find.text('Add a stream'), findsOneWidget);
    expect(_Video.created, 2);
  });

  testWidgets('large text and long names fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = await pump(tester, size: const Size(640, 360), locale: fr);
    expect(tester.takeException(), isNull);
    store
      ..add(stream('_with_quite_a_very_long_display_name'))
      ..add(stream('3'))
      ..add(stream('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Agrandir le live que vous écoutez'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('no followed channel live, it says so', (tester) async {
    followed = () async => [stream('1')];
    await pump(tester);

    await tester.tap(find.byTooltip('Add a stream'));
    await tester.pumpAndSettle();

    expect(
      find.text('None of the channels you follow are live right now.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed load says so', (tester) async {
    followed = () async => throw Exception('offline');
    await pump(tester);

    await tester.tap(find.byTooltip('Add a stream'));
    await tester.pumpAndSettle();

    expect(find.text('Couldn’t load the channels you follow.'), findsOneWidget);
  });

  testWidgets('in French', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    expect(find.text('Multi-live'), findsOneWidget);
    expect(find.byTooltip('Ajouter un live'), findsOneWidget);
  });

  testWidgets('the tip shows once, with a second stream', (tester) async {
    final settings = SettingsStore.fromJson({});
    final store = MultistreamStore(
      focus: PlaybackFocus(),
      createPlayer: (_) {
        final player = MockPlayer();
        when(() => player.paused).thenReturn(false);
        when(player.handleAppBackground).thenAnswer((_) async {});
        return player;
      },
    )..add(stream('1'));
    await pumpLocalized(
      tester,
      Provider<SettingsStore>.value(
        value: settings,
        child: MultistreamScreen(
          store: store,
          loadFollowed: () async => const [],
          videoFor: (_) => const SizedBox.expand(),
        ),
      ),
      locale: const Locale('en'),
    );
    const tip = 'Tap a stream to hear it';
    expect(find.text(tip), findsNothing);

    store.add(stream('2'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(tip), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    expect(find.text(tip), findsNothing);
    expect(settings.isNewFeature(NewFeature.multistreamListen.name), isFalse);
  });
}
