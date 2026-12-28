import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/services/bonus_collector.dart';

class _MockPointsService extends Mock implements TwitchPointsService {}

void main() {
  late _MockPointsService points;
  String? chest;
  String? token;
  var enabled = true;

  Future<CommunityPointsContext> read() =>
      points.fetchContext(userLogin: 'streamer', authToken: 'webtok');

  Future<String?> claim() => points.claimBonus(
    channelId: '42',
    claimId: 'chest-1',
    authToken: 'webtok',
  );

  setUp(() {
    points = _MockPointsService();
    chest = 'chest-1';
    token = 'webtok';
    enabled = true;
    when(
      read,
    ).thenAnswer((_) async => CommunityPointsContext(availableClaimId: chest));
    when(claim).thenAnswer((_) async => null);
  });

  BonusCollector collector() => BonusCollector(
    pointsService: points,
    channelId: '42',
    channelLogin: 'streamer',
    token: () => token,
    enabled: () => enabled,
  );

  test('collects the chest Twitch offers', () async {
    await collector().collect();
    verify(claim).called(1);
  });

  test('sends nothing more when there is no chest', () async {
    chest = null;
    await collector().collect();
    verify(read).called(1);
    verifyNever(claim);
  });

  test('asks nothing when turned off or signed out', () async {
    enabled = false;
    await collector().collect();
    enabled = true;
    token = null;
    await collector().collect();
    token = '';
    await collector().collect();
    verifyZeroInteractions(points);
  });

  test('leaves the chest to the channel page opened meanwhile', () async {
    when(read).thenAnswer((_) async {
      enabled = false;
      return CommunityPointsContext(availableClaimId: chest);
    });
    await collector().collect();
    verifyNever(claim);
  });

  test('a passing error is tried again, a refused chest is not, '
      'but the next one is', () async {
    final bonus = collector();
    when(claim).thenAnswer((_) async => 'request_failed');
    await bonus.collect();
    await bonus.collect();
    verify(claim).called(2);

    when(claim).thenAnswer((_) async => 'failed integrity check');
    await bonus.collect();
    await bonus.collect();
    verify(claim).called(1);

    chest = 'chest-2';
    when(
      () => points.claimBonus(
        channelId: '42',
        claimId: 'chest-2',
        authToken: 'webtok',
      ),
    ).thenAnswer((_) async => null);
    await bonus.collect();
    verify(
      () => points.claimBonus(
        channelId: '42',
        claimId: 'chest-2',
        authToken: 'webtok',
      ),
    ).called(1);
  });
}
