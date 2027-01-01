import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/vod.dart';

import '../helpers/fake_vod_host.dart';

Vod _vod({bool restricted = false}) => Vod(
  id: '1',
  title: '',
  lengthSeconds: 10,
  createdAt: DateTime.utc(2026, 12, 20),
  viewCount: 0,
  ownerId: '42',
  ownerLogin: 'streamer',
  ownerDisplayName: 'Streamer',
  isRestricted: restricted,
);

void main() {
  late FakeVodHost host;

  setUp(() => host = FakeVodHost()..answerUsher());

  void refuse(VodForbiddenException error) => when(
    () => host.vods.getVodUsherUrl(
      vodId: any(named: 'vodId'),
      forceFreshToken: any(named: 'forceFreshToken'),
      anonymous: any(named: 'anonymous'),
      ownAccessOnly: any(named: 'ownAccessOnly'),
    ),
  ).thenThrow(error);

  void diagnose(VodPlaybackProblem? problem) => when(
    () => host.vods.diagnoseVodPlaylist(any()),
  ).thenAnswer((_) async => problem);

  Matcher unavailable(VodPlaybackProblem problem) => throwsA(
    isA<VodUnavailableException>().having((e) => e.problem, 'why', problem),
  );

  test(
    'lists the qualities the player would get, with their bandwidth',
    () async {
      final qualities = await host.service.qualities('1');

      expect(
        [for (final q in qualities) q.name],
        ['1080p60', '160p', 'Audio Only'],
      );
      expect(host.usherUrls.single, (
        fresh: false,
        anonymous: false,
        own: true,
      ));
    },
  );

  test(
    'a subscriber-only video is offered only with the viewer\'s own access',
    () async {
      expect(await host.service.isOpenTo(_vod()), isTrue);
      expect(host.usherUrls, isEmpty);

      expect(await host.service.isOpenTo(_vod(restricted: true)), isTrue);
      expect(host.usherUrls.single.own, isTrue);

      refuse(const VodForbiddenException('vod_manifest_restricted'));
      expect(await host.service.isOpenTo(_vod(restricted: true)), isFalse);
      await expectLater(
        host.service.qualities('1'),
        unavailable(VodPlaybackProblem.subscriberOnly),
      );
    },
  );

  test(
    'a playlist usher closes to subscribers is refused, not worked around',
    () async {
      host.onMaster = () => FakeVodHost.status(403);
      diagnose(VodPlaybackProblem.subscriberOnly);

      await expectLater(
        host.service.qualities('1'),
        unavailable(VodPlaybackProblem.subscriberOnly),
      );
      expect(host.usherUrls, hasLength(1));
    },
  );

  test('a rejected viewer token falls back to the anonymous one', () async {
    var calls = 0;
    host.onMaster = () => calls++ == 0 ? FakeVodHost.status(403) : null;
    diagnose(VodPlaybackProblem.tokenRejected);

    expect(await host.service.qualities('1'), hasLength(3));
    expect(host.usherUrls.last, (fresh: true, anonymous: true, own: true));
  });

  test('a server error and a hotspot page can be tried again', () async {
    host.onMaster = () => FakeVodHost.status(503);
    await expectLater(
      host.service.qualities('1'),
      throwsA(isA<ServerException>()),
    );

    host.onMaster = () => FakeVodHost.ok('<html>Welcome</html>'.codeUnits);
    await expectLater(
      host.service.qualities('1'),
      throwsA(isA<NetworkException>()),
    );
  });
}
