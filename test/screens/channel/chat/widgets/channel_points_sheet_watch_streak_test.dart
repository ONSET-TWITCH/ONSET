import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/apis/twitch_watch_streak_service.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/watch_streak.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/chat/widgets/channel_points_sheet.dart';
import 'package:onset/screens/channel/chat/widgets/resub_share_card.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/services/hermes_client.dart';

import '../../../../helpers/chat_message_harness.dart';

class MockPointsService extends Mock implements TwitchPointsService {}

class MockHermesClient extends Mock implements HermesClient {}

class MockWatchStreakService extends Mock implements TwitchWatchStreakService {}

class MockViewerActions extends Mock implements TwitchViewerActionsService {}

void main() {
  late MockPointsService points;
  late MockWatchStreakService streaks;

  setUp(() {
    points = MockPointsService();
    streaks = MockWatchStreakService();
    when(
      () => points.fetchContext(
        userLogin: any(named: 'userLogin'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => const CommunityPointsContext(balance: 1200));
  });

  Future<ChannelEventsStore> pump(
    WidgetTester tester,
    WatchStreak? streak, {
    bool live = true,
    TwitchViewerActionsService? actions,
    ChatStore? chatStore,
  }) async {
    when(
      () => streaks.getWatchStreak(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => streak);
    final store = ChannelEventsStore(
      channelId: '42',
      channelLogin: 'streamer',
      channelName: 'Streamer',
      isChannelLive: () => live,
      client: MockHermesClient(),
      pointsService: points,
      watchStreakService: streaks,
      viewerActionsService: actions,
      tokenProvider: () async => 'tok',
    );
    await store.refreshPoints();
    await store.refreshWatchStreak();
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChannelPointsSheet(
            points: store.points,
            store: store,
            chatStore: chatStore,
          ),
        ),
      ),
    );
    return store;
  }

  testWidgets('the streak tops the panel, as on Twitch', (tester) async {
    await pump(
      tester,
      const WatchStreak(value: 4, threshold: 5, pointsBonus: 450),
    );

    expect(find.text('Your Watch Streak: 4'), findsOneWidget);
    expect(
      find.text('1 more stream to earn 450 bonus channel points'),
      findsOneWidget,
    );
    expect(find.text('4/5'), findsOneWidget);
    expect(
      find.text(
        'Twitch counts streaks. Watch each of the channel’s streams to keep '
        'yours going.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('may not count'), findsNothing);
  });

  testWidgets('a suspended streak on an offline channel', (tester) async {
    await pump(
      tester,
      const WatchStreak(value: 9, state: WatchStreakState.suspended),
      live: false,
    );

    expect(find.text('Watch Streak expiring'), findsOneWidget);
    expect(find.text('9/9'), findsNothing);
  });

  testWidgets('no streak, no card', (tester) async {
    await pump(tester, null);

    expect(find.textContaining('Watch Streak'), findsNothing);
    expect(find.textContaining('Twitch counts streaks'), findsNothing);
    expect(find.byKey(WatchStreakCard.helpKey), findsOneWidget);
  });

  testWidgets('no streak and no balance, no help either', (tester) async {
    when(
      () => points.fetchContext(
        userLogin: any(named: 'userLogin'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => CommunityPointsContext.empty);
    await pump(tester, null);

    expect(find.byKey(WatchStreakCard.helpKey), findsNothing);
  });

  testWidgets('an expiring streak counts down every second', (tester) async {
    await pump(
      tester,
      WatchStreak(
        value: 9,
        state: WatchStreakState.suspended,
        expiresAt: clock.now().add(const Duration(minutes: 1, seconds: 30)),
      ),
      live: false,
    );
    String subtitle() =>
        tester.widget<Text>(find.textContaining('to save your streak')).data!;

    final before = subtitle();
    await tester.pump(const Duration(seconds: 2));
    expect(subtitle(), isNot(before));
  });

  testWidgets('a milestone to share offers Share in chat, once', (
    tester,
  ) async {
    final actions = MockViewerActions();
    when(
      () => actions.shareWatchStreak(
        channelId: '42',
        milestoneId: 'm1',
        authToken: 'tok',
      ),
    ).thenAnswer((_) async => ViewerActionOutcome.done);
    await pump(
      tester,
      const WatchStreak(value: 5, milestoneId: 'm1', canShare: true),
      actions: actions,
    );

    await tester.tap(find.byKey(WatchStreakCard.shareKey));
    await tester.pumpAndSettle();
    expect(find.text('Your watch streak was shared in chat.'), findsOneWidget);
    expect(find.byKey(WatchStreakCard.shareKey), findsNothing);
  });

  testWidgets('a refused share says so and keeps the button', (tester) async {
    final actions = MockViewerActions();
    when(
      () => actions.shareWatchStreak(
        channelId: any(named: 'channelId'),
        milestoneId: any(named: 'milestoneId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => ViewerActionOutcome.integrityRefused);
    await pump(
      tester,
      const WatchStreak(value: 5, milestoneId: 'm1', canShare: true),
      actions: actions,
    );

    await tester.tap(find.byKey(WatchStreakCard.shareKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('anti-bot'), findsOneWidget);
    expect(find.byKey(WatchStreakCard.shareKey), findsOneWidget);
  });

  group('with the chat, sharing asks for a message', () {
    late MockViewerActions actions;
    late ChatStore chat;

    setUp(() {
      actions = MockViewerActions();
      chat = fakeChatStore();
      final assets = chat.assetsStore;
      when(() => assets.userEmoteSectionToEmotes).thenReturn({});
    });

    void answer(ViewerActionOutcome outcome) => when(
      () => actions.shareWatchStreak(
        channelId: '42',
        milestoneId: 'm1',
        authToken: 'tok',
      ),
    ).thenAnswer((_) async => outcome);

    Future<void> share(WidgetTester tester, String? message) async {
      await pump(
        tester,
        const WatchStreak(value: 5, milestoneId: 'm1', canShare: true),
        actions: actions,
        chatStore: chat,
      );
      await tester.tap(find.byKey(WatchStreakCard.shareKey));
      await tester.pumpAndSettle();
      expect(find.text('Share your watch streak in chat?'), findsOneWidget);
      if (message == null) {
        await tester.tapAt(Offset.zero);
      } else {
        await tester.enterText(
          find.byKey(ResubShareDialog.messageKey),
          message,
        );
        await tester.tap(find.byKey(ResubShareDialog.sendKey));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('the message follows the shared streak in chat', (
      tester,
    ) async {
      answer(ViewerActionOutcome.done);
      await share(tester, '  5 in a row  ');

      verify(
        () => actions.shareWatchStreak(
          channelId: '42',
          milestoneId: 'm1',
          authToken: 'tok',
        ),
      ).called(1);
      verify(() => chat.sendMessage('5 in a row')).called(1);
      expect(
        find.text('Your watch streak was shared in chat.'),
        findsOneWidget,
      );
    });

    testWidgets('no message, only the streak', (tester) async {
      answer(ViewerActionOutcome.done);
      await share(tester, '   ');

      verify(
        () => actions.shareWatchStreak(
          channelId: '42',
          milestoneId: 'm1',
          authToken: 'tok',
        ),
      ).called(1);
      verifyNever(() => chat.sendMessage(any()));
    });

    testWidgets('a refused share sends no message', (tester) async {
      answer(ViewerActionOutcome.integrityRefused);
      await share(tester, 'gg');

      verifyNever(() => chat.sendMessage(any()));
      expect(find.byKey(WatchStreakCard.shareKey), findsOneWidget);
    });

    testWidgets('cancelling shares nothing', (tester) async {
      answer(ViewerActionOutcome.done);
      await share(tester, null);

      verifyNever(
        () => actions.shareWatchStreak(
          channelId: any(named: 'channelId'),
          milestoneId: any(named: 'milestoneId'),
          authToken: any(named: 'authToken'),
        ),
      );
      verifyNever(() => chat.sendMessage(any()));
    });
  });

  testWidgets('nothing to share, no button', (tester) async {
    await pump(
      tester,
      const WatchStreak(value: 5, milestoneId: 'm1'),
      actions: MockViewerActions(),
    );
    expect(find.byKey(WatchStreakCard.shareKey), findsNothing);
  });

  testWidgets('the streak help opens on a tap and closes again', (
    tester,
  ) async {
    await pump(
      tester,
      const WatchStreak(value: 4, threshold: 5, pointsBonus: 450),
    );
    expect(find.byKey(WatchStreakCard.helpBodyKey), findsNothing);
    await tester.tap(find.byKey(WatchStreakCard.helpKey));
    await tester.pumpAndSettle();
    expect(find.byKey(WatchStreakCard.helpBodyKey), findsOneWidget);
    await tester.tap(find.byKey(WatchStreakCard.helpKey));
    await tester.pumpAndSettle();
    expect(find.byKey(WatchStreakCard.helpBodyKey), findsNothing);
  });
}
