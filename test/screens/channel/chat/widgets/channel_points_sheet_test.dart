import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show ObservableList;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/apis/twitch_tv_auth_service.dart';
import 'package:onset/main.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/emotes.dart';
import 'package:onset/models/irc.dart';
import 'package:onset/screens/channel/chat/emote_menu/emote_menu_section.dart';
import 'package:onset/screens/channel/chat/stores/chat_assets_store.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/chat/widgets/channel_points_sheet.dart';
import 'package:onset/screens/channel/chat/widgets/prediction_dialogs.dart';
import 'package:onset/screens/channel/chat/widgets/resub_share_card.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/twitch_tv_session_store.dart';
import 'package:onset/services/hermes_client.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/chat_message_harness.dart';
import '../../../../helpers/l10n.dart';

class MockPointsService extends Mock implements TwitchPointsService {}

class MockHermesClient extends Mock implements HermesClient {}

const _hydrate = PointsReward(id: 'hydrate', title: 'Hydrate', cost: 100);
const _song = PointsReward(
  id: 'song',
  title: 'Request a song',
  cost: 200,
  requiresInput: true,
);
const _pricey = PointsReward(id: 'pricey', title: 'Pick a game', cost: 5000);
const _builtIn = PointsReward(
  id: 'auto',
  title: 'Highlight my message',
  cost: 50,
  automaticType: 'SEND_HIGHLIGHTED_MESSAGE',
);

Prediction _prediction({String status = 'ACTIVE'}) => Prediction(
  id: 'pred',
  title: 'Will he win?',
  status: status,
  outcomes: const [
    PredictionOutcome(
      id: 'yes',
      title: 'Yes',
      color: 'BLUE',
      totalPoints: 3000,
      totalUsers: 3,
    ),
    PredictionOutcome(
      id: 'no',
      title: 'No',
      color: 'PINK',
      totalPoints: 1000,
      totalUsers: 1,
    ),
  ],
);

class _MockTvAuth extends Mock implements TwitchTvAuthService {}

class _MockAuth extends Mock implements AuthStore {}

