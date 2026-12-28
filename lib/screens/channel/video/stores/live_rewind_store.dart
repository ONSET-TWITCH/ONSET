import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/screens/vod/stores/vod_chat_replay_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';

part 'live_rewind_store.g.dart';

enum RewindMode { live, entering, rewound, returning }

abstract interface class RewindableLive {
  String get userLogin;
  String? get streamId;
  bool get paused;
  int? get latencyMs;
  String get streamQuality;
  bool get muted;
  double get volume;
  void setFocusSuppressed(bool suppressed, {bool stillWatching});
  void handlePausePlay();
  void resumeAtLive();
  void setSilenced(bool silenced);
  void reassertAutoPip();
  void toggleMute();
  void setVolume(double volume);
}

typedef RewindVodFactory =
    VodPlayerController Function(String vodId, Duration startAt);

typedef RewindReplayFactory = VodChatReplayStore Function(String vodId);

class LiveRewindStore = LiveRewindStoreBase with _$LiveRewindStore;

abstract class LiveRewindStoreBase with Store {
  LiveRewindStoreBase({
    required this.live,
    required this.vodService,
    required this.createVod,
    this.createReplay,
    DateTime Function()? now,
  }) : _now = now ?? clock.now {
    _disposeBroadcast = reaction(
      (_) => (id: live.streamId, framed: live.latencyMs != null),
      (state) => _onBroadcast(state.id, framed: state.framed),
      fireImmediately: true,
    );
  }

  static const rewindStep = Duration(seconds: 10);
  static const recordingLag = Duration(seconds: 8);
  static const endGuard = Duration(seconds: 12);
  static const prewarmGap = Duration(seconds: 6);
  static const reanchorTolerance = Duration(seconds: 10);
  static const lengthRefresh = Duration(seconds: 60);
  static const enterTimeout = Duration(seconds: 12);
  static const returnTimeout = Duration(seconds: 8);
  static const checkDelay = Duration(seconds: 5);
  static const retryDelay = Duration(seconds: 60);
  static const retryCap = Duration(minutes: 8);
  static const nativeStale = Duration(seconds: 20);
  static const frameGrace = Duration(seconds: 1);
  static const fadeDuration = Duration(milliseconds: 180);

  final RewindableLive live;
  final TwitchVodService vodService;
  final RewindVodFactory createVod;
  final RewindReplayFactory? createReplay;
  final DateTime Function() _now;

  VoidCallback? onUnavailable;

  VoidCallback? onSettled;

  var covered = false;

  @readonly
  var _mode = RewindMode.live;

  @readonly
  var _eligible = false;

  @readonly
  var _fading = false;

  @readonly
  VodPlayerController? _vod;

  @readonly
  VodChatReplayStore? _replay;

  bool get vodVisible =>
      _mode == RewindMode.rewound || _mode == RewindMode.returning;

  String? get vodId => _vod == null ? null : _session?.vodId;

  String? _checkedStreamId;
  String? _rewoundStreamId;
  var _checkEpoch = 0;
  var _modeEpoch = 0;
  var _disposed = false;
  var _retryIn = retryDelay;
  var _returnRetried = false;
  ({String vodId, String mediaUrl})? _source;
  ({String vodId, String mediaUrl})? _session;

  Duration _anchorLength = Duration.zero;
  DateTime _anchorAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _endedAt;
  Duration _latencyAtEntry = Duration.zero;
  Duration _nativeSeen = Duration.zero;
  DateTime? _nativeGrewAt;
  final _tick = Observable(0);

  Timer? _modeTimeout;
  Timer? _refreshTimer;
  Timer? _checkTimer;
  Timer? _ticker;
  Timer? _graceTimer;
  Timer? _fadeTimer;
  ReactionDisposer? _disposeBroadcast;
  ReactionDisposer? _disposeVodStatus;
  ReactionDisposer? _disposeVodPosition;
  ReactionDisposer? _disposeLivePlaying;
  ReactionDisposer? _disposeReplayPosition;

  Duration get _elapsed {
    _tick.value;
    return (_endedAt ?? _now()).difference(_anchorAt);
  }

  Duration get _projectedEnd => _anchorLength + _elapsed;

  Duration get liveEdge => _projectedEnd + recordingLag - _latencyAtEntry;

  Duration get _vodEnd {
    final projected = _projectedEnd;
    final native = _vod?.duration ?? Duration.zero;
    if (native > _nativeSeen) {
      if (_nativeSeen > Duration.zero) _nativeGrewAt = _now();
      _nativeSeen = native;
    }
    final grewAt = _nativeGrewAt;
    final fresh = grewAt != null && _now().difference(grewAt) <= nativeStale;
    return fresh && native < projected ? native : projected;
  }

  Duration get _playableEnd => _vodEnd - endGuard;

  Duration get behindLive {
    final behind = liveEdge - (_vod?.position ?? Duration.zero);
    return behind.isNegative ? Duration.zero : behind;
  }

