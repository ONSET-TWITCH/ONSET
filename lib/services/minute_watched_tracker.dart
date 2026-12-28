import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';

class WatchTime {
  WatchTime({
    required TwitchSpadeService spadeService,
    required AuthStore authStore,
    required String channelId,
    required String channelLogin,
    required StreamTwitch? Function() stream,
    VoidCallback? refreshStream,
    void Function(int? status)? onResult,
  }) {
    unawaited(
      TwitchSpadeService.deviceId().then((deviceId) {
        if (_disposed) return;
        _disposeReaction = reaction<String?>(
          (_) => authStore.isLoggedIn ? stream()?.id : null,
          (broadcastId) {
            _tracker?.dispose();
            _missingTimer?.cancel();
            if (broadcastId == null && refreshStream != null) {
              _missingTimer = Timer.periodic(const Duration(minutes: 1), (_) {
                if (authStore.isLoggedIn) refreshStream();
              });
            }
            _tracker = broadcastId == null
                ? null
                : (MinuteWatchedTracker(
                    spadeService: spadeService,
                    deviceId: deviceId,
                    channelId: channelId,
                    channelLogin: channelLogin,
                    viewerLogin: () => authStore.user.details?.login ?? '',
                    viewerUserId: () => authStore.user.details?.id ?? '',
                    broadcastId: () => stream()?.id ?? '',
                    gameName: () => stream()?.gameName ?? '',
                    gameId: () => stream()?.gameId ?? '',
                    onResult: onResult,
                  )..start());
          },
          fireImmediately: true,
        );
      }),
    );
  }

  ReactionDisposer? _disposeReaction;
  MinuteWatchedTracker? _tracker;
  Timer? _missingTimer;
  var _disposed = false;

  void dispose() {
    _disposed = true;
    _disposeReaction?.call();
    _missingTimer?.cancel();
    _tracker?.dispose();
  }
}

class MinuteWatchedTracker {
  final TwitchSpadeService _spadeService;
  final String _channelId;
  final String _channelLogin;
  final String Function() _viewerLogin;
  final String Function() _viewerUserId;
  final String Function()? _broadcastId;
  final String Function()? _gameName;
  final String Function()? _gameId;
  final String _deviceId;
  final String _playSessionId;
  final void Function(int? status)? _onResult;

  Timer? _timer;
  var _disposed = false;

  MinuteWatchedTracker({
    required TwitchSpadeService spadeService,
    required String channelId,
    required String channelLogin,
    required String Function() viewerLogin,
    required String Function() viewerUserId,
    required String deviceId,
    String Function()? broadcastId,
    String Function()? gameName,
    String Function()? gameId,
    void Function(int? status)? onResult,
  }) : _spadeService = spadeService,
       _channelId = channelId,
       _channelLogin = channelLogin,
       _viewerLogin = viewerLogin,
       _viewerUserId = viewerUserId,
       _broadcastId = broadcastId,
       _gameName = gameName,
       _gameId = gameId,
       _deviceId = deviceId,
       _onResult = onResult,
       _playSessionId = TwitchSpadeService.generatePlaySessionId();

  void start() {
    if (_disposed || _timer != null) return;
    _sendEvent();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _sendEvent());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _disposed = true;
    stop();
  }

  void _sendEvent() {
    if (_disposed) return;
    final login = _viewerLogin();
    final userId = _viewerUserId();
    if (login.isEmpty || userId.isEmpty) return;
    unawaited(
      _spadeService
          .sendMinuteWatched(
            channelId: _channelId,
            broadcastId: _broadcastId?.call() ?? '',
            channelLogin: _channelLogin,
            viewerLogin: login,
            viewerUserId: userId,
            playSessionId: _playSessionId,
            deviceId: _deviceId,
            game: _gameName?.call(),
            gameId: _gameId?.call(),
          )
          .then((status) {
            if (!_disposed) _onResult?.call(status);
          })
          .catchError((Object e) {
            if (kDebugMode) debugPrint('Minute-watched event failed: $e');
          }),
    );
  }
}
