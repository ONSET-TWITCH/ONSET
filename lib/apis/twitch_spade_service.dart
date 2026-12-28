import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/constants.dart';

class TwitchSpadeService extends BaseApiClient {
  TwitchSpadeService(Dio dio) : super(dio, 'https://spade.twitch.tv');

  static const _deviceIdKey = 'spade_device_id';

  static const _storageTimeout = Duration(seconds: 3);

  static final _random = Random.secure();

  static Future<String> deviceId([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) async {
    try {
      final existing = await storage
          .read(key: _deviceIdKey)
          .timeout(_storageTimeout);
      if (existing != null && existing.isNotEmpty) return existing;
      final generated = generatePlaySessionId();
      await storage
          .write(key: _deviceIdKey, value: generated)
          .timeout(_storageTimeout);
      return generated;
    } catch (_) {
      return generatePlaySessionId();
    }
  }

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

  Future<int?> sendMinuteWatched({
    required String channelId,
    required String broadcastId,
    required String channelLogin,
    required String viewerLogin,
    required String viewerUserId,
    required String playSessionId,
    required String deviceId,
    String? game,
    String? gameId,
  }) async {
    final payload = {
      'event': 'minute-watched',
      'properties': {
        'channel_id': int.tryParse(channelId) ?? 0,
        'broadcast_id': int.tryParse(broadcastId) ?? 0,
        'channel': channelLogin,
        'game': game ?? '',
        'game_id': gameId ?? '',
        'live': true,
        'player': 'site',
        'user_id': int.tryParse(viewerUserId) ?? 0,
        'login': viewerLogin,
        'logged_in': true,
        'play_session_id': playSessionId,
        'device_id': deviceId,
        'content_mode': 'live',
        'backend': 'mediaplayer',
        'platform': 'web',
        'client_time': DateTime.now().millisecondsSinceEpoch / 1000.0,
      },
    };

    final jsonString = jsonEncode(payload);
    final encoded = base64Encode(utf8.encode(jsonString));

    final int? status;
    try {
      final response = await dio.post<dynamic>(
        '$baseUrl/track',
        data: {'data': encoded},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      status = response.statusCode;
    } catch (e) {
      if (kDebugMode) debugPrint('Spade minute-watched failed: $e');
      if (e is DioException && e.type == DioExceptionType.receiveTimeout) {
        return 0;
      }
      final refused = e is DioException ? e.response?.statusCode ?? 0 : 0;
      return await _sendThroughGql(jsonString) ?? refused;
    }
    if (status == 204) return status;
    return await _sendThroughGql(jsonString) ?? status;
  }

  static const _gqlMutation =
      'mutation SendEvents(\$input: SendSpadeEventsInput!) { '
      'sendSpadeEvents(input: \$input) { statusCode } }';

  Future<int?> _sendThroughGql(String event) async {
    try {
      final body = await post<JsonMap>(
        kTwitchGqlUrl,
        headers: {'Client-ID': kTwitchWebClientId},
        data: {
          'operationName': 'SendEvents',
          'query': _gqlMutation,
          'variables': {
            'input': {
              'data': base64Encode(gzip.encode(utf8.encode(event))),
              'repository': 'twilight',
              'encoding': 'GZIP_B64',
            },
          },
        },
      );
      final sent = (body['data'] as Map?)?['sendSpadeEvents'] as Map?;
      return sent?['statusCode'] as int?;
    } catch (e) {
      if (kDebugMode) debugPrint('GQL minute-watched failed: $e');
      return null;
    }
  }
}
