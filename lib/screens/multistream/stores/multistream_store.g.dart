// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'multistream_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MultistreamStore on MultistreamStoreBase, Store {
  Computed<bool>? _$isFullComputed;

  @override
  bool get isFull => (_$isFullComputed ??= Computed<bool>(
    () => super.isFull,
    name: 'MultistreamStoreBase.isFull',
  )).value;

  late final _$_audibleAtom = Atom(
    name: 'MultistreamStoreBase._audible',
    context: context,
  );

  int get audible {
    _$_audibleAtom.reportRead();
    return super._audible;
  }

  @override
  int get _audible => audible;

  @override
  set _audible(int value) {
    _$_audibleAtom.reportWrite(value, super._audible, () {
      super._audible = value;
    });
  }

  late final _$MultistreamStoreBaseActionController = ActionController(
    name: 'MultistreamStoreBase',
    context: context,
  );

  @override
  void add(StreamTwitch stream) {
    final _$actionInfo = _$MultistreamStoreBaseActionController.startAction(
      name: 'MultistreamStoreBase.add',
    );
    try {
      return super.add(stream);
    } finally {
      _$MultistreamStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void remove(int index) {
    final _$actionInfo = _$MultistreamStoreBaseActionController.startAction(
      name: 'MultistreamStoreBase.remove',
    );
    try {
      return super.remove(index);
    } finally {
      _$MultistreamStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void listen(int index) {
    final _$actionInfo = _$MultistreamStoreBaseActionController.startAction(
      name: 'MultistreamStoreBase.listen',
    );
    try {
      return super.listen(index);
    } finally {
      _$MultistreamStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
isFull: ${isFull}
    ''';
  }
}
