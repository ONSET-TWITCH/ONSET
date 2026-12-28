import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/services/background_audio.dart';
import 'package:onset/services/cast_bridge.dart';
import 'package:onset/services/minute_watched_tracker.dart';
import 'package:onset/stores/cast_store.dart';

class CastWatch {
  CastWatch({
    required CastStore cast,
    required TwitchApi twitchApi,
    required TwitchSpadeService spadeService,
    required AuthStore authStore,
    required Future<void> Function() Function(StreamTwitch stream) collectBonus,
    BackgroundAudio? backgroundAudio,
  }) : _cast = cast,
       _twitchApi = twitchApi,
       _spadeService = spadeService,
       _authStore = authStore,
       _collectBonus = collectBonus,
       _backgroundAudio = backgroundAudio ?? BackgroundAudio.shared {
    _disposeReaction = reaction((_) => _cast.casting, _follow);
    _lifecycle = AppLifecycleListener(onInactive: _keepRunning);
  }

  static const refreshInterval = Duration(minutes: 5);

  final CastStore _cast;
  final TwitchApi _twitchApi;
  final TwitchSpadeService _spadeService;
  final AuthStore _authStore;
  final Future<void> Function() Function(StreamTwitch stream) _collectBonus;
  final BackgroundAudio _backgroundAudio;

  final _stream = Observable<StreamTwitch?>(null);
  late final ReactionDisposer _disposeReaction;
  late final AppLifecycleListener _lifecycle;
  WatchTime? _watchTime;
  Timer? _refreshTimer;

  void _follow(CastMedia? media) {
    _watchTime?.dispose();
    _watchTime = null;
    _refreshTimer?.cancel();
    unawaited(_backgroundAudio.hide(this));
    final stream = media?.stream;
    runInAction(() => _stream.value = stream);
    if (media == null || stream == null) return;
    final collect = _collectBonus(stream);
    _watchTime = WatchTime(
      spadeService: _spadeService,
      authStore: _authStore,
      channelId: stream.userId,
      channelLogin: stream.userLogin,
      stream: () => _cast.paused ? null : _stream.value,
      onResult: (_) => unawaited(collect()),
    );
    _refreshTimer = Timer.periodic(
      refreshInterval,
      (_) => unawaited(_refresh(media, stream.userLogin)),
    );
  }

  Future<void> _refresh(CastMedia media, String login) async {
    try {
      final stream = await _twitchApi.getStream(userLogin: login, quiet: true);
      if (!identical(media, _cast.casting)) return;
      runInAction(() => _stream.value = stream);
    } on ApiException catch (e) {
      if (e.statusCode == 404) _cast.liveEnded(media);
    } catch (e) {
      debugPrint('Cast stream refresh failed: $e');
    }
  }

  void _keepRunning() {
    final stream = _stream.value;
    if (stream == null || _backgroundAudio.playing) return;
    _show(stream);
  }

  void _show(StreamTwitch stream) {
    final device = _cast.status.deviceName;
    unawaited(
      _backgroundAudio.show(
        owner: this,
        title: stream.userName,
        subtitle: device == null
            ? stream.title
            : L10n.current.castConnectedTo(device: device),
        playing: !_cast.paused,
        keepAwake: true,
        onCommand: _onCommand,
      ),
    );
  }

  void _onCommand(MediaCommand command) {
    if (command == MediaCommand.stop) {
      unawaited(_cast.stopCasting());
      return;
    }
    _cast.setPaused(command == MediaCommand.pause);
    if (_stream.value case final stream?) _show(stream);
  }

  void dispose() {
    _disposeReaction();
    _lifecycle.dispose();
    _follow(null);
  }
}
