import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/models/celebration.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/creator_goal.dart';
import 'package:onset/models/hermes.dart';
import 'package:onset/models/stream_push.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/services/hermes_client.dart';

import '../../../fixtures/community_gql_payloads.dart';
import '../../../fixtures/hermes_frames.dart';

class MockPointsService extends Mock implements TwitchPointsService {}

class MockHermesClient extends Mock implements HermesClient {}

const _tick = Duration(milliseconds: 1);

const _reward = PointsReward(id: 'r1', title: 'Hydrate', cost: 100);

void main() {
  setUpAll(() {
    registerFallbackValue(_reward);
  });

  late MockPointsService points;
  late MockHermesClient hermes;
  late StreamController<HermesEvent> events;

  setUp(() {
    points = MockPointsService();
    hermes = MockHermesClient();
    events = StreamController<HermesEvent>.broadcast();

    when(() => hermes.events).thenAnswer((_) => events.stream);
    when(() => hermes.subscribeAll(any())).thenAnswer((_) async {});
    when(() => hermes.pause()).thenReturn(null);
    when(() => hermes.resume()).thenAnswer((_) async {});
    when(() => hermes.dispose()).thenReturn(null);
    when(
      () => points.fetchContext(
        userLogin: any(named: 'userLogin'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => CommunityPointsContext.empty);
    when(
      () => points.redeemReward(
        channelId: any(named: 'channelId'),
        reward: any(named: 'reward'),
        authToken: any(named: 'authToken'),
        userInput: any(named: 'userInput'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => points.makePrediction(
        eventId: any(named: 'eventId'),
        outcomeId: any(named: 'outcomeId'),
        points: any(named: 'points'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => points.claimBonus(
        channelId: any(named: 'channelId'),
        claimId: any(named: 'claimId'),
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => null);
  });

  tearDown(() => events.close());

  ChannelEventsStore build({
    Future<String?> Function()? tokenProvider,
    String? channelLogin = 'streamer',
    String? viewerId,
    bool Function()? shouldAutoClaimBonus,
  }) => ChannelEventsStore(
    channelId: '42',
    channelLogin: channelLogin,
    viewerId: viewerId,
    client: hermes,
    pointsService: points,
    tokenProvider: tokenProvider,
    shouldAutoClaimBonus: shouldAutoClaimBonus,
  );

  void verifyClaimed(int times) => verify(
    () => points.claimBonus(
      channelId: any(named: 'channelId'),
      claimId: any(named: 'claimId'),
      authToken: any(named: 'authToken'),
    ),
  ).called(times);

  void verifyNeverClaimed() => verifyNever(
    () => points.claimBonus(
      channelId: any(named: 'channelId'),
      claimId: any(named: 'claimId'),
      authToken: any(named: 'authToken'),
    ),
  );

  void whenChest(String claimId, {int? balance}) => when(
    () => points.fetchContext(
      userLogin: any(named: 'userLogin'),
      authToken: any(named: 'authToken'),
    ),
  ).thenAnswer(
    (_) async =>
        CommunityPointsContext(availableClaimId: claimId, balance: balance),
  );

  void verifyRedeemCalled(int times) => verify(
    () => points.redeemReward(
      channelId: any(named: 'channelId'),
      reward: any(named: 'reward'),
      authToken: any(named: 'authToken'),
      userInput: any(named: 'userInput'),
    ),
  ).called(times);

  test('a shoutout of this channel is handed to the chat', () async {
    final store = build();
    final shoutouts = [];
    store.shoutouts.listen(shoutouts.add);
    await store.connect();
    verify(
      () => hermes.subscribeAll(any(that: contains('shoutout.42'))),
    ).called(1);
    for (final channel in ['42', '43']) {
      events.add(
        HermesEvent(
          topic: 'shoutout.$channel',
          type: 'create',
          data: {
            'broadcasterUserID': channel,
            'targetLogin': 'kai',
            'targetUserID': '33',
            'targetUserDisplayName': 'Kai',
            'shoutoutID': 's-$channel',
          },
        ),
      );
    }
    await pumpEventQueue();
    expect(shoutouts, hasLength(1));
    store.dispose();
  });

  group('emote entitlements', () {
    test('a message on the viewer’s subscriptions topic says so', () async {
      final store = build(viewerId: '7');
      final changes = <void>[];
      store.entitlementChanges.listen(changes.add);
      await store.connect();
      verify(
        () => hermes.subscribeAll(
          any(that: contains('user-subscribe-events-v1.7')),
        ),
      ).called(1);

      events.add(
        const HermesEvent(
          topic: 'user-subscribe-events-v1.7',
          type: '',
          data: {'channel_id': '42', 'user_id': '7'},
        ),
      );
      events.add(
        const HermesEvent(
          topic: 'user-subscribe-events-v1.8',
          type: '',
          data: {},
        ),
      );
      await pumpEventQueue();
      expect(changes, hasLength(1));
      store.dispose();
    });

    test(
      'a redeem that ends after leaving the channel does not throw',
      () async {
        final answer = Completer<String?>();
        when(
          () => points.redeemReward(
            channelId: any(named: 'channelId'),
            reward: any(named: 'reward'),
            authToken: any(named: 'authToken'),
            userInput: any(named: 'userInput'),
          ),
        ).thenAnswer((_) => answer.future);
        final store = build(tokenProvider: () async => 'tok');
        final redeem = store.redeemReward(
          const PointsReward(
            id: 'auto',
            title: '',
            cost: 100,
            automaticType: 'RANDOM_SUB_EMOTE_UNLOCK',
          ),
        );
        await pumpEventQueue();
        store.dispose();
        answer.complete(null);
        expect((await redeem).isSuccess, isTrue);
      },
    );

    test('redeeming an emote unlock says so, other rewards do not', () async {
      final store = build(tokenProvider: () async => 'tok');
      final changes = <void>[];
      store.entitlementChanges.listen(changes.add);

      await store.redeemReward(_reward);
      await store.redeemReward(
        const PointsReward(
          id: 'auto',
          title: '',
          cost: 100,
          automaticType: 'RANDOM_SUB_EMOTE_UNLOCK',
        ),
      );
      await pumpEventQueue();
      expect(changes, hasLength(1));

      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'NOT_ENOUGH_POINTS');
      await store.redeemReward(
        const PointsReward(
          id: 'auto',
          title: '',
          cost: 100,
          automaticType: 'CHOSEN_SUB_EMOTE_UNLOCK',
        ),
      );
      await pumpEventQueue();
      expect(changes, hasLength(1));
      store.dispose();
    });
  });

  test('a malformed celebration is dropped without throwing', () async {
    final store = build();
    await store.connect();

    events.add(
      const HermesEvent(
        topic: 'celebration-events-v1.42',
        type: 'alert_sets_celebration',
        data: {'type': 5, 'area': 1},
      ),
    );
    await pumpEventQueue();

    expect(store.celebration, isNull);
    store.dispose();
  });

  group('a second tap while the token is still being read', () {
    test('cannot redeem twice', () async {
      final token = Completer<String?>();
      final store = build(tokenProvider: () => token.future);

      final first = store.redeemReward(_reward);
      final second = store.redeemReward(_reward);
      token.complete('tok');

      final results = await Future.wait([first, second]);

      expect(results.first.isSuccess, isTrue);
      expect(results.last.rawCode, 'busy');
      verifyRedeemCalled(1);
    });

    test('cannot bet twice', () async {
      final token = Completer<String?>();
      final store = build(tokenProvider: () => token.future);

      Future<PointsActionResult> bet() =>
          store.placePrediction(eventId: 'e', outcomeId: 'o', points: 10);
      final first = bet();
      final second = bet();
      token.complete('tok');

      final results = await Future.wait([first, second]);

      expect(results.first.isSuccess, isTrue);
      expect(results.last.rawCode, 'busy');
      verify(
        () => points.makePrediction(
          eventId: any(named: 'eventId'),
          outcomeId: any(named: 'outcomeId'),
          points: any(named: 'points'),
          authToken: any(named: 'authToken'),
        ),
      ).called(1);
    });

    test('a claim blocks a redeem started behind it', () async {
      when(
        () => points.fetchContext(
          userLogin: any(named: 'userLogin'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer(
        (_) async => const CommunityPointsContext(
          balance: 500,
          availableClaimId: 'chest',
        ),
      );
      var token = Completer<String?>()..complete('tok');
      final store = build(tokenProvider: () => token.future);
      await store.refreshPoints();

      token = Completer<String?>();
      final claim = store.claimBonus();
      final redeem = store.redeemReward(_reward);
      token.complete('tok');

      final results = await Future.wait([claim, redeem]);

      expect(results.first.isSuccess, isTrue);
      expect(results.last.rawCode, 'busy');
      verifyNever(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      );
      expect(store.pointsActionInFlight, isFalse);
    });
  });

  void verifyFetches(int times) => verify(
    () => points.fetchContext(
      userLogin: any(named: 'userLogin'),
      authToken: any(named: 'authToken'),
    ),
  ).called(times);

  void verifyNoFetch() => verifyNever(
    () => points.fetchContext(
      userLogin: any(named: 'userLogin'),
      authToken: any(named: 'authToken'),
    ),
  );

  HermesEvent celebrationEvent({
    String channel = '42',
    String type = 'alert_sets_celebration',
    String? id,
  }) => HermesEvent(
    topic: 'celebration-events-v1.$channel',
    type: type,
    data: {'type': 'FIREWORKS', 'alert_event_id': ?id},
  );

  group('points actions', () {
    test('without a token nothing is sent', () async {
      final store = build(tokenProvider: () async => null);

      final result = await store.redeemReward(_reward);

      expect(result.status, PointsActionStatus.notAuthenticated);
      expect(store.pointsActionInFlight, isFalse);
      verifyNever(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      );
    });

    test('an empty token counts as none, and so does no provider', () async {
      expect(
        (await build(
          tokenProvider: () async => '',
        ).redeemReward(_reward)).status,
        PointsActionStatus.notAuthenticated,
      );
      expect(
        (await build().redeemReward(_reward)).status,
        PointsActionStatus.notAuthenticated,
      );
    });

    test('a success refreshes the balance and frees the controls', () async {
      final store = build(tokenProvider: () async => 'tok');

      final result = await store.redeemReward(_reward, userInput: 'hi');

      expect(result.isSuccess, isTrue);
      expect(store.pointsActionInFlight, isFalse);
      verify(
        () => points.redeemReward(
          channelId: '42',
          reward: _reward,
          authToken: 'tok',
          userInput: 'hi',
        ),
      ).called(1);
      verify(
        () => points.fetchContext(userLogin: 'streamer', authToken: 'tok'),
      ).called(1);
    });

    test('an integrity refusal blocks that action only, no refresh', () async {
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      final store = build(tokenProvider: () async => 'tok');

      final result = await store.redeemReward(_reward);

      expect(result.status, PointsActionStatus.integrityRefused);
      expect(store.isIntegrityBlocked(redeemAction), isTrue);
      expect(store.isIntegrityBlocked(claimAction), isFalse);
      expect(store.isIntegrityBlocked(predictAction), isFalse);
      verifyNoFetch();
    });

    test('another refusal neither blocks nor refreshes', () async {
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'NOT_ENOUGH_POINTS');
      final store = build(tokenProvider: () async => 'tok');

      final result = await store.redeemReward(_reward);

      expect(result.status, PointsActionStatus.unknown);
      expect(result.rawCode, 'NOT_ENOUGH_POINTS');
      expect(store.isIntegrityBlocked(redeemAction), isFalse);
      verifyNoFetch();
    });

    test('a reward that changed since it was read is read again', () async {
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => 'PROPERTIES_MISMATCH');
      final store = build(tokenProvider: () async => 'tok');

      final result = await store.redeemReward(_reward);

      expect(result.rawCode, 'PROPERTIES_MISMATCH');
      verify(
        () => points.fetchContext(userLogin: 'streamer', authToken: 'tok'),
      ).called(1);
    });

    test('a request that throws still frees the controls', () async {
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenThrow(StateError('boom'));
      final store = build(tokenProvider: () async => 'tok');

      await expectLater(store.redeemReward(_reward), throwsStateError);

      expect(store.pointsActionInFlight, isFalse);
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) async => null);
      expect((await store.redeemReward(_reward)).isSuccess, isTrue);
    });

    test('the flag is up while a request is in flight', () async {
      final reply = Completer<String?>();
      when(
        () => points.redeemReward(
          channelId: any(named: 'channelId'),
          reward: any(named: 'reward'),
          authToken: any(named: 'authToken'),
          userInput: any(named: 'userInput'),
        ),
      ).thenAnswer((_) => reply.future);
      final store = build(tokenProvider: () async => 'tok');

      final redeem = store.redeemReward(_reward);
      expect(store.pointsActionInFlight, isTrue);
      reply.complete(null);
      await redeem;

      expect(store.pointsActionInFlight, isFalse);
    });

    test('no chest on offer: claiming sends nothing', () async {
      final store = build(tokenProvider: () async => 'tok');

      final result = await store.claimBonus();

      expect(result.rawCode, 'no_claim');
      verifyNever(
        () => points.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      );
    });

    test('a chest on offer is claimed with its id', () async {
      when(
        () => points.fetchContext(
          userLogin: any(named: 'userLogin'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer(
        (_) async => const CommunityPointsContext(availableClaimId: 'chest'),
      );
      final store = build(tokenProvider: () async => 'tok');
      await store.refreshPoints();

      await store.claimBonus();

      verify(
        () => points.claimBonus(
          channelId: '42',
          claimId: 'chest',
          authToken: 'tok',
        ),
      ).called(1);
    });

    test('a chest claim refreshes the balance on success', () async {
      whenChest('chest', balance: 500);
      final store = build(tokenProvider: () async => 'tok');
      await store.refreshPoints();

      final result = await store.claimBonus();

      expect(result.isSuccess, isTrue);
      expect(store.points.balance, 500);
      expect(store.pointsActionInFlight, isFalse);
    });

    test('no Twitch session: a chest claim sends nothing, does not '
        'throw', () async {
      whenChest('chest');
      final store = build(tokenProvider: () async => null);
      await store.refreshPoints();

      final result = await store.claimBonus();

      expect(result.status, PointsActionStatus.notAuthenticated);
      expect(store.pointsActionInFlight, isFalse);
      verifyNeverClaimed();
    });

    test('an integrity refusal on a chest is reported, not thrown', () async {
      whenChest('chest');
      when(
        () => points.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      final store = build(tokenProvider: () async => 'tok');
      await store.refreshPoints();

      final result = await store.claimBonus();

      expect(result.status, PointsActionStatus.integrityRefused);
      expect(store.isIntegrityBlocked(claimAction), isTrue);
      expect(store.pointsActionInFlight, isFalse);
    });

    test('a bet passes its ids and stake through', () async {
      final store = build(tokenProvider: () async => 'tok');

      await store.placePrediction(eventId: 'e1', outcomeId: 'o2', points: 250);

      verify(
        () => points.makePrediction(
          eventId: 'e1',
          outcomeId: 'o2',
          points: 250,
          authToken: 'tok',
        ),
      ).called(1);
    });

    test('a refresh without a channel login reads nothing', () async {
      final store = build(channelLogin: null, tokenProvider: () async => 'x');

      await store.refreshPoints();

      verifyNoFetch();
    });
  });

  group('connect', () {
    test('subscribes the channel topics, and the viewer ones', () async {
      final store = build(viewerId: '7');

      await store.connect();

      verify(
        () => hermes.subscribeAll([
          ...HermesTopics.forChannel('42'),
          ...HermesTopics.forViewer('7'),
          'community-moments-channel-v1.42',
          'private-callout.7.42',
        ]),
      ).called(1);
      store.dispose();
    });

    test('a signed-out viewer only gets the channel topics', () async {
      final store = build();

      await store.connect();

      verify(
        () => hermes.subscribeAll(HermesTopics.forChannel('42')),
      ).called(1);
      store.dispose();
    });

    test('a second connect does nothing', () async {
      final store = build();

      await store.connect();
      await store.connect();

      verify(() => hermes.subscribeAll(any())).called(1);
      verifyFetches(1);
      store.dispose();
    });
  });

  group('routing', () {
    test('a celebration plays; another type or channel does not', () async {
      final store = build();
      await store.connect();

      events
        ..add(celebrationEvent(type: 'something_else'))
        ..add(celebrationEvent(channel: '99'));
      await pumpEventQueue();
      expect(store.celebration, isNull);

      events.add(celebrationEvent());
      await pumpEventQueue();
      expect(store.celebration?.effect, CelebrationEffect.fireworks);

      store.clearCelebration();
      expect(store.celebration, isNull);
      store.dispose();
    });

    test('stream state pushes reach their listeners', () async {
      final store = build();
      await store.connect();
      final pushes = <StreamPush>[];
      final sub = store.streamPushes.listen(pushes.add);

      events
        ..add(
          const HermesEvent(
            topic: 'video-playback-by-id.42',
            type: 'viewcount',
            data: {'type': 'viewcount', 'viewers': 12},
          ),
        )
        ..add(
          const HermesEvent(
            topic: 'video-playback-by-id.7',
            type: 'stream-down',
            data: {'type': 'stream-down'},
          ),
        )
        ..add(
          const HermesEvent(
            topic: 'broadcast-settings-update.42',
            type: 'broadcast_settings_update',
            data: {'status': 'Hi'},
          ),
        );
      await pumpEventQueue();

      expect(pushes, hasLength(2));
      expect((pushes.first as ViewerCountPush).viewers, 12);
      expect((pushes.last as BroadcastSettingsPush).title, 'Hi');
      await sub.cancel();
      store.dispose();
    });

    test('creator goals are tracked and a reached one is said once', () async {
      final store = build();
      await store.connect();
      final reached = <CreatorGoal>[];
      final sub = store.goalsReached.listen(reached.add);

      HermesEvent goal(String type, num current, {String id = 'g'}) =>
          HermesEvent(
            topic: 'creator-goals-events-v1.42',
            type: type,
            data: {
              'goal': {
                'id': id,
                'contributionType': 'FOLLOWERS',
                'state': 'STARTED',
                'currentContributions': current,
                'targetContributions': 10,
              },
            },
          );

      events
        ..add(goal('goal_created', 2))
        ..add(goal('goal_created', 1, id: 'h'));
      await pumpEventQueue();
      expect(store.goals.map((g) => g.id), ['g', 'h']);
      expect(store.goals.first.kind, CreatorGoalKind.followers);

      events
        ..add(goal('goal_updated', 10))
        ..add(goal('goal_achieved', 10))
        ..add(goal('goal_updated', 11));
      await pumpEventQueue();
      expect(reached.map((g) => g.id), ['g']);
      expect(store.goals.first.current, 11);

      events.add(goal('goal_ended', 11));
      await pumpEventQueue();
      expect(store.goals.map((g) => g.id), ['h']);
      await sub.cancel();
      store.dispose();
    });

    test('a goal long past its target when first seen is not said', () async {
      final store = build();
      await store.connect();
      final reached = <CreatorGoal>[];
      final sub = store.goalsReached.listen(reached.add);

      HermesEvent live(String pubsub) {
        final decoded = jsonDecode(pubsub) as Map<String, dynamic>;
        return HermesEvent(
          topic: 'creator-goals-events-v1.42',
          type: decoded['type'] as String,
          data: decoded['data'] as Map<String, dynamic>,
        );
      }

      events
        ..add(live(hermesGoalPastTarget))
        ..add(live(hermesGoalPastTargetNext))
        ..add(
          live(
            hermesGoalPastTarget.replaceFirst('goal_updated', 'goal_achieved'),
          ),
        );
      await pumpEventQueue();
      expect(reached, isEmpty);
      expect(store.goals, isEmpty);

      events.add(live(hermesGoalAchieved));
      await pumpEventQueue();
      expect(reached.map((g) => g.id), ['3NVmOjWKk3jpGY7GRc7lBSJNVQu']);
      await sub.cancel();
      store.dispose();
    });

    test('a goal first seen past its target shows again once the streamer '
        'raises the target', () async {
      final store = build();
      await store.connect();
      final reached = <CreatorGoal>[];
      final sub = store.goalsReached.listen(reached.add);

      HermesEvent live(String pubsub) {
        final decoded = jsonDecode(pubsub) as Map<String, dynamic>;
        return HermesEvent(
          topic: 'creator-goals-events-v1.42',
          type: decoded['type'] as String,
          data: decoded['data'] as Map<String, dynamic>,
        );
      }

      events
        ..add(live(hermesGoalPastTarget))
        ..add(
          live(
            hermesGoalPastTargetNext.replaceFirst(
              '"targetContributions":100',
              '"targetContributions":400',
            ),
          ),
        );
      await pumpEventQueue();
      expect(store.goals.map((g) => g.id), ['3NAiO67h6fbhlqp65sHT9D09NaB']);
      expect(store.goals.single.target, 400);
      expect(store.bannerGoals.map((g) => g.id), [
        '3NAiO67h6fbhlqp65sHT9D09NaB',
      ]);
      expect(reached, isEmpty);

      events.add(
        live(
          hermesGoalPastTargetNext
              .replaceFirst(
                '"currentContributions":346',
                '"currentContributions":400',
              )
              .replaceFirst(
                '"targetContributions":100',
                '"targetContributions":400',
              ),
        ),
      );
      await pumpEventQueue();
      expect(reached.map((g) => g.id), ['3NAiO67h6fbhlqp65sHT9D09NaB']);
      await sub.cancel();
      store.dispose();
    });

    group('goals on open', () {
      ChannelEventsStore open(Object? body, {int status = 200}) {
        final dio = Dio();
        DioAdapter(dio: dio).onPost(
          'https://gql.twitch.tv/gql',
          (server) => server.reply(status, body),
          data: Matchers.any,
        );
        return ChannelEventsStore(
          channelId: '124835948',
          channelLogin: 'ddg',
          client: hermes,
          pointsService: points,
          communityService: TwitchCommunityService(dio),
        );
      }

      HermesEvent followers(int current) => HermesEvent(
        topic: 'creator-goals-events-v1.124835948',
        type: 'goal_updated',
        data: {
          'goal': {
            'id': '3LgCXO6W3fvKyCm4RBYJIWDU3cd',
            'contributionType': 'FOLLOWERS',
            'state': 'ACTIVE',
            'currentContributions': current,
            'targetContributions': 2480000,
          },
        },
      );

      test('the active goals show at once, one already past its target '
          'does not', () {
        fakeAsync((async) {
          final store = open(creatorGoalsResponse);
          final reached = <CreatorGoal>[];
          store.goalsReached.listen(reached.add);
          unawaited(store.connect());
          async.elapse(_tick);

          expect(store.goals.map((g) => g.id), [
            '3LgCXO6W3fvKyCm4RBYJIWDU3cd',
          ]);

          events.add(
            HermesEvent(
              topic: 'creator-goals-events-v1.124835948',
              type: 'goal_updated',
              data: {
                'goal': {
                  'id': '3NAiO67h6fbhlqp65sHT9D09NaB',
                  'contributionType': 'NEW_SUBS',
                  'state': 'ACTIVE',
                  'currentContributions': 367,
                  'targetContributions': 100,
                },
              },
            ),
          );
          async.flushMicrotasks();
          expect(reached, isEmpty);
          expect(store.goals.map((g) => g.id), [
            '3LgCXO6W3fvKyCm4RBYJIWDU3cd',
          ]);

          events.add(followers(2480000));
          async.flushMicrotasks();
          expect(reached.map((g) => g.id), ['3LgCXO6W3fvKyCm4RBYJIWDU3cd']);
          store.dispose();
        });
      });

      test('a goal Hermes already sent keeps its newer numbers', () {
        fakeAsync((async) {
          final store = open(creatorGoalsResponse);
          unawaited(store.connect());
          events.add(followers(2473600));
          async.elapse(_tick);

          expect(store.goals.single.id, '3LgCXO6W3fvKyCm4RBYJIWDU3cd');
          expect(store.goals.single.current, 2473600);
          store.dispose();
        });
      });

      test('a goal Hermes ended before the read is not brought back', () {
        fakeAsync((async) {
          final store = open(creatorGoalsResponse);
          unawaited(store.connect());
          events.add(
            HermesEvent(
              topic: 'creator-goals-events-v1.124835948',
              type: 'goal_ended',
              data: {
                'goal': {'id': '3LgCXO6W3fvKyCm4RBYJIWDU3cd'},
              },
            ),
          );
          async.elapse(_tick);

          expect(
            store.goals.map((g) => g.id),
            isNot(contains('3LgCXO6W3fvKyCm4RBYJIWDU3cd')),
          );
          store.dispose();
        });
      });

      test('a failed read leaves no goal', () {
        fakeAsync((async) {
          final store = open({'error': 'boom'}, status: 500);
          unawaited(store.connect());
          async.elapse(_tick);

          expect(store.goals, isEmpty);
          store.dispose();
        });
      });
    });

    group('creator goal banner', () {
      HermesEvent goal(
        String type, {
        num? current = 2,
        String id = 'g',
        String state = 'STARTED',
      }) => HermesEvent(
        topic: 'creator-goals-events-v1.42',
        type: type,
        data: {
          'goal': {
            'id': id,
            'contributionType': 'SUBS',
            'state': state,
            'currentContributions': ?current,
            if (current != null) 'targetContributions': 10,
          },
        },
      );

      List<String> ids(ChannelEventsStore store) => [
        for (final goal in store.bannerGoals) goal.id,
      ];

      test('an ended event without numbers removes the goal', () async {
        final store = build();
        await store.connect();
        events
          ..add(goal('goal_created'))
          ..add(goal('goal_created', id: 'h'));
        await pumpEventQueue();

        events
          ..add(goal('goal_ended', current: null))
          ..add(goal('goal_updated', current: null, id: 'h', state: 'ENDED'));
        await pumpEventQueue();
        expect(store.goals, isEmpty);
        store.dispose();
      });

      test('a reached goal goes away on its own after a while', () {
        fakeAsync((async) {
          final store = build();
          unawaited(store.connect());
          events
            ..add(goal('goal_created'))
            ..add(goal('goal_created', id: 'h'));
          async.flushMicrotasks();

          events.add(goal('goal_achieved', current: 10));
          async
            ..flushMicrotasks()
            ..elapse(kReachedGoalShownFor - _tick);
          expect(ids(store), ['g', 'h']);
          expect(store.goals.first.isReached, isTrue);

          async.elapse(_tick);
          expect(ids(store), ['h']);
          expect(store.goals.map((g) => g.id), ['g', 'h']);

          events.add(goal('goal_updated', current: 11));
          async.flushMicrotasks();
          expect(ids(store), ['h']);
          store.dispose();
        });
      });

      test('a goal already reached when it arrives is not shown', () {
        fakeAsync((async) {
          final store = build();
          unawaited(store.connect());
          events
            ..add(goal('goal_updated', current: 12))
            ..add(goal('goal_updated', current: 13));
          async.flushMicrotasks();
          expect(store.bannerGoals, isEmpty);
          expect(store.goals, isEmpty);
          store.dispose();
        });
      });

      test('a dismissed goal stays hidden, another one still shows', () async {
        final store = build();
        await store.connect();
        events.add(goal('goal_created'));
        await pumpEventQueue();

        store.dismissGoal('g');
        expect(store.bannerGoals, isEmpty);

        events
          ..add(goal('goal_updated', current: 5))
          ..add(goal('goal_created', id: 'h'));
        await pumpEventQueue();
        expect(ids(store), ['h']);
        expect(store.goals.map((g) => g.id), ['g', 'h']);
        expect(store.goals.first.current, 5);
        store.dispose();
      });

      test('disposing cancels the pending removal', () {
        fakeAsync((async) {
          final store = build();
          unawaited(store.connect());
          events.add(goal('goal_achieved', current: 10));
          async.flushMicrotasks();
          store.dispose();
          expect(async.pendingTimers, isEmpty);
        });
      });
    });

    test('a creator goal is kept when it is an object', () async {
      final store = build();
      await store.connect();

      events.add(
        const HermesEvent(
          topic: 'creator-goals-events-v1.42',
          type: 'goal_updated',
          data: {
            'goal': {'id': 'g', 'currentContributions': 3},
          },
        ),
      );
      await pumpEventQueue();
      expect(store.creatorGoal, {'id': 'g', 'currentContributions': 3});

      events.add(
        const HermesEvent(
          topic: 'creator-goals-events-v1.42',
          type: 'goal_updated',
          data: {'goal': 'nope'},
        ),
      );
      await pumpEventQueue();
      expect(store.creatorGoal, {'id': 'g', 'currentContributions': 3});
      store.dispose();
    });

    test("the viewer's own topic refreshes the balance", () {
      fakeAsync((async) {
        final store = build(viewerId: '7');
        unawaited(store.connect());
        async.flushMicrotasks();
        verifyFetches(1);

        events.add(
          const HermesEvent(
            topic: 'community-points-user-v1.7',
            type: 'points-earned',
            data: {},
          ),
        );
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 2));

        verifyFetches(1);
        store.dispose();
      });
    });

    test('a burst of points events costs one request', () {
      fakeAsync((async) {
        final store = build();
        unawaited(store.connect());
        async.flushMicrotasks();
        verifyFetches(1);

        for (var i = 0; i < 5; i++) {
          events.add(
            const HermesEvent(
              topic: 'community-points-channel-v1.42',
              type: 'reward-redeemed',
              data: {},
            ),
          );
          async.flushMicrotasks();
          async.elapse(const Duration(milliseconds: 300));
        }
        verifyNoFetch();

        async.elapse(const Duration(seconds: 2));
        verifyFetches(1);

        events.add(
          const HermesEvent(
            topic: 'predictions-channel-v1.42',
            type: 'event-updated',
            data: {},
          ),
        );
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 2));
        verifyFetches(1);
        store.dispose();
      });
    });
  });

  group('celebrations', () {
    test('the same event plays once', () async {
      final store = build();
      await store.connect();

      events.add(celebrationEvent(id: 'gift-1'));
      await pumpEventQueue();
      expect(store.celebration, isNotNull);
      store.clearCelebration();

      events.add(celebrationEvent(id: 'gift-1'));
      await pumpEventQueue();
      expect(store.celebration, isNull);

      // Without an id there is nothing to de-duplicate on.
      events
        ..add(celebrationEvent())
        ..add(celebrationEvent());
      await pumpEventQueue();
      expect(store.celebration, isNotNull);
      store.dispose();
    });

    test('only the last fifty are remembered', () async {
      final store = build();
      await store.connect();

      Future<bool> plays(String id) async {
        store.clearCelebration();
        events.add(celebrationEvent(id: id));
        await pumpEventQueue();
        return store.celebration != null;
      }

      for (var i = 0; i <= 50; i++) {
        expect(await plays('e$i'), isTrue);
      }

      // e0 was evicted by e50; e2 is still remembered.
      expect(await plays('e0'), isTrue);
      expect(await plays('e2'), isFalse);
      store.dispose();
    });

    test('the preview cycles through every effect, then the sizes', () {
      final store = build();
      final seen = <(CelebrationEffect, CelebrationIntensity)>[];

      for (var i = 0; i < 6; i++) {
        store.playPreviewCelebration();
        final celebration = store.celebration!;
        seen.add((celebration.effect, celebration.intensity));
        expect(celebration.eventId, isNull);
      }

      expect(seen.map((e) => e.$1).take(5).toSet(), hasLength(5));
      expect(seen.take(5).map((e) => e.$2).toSet(), {
        CelebrationIntensity.cool,
      });
      expect(seen.last, (
        CelebrationEffect.fireworks,
        CelebrationIntensity.noice,
      ));
    });
  });

  group('polling', () {
    test('a signed-in viewer is polled every minute', () {
      fakeAsync((async) {
        final store = build(tokenProvider: () async => 'tok');
        unawaited(store.connect());
        async.flushMicrotasks();
        verifyFetches(1);

        async.elapse(const Duration(seconds: 59));
        verifyNoFetch();
        async.elapse(const Duration(seconds: 1));
        verifyFetches(1);
        async.elapse(const Duration(minutes: 2));
        verifyFetches(2);
        store.dispose();
      });
    });

    test('a signed-out viewer is not polled', () {
      fakeAsync((async) {
        final store = build(tokenProvider: () async => null);
        unawaited(store.connect());
        async.flushMicrotasks();
        verifyFetches(1);

        async.elapse(const Duration(minutes: 5));
        verifyNoFetch();
        store.dispose();
      });
    });

    test('without a channel login nothing is polled', () {
      fakeAsync((async) {
        final store = build(channelLogin: null, tokenProvider: () async => 't');
        unawaited(store.connect());
        async.elapse(const Duration(minutes: 5));

        verifyNoFetch();
        store.dispose();
      });
    });
  });

  group('lifecycle', () {
    test('pause stops the socket and every timer', () {
      fakeAsync((async) {
        final store = build(tokenProvider: () async => 'tok');
        unawaited(store.connect());
        async.flushMicrotasks();
        verifyFetches(1);

        events.add(
          const HermesEvent(
            topic: 'community-points-channel-v1.42',
            type: 'reward-redeemed',
            data: {},
          ),
        );
        async.flushMicrotasks();
        store.pause();
        async.elapse(const Duration(minutes: 5));

        verify(() => hermes.pause()).called(1);
        verifyNoFetch();
        store.dispose();
      });
    });

    test('resume reconnects, catches up and polls again', () {
      fakeAsync((async) {
        final store = build(tokenProvider: () async => 'tok');
        unawaited(store.connect());
        async.flushMicrotasks();
        store.pause();
        verifyFetches(1);

        unawaited(store.resume());
        async.flushMicrotasks();
        verify(() => hermes.resume()).called(1);
        verifyFetches(1);

        async.elapse(const Duration(seconds: 60));
        verifyFetches(1);
        store.dispose();
      });
    });

    test('resume before connect does nothing', () async {
      final store = build(tokenProvider: () async => 'tok');

      await store.resume();

      verifyNever(() => hermes.resume());
      verifyNoFetch();
    });

    test('dispose closes the client and ignores later events', () async {
      final store = build();
      await store.connect();

      store.dispose();
      events.add(celebrationEvent());
      await pumpEventQueue();

      verify(() => hermes.dispose()).called(1);
      expect(store.celebration, isNull);
    });
  });

  group('audience labels', () {
    HermesEvent labels(List<Map<String, Object?>> list) => HermesEvent(
      topic: 'content-classification-labels-v1.42',
      type: '',
      data: {'jitter': 0, 'content_classification_labels': list},
    );

    test('live label changes keep the enabled ones', () async {
      final store = build();
      await store.connect();
      expect(store.contentLabels, isNull);

      events.add(
        labels([
          {'label_id': 'Gambling', 'is_enabled': true},
          {'label_id': 'SexualThemes', 'is_enabled': false},
          {'label_id': 'ProfanityVulgarity', 'is_enabled': true},
          {'is_enabled': true},
        ]),
      );
      await pumpEventQueue();
      expect(store.contentLabels, ['Gambling', 'ProfanityVulgarity']);

      events.add(labels([]));
      await pumpEventQueue();
      expect(store.contentLabels, isEmpty);
      store.dispose();
    });

    test('an unreadable update changes nothing', () async {
      final store = build();
      await store.connect();
      events.add(
        const HermesEvent(
          topic: 'content-classification-labels-v1.42',
          type: '',
          data: {'content_classification_labels': 'junk'},
        ),
      );
      await pumpEventQueue();
      expect(store.contentLabels, isNull);
      store.dispose();
    });

    test('paid promotion is read once, false when unknown', () async {
      var asked = 0;
      final store = ChannelEventsStore(
        channelId: '42',
        client: hermes,
        pointsService: points,
        paidPromotionOf: (id) async {
          asked++;
          expect(id, '42');
          return true;
        },
      );
      expect(store.paidPromotion, isFalse);
      await store.connect();
      await pumpEventQueue();
      expect(store.paidPromotion, isTrue);
      expect(asked, 1);
      store.dispose();
    });
  });

  group('Bits balance and gift counter', () {
    test('the viewer\'s Bits balance follows its topic', () async {
      final store = build(viewerId: '7');
      await store.connect();
      verify(
        () => hermes.subscribeAll(
          any(
            that: allOf(
              contains('user-bits-updates-v1.7'),
              contains('channel-sub-gifts-v1.42'),
            ),
          ),
        ),
      ).called(1);
      expect(store.bitsBalance, isNull);

      events.add(
        const HermesEvent(
          topic: 'user-bits-updates-v1.7',
          type: 'balance_update',
          data: {'balance': 1250, 'change_in_balance': -100},
        ),
      );
      events.add(
        const HermesEvent(
          topic: 'user-bits-updates-v1.8',
          type: 'balance_update',
          data: {'balance': 9},
        ),
      );
      events.add(
        const HermesEvent(
          topic: 'user-bits-updates-v1.7',
          type: 'balance_update',
          data: {'balance': 'lots'},
        ),
      );
      await pumpEventQueue();
      expect(store.bitsBalance, 1250);
      store.dispose();
    });

    test('gifts in this channel add up once each', () async {
      final store = build();
      await store.connect();
      HermesEvent gift(
        String uuid,
        Object count, {
        String channel = '42',
        String type = 'mystery-gift-purchase',
      }) => HermesEvent(
        topic: 'channel-sub-gifts-v1.42',
        type: type,
        data: {'uuid': uuid, 'count': count, 'channel_id': channel},
      );
      events
        ..add(gift('a', 5))
        ..add(gift('a', 5))
        ..add(gift('b', 1))
        ..add(gift('c', 3, channel: '43'))
        ..add(gift('d', -2))
        ..add(gift('e', 1, type: 'sub-gift'))
        ..add(gift('f', 5, type: 'subgift'));
      await pumpEventQueue();
      expect(store.giftedSinceJoining, 6);
      store.dispose();
    });
  });

  group('private callouts and prediction wins', () {
    Map<String, dynamic> callout(String id) => {
      'private_callout': {
        'id': id,
        'type': 'weekly_rewards',
        'body': 'Keep watching to earn rewards!',
        'render_style': 'default',
        'thumbnail_url': '',
        'actions': [
          {
            'id': 'a',
            'type': 'link',
            'body': 'Learn more',
            'url': 'javascript:x',
          },
          {
            'id': 'b',
            'type': 'link',
            'body': 'Learn more',
            'url': 'https://www.twitch.tv/settings',
          },
        ],
      },
    };

    test('a callout for this viewer and channel is said once', () async {
      final store = build(viewerId: '7');
      final shown = [];
      store.privateCallouts.listen(shown.add);
      await store.connect();
      for (final topic in [
        'private-callout.7.42',
        'private-callout.7.42',
        'private-callout.7.43',
      ]) {
        events.add(
          HermesEvent(
            topic: topic,
            type: 'private_callout',
            data: callout('c1'),
          ),
        );
      }
      await pumpEventQueue();

      expect(shown, hasLength(1));
      expect(
        shown.single.actionUrl.toString(),
        'https://www.twitch.tv/settings',
      );
      store.dispose();
    });

    test('a won prediction on the viewer topic is celebrated once', () async {
      final store = build(viewerId: '7');
      final wins = [];
      store.predictionWins.listen(wins.add);
      await store.connect();
      Map<String, dynamic> result(String type) => {
        'timestamp': '2026-11-09T20:00:00Z',
        'prediction': {
          'id': 'p1',
          'event_id': 'e1',
          'outcome_id': 'o1',
          'channel_id': '42',
          'points': 500,
          'result': {
            'type': type,
            'points_won': 1250,
            'is_acknowledged': false,
          },
        },
      };
      for (final (topic, type) in [
        ('predictions-user-v1.7', 'LOSE'),
        ('predictions-channel-v1.42', 'WIN'),
        ('predictions-user-v1.7', 'WIN'),
        ('predictions-user-v1.7', 'WIN'),
      ]) {
        events.add(
          HermesEvent(
            topic: topic,
            type: 'prediction-result',
            data: result(type),
          ),
        );
      }
      await pumpEventQueue();

      expect(wins.map((w) => w.points), [1250]);
      store.dispose();
    });
  });

  group('auto-claiming the bonus chest', () {
    test('on, with a session, a chest is claimed once as it appears', () async {
      whenChest('chest', balance: 500);
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();

      verify(
        () => points.claimBonus(
          channelId: '42',
          claimId: 'chest',
          authToken: 'tok',
        ),
      ).called(1);
    });

    test('off, nothing is claimed even when a chest appears', () async {
      whenChest('chest');
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => false,
      );

      await store.refreshPoints();
      await pumpEventQueue();

      verifyNeverClaimed();
    });

    test('on but no setting provider at all claims nothing', () async {
      whenChest('chest');
      final store = build(viewerId: '7', tokenProvider: () async => 'tok');

      await store.refreshPoints();
      await pumpEventQueue();

      verifyNeverClaimed();
    });

    test('the same chest is claimed once across repeated refreshes', () async {
      whenChest('chest');
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();
      await store.refreshPoints();
      await pumpEventQueue();

      verifyClaimed(1);
    });

    test('a chest that failed on a recoverable error is tried again', () async {
      whenChest('chest');
      var calls = 0;
      when(
        () => points.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async {
        calls++;
        return calls == 1 ? 'request_failed' : null;
      });
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();
      await store.refreshPoints();
      await pumpEventQueue();

      verifyClaimed(2);
    });

    test('a different chest is claimed again', () async {
      whenChest('chest-1');
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();

      whenChest('chest-2');
      await store.refreshPoints();
      await pumpEventQueue();

      verify(
        () => points.claimBonus(
          channelId: '42',
          claimId: 'chest-1',
          authToken: 'tok',
        ),
      ).called(1);
      verify(
        () => points.claimBonus(
          channelId: '42',
          claimId: 'chest-2',
          authToken: 'tok',
        ),
      ).called(1);
    });

    test('signed out, nothing is auto-claimed when a chest appears', () async {
      whenChest('chest');
      final store = build(
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();

      verifyNeverClaimed();
    });

    test('no Twitch session: auto-claim does nothing silently, no throw', () {
      whenChest('chest');
      fakeAsync((async) {
        final store = build(
          viewerId: '7',
          tokenProvider: () async => null,
          shouldAutoClaimBonus: () => true,
        );

        unawaited(store.refreshPoints());
        async.flushMicrotasks();

        verifyNeverClaimed();
        store.dispose();
      });
    });

    test('an integrity refusal stops auto-claim for the rest of the '
        'session', () async {
      whenChest('chest-1');
      when(
        () => points.claimBonus(
          channelId: any(named: 'channelId'),
          claimId: any(named: 'claimId'),
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => 'failed integrity check');
      final store = build(
        viewerId: '7',
        tokenProvider: () async => 'tok',
        shouldAutoClaimBonus: () => true,
      );

      await store.refreshPoints();
      await pumpEventQueue();
      expect(store.isIntegrityBlocked(claimAction), isTrue);

      whenChest('chest-2');
      await store.refreshPoints();
      await pumpEventQueue();

      verifyClaimed(1);
    });
  });

  test('a logged-out viewer gets no community moments', () async {
    final store = build();
    final moments = [];
    store.communityMoments.listen(moments.add);
    await store.connect();
    events.add(
      const HermesEvent(
        topic: 'community-moments-channel-v1.42',
        type: 'active',
        data: {'moment_id': 'm1', 'channel_id': '42'},
      ),
    );
    await pumpEventQueue();
    expect(moments, isEmpty);
    store.dispose();
  });
}