  void _onBroadcast(String? id, {required bool framed}) {
    if (_disposed) return;
    if (id == null) {
      _endedAt ??= _now();
      _checkedStreamId = null;
      _checkEpoch++;
      _checkTimer?.cancel();
      if (_eligible) runInAction(() => _eligible = false);
      return;
    }
    if (vodVisible && _endedAt != null) {
      _anchor(_projectedEnd);
      _endedAt = null;
    }
    if (_mode != RewindMode.live && id != _rewoundStreamId) {
      covered ? dropToLive(resume: false) : returnToLive();
    }
    if (!framed || id == _checkedStreamId) return;
    _checkedStreamId = id;
    _retryIn = retryDelay;
    _scheduleCheck(id, checkDelay);
  }

  void _scheduleCheck(String streamId, Duration after) {
    _checkTimer?.cancel();
    final epoch = ++_checkEpoch;
    _checkTimer = Timer(after, () => unawaited(_check(streamId, epoch)));
  }

  Future<void> _check(String streamId, int epoch) async {
    if (_disposed || epoch != _checkEpoch) return;
    _source = null;
    runInAction(() => _eligible = false);
    try {
      final archive = await vodService.getLiveArchive(live.userLogin);
      final vodId = archive?.vodId;
      if (vodId != null && archive?.streamId == streamId) {
        final url = await vodService.getVodUsherUrl(vodId: vodId);
        final playlist = await vodService.openRecordingPlaylist(url);
        if (_disposed || epoch != _checkEpoch) return;
        if (playlist != null) {
          _source = (vodId: vodId, mediaUrl: playlist.mediaUrl);
          runInAction(() => _eligible = true);
          return;
        }
      }
    } catch (e) {
      debugPrint('LiveRewindStore eligibility: ${e.runtimeType}');
    }
    if (_disposed || epoch != _checkEpoch) return;
    final wait = _retryIn;
    _retryIn = wait * 2 > retryCap ? retryCap : wait * 2;
    _scheduleCheck(streamId, wait);
  }

  @action
  Future<void> rewind() async {
    final source = _source;
    if (!_eligible || source == null || _mode != RewindMode.live) return;
    _mode = RewindMode.entering;
    _session = source;
    _endedAt = null;
    _nativeSeen = Duration.zero;
    _nativeGrewAt = null;
    _rewoundStreamId = live.streamId;
    final epoch = ++_modeEpoch;
    final length = await vodService.recordingLength(source.mediaUrl);
    if (_disposed || epoch != _modeEpoch) return;
    if (length == null) {
      _abort();
      return;
    }
    _anchor(length);
    _latencyAtEntry = Duration(milliseconds: live.latencyMs ?? 0);
    final wanted = liveEdge - rewindStep;
    final start = wanted > _playableEnd ? _playableEnd : wanted;
    final vod = createVod(
      source.vodId,
      start.isNegative ? Duration.zero : start,
    );
    vod.setQuality(live.streamQuality);
    if (live.volume != 1) vod.setVolume(live.volume);
    if (live.muted) vod.toggleMute();
    runInAction(() => _vod = vod);
    _disposeVodStatus = reaction(
      (_) => vod.status,
      _onVodStatus,
      fireImmediately: true,
    );
    _disposeVodPosition = reaction((_) => vod.position, (_) => _watchEnd());
    _modeTimeout = Timer(enterTimeout, () {
      if (_mode == RewindMode.entering) _abort();
    });
  }

  void _anchor(Duration length) {
    _anchorLength = length;
    _anchorAt = _now();
  }

  void _onVodStatus(VodPlaybackStatus status) {
    switch ((_mode, status)) {
      case (RewindMode.entering, VodPlaybackStatus.playing):
        _showVod();
      case (
        RewindMode.entering,
        VodPlaybackStatus.failed || VodPlaybackStatus.problem,
      ):
        if (status == VodPlaybackStatus.problem) {
          runInAction(() => _eligible = false);
        }
        _abort();
      case (
        RewindMode.rewound,
        VodPlaybackStatus.failed ||
            VodPlaybackStatus.problem ||
            VodPlaybackStatus.ended,
      ):
        covered ? dropToLive(resume: false) : returnToLive();
      default:
    }
  }

