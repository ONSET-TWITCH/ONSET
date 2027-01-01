import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/screens/clips/clip_media_backend.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';
import 'package:onset/services/audio_focus.dart';
import 'package:onset/services/background_audio.dart';
import 'package:simple_pip_mode/simple_pip.dart';

part 'file_vod_store.g.dart';

class FileVodStore = FileVodStoreBase with _$FileVodStore;

abstract class FileVodStoreBase
    with Store
    implements VodPlayerController, VideoSurfacePlayer {
  FileVodStoreBase({
    required this.path,
    required this.duration,
    required this.settingsStore,
    Duration startAt = Duration.zero,
    this.mediaTitle = '',
    this.mediaSubtitle = '',
    ClipMediaBackend? backend,
    BackgroundAudio? backgroundAudio,
    AudioFocus? audioFocus,
    @visibleForTesting this.overlayHideDelay = const Duration(seconds: 5),
    @visibleForTesting this.errorGrace = const Duration(seconds: 4),
  }) : backend =
           backend ??
           MediaKitClipBackend(
             pausesInBackground: !settingsStore.backgroundAudio,
           ),
       _backgroundAudio = backgroundAudio ?? BackgroundAudio.shared,
       _audioFocus = audioFocus ?? AudioFocus.shared,
       _position = startAt {
    _subscriptions = [
      this.backend.playing.listen(_onPlaying),
      this.backend.position.listen(_onPosition),
      this.backend.buffering.listen(_onBuffering),
      this.backend.completed.listen(_onCompleted),
      this.backend.error.listen(_onError),
    ];
    ready = _open();
    _scheduleOverlayHide();
    _disposers = [
      reaction(
        (_) => (
          show:
              settingsStore.backgroundAudio &&
              _focused &&
              _hasPlayed &&
              !_notificationStopped &&
              _problem == null,
          playing: !paused,
        ),
        (notification) {
          if (!notification.show) {
            unawaited(_backgroundAudio.hide(this));
            return;
          }
          unawaited(
            _backgroundAudio.show(
              owner: this,
              title: mediaTitle,
              subtitle: mediaSubtitle,
              playing: notification.playing,
              onCommand: _onMediaCommand,
            ),
          );
        },
      ),
      reaction((_) => _focused && !paused, (bool playing) {
        if (playing) {
          _pausedForFocus = false;
          unawaited(_audioFocus.request(this, _onAudioFocus));
        } else if (!_pausedForFocus) {
          unawaited(_audioFocus.abandon(this));
        }
      }),
      if (Platform.isAndroid)
        autorun((_) async {
          if (!_focused) return;
          final available =
              !paused &&
              settingsStore.autoPictureInPicture &&
              await SimplePip.isAutoPipAvailable;
          if (_disposed || !_focused) return;
          pip.setAutoPipMode(autoEnter: available);
        }),
    ];
  }

  String path;
  final SettingsStore settingsStore;
  final String mediaTitle;
  final String mediaSubtitle;
  final ClipMediaBackend backend;
  final Duration overlayHideDelay;
  final Duration errorGrace;
  final BackgroundAudio _backgroundAudio;
  final AudioFocus _audioFocus;
  final pip = SimplePip();

  late final List<StreamSubscription<Object?>> _subscriptions;
  late final List<ReactionDisposer> _disposers;
  Timer? _overlayTimer;
  Timer? _errorTimer;
  var _disposed = false;
  var _pausedForFocus = false;
  bool? _pipPlaying;
  late Duration? _shift = path.endsWith('.mp4') ? null : Duration.zero;

  @override
  late final Future<void> ready;

  @override
  void Function()? onFatalError;

  @override
  final Duration duration;

  @override
  Duration get buffered => duration;

  @override
  final List<String> qualities = const [];

  @override
  final String quality = '';

  @readonly
  var _status = VodPlaybackStatus.loading;

  @readonly
  VodPlaybackProblem? _problem;

  @readonly
  Duration _position;

  @readonly
  var _playbackRate = 1.0;

  @readonly
  var _muted = false;

  @readonly
  var _volume = 1.0;

  @readonly
  var _overlayVisible = true;

  @readonly
  var _isInPipMode = false;

  @observable
  var _focused = true;

  @observable
  var _hasPlayed = false;

  @observable
  var _notificationStopped = false;

  @override
  @computed
  int get positionSeconds => _position.inSeconds;

  @override
  bool get paused =>
      _status != VodPlaybackStatus.playing &&
      _status != VodPlaybackStatus.buffering;

  @override
  bool get ended => _status == VodPlaybackStatus.ended;

  @override
  @action
  void setFocused(bool focused) => _focused = focused;

  Future<void> _open() async {
    if (!await File(path).exists()) {
      _fail(VodPlaybackProblem.notFound);
      return;
    }
    if (_disposed) return;
    await backend.open(
      path,
      start: _shift == null ? Duration.zero : _position,
      play: _focused,
    );
  }

  @action
  void _fail(VodPlaybackProblem problem) {
    _problem = problem;
    _status = VodPlaybackStatus.problem;
    _overlayVisible = true;
  }

  @action
  void _onPlaying(bool playing) {
    if (_problem != null) return;
    if (playing) {
      _status = VodPlaybackStatus.playing;
      _hasPlayed = true;
      _notificationStopped = false;
      _scheduleOverlayHide();
      if (!_focused) unawaited(backend.pause());
    } else if (!ended && _status != VodPlaybackStatus.loading) {
      _status = VodPlaybackStatus.paused;
      _overlayTimer?.cancel();
      _overlayVisible = true;
    }
    _syncPip();
  }

  void _syncPip() {
    if (!Platform.isAndroid || _disposed || _pipPlaying == !paused) return;
    _pipPlaying = !paused;
    pip.setIsPlaying(!paused);
  }

  @action
  void _onPosition(Duration position) {
    if (_status == VodPlaybackStatus.loading || ended) return;
    if (position == Duration.zero && _position > Duration.zero) return;
    final shift = _shift;
    if (shift != null) {
      _position = position > shift ? position - shift : Duration.zero;
    } else if (position > Duration.zero) {
      _shift = position;
      if (_position > Duration.zero) unawaited(_seek());
    }
  }

  @action
  void _onBuffering(bool buffering) {
    if (buffering && _status == VodPlaybackStatus.playing) {
      _status = VodPlaybackStatus.buffering;
    } else if (!buffering && _status == VodPlaybackStatus.buffering) {
      _status = VodPlaybackStatus.playing;
    }
  }

  @action
  void _onCompleted(bool completed) {
    if (!completed) return;
    _status = VodPlaybackStatus.ended;
    _overlayTimer?.cancel();
    _overlayVisible = true;
    _syncPip();
  }

  void _onError(String error) {
    debugPrint('FileVodStore playback error');
    if (_disposed || _errorTimer != null) return;
    final at = _position;
    _errorTimer = Timer(errorGrace, () {
      _errorTimer = null;
      final stuck = _status == VodPlaybackStatus.loading || !paused;
      if (!stuck || _position != at) return;
      if (!path.endsWith('.m3u8')) return _fail(VodPlaybackProblem.unknown);
      path = path.replaceFirst(RegExp(r'm3u8$'), 'ts');
      unawaited(_open());
    });
  }

  void _onMediaCommand(MediaCommand command) {
    if (_disposed) return;
    switch (command) {
      case MediaCommand.play:
        if (paused) play();
      case MediaCommand.pause:
        _pausedForFocus = false;
        if (!paused) pause();
      case MediaCommand.stop:
        _pausedForFocus = false;
        if (!paused) pause();
        runInAction(() => _notificationStopped = true);
    }
  }

  void _onAudioFocus(AudioFocusChange change) {
    if (_disposed) return;
    switch (change) {
      case AudioFocusChange.lossTransient:
        if (paused) return;
        _pausedForFocus = true;
        pause();
      case AudioFocusChange.loss || AudioFocusChange.noisy:
        _pausedForFocus = false;
        if (!paused) pause();
      case AudioFocusChange.gain:
        if (!_pausedForFocus || !paused || !_focused) return;
        _pausedForFocus = false;
        play();
    }
  }

  @override
  @action
  void play() {
    _focused = true;
    if (ended) seekTo(Duration.zero);
    unawaited(backend.play());
  }

  @override
  void pause() => unawaited(backend.pause());

  @override
  void togglePlay() => paused ? play() : pause();

  @override
  @action
  void seekTo(Duration target) {
    final end = duration - const Duration(seconds: 1);
    var clamped = target < Duration.zero ? Duration.zero : target;
    if (end > Duration.zero && clamped > end) clamped = end;
    _position = clamped;
    if (ended) _status = VodPlaybackStatus.paused;
    unawaited(_seek());
    showOverlay();
  }

  Future<void> _seek() async {
    if (_shift case final shift?) await backend.seek(_position + shift);
  }

  @override
  void seekBy(Duration delta) => seekTo(_position + delta);

  @override
  @action
  void setPlaybackRate(double rate) {
    if (!kVodPlaybackRates.contains(rate)) return;
    _playbackRate = rate;
    unawaited(backend.setRate(rate));
  }

  @override
  void setQuality(String quality) {}

  @override
  @action
  void toggleMute() {
    _muted = !_muted;
    unawaited(backend.setVolume(_muted ? 0 : _volume));
  }

  @override
  @action
  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _muted = false;
    unawaited(backend.setVolume(_volume));
  }

  @override
  Widget buildVideo({required bool fill}) => backend.buildVideo(fill: fill);

  @override
  @action
  void handleVideoTap() {
    _overlayTimer?.cancel();
    if (_overlayVisible && !paused) {
      _overlayVisible = false;
    } else {
      showOverlay();
    }
  }

  @override
  @action
  void showOverlay() {
    _overlayVisible = true;
    _scheduleOverlayHide();
  }

  void _scheduleOverlayHide() {
    _overlayTimer?.cancel();
    _overlayTimer = Timer(overlayHideDelay, () {
      if (!_disposed && !paused) runInAction(() => _overlayVisible = false);
    });
  }

  @override
  void requestPictureInPicture() {
    if (Platform.isAndroid) pip.enterPipMode(autoEnter: true);
  }

  @override
  @action
  void onPipEntered() => _isInPipMode = true;

  @override
  @action
  void onPipExited() => _isInPipMode = false;

  @override
  Future<Duration?> currentPositionForSave() async => _position;

  @override
  void dispose() {
    _disposed = true;
    _overlayTimer?.cancel();
    _errorTimer?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    for (final dispose in _disposers) {
      dispose();
    }
    unawaited(_backgroundAudio.hide(this));
    unawaited(_audioFocus.abandon(this));
    if (Platform.isAndroid && _focused) pip.setAutoPipMode(autoEnter: false);
    unawaited(backend.dispose());
  }
}
