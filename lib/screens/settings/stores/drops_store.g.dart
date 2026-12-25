// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drops_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$DropsStore on DropsStoreBase, Store {
  late final _$_inventoryAtom = Atom(
    name: 'DropsStoreBase._inventory',
    context: context,
  );

  DropsInventory? get inventory {
    _$_inventoryAtom.reportRead();
    return super._inventory;
  }

  @override
  DropsInventory? get _inventory => inventory;

  @override
  set _inventory(DropsInventory? value) {
    _$_inventoryAtom.reportWrite(value, super._inventory, () {
      super._inventory = value;
    });
  }

  late final _$_campaignsAtom = Atom(
    name: 'DropsStoreBase._campaigns',
    context: context,
  );

  List<DropCampaign>? get campaigns {
    _$_campaignsAtom.reportRead();
    return super._campaigns;
  }

  @override
  List<DropCampaign>? get _campaigns => campaigns;

  @override
  set _campaigns(List<DropCampaign>? value) {
    _$_campaignsAtom.reportWrite(value, super._campaigns, () {
      super._campaigns = value;
    });
  }

  late final _$_loadingAtom = Atom(
    name: 'DropsStoreBase._loading',
    context: context,
  );

  bool get loading {
    _$_loadingAtom.reportRead();
    return super._loading;
  }

  @override
  bool get _loading => loading;

  @override
  set _loading(bool value) {
    _$_loadingAtom.reportWrite(value, super._loading, () {
      super._loading = value;
    });
  }

  late final _$_loadedAtom = Atom(
    name: 'DropsStoreBase._loaded',
    context: context,
  );

  bool get loaded {
    _$_loadedAtom.reportRead();
    return super._loaded;
  }

  @override
  bool get _loaded => loaded;

  @override
  set _loaded(bool value) {
    _$_loadedAtom.reportWrite(value, super._loaded, () {
      super._loaded = value;
    });
  }

  late final _$_claimingDropIdAtom = Atom(
    name: 'DropsStoreBase._claimingDropId',
    context: context,
  );

  String? get claimingDropId {
    _$_claimingDropIdAtom.reportRead();
    return super._claimingDropId;
  }

  @override
  String? get _claimingDropId => claimingDropId;

  @override
  set _claimingDropId(String? value) {
    _$_claimingDropIdAtom.reportWrite(value, super._claimingDropId, () {
      super._claimingDropId = value;
    });
  }

  late final _$refreshAsyncAction = AsyncAction(
    'DropsStoreBase.refresh',
    context: context,
  );

  @override
  Future<void> refresh() {
    return _$refreshAsyncAction.run(() => super.refresh());
  }

  late final _$claimAsyncAction = AsyncAction(
    'DropsStoreBase.claim',
    context: context,
  );

  @override
  Future<DropClaimResult?> claim(TimedDrop drop) {
    return _$claimAsyncAction.run(() => super.claim(drop));
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
