import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:onset/apis/twitch_spade_service.dart';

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

  group('sendMinuteWatched', () {
    test('POSTs a base64-encoded JSON payload to /track', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(204, ''),
        data: Matchers.any,
      );

      await service.sendMinuteWatched(
        channelId: '123',
        broadcastId: 'broadcast-1',
        channelLogin: 'streamer',
        viewerLogin: 'viewer',
        viewerUserId: '456',
        playSessionId: 'session-id',
        game: 'Overwatch',
        gameId: '515025',
      );

      expect(requests, hasLength(1));
      final req = requests.single;
      expect(req.headers['Content-Type'], 'text/plain; charset=utf-8');

      final decoded = jsonDecode(
        utf8.decode(base64Decode(req.data as String)),
      ) as Map<String, dynamic>;
      expect(decoded['event'], 'minute-watched');

      final props = decoded['properties'] as Map<String, dynamic>;
      expect(props['channel_id'], '123');
      expect(props['broadcast_id'], 'broadcast-1');
      expect(props['channel'], 'streamer');
      expect(props['login'], 'viewer');
      expect(props['user_id'], 456);
      expect(props['play_session_id'], 'session-id');
      expect(props['game'], 'Overwatch');
      expect(props['game_id'], '515025');
      expect(props['logged_in'], true);
      expect(props['live'], true);
      expect(props['player'], 'site');
      expect(props['platform'], 'web');
      expect(props['client_time'], isA<double>());
    });

    test('swallows errors silently', () async {
      adapter.onPost(
        'https://spade.twitch.tv/track',
        (server) => server.reply(500, 'error'),
        data: Matchers.any,
      );

      await expectLater(
        service.sendMinuteWatched(
          channelId: '1',
          broadcastId: '',
          channelLogin: 'x',
          viewerLogin: 'v',
          viewerUserId: '2',
          playSessionId: 'sid',
        ),
        completes,
      );
    });
  });
}