  void _showVod() {
    _modeTimeout?.cancel();
    runInAction(() => _mode = RewindMode.rewound);
    live.setFocusSuppressed(true, stillWatching: true);
    if (!live.paused) live.handlePausePlay();
    _startReplay();
    _refreshTimer = Timer.periodic(lengthRefresh, (_) => _refreshLength());
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => runInAction(() => _tick.value++),
    );
    onSettled?.call();
  }

  void _startReplay() {
    final source = _session;
    final vod = _vod;
    final create = createReplay;
    if (source == null || vod == null || create == null) return;
    final replay = create(source.vodId);
    runInAction(() => _replay = replay);
    _disposeReplayPosition = reaction(
      (_) => vod.positionSeconds,
      replay.onPositionSecond,
      fireImmediately: true,
    );
  }

  Future<void> _refreshLength() async {
    final source = _session;
    if (source == null || _endedAt != null) return;
    final epoch = _modeEpoch;
    final length = await vodService.recordingLength(source.mediaUrl);
    if (_disposed || epoch != _modeEpoch || length == null) return;
    if ((length - _projectedEnd).abs() > reanchorTolerance) _anchor(length);
  }

  void _watchEnd() {
    if (_mode != RewindMode.rewound) return;
    final position = _vod?.position;
    if (position != null && _vodEnd - position < prewarmGap) returnToLive();
  }

  void skip(Duration delta) {
    final vod = _vod;
    if (vod != null) seekTo(vod.position + delta);
  }

  void seekTo(Duration target) {
    final vod = _vod;
    if (_mode != RewindMode.rewound || vod == null) return;
    if (target > _playableEnd) {
      returnToLive();
      return;
    }
    vod.seekTo(target.isNegative ? Duration.zero : target);
  }

  @action
  void returnToLive() {
    switch (_mode) {
      case RewindMode.entering:
        _modeEpoch++;
        _releaseVod();
        _mode = RewindMode.live;
        live.reassertAutoPip();
      case RewindMode.rewound when _endedAt != null && live.streamId == null:
        live.setFocusSuppressed(false);
        _finishReturn();
      case RewindMode.rewound:
        _mode = RewindMode.returning;
        _modeEpoch++;
        _refreshTimer?.cancel();
        _returnRetried = false;
        live
          ..setSilenced(true)
          ..setFocusSuppressed(false)
          ..resumeAtLive();
        _watchLivePlaying();
        _modeTimeout = Timer(returnTimeout, _returnTimedOut);
      case RewindMode.live || RewindMode.returning:
    }
  }

  void _watchLivePlaying() {
    var playing = false;
    int? playingFrom;
    _disposeLivePlaying = reaction(
      (_) => (playing: !live.paused, latency: live.latencyMs),
      (state) {
        if (!state.playing) {
          playing = false;
          _graceTimer?.cancel();
          return;
        }
        if (!playing) {
          playing = true;
          playingFrom = state.latency;
          _graceTimer?.cancel();
          _graceTimer = Timer(frameGrace, _fadeOut);
          return;
        }
        if (state.latency != playingFrom) _fadeOut();
      },
      fireImmediately: true,
    );
  }

  void _returnTimedOut() {
    if (_mode != RewindMode.returning || _fading) return;
    if (_returnRetried) {
      _finishReturn();
      return;
    }
    _returnRetried = true;
    live.resumeAtLive();
    _modeTimeout = Timer(returnTimeout, _returnTimedOut);
  }

  void _fadeOut() {
    if (_mode != RewindMode.returning || _fading) return;
    _modeTimeout?.cancel();
    _graceTimer?.cancel();
    runInAction(() => _fading = true);
    _fadeTimer = Timer(fadeDuration, _finishReturn);
  }

  void _finishReturn() {
    if (_mode == RewindMode.live) return;
    if (_mode == RewindMode.returning) live.setSilenced(false);
    _carrySound();
    _releaseVod();
    runInAction(() => _mode = RewindMode.live);
    live.reassertAutoPip();
    onSettled?.call();
  }

  @action
  void dropToLive({bool resume = true}) {
    final was = _mode;
    if (was == RewindMode.live) return;
    _modeEpoch++;
    if (was != RewindMode.entering) _carrySound();
    _releaseVod();
    _mode = RewindMode.live;
    if (was == RewindMode.returning) live.setSilenced(false);
    if (covered) return;
    if (was == RewindMode.rewound) {
      live.setFocusSuppressed(false);
      if (resume && _endedAt == null) live.resumeAtLive();
    }
    live.reassertAutoPip();
  }

  void _carrySound() {
    final vod = _vod;
    if (vod == null) return;
    if (vod.volume != live.volume) live.setVolume(vod.volume);
    if (vod.muted != live.muted) live.toggleMute();
  }

  void _releaseVod() {
    _modeTimeout?.cancel();
    _refreshTimer?.cancel();
    _ticker?.cancel();
    _graceTimer?.cancel();
    _fadeTimer?.cancel();
    _disposeVodStatus?.call();
    _disposeVodPosition?.call();
    _disposeLivePlaying?.call();
    _disposeReplayPosition?.call();
    _disposeVodStatus = null;
    _disposeVodPosition = null;
    _disposeLivePlaying = null;
    _disposeReplayPosition = null;
    final vod = _vod;
    final replay = _replay;
    runInAction(() {
      _vod = null;
      _replay = null;
      _fading = false;
    });
    vod?.dispose();
    replay?.dispose();
  }

  void _abort() {
    _releaseVod();
    runInAction(() => _mode = RewindMode.live);
    if (!covered) live.reassertAutoPip();
    onUnavailable?.call();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _disposeBroadcast?.call();
    _checkTimer?.cancel();
    final was = _mode;
    _releaseVod();
    if (was == RewindMode.rewound) live.setFocusSuppressed(false);
    if (was == RewindMode.returning) live.setSilenced(false);
  }
}
