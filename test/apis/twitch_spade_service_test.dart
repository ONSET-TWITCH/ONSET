import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_spade_service.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late TwitchSpadeService service;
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
    service = TwitchSpadeService(dio);
  });

  group('generatePlaySessionId', () {
    test('returns a valid UUID v4 string', () {
      final id = TwitchSpadeService.generatePlaySessionId();
      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('generates unique ids', () {
      final ids = List.generate(50, (_) => TwitchSpadeService.generatePlaySessionId());
      expect(ids.toSet().length, ids.length);
    });
  });

  String decodePayload(RequestOptions req) {
    final data = req.data;
    final base64 = data is Map
        ? data['data'] as String
        : data as String;
    return utf8.decode(base64Decode(base64));
  }

  group('sendMinuteWatched', () {
    test('POSTs a form-urlencoded data= field to /track', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(204, ''),
        data: Matchers.any,
      );

      final status = await service.sendMinuteWatched(
        channelId: '123',
        broadcastId: '789',
        channelLogin: 'streamer',
        viewerLogin: 'viewer',
        viewerUserId: '456',
        playSessionId: 'session-id',
        deviceId: 'device-abc',
        game: 'Overwatch',
        gameId: '515025',
      );

      expect(status, 204);
      expect(requests, hasLength(1));
      final req = requests.single;
      expect(req.contentType, startsWith('application/x-www-form-urlencoded'));
      expect(req.data, isA<Map<dynamic, dynamic>>());
      expect((req.data as Map)['data'], isA<String>());

      final decoded =
          jsonDecode(decodePayload(req)) as Map<String, dynamic>;
      expect(decoded['event'], 'minute-watched');

      final props = decoded['properties'] as Map<String, dynamic>;
      expect(props['channel_id'], 123);
      expect(props['channel_id'], isA<int>());
      expect(props['broadcast_id'], 789);
      expect(props['broadcast_id'], isA<int>());
      expect(props['channel'], 'streamer');
      expect(props['login'], 'viewer');
      expect(props['user_id'], 456);
      expect(props['play_session_id'], 'session-id');
      expect(props['device_id'], 'device-abc');
      expect(props['content_mode'], 'live');
      expect(props['backend'], 'mediaplayer');
      expect(props['game'], 'Overwatch');
      expect(props['game_id'], '515025');
      expect(props['logged_in'], true);
      expect(props['live'], true);
      expect(props['player'], 'site');
      expect(props['platform'], 'web');
      expect(props['client_time'], isA<double>());
    });

    test('non-numeric channel and broadcast ids serialize as 0', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(204, ''),
        data: Matchers.any,
      );

      await service.sendMinuteWatched(
        channelId: 'abc',
        broadcastId: '',
        channelLogin: 'streamer',
        viewerLogin: 'viewer',
        viewerUserId: '456',
        playSessionId: 'session-id',
        deviceId: 'device-abc',
      );

      final props =
          (jsonDecode(decodePayload(requests.single))
                  as Map<String, dynamic>)['properties']
              as Map<String, dynamic>;
      expect(props['channel_id'], 0);
      expect(props['broadcast_id'], 0);
    });

    test('returns the non-2xx status so a rejected watch is visible', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(400, ''),
        data: Matchers.any,
      );

      final status = await service.sendMinuteWatched(
        channelId: '1',
        broadcastId: '',
        channelLogin: 'x',
        viewerLogin: 'v',
        viewerUserId: '2',
        playSessionId: 'sid',
        deviceId: 'device-abc',
      );

      expect(status, 400);
    });

    test('returns a server error status instead of throwing', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(500, 'error'),
        data: Matchers.any,
      );

      final status = await service.sendMinuteWatched(
        channelId: '1',
        broadcastId: '',
        channelLogin: 'x',
        viewerLogin: 'v',
        viewerUserId: '2',
        playSessionId: 'sid',
        deviceId: 'device-abc',
      );

      expect(status, 500);
    });

    group('spade blocked by an ad blocker', () {
      Future<int?> send() => service.sendMinuteWatched(
        channelId: '123',
        broadcastId: '789',
        channelLogin: 'streamer',
        viewerLogin: 'viewer',
        viewerUserId: '456',
        playSessionId: 'sid',
        deviceId: 'device-abc',
      );

      void gqlAnswers(Object? body) => adapter.onPost(
        'https://gql.twitch.tv/gql',
        (server) => server.reply(200, body),
        data: Matchers.any,
      );

      test('unreachable: the same event goes through gql, without any '
          'credential', () async {
        adapter.onPost(
          'https://spade.twitch.tv/track',
          (server) => server.throws(
            0,
            DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.connectionError,
            ),
          ),
          data: Matchers.any,
        );
        gqlAnswers({
          'data': {
            'sendSpadeEvents': {'statusCode': 204},
          },
        });

        expect(await send(), 204);
        expect(requests, hasLength(2));
        final gql = requests.last;
        expect(gql.headers.keys, isNot(contains('Authorization')));
        final input =
            ((gql.data as Map)['variables'] as Map)['input']
                as Map<String, Object?>;
        expect(input['encoding'], 'GZIP_B64');
        expect(
          utf8.decode(gzip.decode(base64Decode(input['data']! as String))),
          decodePayload(requests.first),
        );
      });

      test('a block page answered in its place is not taken for a success',
          () async {
        adapter.onPost(
          'https://spade.twitch.tv/track',
          (server) => server.reply(200, ''),
          data: Matchers.any,
        );
        gqlAnswers({
          'data': {
            'sendSpadeEvents': {'statusCode': 204},
          },
        });

        expect(await send(), 204);
        expect(requests, hasLength(2));
      });

      test('gql refusing too keeps the first status', () async {
        adapter.onPost(
          'https://spade.twitch.tv/track',
          (server) => server.reply(403, ''),
          data: Matchers.any,
        );
        gqlAnswers({
          'errors': [
            {'message': 'no'},
          ],
        });

        expect(await send(), 403);
      });

      test('an answer that never came may have counted: not sent twice',
          () async {
        adapter.onPost(
          'https://spade.twitch.tv/track',
          (server) => server.throws(
            0,
            DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.receiveTimeout,
            ),
          ),
          data: Matchers.any,
        );

        expect(await send(), 0);
        expect(requests, hasLength(1));
      });

      test('spade working is never doubled', () async {
        adapter.onPost(
          'https://spade.twitch.tv/track',
          (server) => server.reply(204, ''),
          data: Matchers.any,
        );

        expect(await send(), 204);
        expect(requests, hasLength(1));
      });
    });

    test('returns 0 when twitch cannot be reached', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.throws(
          0,
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionError,
          ),
        ),
        data: Matchers.any,
      );

      final status = await service.sendMinuteWatched(
        channelId: '1',
        broadcastId: '',
        channelLogin: 'x',
        viewerLogin: 'v',
        viewerUserId: '2',
        playSessionId: 'sid',
        deviceId: 'device-abc',
      );

      expect(status, 0);
    });
  });

  group('deviceId', () {
    late _MockSecureStorage storage;

    setUp(() {
      storage = _MockSecureStorage();
    });

    test('returns the already stored id without regenerating it', () async {
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 'stored-device-id');

      final id = await TwitchSpadeService.deviceId(storage);

      expect(id, 'stored-device-id');
      verifyNever(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      );
    });

    test('generates, persists and reuses an id on first launch', () async {
      String? saved;
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => saved);
      when(
        () => storage.write(key: any(named: 'key'), value: any(named: 'value')),
      ).thenAnswer((invocation) async {
        saved = invocation.namedArguments[#value] as String;
      });

      final first = await TwitchSpadeService.deviceId(storage);
      expect(first, isNotEmpty);
      expect(saved, first);

      final second = await TwitchSpadeService.deviceId(storage);
      expect(second, first);
      verify(
        () => storage.write(key: any(named: 'key'), value: any(named: 'value')),
      ).called(1);
    });

    test('falls back to an id without throwing when storage fails', () async {
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenThrow(Exception('keystore unavailable'));

      final id = await TwitchSpadeService.deviceId(storage);

      expect(id, isNotEmpty);
    });

    test('falls back to an id when storage never answers', () {
      fakeAsync((async) {
        when(
          () => storage.read(key: any(named: 'key')),
        ).thenAnswer((_) => Completer<String?>().future);

        String? id;
        TwitchSpadeService.deviceId(storage).then((value) => id = value);
        async.elapse(const Duration(seconds: 5));

        expect(id, isNotNull);
        expect(id, isNotEmpty);
      });
    });
  });
}
