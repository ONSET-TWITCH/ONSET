import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:onset/apis/twitch_stream_service.dart';
import 'package:onset/screens/channel/video/player_engine_resolver.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/playback_token_cache.dart';

/// Asks for a stream's playback token as soon as its card is pressed, so the
/// native player finds it cached (or on its way, see
/// [PlaybackTokenCache.pending]) instead of waiting a GQL round trip after
/// the channel opens, like the official app's theatre preload.
class PlaybackPreloader {
  PlaybackPreloader(this._service, {bool? hasIvs})
    : _hasIvs = hasIvs ?? (Platform.isAndroid || Platform.isIOS);

  /// The app-wide preloader, sharing [PlaybackTokenCache.shared] with the
  /// players (replaced in tests).
  static PlaybackPreloader instance = PlaybackPreloader(
    TwitchStreamService(tokenCache: PlaybackTokenCache.shared, http),
  );

  static final Dio http =
      Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 8),
          ),
        )
        ..httpClientAdapter = IOHttpClientAdapter(
          createHttpClient: playbackHttpClient,
        );

  static HttpClient playbackHttpClient() =>
      HttpClient()..idleTimeout = const Duration(seconds: 60);

  final TwitchStreamService _service;
  final bool _hasIvs;

  /// Preloads [login]'s token when the IVS engine will play it (the other
  /// engines, and IVS outside Android, do not use it). [authToken] must be
  /// the one the player will send (the twitch.tv web token), or the player
  /// would look for another cache entry.
  void preload({
    required String login,
    required PlayerEngine engine,
    String? authToken,
  }) {
    final resolved = resolvePlayerEngine(
      setting: engine,
      hasIvs: _hasIvs,
      forceWeb: false,
    );
    if (resolved != PlayerEngine.ivs || login.isEmpty) return;
    unawaited(_service.preload(login, authToken: authToken));
  }
}
