// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vod_downloads_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$VodDownloadsStore on VodDownloadsStoreBase, Store {
  Computed<int>? _$usedBytesComputed;

  @override
  int get usedBytes => (_$usedBytesComputed ??= Computed<int>(
    () => super.usedBytes,
    name: 'VodDownloadsStoreBase.usedBytes',
  )).value;

  late final _$_loadedAtom = Atom(
    name: 'VodDownloadsStoreBase._loaded',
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

  @override
  String toString() {
    return '''
usedBytes: ${usedBytes}
    ''';
  }
}
