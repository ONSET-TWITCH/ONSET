import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show ObservableList;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/apis/twitch_watch_streak_service.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/emotes.dart';
import 'package:onset/models/resub_notification.dart';
import 'package:onset/screens/channel/chat/emote_menu/emote_menu_section.dart';
import 'package:onset/screens/channel/chat/stores/chat_assets_store.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/chat/widgets/resub_share_card.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/hermes_client.dart';
import 'package:onset/widgets/motion/rolling_number.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/chat_store_harness.dart';
import '../../../../helpers/l10n.dart';

class MockPointsService extends Mock implements TwitchPointsService {}

class MockHermesClient extends Mock implements HermesClient {}

class MockWatchStreakService extends Mock implements TwitchWatchStreakService {}

class MockViewerActions extends Mock implements TwitchViewerActionsService {}

class MockCommunity extends Mock implements TwitchCommunityService {}

const _kappa = Emote(
  name: 'Kappa',
  zeroWidth: false,
  url: 'https://static-cdn.jtvnw.net/emoticons/v2/25/3.0',
  type: EmoteType.twitchGlobal,
);

void main() {
  late MockPointsService points;
  late MockWatchStreakService streaks;
  late MockViewerActions actions;
  late MockCommunity community;
  late SettingsStore settings;

  setUp(() {
    points = MockPointsService();
    streaks = MockWatchStreakService();
    actions = MockViewerActions();
    community = MockCommunity();
    settings = SettingsStore.fromJson({});
    when(
      () => points.fetchContext(
        userLogin: any(named: 'userLogin'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => const CommunityPointsContext(balance: 1200));
    when(
      () => streaks.getWatchStreak(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => actions.shareResub(
        channelLogin: any(named: 'channelLogin'),
        tokenId: any(named: 'tokenId'),
        message: any(named: 'message'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => ViewerActionOutcome.done);
  });

  Future<ChannelEventsStore> events(
    WidgetTester tester,
    ResubNotification? resub,
  ) async {
    when(
      () => community.getResubNotification(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => resub);
    final store = ChannelEventsStore(
      channelId: '12345',
      channelLogin: 'streamer',
      channelName: 'Streamer',
      client: MockHermesClient(),
      pointsService: points,
      watchStreakService: streaks,
      viewerActionsService: actions,
      communityService: community,
      tokenProvider: () async => 'tok',
    );
    await store.refreshWatchStreak();
    await tester.runAsync(pumpEventQueue);
    return store;
  }

  ChatStore newChat() => createTestChatStore(
    settings: settings
      ..showRecentMessages = false
      ..autoSyncChatDelay = false
      ..chatDelay = 0,
    sockets: [],
  );

  ChatStore chatWithEmotes() {
    final chatStore = newChat();
    when(() => chatStore.assetsStore.userEmoteSectionToEmotes).thenReturn({});
    return chatStore;
  }

  Future<void> finish(WidgetTester tester, ChatStore chatStore) async {
    await tester.pumpWidget(const SizedBox());
    chatStore.dispose();
    await tester.pump(const Duration(seconds: 30));
  }

  Widget chat(ChannelEventsStore store, ChatStore chatStore, {double? width}) =>
      Provider<ChannelEventsStore?>.value(
        value: store,
        child: Align(
          alignment: Alignment.bottomRight,
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ResubShareBanner(chatStore: chatStore),
                TextField(
                  focusNode: chatStore.textFieldFocusNode,
                  controller: chatStore.textController,
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> pumpAt(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(360, 740),
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<SettingsStore>.value(
        value: settings,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const resub = ResubNotification(months: 14, tokenId: 't-1');

  Finder months(String text) =>
      find.byWidgetPredicate((w) => w is RollingNumber && w.text == text);

  testWidgets('a shareable resub shows right above the input, and the chat '
      'makes room for it', (tester) async {
    final semantics = tester.ensureSemantics();
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    final base = chatStore.bottomBarHeight;
    await pumpAt(tester, chat(store, chatStore));

    expect(find.bySemanticsLabel('Share your 14-month sub'), findsOneWidget);
    expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);
    expect(
      tester.getSize(find.byKey(ResubShareBanner.shareKey)).height,
      greaterThanOrEqualTo(44),
    );
    expect(find.byTooltip('Hide'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(ResubShareBanner.dismissKey)).left,
      greaterThanOrEqualTo(
        tester
            .getRect(
              find
                  .descendant(
                    of: find.byType(ResubShareBanner),
                    matching: find.byType(Expanded),
                  )
                  .first,
            )
            .right,
      ),
    );
    expect(
      tester.getBottomLeft(find.byKey(ResubShareBanner.shareKey)).dy,
      lessThan(tester.getTopLeft(find.byType(TextField)).dy),
    );
    expect(
      chatStore.bottomBarHeight - base,
      tester.getSize(find.byType(ResubShareBanner)).height,
    );
    semantics.dispose();
    await finish(tester, chatStore);
  });

  testWidgets('the month count rolls in once, after the card is up', (
    tester,
  ) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    chatStore.textController.text = 'GG';
    await pumpAt(tester, chat(store, chatStore));
    expect(find.byType(RollingNumber), findsNothing);
    chatStore.textController.clear();
    await tester.pump();

    expect(months('13'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 360));
    expect(months('14'), findsOneWidget);
    await tester.pumpAndSettle();

    chatStore.textFieldFocusNode.requestFocus();
    await tester.pumpAndSettle();
    chatStore.textFieldFocusNode.unfocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(months('14'), findsOneWidget);
    expect(months('13'), findsNothing);
    await finish(tester, chatStore);
  });

  testWidgets('no roll under reduce motion', (tester) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    chatStore.textController.text = 'GG';
    await pumpAt(tester, chat(store, chatStore), reduceMotion: true);
    chatStore.textController.clear();
    await tester.pump();

    expect(months('14'), findsOneWidget);
    expect(months('13'), findsNothing);
    await tester.pumpAndSettle();
    await finish(tester, chatStore);
  });

  testWidgets('nothing without a shareable resub', (tester) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, null);
    final base = chatStore.bottomBarHeight;
    await pumpAt(tester, chat(store, chatStore));

    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    expect(chatStore.bottomBarHeight, base);
    await finish(tester, chatStore);
  });

  testWidgets('nothing while community highlights are off', (tester) async {
    settings.showCommunityHighlights = false;
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    await pumpAt(tester, chat(store, chatStore));

    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    await finish(tester, chatStore);
  });

  testWidgets('nothing in another channel\'s chat', (tester) async {
    final chatStore = chatWithEmotes();
    when(
      () => community.getResubNotification(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => resub);
    final other = ChannelEventsStore(
      channelId: '99',
      channelLogin: 'other',
      channelName: 'Other',
      client: MockHermesClient(),
      pointsService: points,
      watchStreakService: streaks,
      viewerActionsService: actions,
      communityService: community,
      tokenProvider: () async => 'tok',
    );
    await other.refreshWatchStreak();
    await tester.runAsync(pumpEventQueue);
    await pumpAt(tester, chat(other, chatStore));

    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    await finish(tester, chatStore);
  });

  testWidgets('it steps aside while typing, and the chat gets its room back '
      'once it has left', (tester) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    await pumpAt(tester, chat(store, chatStore));
    final shown = chatStore.bottomBarHeight;
    expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);

    chatStore.textFieldFocusNode.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(chatStore.bottomBarHeight, shown);
    await tester.pumpAndSettle();
    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    expect(chatStore.bottomBarHeight, lessThan(shown));

    chatStore.textController.text = 'GG';
    chatStore.textFieldFocusNode.unfocus();
    await tester.pumpAndSettle();
    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);

    chatStore.textController.clear();
    await tester.pumpAndSettle();
    expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);
    expect(chatStore.bottomBarHeight, shown);
    await finish(tester, chatStore);
  });

  testWidgets('closing hides this offer for good, the resub stays '
      'shareable, and a new offer shows again', (tester) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    final base = chatStore.bottomBarHeight;
    await pumpAt(tester, chat(store, chatStore));

    await tester.tap(find.byKey(ResubShareBanner.dismissKey));
    await tester.pumpAndSettle();

    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    expect(chatStore.bottomBarHeight, base);
    expect(store.canShareResub, isTrue);
    expect(SettingsStore.fromJson(settings.toJson()).dismissedResubTokens, [
      't-1',
    ]);

    await pumpAt(tester, const SizedBox());
    final revisit = await events(tester, resub);
    await pumpAt(tester, chat(revisit, chatStore));
    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);

    await pumpAt(tester, const SizedBox());
    final next = await events(
      tester,
      const ResubNotification(months: 15, tokenId: 't-2'),
    );
    await pumpAt(tester, chat(next, chatStore));
    expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);
    await finish(tester, chatStore);
  });

  testWidgets('leaving the chat while the prompt closes still gives the '
      'chat its room back', (tester) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    final base = chatStore.bottomBarHeight;
    await pumpAt(tester, chat(store, chatStore));
    expect(chatStore.bottomBarHeight, greaterThan(base));

    await tester.tap(find.byKey(ResubShareBanner.dismissKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(chatStore.bottomBarHeight, base);
    await finish(tester, chatStore);
  });

  testWidgets('share opens the dialog, and a share takes the prompt away', (
    tester,
  ) async {
    final chatStore = chatWithEmotes();
    final store = await events(tester, resub);
    await pumpAt(tester, chat(store, chatStore));

    await tester.tap(find.byKey(ResubShareBanner.shareKey));
    await tester.pumpAndSettle();
    expect(find.byType(ResubShareDialog), findsOneWidget);
    when(
      () => community.getResubNotification(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);

    await tester.enterText(find.byKey(ResubShareDialog.messageKey), 'Hi');
    await tester.tap(find.byKey(ResubShareDialog.sendKey));
    await tester.pumpAndSettle();

    verify(
      () => actions.shareResub(
        channelLogin: 'streamer',
        tokenId: 't-1',
        message: 'Hi',
        authToken: 'tok',
      ),
    ).called(1);
    expect(find.text('Your sub was shared in chat.'), findsOneWidget);
    expect(find.byKey(ResubShareBanner.shareKey), findsNothing);
    await finish(tester, chatStore);
  });

  testWidgets('the emote button puts an emote in the message', (tester) async {
    final chatStore = chatWithEmotes();
    final assets = chatStore.assetsStore;
    when(() => assets.recentEmotes).thenReturn(ObservableList<Emote>());
    when(() => assets.userEmoteToObject).thenReturn({'Kappa': _kappa});
    when(() => assets.userEmoteSectionToEmotes).thenReturn({
      UserEmoteSection.global: [_kappa],
    });
    final store = await events(tester, resub);
    await pumpAt(tester, chat(store, chatStore));

    await tester.tap(find.byKey(ResubShareBanner.shareKey));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(ResubShareDialog.messageKey), 'GG');
    expect(find.byType(EmoteCell), findsNothing);
    await tester.tap(find.byKey(ResubShareDialog.emotesKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(EmoteCell));
    await tester.pump();

    expect(find.text('GG Kappa '), findsOneWidget);
    await tester.tap(find.byKey(ResubShareDialog.sendKey));
    await tester.pumpAndSettle();
    verify(
      () => actions.shareResub(
        channelLogin: 'streamer',
        tokenId: 't-1',
        message: 'GG Kappa ',
        authToken: 'tok',
      ),
    ).called(1);
    await finish(tester, chatStore);
  });

  for (final (name, size, width) in [
    ('a 360 px phone', const Size(360, 740), 360.0),
    ('a tablet\'s 256 px side chat', const Size(1280, 854), 256.0),
  ]) {
    testWidgets('fits $name at twice the text', (tester) async {
      final chatStore = chatWithEmotes();
      final store = await events(tester, resub);
      await pumpAt(
        tester,
        chat(store, chatStore, width: width),
        size: size,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);
      final close = tester.getSize(find.byKey(ResubShareBanner.dismissKey));
      expect(close.width, greaterThanOrEqualTo(48));
      expect(close.height, greaterThanOrEqualTo(48));
      await finish(tester, chatStore);
    });
  }

  for (final locale in sweepLocales) {
    for (final (name, size) in frenchScreenSizes) {
      for (final scale in frenchTextScales) {
        testWidgets('the prompt and its dialog at $name ×$scale'
            '${sweepName(locale)}', (tester) async {
          final chatStore = chatWithEmotes();
          final store = await events(
            tester,
            const ResubNotification(months: 12, tokenId: 't-1'),
          );
          final width = size.width > size.height ? 256.0 : size.width;
          await pumpLocalized(
            tester,
            Scaffold(body: chat(store, chatStore, width: width)),
            locale: locale,
            size: size,
            textScale: scale,
            wrap: (app) =>
                Provider<SettingsStore>.value(value: settings, child: app),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(ResubShareBanner.shareKey), findsOneWidget);
          await expectFrenchThroughout(tester, '$name ×$scale, prompt');

          await tester.tap(find.byKey(ResubShareBanner.shareKey));
          await tester.pumpAndSettle();
          await expectFrenchThroughout(tester, '$name ×$scale, dialog');
          await finish(tester, chatStore);
        });
      }
    }
  }
}
