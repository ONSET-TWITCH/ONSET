// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clip_trim_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ClipTrimStore on ClipTrimStoreBase, Store {
  Computed<double>? _$lengthComputed;

  @override
  double get length => (_$lengthComputed ??= Computed<double>(
    () => super.length,
    name: 'ClipTrimStoreBase.length',
  )).value;
  Computed<bool>? _$canPublishComputed;

  @override
  bool get canPublish => (_$canPublishComputed ??= Computed<bool>(
    () => super.canPublish,
    name: 'ClipTrimStoreBase.canPublish',
  )).value;

  late final _$_statusAtom = Atom(
    name: 'ClipTrimStoreBase._status',
    context: context,
  );

  ClipTrimStatus get status {
    _$_statusAtom.reportRead();
    return super._status;
  }

  @override
  ClipTrimStatus get _status => status;

  @override
  set _status(ClipTrimStatus value) {
    _$_statusAtom.reportWrite(value, super._status, () {
      super._status = value;
    });
  }

  late final _$_startAtom = Atom(
    name: 'ClipTrimStoreBase._start',
    context: context,
  );

  double get start {
    _$_startAtom.reportRead();
    return super._start;
  }

  @override
  double get _start => start;

  @override
  set _start(double value) {
    _$_startAtom.reportWrite(value, super._start, () {
      super._start = value;
    });
  }

  late final _$_endAtom = Atom(
    name: 'ClipTrimStoreBase._end',
    context: context,
  );

  double get end {
    _$_endAtom.reportRead();
    return super._end;
  }

  @override
  double get _end => end;

  @override
  set _end(double value) {
    _$_endAtom.reportWrite(value, super._end, () {
      super._end = value;
    });
  }

  late final _$_clipLengthAtom = Atom(
    name: 'ClipTrimStoreBase._clipLength',
    context: context,
  );

  double get clipLength {
    _$_clipLengthAtom.reportRead();
    return super._clipLength;
  }

  @override
  double get _clipLength => clipLength;

  @override
  set _clipLength(double value) {
    _$_clipLengthAtom.reportWrite(value, super._clipLength, () {
      super._clipLength = value;
    });
  }

  late final _$_positionAtom = Atom(
    name: 'ClipTrimStoreBase._position',
    context: context,
  );

  double get position {
    _$_positionAtom.reportRead();
    return super._position;
  }

  @override
  double get _position => position;

  @override
  set _position(double value) {
    _$_positionAtom.reportWrite(value, super._position, () {
      super._position = value;
    });
  }

  late final _$_playingAtom = Atom(
    name: 'ClipTrimStoreBase._playing',
    context: context,
  );

  bool get playing {
    _$_playingAtom.reportRead();
    return super._playing;
  }

  @override
  bool get _playing => playing;

  @override
  set _playing(bool value) {
    _$_playingAtom.reportWrite(value, super._playing, () {
      super._playing = value;
    });
  }

  late final _$_refusalAtom = Atom(
    name: 'ClipTrimStoreBase._refusal',
    context: context,
  );

  AccountEditOutcome? get refusal {
    _$_refusalAtom.reportRead();
    return super._refusal;
  }

  @override
  AccountEditOutcome? get _refusal => refusal;

  @override
  set _refusal(AccountEditOutcome? value) {
    _$_refusalAtom.reportWrite(value, super._refusal, () {
      super._refusal = value;
    });
  }

  late final _$_refusalReasonAtom = Atom(
    name: 'ClipTrimStoreBase._refusalReason',
    context: context,
  );

  String? get refusalReason {
    _$_refusalReasonAtom.reportRead();
    return super._refusalReason;
  }

  @override
  String? get _refusalReason => refusalReason;

  @override
  set _refusalReason(String? value) {
    _$_refusalReasonAtom.reportWrite(value, super._refusalReason, () {
      super._refusalReason = value;
    });
  }

  late final _$titleAtom = Atom(
    name: 'ClipTrimStoreBase.title',
    context: context,
  );

  @override
  String get title {
    _$titleAtom.reportRead();
    return super.title;
  }

  @override
  set title(String value) {
    _$titleAtom.reportWrite(value, super.title, () {
      super.title = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    'ClipTrimStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$publishAsyncAction = AsyncAction(
    'ClipTrimStoreBase.publish',
    context: context,
  );

  @override
  Future<void> publish() {
    return _$publishAsyncAction.run(() => super.publish());
  }

  late final _$ClipTrimStoreBaseActionController = ActionController(
    name: 'ClipTrimStoreBase',
    context: context,
  );

  @override
  void _onDuration(Duration duration) {
    final _$actionInfo = _$ClipTrimStoreBaseActionController.startAction(
      name: 'ClipTrimStoreBase._onDuration',
    );
    try {
      return super._onDuration(duration);
    } finally {
      _$ClipTrimStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _onPosition(Duration position) {
    final _$actionInfo = _$ClipTrimStoreBaseActionController.startAction(
      name: 'ClipTrimStoreBase._onPosition',
    );
    try {
      return super._onPosition(position);
    } finally {
      _$ClipTrimStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setStart(double seconds) {
    final _$actionInfo = _$ClipTrimStoreBaseActionController.startAction(
      name: 'ClipTrimStoreBase.setStart',
    );
    try {
      return super.setStart(seconds);
    } finally {
      _$ClipTrimStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setEnd(double seconds) {
    final _$actionInfo = _$ClipTrimStoreBaseActionController.startAction(
      name: 'ClipTrimStoreBase.setEnd',
    );
    try {
      return super.setEnd(seconds);
    } finally {
      _$ClipTrimStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void shift(double seconds) {
    final _$actionInfo = _$ClipTrimStoreBaseActionController.startAction(
      name: 'ClipTrimStoreBase.shift',
    );
    try {
      return super.shift(seconds);
    } finally {
      _$ClipTrimStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
title: ${title},
length: ${length},
canPublish: ${canPublish}
    ''';
  }
}
