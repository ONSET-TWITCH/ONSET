import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/multistream/multistream_screen.dart';
import 'package:onset/screens/multistream/stores/multistream_store.dart';
import 'package:onset/services/playback_focus.dart';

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

void main() {
  late Map<String, MockPlayer> players;
  late Future<List<StreamTwitch>> Function() followed;

  setUp(() {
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
        videoFor: (player) => ColoredBox(
          key: ValueKey(
            'video-${players.keys.firstWhere((k) => identical(players[k], player))}',
          ),
          color: Colors.black,
        ),
      ),
      size: size,
      locale: locale,
    );
    return store;
  }

  testWidgets('one stream fills the screen, with its sound', (tester) async {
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

  testWidgets('four streams fit the screen in two rows of two', (tester) async {
    final store = await pump(tester);
    for (final id in ['2', '3', '4']) {
      store.add(stream(id));
    }
    await tester.pump();

    final first = tester.getRect(find.byKey(const ValueKey('video-1')));
    final second = tester.getRect(find.byKey(const ValueKey('video-2')));
    final third = tester.getRect(find.byKey(const ValueKey('video-3')));
    expect(second.top, first.top);
    expect(third.top, greaterThan(first.top));
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Add a stream'), findsNothing);
  });

  testWidgets('two streams sit side by side in landscape', (tester) async {
    final store = await pump(tester, size: const Size(844, 390));
    store.add(stream('2'));
    await tester.pump();

    final first = tester.getRect(find.byKey(const ValueKey('video-1')));
    final second = tester.getRect(find.byKey(const ValueKey('video-2')));
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.left));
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
}