void main() {
  setUpAll(() => registerFallbackValue(_hydrate));

  late MockPointsService service;
  late ChannelEventsStore store;
  late CommunityPointsContext context;
  late PredictionAccess access;

  setUp(() {
    service = MockPointsService();
    access = const PredictionAccess(hasAcceptedTerms: true);
    context = const CommunityPointsContext();
    when(
      () => service.fetchContext(
        userLogin: any(named: 'userLogin'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => context);
    when(
      () => service.redeemReward(
        channelId: any(named: 'channelId'),
        reward: any(named: 'reward'),
        authToken: any(named: 'authToken'),
        userInput: any(named: 'userInput'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => service.makePrediction(
        eventId: any(named: 'eventId'),
        outcomeId: any(named: 'outcomeId'),
        points: any(named: 'points'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => service.fetchPredictionAccess(
        eventId: any(named: 'eventId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => access);
    when(
      () => service.acceptPredictionTerms(
        temporaryBadgeEnabled: any(named: 'temporaryBadgeEnabled'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => service.claimBonus(
        channelId: any(named: 'channelId'),
        claimId: any(named: 'claimId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
    store = ChannelEventsStore(
      channelId: '42',
      channelLogin: 'streamer',
      client: MockHermesClient(),
      pointsService: service,
      tokenProvider: () async => 'tok',
    );
  });

  /// Shows the sheet for [points], loaded into the store as Twitch would.
  Future<void> pump(
    WidgetTester tester,
    CommunityPointsContext points, {
    TwitchTvSessionStore? tvSession,
    AuthStore? auth,
    ChatStore? chatStore,
  }) async {
    context = points;
    await store.refreshPoints();
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<AuthStore?>.value(
        value: auth,
        child: Provider<TwitchTvSessionStore?>.value(
          value: tvSession,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: Scaffold(
              body: ChannelPointsSheet(
                points: points,
                store: store,
                chatStore: chatStore,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openBet(WidgetTester tester, {int balance = 1000}) async {
    await pump(
      tester,
      CommunityPointsContext(balance: balance, predictions: [_prediction()]),
    );
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
  }

  FilledButton betButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.ancestor(
      of: find.textContaining(RegExp(r'^Bet')),
      matching: find.byType(FilledButton),
    ),
  );

  /// What a tap on the reward [title] does (null: not tappable).
  VoidCallback? tile(WidgetTester tester, String title) {
    final row = find.ancestor(
      of: find.text(title),
      matching: find.byType(RewardRow),
    );
    return tester.widget<RewardRow>(row).onTapFor(tester.element(row));
  }

  void verifyNoRedeem() => verifyNever(
    () => service.redeemReward(
      channelId: any(named: 'channelId'),
      reward: any(named: 'reward'),
      authToken: any(named: 'authToken'),
      userInput: any(named: 'userInput'),
    ),
  );

  group('rewards', () {
    testWidgets('only an affordable reward this app can spend on is tapped', (
      tester,
    ) async {
      await pump(
        tester,
        const CommunityPointsContext(
          balance: 1000,
          rewards: [
            _builtIn,
            _hydrate,
            _pricey,
            PointsReward(
              id: 'random',
              title: 'Unlock a random sub emote',
              cost: 50,
              automaticType: 'RANDOM_SUB_EMOTE_UNLOCK',
            ),
          ],
        ),
      );

      expect(tile(tester, 'Hydrate'), isNotNull);
      expect(tile(tester, 'Pick a game'), isNull);
      expect(tile(tester, 'Highlight my message'), isNotNull);
      expect(tile(tester, 'Unlock a random sub emote'), isNull);
    });

    testWidgets('a reward on cooldown counts down, then can be redeemed', (
      tester,
    ) async {
      final cooling = PointsReward(
        id: 'cooling',
        title: 'Hydrate',
        cost: 100,
        isInStock: false,
        cooldownExpiresAt: clock.now().add(
          const Duration(minutes: 4, seconds: 12),
        ),
      );
      await pump(
        tester,
        CommunityPointsContext(balance: 1000, rewards: [cooling]),
      );

      expect(find.text('Available in 4:12'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);
      await tester.tap(find.text('Hydrate'));
      await tester.pump();
      expect(find.text('Spend 100 points?'), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Available in 4:11'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);

      await tester.pump(const Duration(minutes: 4, seconds: 10));
      expect(find.text('Available in 0:01'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);

      context = const CommunityPointsContext(
        balance: 1000,
        rewards: [PointsReward(id: 'cooling', title: 'Hydrate', cost: 100)],
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Available in'), findsNothing);
      expect(tile(tester, 'Hydrate'), isNotNull);
      await tester.pump(const Duration(seconds: 6));
      verify(
        () => service.fetchContext(
          userLogin: any(named: 'userLogin'),
          authToken: any(named: 'authToken'),
        ),
      ).called(2);
      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      expect(find.text('Spend 100 points?'), findsOneWidget);
    });

    testWidgets('the countdown fades out when the cooldown ends, its ticks '
        'do not', (tester) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'cooling',
              title: 'Hydrate',
              cost: 100,
              isInStock: false,
              cooldownExpiresAt: clock.now().add(const Duration(seconds: 2)),
            ),
          ],
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Available in'), findsOneWidget);
      expect(find.text('Available in 0:01'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 100));
      final line = find.text('Available in 0:01');
      expect(line, findsOneWidget);
      final opacity = tester
          .widget<FadeTransition>(
            find
                .ancestor(of: line, matching: find.byType(FadeTransition))
                .first,
          )
          .opacity
          .value;
      expect(opacity, inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(find.textContaining('Available in'), findsNothing);
    });

    testWidgets('a cooled reward stays out of reach until Twitch puts it '
        'back in stock', (tester) async {
      final cooling = CommunityPointsContext(
        balance: 1000,
        rewards: [
          PointsReward(
            id: 'cooling',
            title: 'Hydrate',
            cost: 100,
            isInStock: false,
            cooldownExpiresAt: clock.now().add(const Duration(seconds: 1)),
          ),
        ],
      );
      await pump(tester, cooling);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      verify(
        () => service.fetchContext(
          userLogin: any(named: 'userLogin'),
          authToken: any(named: 'authToken'),
        ),
      ).called(2);
      expect(find.textContaining('Available in'), findsNothing);
      expect(find.text('Sold out for this stream'), findsNothing);
      expect(tile(tester, 'Hydrate'), isNull);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Sold out for this stream'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);
    });

    testWidgets('a phone clock running ahead asks Twitch once more when the '
        'wait ends', (tester) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'cooling',
              title: 'Hydrate',
              cost: 100,
              isInStock: false,
              cooldownExpiresAt: clock.now().add(const Duration(seconds: 1)),
            ),
          ],
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      context = const CommunityPointsContext(
        balance: 1000,
        rewards: [_hydrate],
      );

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Sold out for this stream'), findsNothing);
      expect(tile(tester, 'Hydrate'), isNotNull);

      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      verify(
        () => service.fetchContext(
          userLogin: any(named: 'userLogin'),
          authToken: any(named: 'authToken'),
        ),
      ).called(3);
    });

    testWidgets('a cooldown long over with no stock back is sold out', (
      tester,
    ) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'cooled',
              title: 'Hydrate',
              cost: 100,
              isInStock: false,
              cooldownExpiresAt: clock.now().subtract(
                const Duration(minutes: 1),
              ),
            ),
          ],
        ),
      );

      expect(find.text('Sold out for this stream'), findsOneWidget);
    });

    testWidgets('missing points come before a cooldown or a sold-out reward', (
      tester,
    ) async {
      final soon = clock.now().add(const Duration(minutes: 1));
      await pump(
        tester,
        CommunityPointsContext(
          balance: 100,
          rewards: [
            const PointsReward(
              id: 'p',
              title: 'Stopped',
              cost: 500,
              isPaused: true,
            ),
            PointsReward(
              id: 'c',
              title: 'Cooling',
              cost: 500,
              isInStock: false,
              cooldownExpiresAt: soon,
            ),
            const PointsReward(
              id: 's',
              title: 'Gone',
              cost: 600,
              isInStock: false,
            ),
            PointsReward(
              id: 'a',
              title: 'Cooling cheap',
              cost: 50,
              isInStock: false,
              cooldownExpiresAt: soon,
            ),
            const PointsReward(
              id: 'g',
              title: 'Gone cheap',
              cost: 50,
              isInStock: false,
            ),
          ],
        ),
      );

      String reason(String title) => tester
          .widgetList<Text>(
            find.descendant(
              of: find.ancestor(
                of: find.text(title),
                matching: find.byType(RewardRow),
              ),
              matching: find.byType(Text),
            ),
          )
          .last
          .data!;

      expect(reason('Stopped'), 'Paused');
      expect(reason('Cooling'), 'You need 400 more points');
      expect(reason('Gone'), 'You need 500 more points');
      expect(reason('Cooling cheap'), 'Available in 1:00');
      expect(reason('Gone cheap'), 'Sold out for this stream');
    });

    testWidgets('a cooled reward Twitch keeps out of stock is sold out', (
      tester,
    ) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'cooling',
              title: 'Hydrate',
              cost: 100,
              isInStock: false,
              cooldownExpiresAt: clock.now().add(const Duration(seconds: 1)),
            ),
          ],
        ),
      );
      context = const CommunityPointsContext(
        balance: 1000,
        rewards: [
          PointsReward(
            id: 'cooling',
            title: 'Hydrate',
            cost: 100,
            isInStock: false,
          ),
        ],
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Sold out for this stream'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);
    });

    testWidgets('an hour-long cooldown shows its hours', (tester) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'long',
              title: 'Hydrate',
              cost: 100,
              isInStock: false,
              cooldownExpiresAt: clock.now().add(
                const Duration(hours: 1, minutes: 2, seconds: 15),
              ),
            ),
          ],
        ),
      );

      expect(find.text('Available in 1:02:15'), findsOneWidget);
    });

    testWidgets('a paused or sold-out reward says so and cannot be tapped', (
      tester,
    ) async {
      await pump(
        tester,
        const CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(id: 'p', title: 'Hydrate', cost: 100, isPaused: true),
            PointsReward(
              id: 's',
              title: 'Request a song',
              cost: 200,
              isInStock: false,
            ),
            PointsReward(id: 'n', title: 'Pick a game', cost: 300),
          ],
        ),
      );

      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Sold out for this stream'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Paused')).style?.color,
        SheetColors.of(tester.element(find.text('Paused'))).secondary,
      );
      expect(
        tester
            .widgetList<AnimatedOpacity>(
              find.ancestor(
                of: find.text('Paused'),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .map((fade) => fade.opacity),
        everyElement(1),
      );
      expect(
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(
                of: find.text('Hydrate'),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .opacity,
        0.5,
      );
      expect(tile(tester, 'Hydrate'), isNull);
      expect(tile(tester, 'Request a song'), isNull);
      expect(tile(tester, 'Pick a game'), isNotNull);
      final normal = find.ancestor(
        of: find.text('Pick a game'),
        matching: find.byType(RewardRow),
      );
      expect(
        find.descendant(of: normal, matching: find.byType(Text)),
        findsNWidgets(2),
      );
    });

    for (final (locale, missing) in [
      (en, 'You need 4 000 more points'),
      (fr, 'Il vous manque 4 000 points'),
    ]) {
      testWidgets('a reward out of reach says how many points are missing '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        const points = CommunityPointsContext(
          balance: 1000,
          rewards: [_hydrate, _pricey],
        );
        context = points;
        await store.refreshPoints();
        await pumpLocalized(
          tester,
          Scaffold(
            body: ChannelPointsSheet(points: points, store: store),
          ),
          locale: locale,
        );
        await tester.pump();

        expect(find.text(missing), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(missing)), findsOneWidget);
        expect(
          tester.widget<Text>(find.text(missing)).style?.color,
          SheetColors.of(tester.element(find.text(missing))).secondary,
        );
        expect(tile(tester, 'Pick a game'), isNull);
        final hydrate = find.ancestor(
          of: find.text('Hydrate'),
          matching: find.byType(RewardRow),
        );
        expect(
          find.descendant(of: hydrate, matching: find.byType(Text)),
          findsNWidgets(2),
        );
        semantics.dispose();
      });
    }

    testWidgets('a single missing point is singular', (tester) async {
      await pump(
        tester,
        const CommunityPointsContext(balance: 4999, rewards: [_pricey]),
      );

      expect(find.text('You need 1 more point'), findsOneWidget);
    });

    testWidgets('the dialog shows the reward prompt', (tester) async {
      await pump(
        tester,
        const CommunityPointsContext(
          balance: 1000,
          rewards: [
            PointsReward(
              id: 'song',
              title: 'Request a song',
              cost: 200,
              requiresInput: true,
              prompt: 'Artist and title, please',
            ),
          ],
        ),
      );

      await tester.tap(find.text('Request a song'));
      await tester.pumpAndSettle();

      expect(find.text('Artist and title, please'), findsOneWidget);
    });

    for (final locale in [en, fr]) {
      testWidgets('unavailable rewards fit a 360 wide phone at text scale 2 '
          '(${locale.languageCode})', (tester) async {
        final points = CommunityPointsContext(
          balance: 100000,
          rewards: [
            PointsReward(
              id: 'c',
              title: 'A very long reward title that keeps going and going',
              cost: 10000,
              cooldownExpiresAt: clock.now().add(
                const Duration(hours: 1, minutes: 2, seconds: 15),
              ),
            ),
            const PointsReward(
              id: 'p',
              title: 'Paused reward with a long title as well',
              cost: 250000,
              isPaused: true,
            ),
            const PointsReward(
              id: 's',
              title: 'Sold out reward',
              cost: 100000,
              isInStock: false,
            ),
            const PointsReward(
              id: 'm',
              title: 'A reward still far out of reach for now',
              cost: 137550,
            ),
          ],
        );
        context = points;
        await store.refreshPoints();
        await pumpLocalized(
          tester,
          Scaffold(
            body: ChannelPointsSheet(points: points, store: store),
          ),
          locale: locale,
          size: const Size(360, 2400),
          textScale: 2,
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(RewardRow), findsNWidgets(4));
      });
    }

    testWidgets('signed out: nothing can be tapped, and it says why', (
      tester,
    ) async {
      await pump(tester, const CommunityPointsContext(rewards: [_hydrate]));

      expect(find.text('Log in to see your balance.'), findsOneWidget);
      expect(tile(tester, 'Hydrate'), isNull);
    });

    testWidgets('logged in without the Twitch web token: says the balance '
        'needs it, not to log in', (tester) async {
      final auth = _MockAuth();
      when(() => auth.isLoggedIn).thenReturn(true);
      when(() => auth.twitchWebToken).thenReturn(null);
      await pump(
        tester,
        const CommunityPointsContext(rewards: [_hydrate]),
        auth: auth,
      );

      expect(
        find.text(
          'To see your balance, ONSET needs your Twitch web session. '
          'Log out and log in again to connect it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Log in to see your balance.'), findsNothing);
    });

    testWidgets('logged in with an expired Twitch web session: says the '
        'balance needs it, not to log in', (tester) async {
      final auth = _MockAuth();
      when(() => auth.isLoggedIn).thenReturn(true);
      when(() => auth.twitchWebToken).thenReturn('stale');
      when(() => auth.webSessionExpired).thenReturn(true);
      await pump(
        tester,
        const CommunityPointsContext(rewards: [_hydrate]),
        auth: auth,
      );

      expect(
        find.text(
          'To see your balance, ONSET needs your Twitch web session. '
          'Log out and log in again to connect it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Log in to see your balance.'), findsNothing);
    });

    testWidgets('logged out: still asks to log in', (tester) async {
      final auth = _MockAuth();
      when(() => auth.isLoggedIn).thenReturn(false);
      when(() => auth.twitchWebToken).thenReturn(null);
      await pump(
        tester,
        const CommunityPointsContext(rewards: [_hydrate]),
        auth: auth,
      );

      expect(find.text('Log in to see your balance.'), findsOneWidget);
    });

    testWidgets('a reward that asks for text waits for it', (tester) async {
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_song]),
      );

      await tester.tap(find.text('Request a song'));
      await tester.pumpAndSettle();
      expect(find.text('Spend 200 points?'), findsOneWidget);
      FilledButton redeem() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Redeem'),
      );
      expect(redeem().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '  Darude  ');
      await tester.pump();
      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      verify(
        () => service.redeemReward(
          channelId: '42',
          reward: _song,
          authToken: 'tok',
          userInput: 'Darude',
        ),
      ).called(1);
      expect(find.text('Redeemed “Request a song”'), findsOneWidget);
    });

    testWidgets('the reward text gets the emote picker, and emotes count', (
      tester,
    ) async {
      const kappa = Emote(
        name: 'Kappa',
        zeroWidth: false,
        url: 'https://static-cdn.jtvnw.net/emoticons/v2/25/3.0',
        type: EmoteType.twitchGlobal,
      );
      final chat = fakeChatStore();
      final assets = chat.assetsStore;
      when(() => chat.userState).thenReturn(const USERSTATE());
      when(() => assets.recentEmotes).thenReturn(ObservableList<Emote>());
      when(() => assets.userEmoteToObject).thenReturn({'Kappa': kappa});
      when(() => assets.userEmoteSectionToEmotes).thenReturn({
        UserEmoteSection.global: [kappa],
      });
      when(() => chat.addEmote(kappa, into: any(named: 'into'))).thenAnswer((
        invocation,
      ) {
        final into = invocation.namedArguments[#into] as TextEditingController;
        into.text += 'Kappa ';
      });
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_song]),
        chatStore: chat,
      );
      FilledButton redeem() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Redeem'),
      );

      await tester.tap(find.text('Request a song'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(EmoteTextField.emotesKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(EmoteCell));
      await tester.pump();
      expect(redeem().onPressed, isNotNull);

      await tester.enterText(find.byType(TextField).first, 'a' * 198);
      await tester.tap(find.byType(EmoteCell));
      await tester.pump();
      expect(redeem().onPressed, isNull);
    });

    testWidgets('the message is capped at 200 characters, and counted', (
      tester,
    ) async {
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_song]),
      );
      await tester.tap(find.text('Request a song'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'a' * 260);
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, 200);
      expect(find.text('200 / 200'), findsOneWidget);
    });

    testWidgets('a reward without text is confirmed and sent bare', (
      tester,
    ) async {
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_hydrate]),
      );

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      verify(
        () => service.redeemReward(
          channelId: '42',
          reward: _hydrate,
          authToken: 'tok',
        ),
      ).called(1);
    });

    testWidgets('a redeem shows it is running, then names the reward above '
        'the open sheet', (tester) async {
      final answer = Completer<String?>();
      when(
        () => service.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) => answer.future);
      context = const CommunityPointsContext(
        balance: 1000,
        rewards: [_hydrate, _song],
      );
      await store.refreshPoints();
      tester.view
        ..physicalSize = const Size(800, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showOnsetSheet<void>(
                  context: context,
                  builder: (_) =>
                      ChannelPointsSheet(points: store.points, store: store),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeem'));
      await tester.pump();

      final hydrate = find.ancestor(
        of: find.text('Hydrate').first,
        matching: find.byType(RewardRow),
      );
      expect(
        find.descendant(
          of: hydrate,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tile(tester, 'Request a song'), isNull);
      expect(
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(
                of: find.descendant(
                  of: find.ancestor(
                    of: find.text('Request a song'),
                    matching: find.byType(RewardRow),
                  ),
                  matching: find.byType(SheetGlyph),
                ),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .opacity,
        1,
      );

      answer.complete(null);
      await tester.pumpAndSettle();

      expect(find.text('Redeemed “Hydrate”').hitTestable(), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tile(tester, 'Request a song'), isNotNull);
      await tester.tap(find.text('Request a song'));
      await tester.pumpAndSettle();
      expect(find.text('Your message'), findsOneWidget);
    });

    testWidgets('cancel spends nothing', (tester) async {
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_hydrate]),
      );

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNoRedeem();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('an integrity refusal is reported as such', (tester) async {
      when(
        () => service.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_hydrate]),
      );

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      expect(find.textContaining('anti-bot check'), findsOneWidget);
    });

    testWidgets('an integrity refusal offers to connect a Twitch session', (
      tester,
    ) async {
      when(
        () => service.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_hydrate]),
        tvSession: TwitchTvSessionStore(
          auth: _MockTvAuth(),
          viewerId: () => '77',
        ),
      );

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(SnackBarAction, 'Connect'), findsOneWidget);
    });

    testWidgets('a refusal through the connected Twitch session does not '
        'ask to connect one', (tester) async {
      when(
        () => service.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => PointsActionResult.tvSessionRefusedCode);
      await pump(
        tester,
        const CommunityPointsContext(balance: 1000, rewards: [_hydrate]),
        tvSession: TwitchTvSessionStore(
          auth: _MockTvAuth(),
          viewerId: () => '77',
        ),
      );

      await tester.tap(find.text('Hydrate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Redeem'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Twitch refused this with the error “failed integrity check”. '
          'Try again in a few minutes.',
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBarAction), findsNothing);
    });

    testWidgets('a channel without rewards says so', (tester) async {
      await pump(tester, const CommunityPointsContext(balance: 10));

      expect(find.text('This channel has no rewards set up.'), findsOneWidget);
    });
  });

  group('the bonus chest', () {
    const withChest = CommunityPointsContext(
      balance: 1000,
      availableClaimId: 'chest',
    );

    // `FilledButton.icon` builds a subclass, which `byType` would miss.
    FilledButton collect(WidgetTester tester) => tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Collect bonus'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      ),
    );

    testWidgets('is offered only while there is one', (tester) async {
      await pump(tester, const CommunityPointsContext(balance: 1000));
      expect(find.text('Collect bonus'), findsNothing);

      await pump(tester, withChest);
      expect(collect(tester).onPressed, isNotNull);
    });

    testWidgets('is disabled while an action is in flight', (tester) async {
      final reply = Completer<String?>();
      when(
        () => service.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) => reply.future);
      await pump(tester, withChest);

      await tester.tap(find.text('Collect bonus'));
      await tester.pump();
      expect(collect(tester).onPressed, isNull);

      reply.complete(null);
      await tester.pumpAndSettle();
      expect(collect(tester).onPressed, isNotNull);
    });

    testWidgets('an integrity refusal replaces it with an explanation', (
      tester,
    ) async {
      when(
        () => service.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      await pump(tester, withChest);

      await tester.tap(find.text('Collect bonus'));
      await tester.pumpAndSettle();

      expect(find.text('Collect bonus'), findsNothing);
      expect(
        find.textContaining('Twitch’s anti-bot check refused the bonus'),
        findsOneWidget,
      );
    });

    testWidgets('a refusal through the connected Twitch session says so, '
        'without asking to connect one', (tester) async {
      when(
        () => service.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => PointsActionResult.tvSessionRefusedCode);
      await pump(tester, withChest);

      await tester.tap(find.text('Collect bonus'));
      await tester.pumpAndSettle();

      expect(find.text('Collect bonus'), findsNothing);
      expect(
        find.text(
          'Twitch refused the bonus with the error “failed integrity check”. '
          'Reopen the channel in a few minutes to try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Twitch’s anti-bot check refused the bonus'),
        findsNothing,
      );
    });
  });

  group('predictions', () {
    testWidgets('an open one can be bet on', (tester) async {
      await pump(
        tester,
        CommunityPointsContext(balance: 1000, predictions: [_prediction()]),
      );

      expect(find.text('PREDICTION — OPEN'), findsOneWidget);
      expect(find.text('Tap an outcome to bet.'), findsOneWidget);
      expect(find.text('1.33×'), findsOneWidget);
      expect(find.text('4.00×'), findsOneWidget);
    });

    testWidgets('a locked one shows its odds but takes no bet', (tester) async {
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          predictions: [_prediction(status: 'LOCKED')],
        ),
      );

      expect(find.text('PREDICTION — LOCKED'), findsOneWidget);
      expect(find.text('Tap an outcome to bet.'), findsNothing);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(find.text('BET ON'), findsNothing);
    });
  });

  group('the bet sheet', () {
    testWidgets('starts at the minimum, offers what the balance allows', (
      tester,
    ) async {
      await openBet(tester, balance: 1500);

      expect(find.text('BET ON'), findsOneWidget);
      expect(find.text('Bet 10'), findsOneWidget);
      expect(find.widgetWithText(SheetChoicePill, '10'), findsOneWidget);
      expect(find.widgetWithText(SheetChoicePill, '100'), findsOneWidget);
      expect(find.widgetWithText(SheetChoicePill, '1 000'), findsOneWidget);
      expect(find.widgetWithText(SheetChoicePill, '10 000'), findsNothing);

      await tester.tap(find.widgetWithText(SheetChoicePill, 'Max'));
      await tester.pump();
      expect(find.text('Bet 1 500'), findsOneWidget);
    });

    testWidgets('more than the balance cannot be bet', (tester) async {
      await openBet(tester, balance: 1500);

      await tester.enterText(find.byType(TextField), '2000');
      await tester.pump();

      expect(betButton(tester).onPressed, isNull);
    });

    testWidgets('a balance under the minimum cannot bet at all', (
      tester,
    ) async {
      await openBet(tester, balance: 5);

      expect(find.text('You need at least 10 points to bet.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a bet is sent with its outcome and stake', (tester) async {
      await openBet(tester);

      await tester.tap(find.widgetWithText(SheetChoicePill, '100'));
      await tester.pump();
      await tester.tap(find.text('Bet 100'));
      await tester.pumpAndSettle();

      verify(
        () => service.makePrediction(
          eventId: 'pred',
          outcomeId: 'yes',
          points: 100,
          authToken: 'tok',
        ),
      ).called(1);
      expect(find.text('Done.'), findsOneWidget);
    });

    testWidgets('the stake takes digits only', (tester) async {
      await openBet(tester);
      await tester.enterText(find.byType(TextField), '1,5e2-');
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '152');
      expect(find.text('Bet 152'), findsOneWidget);
    });

    testWidgets('clearing the field does not keep the last stake', (
      tester,
    ) async {
      await openBet(tester);

      await tester.enterText(find.byType(TextField), '500');
      await tester.pump();
      expect(find.text('Bet 500'), findsOneWidget);
      expect(betButton(tester).onPressed, isNotNull);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();

      expect(find.text('Bet 500'), findsNothing);
      expect(find.text('Bet'), findsOneWidget);
      expect(betButton(tester).onPressed, isNull);
    });
  });

  group('prediction terms, spectators and moderators', () {
    void verifyBet(int points) => verify(
      () => service.makePrediction(
        eventId: 'pred',
        outcomeId: 'yes',
        points: points,
        authToken: 'tok',
      ),
    ).called(1);

    void verifyNoBet() => verifyNever(
      () => service.makePrediction(
        eventId: any(named: 'eventId'),
        outcomeId: any(named: 'outcomeId'),
        points: any(named: 'points'),
        authToken: any(named: 'authToken'),
      ),
    );

    testWidgets('a first bet asks for the terms, then accepts them', (
      tester,
    ) async {
      access = const PredictionAccess(hasAcceptedTerms: false);
      await openBet(tester);
      await tester.tap(find.text('Bet 10'));
      await tester.pumpAndSettle();

      expect(
        find.text('Predict “Yes” with 10 channel points?'),
        findsOneWidget,
      );
      expect(find.text('Prediction terms'), findsOneWidget);
      verifyNoBet();

      await tester.tap(find.byKey(PredictionTermsDialog.acceptKey));
      await tester.pumpAndSettle();

      verify(
        () => service.acceptPredictionTerms(
          temporaryBadgeEnabled: true,
          authToken: 'tok',
        ),
      ).called(1);
      verifyBet(10);
    });

    testWidgets('going back from the terms bets nothing', (tester) async {
      access = const PredictionAccess(hasAcceptedTerms: false);
      await openBet(tester);
      await tester.tap(find.text('Bet 10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();

      verifyNoBet();
      verifyNever(
        () => service.acceptPredictionTerms(
          temporaryBadgeEnabled: any(named: 'temporaryBadgeEnabled'),
          authToken: any(named: 'authToken'),
        ),
      );
    });

    testWidgets('a region-locked viewer predicts with 0 points', (
      tester,
    ) async {
      access = const PredictionAccess(
        hasAcceptedTerms: true,
        restriction: PredictionRestriction.regionLocked,
      );
      await openBet(tester);

      expect(find.text('BET ON'), findsNothing);
      expect(find.text('Predict “Yes” with 0 channel points?'), findsOneWidget);
      expect(
        find.text(
          'Viewers in your region can only predict without spending '
          'channel points.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(PredictionTermsDialog.acceptKey));
      await tester.pumpAndSettle();

      verifyBet(0);
      expect(
        find.text('You predicted “Yes” with 0 channel points.'),
        findsOneWidget,
      );
    });

    testWidgets('a moderator confirms before betting', (tester) async {
      access = const PredictionAccess(
        hasAcceptedTerms: true,
        restriction: PredictionRestriction.moderator,
      );
      await pump(
        tester,
        CommunityPointsContext(
          balance: 1000,
          predictions: [
            Prediction(
              id: 'pred',
              title: 'Will he win?',
              status: 'ACTIVE',
              creatorId: '42',
              outcomes: _prediction().outcomes,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();

      expect(find.text('You’re taking part as a moderator'), findsOneWidget);
      expect(
        find.textContaining('The streamer created this prediction.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('BET ON'), findsNothing);

      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PredictionModeratorDialog.acceptKey));
      await tester.pumpAndSettle();
      expect(find.text('BET ON'), findsOneWidget);
    });

    testWidgets('a terms refusal shows the terms and retries once', (
      tester,
    ) async {
      var calls = 0;
      when(
        () => service.makePrediction(
          eventId: any(named: 'eventId'),
          outcomeId: any(named: 'outcomeId'),
          points: any(named: 'points'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => calls++ == 0 ? 'MUST_ACCEPT_TOS' : null);
      await openBet(tester);
      await tester.tap(find.text('Bet 10'));
      await tester.pumpAndSettle();

      expect(find.text('Prediction terms'), findsOneWidget);
      await tester.tap(find.byKey(PredictionTermsDialog.acceptKey));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Done.'), findsOneWidget);
    });

    testWidgets('a named refusal is explained', (tester) async {
      when(
        () => service.makePrediction(
          eventId: any(named: 'eventId'),
          outcomeId: any(named: 'outcomeId'),
          points: any(named: 'points'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => 'EVENT_MANAGER');
      await openBet(tester);
      await tester.tap(find.text('Bet 10'));
      await tester.pumpAndSettle();

      expect(
        find.text('Streamers can’t predict on their own channel.'),
        findsOneWidget,
      );
    });

    testWidgets('an integrity refusal offers to connect a Twitch session', (
      tester,
    ) async {
      when(
        () => service.makePrediction(
          eventId: any(named: 'eventId'),
          outcomeId: any(named: 'outcomeId'),
          points: any(named: 'points'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      await pump(
        tester,
        CommunityPointsContext(balance: 1000, predictions: [_prediction()]),
        tvSession: TwitchTvSessionStore(
          auth: _MockTvAuth(),
          viewerId: () => '77',
        ),
      );
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bet 10'));
      await tester.pumpAndSettle();

      expect(find.textContaining('anti-bot check'), findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, 'Connect'), findsOneWidget);
    });
  });

  test('who created a prediction, as the moderator step names it', () {
    Prediction by(String? id, [String? name]) => Prediction(
      id: 'p',
      title: 't',
      status: 'ACTIVE',
      creatorId: id,
      creatorName: name,
    );

    expect(
      predictionCreatorOf(by('42'), channelId: '42', viewerId: '7'),
      PredictionCreator.streamer,
    );
    expect(
      predictionCreatorOf(by('7'), channelId: '42', viewerId: '7'),
      PredictionCreator.self,
    );
    expect(
      predictionCreatorOf(by('9', 'Mod'), channelId: '42', viewerId: '7'),
      PredictionCreator.other,
    );
    expect(
      predictionCreatorOf(by(null), channelId: '42'),
      PredictionCreator.unknown,
    );
  });
}
