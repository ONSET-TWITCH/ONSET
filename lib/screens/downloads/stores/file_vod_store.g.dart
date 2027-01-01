// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_vod_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$FileVodStore on FileVodStoreBase, Store {
  Computed<int>? _$positionSecondsComputed;

  @override
  int get positionSeconds => (_$positionSecondsComputed ??= Computed<int>(
    () => super.positionSeconds,
    name: 'FileVodStoreBase.positionSeconds',
  )).value;

  late final _$_statusAtom = Atom(
    name: 'FileVodStoreBase._status',
    context: context,
  );

  VodPlaybackStatus get status {
    _$_statusAtom.reportRead();
    return super._status;
  }

  @override
  VodPlaybackStatus get _status => status;

  @override
  set _status(VodPlaybackStatus value) {
    _$_statusAtom.reportWrite(value, super._status, () {
      super._status = value;
    });
  }

  late final _$_problemAtom = Atom(
    name: 'FileVodStoreBase._problem',
    context: context,
  );

  VodPlaybackProblem? get problem {
    _$_problemAtom.reportRead();
    return super._problem;
  }

  @override
  VodPlaybackProblem? get _problem => problem;

  @override
  set _problem(VodPlaybackProblem? value) {
    _$_problemAtom.reportWrite(value, super._problem, () {
      super._problem = value;
    });
  }

  late final _$_positionAtom = Atom(
    name: 'FileVodStoreBase._position',
    context: context,
  );

  Duration get position {
    _$_positionAtom.reportRead();
    return super._position;
  }

  @override
  Duration get _position => position;

  @override
  set _position(Duration value) {
    _$_positionAtom.reportWrite(value, super._position, () {
      super._position = value;
    });
  }

  late final _$_playbackRateAtom = Atom(
    name: 'FileVodStoreBase._playbackRate',
    context: context,
  );

  double get playbackRate {
    _$_playbackRateAtom.reportRead();
    return super._playbackRate;
  }

  @override
  double get _playbackRate => playbackRate;

  @override
  set _playbackRate(double value) {
    _$_playbackRateAtom.reportWrite(value, super._playbackRate, () {
      super._playbackRate = value;
    });
  }

  late final _$_mutedAtom = Atom(
    name: 'FileVodStoreBase._muted',
    context: context,
  );

  bool get muted {
    _$_mutedAtom.reportRead();
    return super._muted;
  }

  @override
  bool get _muted => muted;

  @override
  set _muted(bool value) {
    _$_mutedAtom.reportWrite(value, super._muted, () {
      super._muted = value;
    });
  }

  late final _$_volumeAtom = Atom(
    name: 'FileVodStoreBase._volume',
    context: context,
  );

  double get volume {
    _$_volumeAtom.reportRead();
    return super._volume;
  }

  @override
  double get _volume => volume;

  @override
  set _volume(double value) {
    _$_volumeAtom.reportWrite(value, super._volume, () {
      super._volume = value;
    });
  }

  late final _$_overlayVisibleAtom = Atom(
    name: 'FileVodStoreBase._overlayVisible',
    context: context,
  );

  bool get overlayVisible {
    _$_overlayVisibleAtom.reportRead();
    return super._overlayVisible;
  }

  @override
  bool get _overlayVisible => overlayVisible;

  @override
  set _overlayVisible(bool value) {
    _$_overlayVisibleAtom.reportWrite(value, super._overlayVisible, () {
      super._overlayVisible = value;
    });
  }

  late final _$_isInPipModeAtom = Atom(
    name: 'FileVodStoreBase._isInPipMode',
    context: context,
  );

  bool get isInPipMode {
    _$_isInPipModeAtom.reportRead();
    return super._isInPipMode;
  }

  @override
  bool get _isInPipMode => isInPipMode;

  @override
  set _isInPipMode(bool value) {
    _$_isInPipModeAtom.reportWrite(value, super._isInPipMode, () {
      super._isInPipMode = value;
    });
  }

  late final _$_focusedAtom = Atom(
    name: 'FileVodStoreBase._focused',
    context: context,
  );

  @override
  bool get _focused {
    _$_focusedAtom.reportRead();
    return super._focused;
  }

  @override
  set _focused(bool value) {
    _$_focusedAtom.reportWrite(value, super._focused, () {
      super._focused = value;
    });
  }

  late final _$_hasPlayedAtom = Atom(
    name: 'FileVodStoreBase._hasPlayed',
    context: context,
  );

  @override
  bool get _hasPlayed {
    _$_hasPlayedAtom.reportRead();
    return super._hasPlayed;
  }

  @override
  set _hasPlayed(bool value) {
    _$_hasPlayedAtom.reportWrite(value, super._hasPlayed, () {
      super._hasPlayed = value;
    });
  }

  late final _$_notificationStoppedAtom = Atom(
    name: 'FileVodStoreBase._notificationStopped',
    context: context,
  );

  @override
  bool get _notificationStopped {
    _$_notificationStoppedAtom.reportRead();
    return super._notificationStopped;
  }

  @override
  set _notificationStopped(bool value) {
    _$_notificationStoppedAtom.reportWrite(
      value,
      super._notificationStopped,
      () {
        super._notificationStopped = value;
      },
    );
  }

  late final _$FileVodStoreBaseActionController = ActionController(
    name: 'FileVodStoreBase',
    context: context,
  );

  @override
  void setFocused(bool focused) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.setFocused',
    );
    try {
      return super.setFocused(focused);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _fail(VodPlaybackProblem problem) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase._fail',
    );
    try {
      return super._fail(problem);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _onPlaying(bool playing) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase._onPlaying',
    );
    try {
      return super._onPlaying(playing);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _onPosition(Duration position) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase._onPosition',
    );
    try {
      return super._onPosition(position);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _onBuffering(bool buffering) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase._onBuffering',
    );
    try {
      return super._onBuffering(buffering);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _onCompleted(bool completed) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase._onCompleted',
    );
    try {
      return super._onCompleted(completed);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void play() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.play',
    );
    try {
      return super.play();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void seekTo(Duration target) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.seekTo',
    );
    try {
      return super.seekTo(target);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setPlaybackRate(double rate) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.setPlaybackRate',
    );
    try {
      return super.setPlaybackRate(rate);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleMute() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.toggleMute',
    );
    try {
      return super.toggleMute();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setVolume(double volume) {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.setVolume',
    );
    try {
      return super.setVolume(volume);
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void handleVideoTap() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.handleVideoTap',
    );
    try {
      return super.handleVideoTap();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showOverlay() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.showOverlay',
    );
    try {
      return super.showOverlay();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onPipEntered() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.onPipEntered',
    );
    try {
      return super.onPipEntered();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onPipExited() {
    final _$actionInfo = _$FileVodStoreBaseActionController.startAction(
      name: 'FileVodStoreBase.onPipExited',
    );
    try {
      return super.onPipExited();
    } finally {
      _$FileVodStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
positionSeconds: ${positionSeconds}
    ''';
  }
}
