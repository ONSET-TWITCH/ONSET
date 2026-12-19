import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/apis/twitch_tv_session_interceptor.dart';
import 'package:onset/constants.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/twitch_tv_session.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/services/hermes_client.dart';

class _MockHermes extends Mock implements HermesClient {}

const _reward = PointsReward(id: 'r1', title: 'Hydrate', cost: 100);

void main() {
  late List<RequestOptions> sent;

  ChannelEventsStore storeAnswering(Object body) {
    final hermes = _MockHermes();
    when(() => hermes.events).thenAnswer((_) => const Stream.empty());
    final service = TwitchPointsService.withDefaults(
      interceptors: [
        TwitchTvSessionInterceptor(
          credentials: () => const TwitchTvCredentials(
            session: TwitchTvSession(
              accessToken: 'tv-access',
              userId: '77',
              deviceId: 'tvdevice00000001',
            ),
            clientSessionId: 'session000000001',
          ),
          onRejected: (_) {},
        ),
        InterceptorsWrapper(
          onRequest: (options, handler) {
            sent.add(options);
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: body),
            );
          },
        ),
      ],
    );
    return ChannelEventsStore(
      channelId: '1',
      channelLogin: 'chan',
      viewerId: '77',
      client: hermes,
      pointsService: service,
      tokenProvider: () async => 'web-token',
    );
  }

  setUp(() => sent = []);

  test(
    'points mutations from the channel store carry the TV session',
    () async {
      final store = storeAnswering({
        'data': {
          'redeemCommunityPointsCustomReward': {'error': null},
        },
      });
      await store.redeemReward(_reward);
      final headers = {
        for (final e
            in sent
                .singleWhere(
                  (request) => '${(request.data as Map)['query']}'
                      .trimLeft()
                      .startsWith('mutation'),
                )
                .headers
                .entries)
          e.key.toLowerCase(): e.value,
      };
      expect(headers['client-id'], kTwitchTvClientId);
      expect(headers['authorization'], 'OAuth tv-access');
      expect(headers['x-device-id'], 'tvdevice00000001');
    },
  );

  test('a refusal through the TV session is Twitch’s, and blocks the action '
      'like any integrity refusal', () async {
    final store = storeAnswering({
      'errors': [
        {'message': 'failed integrity check'},
      ],
    });

    final result = await store.redeemReward(_reward);

    expect(result.status, PointsActionStatus.tvSessionRefused);
    expect(store.isIntegrityBlocked(redeemAction), isTrue);
  });
}
