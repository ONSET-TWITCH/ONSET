import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:onset/apis/base_api_client.dart';

class TwitchSpadeService extends BaseApiClient {
  TwitchSpadeService(Dio dio) : super(dio, 'https://spade.twitch.tv');

  static final _random = Random.secure();

  static String generatePlaySessionId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}'
        '${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }

  Future<void> sendMinuteWatched({
    required String channelId,
    required String broadcastId,
    required String channelLogin,
    required String viewerLogin,
    required String viewerUserId,
    required String playSessionId,
    String? game,
    String? gameId,
  }) async {
    final payload = {
      'event': 'minute-watched',
      'properties': {
        'channel_id': channelId,
        'broadcast_id': broadcastId,
        'channel': channelLogin,
        'game': game ?? '',
        'game_id': gameId ?? '',
        'live': true,
        'player': 'site',
        'user_id': int.tryParse(viewerUserId) ?? 0,
        'login': viewerLogin,
        'logged_in': true,
        'play_session_id': playSessionId,
        'platform': 'web',
        'client_time': DateTime.now().millisecondsSinceEpoch / 1000.0,
      },
    };

    final jsonString = jsonEncode(payload);
    final encoded = base64Encode(utf8.encode(jsonString));

    try {
      await post<dynamic>(
        '/track',
        data: encoded,
        headers: {'Content-Type': 'text/plain; charset=utf-8'},
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Spade minute-watched failed: $e');
    }
  }
}
