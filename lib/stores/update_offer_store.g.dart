// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_offer_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$UpdateOfferStore on UpdateOfferStoreBase, Store {
  Computed<bool>? _$busyComputed;

  @override
  bool get busy => (_$busyComputed ??= Computed<bool>(
    () => super.busy,
    name: 'UpdateOfferStoreBase.busy',
  )).value;
  Computed<double?>? _$progressComputed;

  @override
  double? get progress => (_$progressComputed ??= Computed<double?>(
    () => super.progress,
    name: 'UpdateOfferStoreBase.progress',
  )).value;

  late final _$_currentAtom = Atom(
    name: 'UpdateOfferStoreBase._current',
    context: context,
  );

  UpdateAvailable? get current {
    _$_currentAtom.reportRead();
    return super._current;
  }

  @override
  UpdateAvailable? get _current => current;

  @override
  set _current(UpdateAvailable? value) {
    _$_currentAtom.reportWrite(value, super._current, () {
      super._current = value;
    });
  }

  late final _$_sheetShownAtom = Atom(
    name: 'UpdateOfferStoreBase._sheetShown',
    context: context,
  );

  bool get sheetShown {
    _$_sheetShownAtom.reportRead();
    return super._sheetShown;
  }

  @override
  bool get _sheetShown => sheetShown;

  @override
  set _sheetShown(bool value) {
    _$_sheetShownAtom.reportWrite(value, super._sheetShown, () {
      super._sheetShown = value;
    });
  }

  late final _$_announcedAtom = Atom(
    name: 'UpdateOfferStoreBase._announced',
    context: context,
  );

  bool get announced {
    _$_announcedAtom.reportRead();
    return super._announced;
  }

  @override
  bool get _announced => announced;

  @override
  set _announced(bool value) {
    _$_announcedAtom.reportWrite(value, super._announced, () {
      super._announced = value;
    });
  }

  late final _$_phaseAtom = Atom(
    name: 'UpdateOfferStoreBase._phase',
    context: context,
  );

  UpdatePhase get phase {
    _$_phaseAtom.reportRead();
    return super._phase;
  }

  @override
  UpdatePhase get _phase => phase;

  @override
  set _phase(UpdatePhase value) {
    _$_phaseAtom.reportWrite(value, super._phase, () {
      super._phase = value;
    });
  }

  late final _$_receivedAtom = Atom(
    name: 'UpdateOfferStoreBase._received',
    context: context,
  );

  int get received {
    _$_receivedAtom.reportRead();
    return super._received;
  }

  @override
  int get _received => received;

  @override
  set _received(int value) {
    _$_receivedAtom.reportWrite(value, super._received, () {
      super._received = value;
    });
  }

  late final _$_totalAtom = Atom(
    name: 'UpdateOfferStoreBase._total',
    context: context,
  );

  int get total {
    _$_totalAtom.reportRead();
    return super._total;
  }

  @override
  int get _total => total;

  @override
  set _total(int value) {
    _$_totalAtom.reportWrite(value, super._total, () {
      super._total = value;
    });
  }

  late final _$_askingAtom = Atom(
    name: 'UpdateOfferStoreBase._asking',
    context: context,
  );

  bool get asking {
    _$_askingAtom.reportRead();
    return super._asking;
  }

  @override
  bool get _asking => asking;

  @override
  set _asking(bool value) {
    _$_askingAtom.reportWrite(value, super._asking, () {
      super._asking = value;
    });
  }

  late final _$UpdateOfferStoreBaseActionController = ActionController(
    name: 'UpdateOfferStoreBase',
    context: context,
  );

  @override
  void setAsking(bool asking) {
    final _$actionInfo = _$UpdateOfferStoreBaseActionController.startAction(
      name: 'UpdateOfferStoreBase.setAsking',
    );
    try {
      return super.setAsking(asking);
    } finally {
      _$UpdateOfferStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void offer(UpdateAvailable update) {
    final _$actionInfo = _$UpdateOfferStoreBaseActionController.startAction(
      name: 'UpdateOfferStoreBase.offer',
    );
    try {
      return super.offer(update);
    } finally {
      _$UpdateOfferStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void markSheetShown() {
    final _$actionInfo = _$UpdateOfferStoreBaseActionController.startAction(
      name: 'UpdateOfferStoreBase.markSheetShown',
    );
    try {
      return super.markSheetShown();
    } finally {
      _$UpdateOfferStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void markAnnounced() {
    final _$actionInfo = _$UpdateOfferStoreBaseActionController.startAction(
      name: 'UpdateOfferStoreBase.markAnnounced',
    );
    try {
      return super.markAnnounced();
    } finally {
      _$UpdateOfferStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
busy: ${busy},
progress: ${progress}
    ''';
  }
}
