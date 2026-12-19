// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_rewind_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$LiveRewindStore on LiveRewindStoreBase, Store {
  late final _$_modeAtom = Atom(
    name: 'LiveRewindStoreBase._mode',
    context: context,
  );

  RewindMode get mode {
    _$_modeAtom.reportRead();
    return super._mode;
  }

  @override
  RewindMode get _mode => mode;

  @override
  set _mode(RewindMode value) {
    _$_modeAtom.reportWrite(value, super._mode, () {
      super._mode = value;
    });
  }

  late final _$_eligibleAtom = Atom(
    name: 'LiveRewindStoreBase._eligible',
    context: context,
  );

  bool get eligible {
    _$_eligibleAtom.reportRead();
    return super._eligible;
  }

  @override
  bool get _eligible => eligible;

  @override
  set _eligible(bool value) {
    _$_eligibleAtom.reportWrite(value, super._eligible, () {
      super._eligible = value;
    });
  }

  late final _$_fadingAtom = Atom(
    name: 'LiveRewindStoreBase._fading',
    context: context,
  );

  bool get fading {
    _$_fadingAtom.reportRead();
    return super._fading;
  }

  @override
  bool get _fading => fading;

  @override
  set _fading(bool value) {
    _$_fadingAtom.reportWrite(value, super._fading, () {
      super._fading = value;
    });
  }

  late final _$_vodAtom = Atom(
    name: 'LiveRewindStoreBase._vod',
    context: context,
  );

  VodPlayerController? get vod {
    _$_vodAtom.reportRead();
    return super._vod;
  }

  @override
  VodPlayerController? get _vod => vod;

  @override
  set _vod(VodPlayerController? value) {
    _$_vodAtom.reportWrite(value, super._vod, () {
      super._vod = value;
    });
  }

  late final _$_replayAtom = Atom(
    name: 'LiveRewindStoreBase._replay',
    context: context,
  );

  VodChatReplayStore? get replay {
    _$_replayAtom.reportRead();
    return super._replay;
  }

  @override
  VodChatReplayStore? get _replay => replay;

  @override
  set _replay(VodChatReplayStore? value) {
    _$_replayAtom.reportWrite(value, super._replay, () {
      super._replay = value;
    });
  }

  late final _$rewindAsyncAction = AsyncAction(
    'LiveRewindStoreBase.rewind',
    context: context,
  );

  @override
  Future<void> rewind() {
    return _$rewindAsyncAction.run(() => super.rewind());
  }

  late final _$LiveRewindStoreBaseActionController = ActionController(
    name: 'LiveRewindStoreBase',
    context: context,
  );

  @override
  void returnToLive() {
    final _$actionInfo = _$LiveRewindStoreBaseActionController.startAction(
      name: 'LiveRewindStoreBase.returnToLive',
    );
    try {
      return super.returnToLive();
    } finally {
      _$LiveRewindStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void dropToLive({bool resume = true}) {
    final _$actionInfo = _$LiveRewindStoreBaseActionController.startAction(
      name: 'LiveRewindStoreBase.dropToLive',
    );
    try {
      return super.dropToLive(resume: resume);
    } finally {
      _$LiveRewindStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
