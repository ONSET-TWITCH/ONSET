import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/models/channel_leaderboards.dart';
import 'package:onset/models/creator_goal.dart';

import '../fixtures/chat_identity_payloads.dart';
import '../fixtures/community_goal_payloads.dart';
import '../fixtures/community_gql_payloads.dart';
import '../fixtures/drops_gql_payloads.dart';
import '../fixtures/legendary_payloads.dart';
import '../fixtures/live_together_payloads.dart';
import '../fixtures/unban_request_payloads.dart';
import '../fixtures/weekly_rewards_payloads.dart';

const _gql = 'https://gql.twitch.tv/gql';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late TwitchCommunityService service;
  late List<RequestOptions> requests;

  setUp(() {
    dio = Dio(BaseOptions());
    adapter = DioAdapter(dio: dio);
    requests = [];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.next(options);
        },
      ),
    );
    service = TwitchCommunityService(dio);
  });

  void reply(Object? body, {int status = 200}) => adapter.onPost(
    _gql,
    (server) => server.reply(status, body),
    data: Matchers.any,
  );

  Map<String, dynamic> sent() {
    final data = requests.single.data;
    return Map<String, dynamic>.from(
      data is String ? jsonDecode(data) as Map : data as Map,
    );
  }

  group('getResubNotification', () {
    test('asks for the channel resub with the viewer token', () async {
      reply(resubNotificationResponse);

      final resub = await service.getResubNotification(
        channelId: '42',
        authToken: 'tok',
      );

      expect(resub?.months, 14);
      expect(sent()['operationName'], 'ChannelResubNotificationQuery');
      expect(sent()['variables'], {'channelId': '42'});
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('sends nothing without a token or with a bad channel id', () async {
      expect(
        await service.getResubNotification(channelId: '42', authToken: ''),
        isNull,
      );
      expect(
        await service.getResubNotification(channelId: 'x', authToken: 'tok'),
        isNull,
      );
      expect(requests, isEmpty);
    });

    test('answers null on a server failure', () async {
      reply({'error': 'boom'}, status: 500);

      expect(
        await service.getResubNotification(channelId: '42', authToken: 'tok'),
        isNull,
      );
    });
  });

  group('getLeaderboards', () {
    test('asks anonymously for the boards and the settings', () async {
      reply(leaderboardsResponse);

      final boards = await service.getLeaderboards(channelId: '42');

      expect(boards?.kinds, [LeaderboardKind.cheers, LeaderboardKind.gifts]);
      expect(sent()['operationName'], 'ChannelLeaderboardsQuery');
      expect(sent()['variables'], {
        'channelId': '42',
        'fetchChannelSettings': true,
      });
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('adds the viewer token when there is one', () async {
      reply(leaderboardsResponse);

      await service.getLeaderboards(channelId: '42', authToken: 'tok');

      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('answers null on an error or a bad id', () async {
      reply({
        'errors': [
          {'message': 'service error'},
        ],
      });

      expect(await service.getLeaderboards(channelId: '42'), isNull);
      expect(await service.getLeaderboards(channelId: '4 2'), isNull);
    });
  });

  group('getShoutoutProfile', () {
    test('reads the profile anonymously without a token', () async {
      reply(shoutoutResponse);

      final profile = await service.getShoutoutProfile(
        channelLogin: 'SomeChannel',
        targetLogin: 'Target',
      );

      expect(profile?.displayName, 'Target');
      expect(profile?.following, isNull);
      expect(sent()['operationName'], 'ShoutoutQuery');
      expect(sent()['variables'], {
        'channelLogin': 'somechannel',
        'targetLogin': 'target',
      });
    });

    test('adds whether the viewer follows with a token', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: (options.data as Map)['operationName'] == 'ShoutoutQuery'
                  ? shoutoutResponse
                  : followingShoutoutStatusResponse,
            ),
          ),
        ),
      );

      final profile = await service.getShoutoutProfile(
        channelLogin: 'somechannel',
        targetLogin: 'target',
        authToken: 'tok',
      );

      expect(profile?.following, isTrue);
      expect(requests, hasLength(2));
      expect(requests.first.headers.containsKey('Authorization'), isFalse);
      expect(requests.last.headers['Authorization'], 'OAuth tok');
    });

    test('a bad login is never sent', () async {
      expect(
        await service.getShoutoutProfile(
          channelLogin: 'some channel',
          targetLogin: 'target',
        ),
        isNull,
      );
      expect(requests, isEmpty);
    });
  });
  group('getDropCampaigns', () {
    test('asks with the viewer token for the progress', () async {
      reply(signedInDropCampaignsResponse());

      final campaigns = await service.getDropCampaigns(
        channelId: '42',
        authToken: 'tok',
      );

      expect(campaigns, hasLength(1));
      expect(sent()['operationName'], 'ViewerDropsCampaignsQuery');
      expect(sent()['variables'], {'channelID': '42'});
      expect(sent()['query'], contains('TimeBasedDropSelfEdgeFragment'));
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('asks without the viewer fields when logged out', () async {
      reply(anonymousDropCampaignsResponse);

      final campaigns = await service.getDropCampaigns(channelId: '42');

      expect(campaigns!.single.drops.single.progress, isNull);
      expect(sent()['query'], isNot(contains('self')));
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('sends nothing for a bad id and answers null on failure', () async {
      expect(await service.getDropCampaigns(channelId: 'x'), isNull);
      expect(requests, isEmpty);

      reply({'error': 'boom'}, status: 500);
      expect(await service.getDropCampaigns(channelId: '42'), isNull);
    });
  });
  group('getAvailableDropCampaigns', () {
    test('asks for the open reward campaigns', () async {
      reply(rewardCampaignsResponse());

      final campaigns = await service.getAvailableDropCampaigns(
        authToken: 'tok',
      );

      expect(campaigns, hasLength(2));
      expect(sent()['operationName'], 'RewardCampaignsAvailableToUser');
      expect(sent()['query'], contains('rewardCampaignsAvailableToUser'));
      expect(sent()['query'], isNot(contains('dropCampaigns')));
    });
  });

  group('getCurrentDropSession', () {
    test('asks with the watched channel id', () async {
      reply(dropSessionResponse(channelId: '42'));

      final (known, session) = await service.getCurrentDropSession(
        channelId: '42',
        authToken: 'tok',
      );

      expect(known, isTrue);
      expect(session!.channelId, '42');
      expect(sent()['variables'], {'channelID': '42'});
      expect(sent()['query'], contains('dropCurrentSession(channelID:'));
    });

    test('sends nothing for a bad id or no token', () async {
      expect(
        await service.getCurrentDropSession(channelId: 'x', authToken: 'tok'),
        (false, null),
      );
      expect(
        await service.getCurrentDropSession(channelId: '42', authToken: ''),
        (false, null),
      );
      expect(requests, isEmpty);
    });
  });
  group('getCreatorGoals', () {
    test('reads the active goals anonymously', () async {
      reply(creatorGoalsResponse);

      final goals = await service.getCreatorGoals(channelId: '124835948');

      expect(goals?.map((g) => g.id), [
        '3NAiO67h6fbhlqp65sHT9D09NaB',
        '3LgCXO6W3fvKyCm4RBYJIWDU3cd',
      ]);
      expect(goals?.first.kind, CreatorGoalKind.newSubs);
      expect(goals?.first.isReached, isTrue);
      expect(goals?.last.current, 2473500);
      expect(goals?.last.target, 2480000);
      expect(goals?.last.isReached, isFalse);
      expect(sent()['variables'], {'id': '124835948'});
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('answers null on an error, a bad shape or a bad id', () async {
      reply({'error': 'boom'}, status: 500);
      expect(await service.getCreatorGoals(channelId: '42'), isNull);

      adapter.reset();
      reply({
        'data': {'user': null},
      });
      expect(await service.getCreatorGoals(channelId: '42'), isNull);

      requests.clear();
      expect(await service.getCreatorGoals(channelId: 'x'), isNull);
      expect(requests, isEmpty);
    });
  });

  group('getCommunityGoals', () {
    test('reads the goals, then the viewer contributions', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final data = options.data;
            final body = data is String ? jsonDecode(data) : data;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: body['operationName'] == 'CommunityGoalQuery'
                    ? communityGoalsResponse([communityGoalFixture()])
                    : goalContributionsResponse({'goal-1': 500}),
              ),
            );
          },
        ),
      );

      final goals = await service.getCommunityGoals(
        channelId: '42',
        authToken: 'tok',
      );

      expect(goals!.single.contributedThisStream, 500);
      expect(requests, hasLength(2));
      expect(requests.first.headers.containsKey('Authorization'), isFalse);
      expect(requests.last.headers['Authorization'], 'OAuth tok');
      final second = requests.last.data;
      expect(
        (second is String ? jsonDecode(second) : second)['operationName'],
        'CommunityGoalUserContributionsQuery',
      );
    });

    test('logged out, asks only for the goals', () async {
      reply(communityGoalsResponse([communityGoalFixture()]));

      final goals = await service.getCommunityGoals(channelId: '42');

      expect(goals!.single.contributedThisStream, 0);
      expect(sent()['operationName'], 'CommunityGoalQuery');
      expect(sent()['variables'], {'id': '42'});
    });

    test('a bad id sends nothing, a failure is null', () async {
      expect(await service.getCommunityGoals(channelId: 'x'), isNull);
      expect(requests, isEmpty);
      reply({'error': 'boom'}, status: 500);
      expect(await service.getCommunityGoals(channelId: '42'), isNull);
    });
  });

  group('weekly rewards and unlockable emotes', () {
    test('weekly rewards are read with the viewer token', () async {
      reply(weeklyRewardsResponse());

      final rewards = await service.getWeeklyRewards(
        channelId: '1000',
        authToken: 'tok',
      );

      expect(rewards!.daysShown, 2);
      final data = requests.single.data as Map;
      expect(data['operationName'], 'WeeklyVisitRewardsQuery');
      expect(data['query'], contains('weeklyVisitRewards'));
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('no token or a bad channel asks nothing', () async {
      expect(
        await service.getWeeklyRewards(channelId: '1000', authToken: ''),
        isNull,
      );
      expect(
        await service.getWeeklyRewards(channelId: 'x', authToken: 'tok'),
        isNull,
      );
      expect(requests, isEmpty);
    });

    test('a failed read hides the card', () async {
      reply(null, status: 500);
      expect(
        await service.getWeeklyRewards(channelId: '1000', authToken: 'tok'),
        isNull,
      );
    });

    test('unlockable emotes are the tier 1 ones, read anonymously', () async {
      reply(unlockableEmotesResponse);

      final emotes = await service.getUnlockableEmotes(channelId: '1000');

      expect(emotes!.map((e) => e.id), ['emotesv2_aaa', '301']);
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('hype chests', () {
    test('the collection is read with the token when there is one', () async {
      reply(legendarySeasonResponse());

      final collection = await service.getLegendaryCollection(
        channelId: '1000',
        authToken: 'tok',
      );

      expect(collection!.unopenedChests, 3);
      final data = requests.single.data as Map;
      expect(data['operationName'], 'LegendaryEmoteCollection');
      expect(data['variables'], {'channelID': '1000'});
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('no season or a failure is nothing', () async {
      reply(noLegendarySeasonResponse);
      expect(await service.getLegendaryCollection(channelId: '1000'), isNull);
      expect(await service.getLegendaryCollection(channelId: 'x'), isNull);
    });
  });

  group('live together', () {
    test('asks for the co-streamers by login, anonymously', () async {
      reply(costreamResponse());

      final roster = await service.getCostreamers(channelLogin: 'ThisChannel');

      expect(roster?.host?.login, 'hostchannel');
      expect(sent()['operationName'], 'CostreamersRoster');
      expect(sent()['variables'], {'login': 'thischannel'});
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('asks for the guest star call by channel id', () async {
      reply(guestStarResponse());

      final session = await service.getGuestStarSession(channelId: '1000');

      expect(session?.members, hasLength(2));
      expect(sent()['operationName'], 'GuestStarSessionViewerQuery');
      expect(sent()['variables'], {'channelID': '1000'});
    });

    test('returns null on a failure or a bad id, without asking', () async {
      reply(null, status: 500);

      expect(await service.getGuestStarSession(channelId: '1000'), isNull);
      expect(await service.getGuestStarSession(channelId: 'x'), isNull);
      expect(await service.getCostreamers(channelLogin: 'a b'), isNull);
      expect(requests, hasLength(1));
    });
  });

  group('getEmoteBitsThreshold', () {
    test('asks the emote card for the tier, anonymously', () async {
      reply({
        'data': {
          'emote': {
            'id': '1',
            'bitsBadgeTierSummary': {'threshold': 5000, 'self': null},
          },
          'user': null,
        },
      });

      expect(await service.getEmoteBitsThreshold(emoteId: '1'), 5000);
      expect(sent()['operationName'], 'EmoteCard');
      expect(sent()['variables'], {'emoteId': '1'});
    });

    test('refuses an odd id without asking', () async {
      expect(await service.getEmoteBitsThreshold(emoteId: '../x'), isNull);
      expect(requests, isEmpty);
    });
  });

  group('getChatIdentity', () {
    test('asks for the badges with the viewer token', () async {
      reply(chatIdentityResponse());

      final identity = await service.getChatIdentity(
        channelId: '1000',
        authToken: 'tok',
      );

      expect(identity?.channelBadges, hasLength(2));
      expect(sent()['operationName'], 'ChatIdentityQuery');
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });

    test('never asks without a token', () async {
      expect(
        await service.getChatIdentity(channelId: '1000', authToken: ''),
        isNull,
      );
      expect(requests, isEmpty);
    });
  });

  group('getUnbanRequest', () {
    test('asks with the viewer token', () async {
      reply(unbanResponse(status: 'PENDING'));

      final state = await service.getUnbanRequest(
        channelId: '1000',
        authToken: 'tok',
      );

      expect(state?.status, 'PENDING');
      expect(sent()['operationName'], 'LastUnbanRequest');
      expect(sent()['variables'], {'channelID': '1000'});
      expect(requests.single.headers['Authorization'], 'OAuth tok');
    });
  });
}
