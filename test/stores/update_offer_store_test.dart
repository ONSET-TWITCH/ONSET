import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/onset_update_service.dart';
import 'package:onset/models/onset_release.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/stores/update_offer_store.dart';

class _MockUpdater extends Mock implements OnsetUpdater {}

const _mb = 1024 * 1024;

OnsetRelease _release(int build) => OnsetRelease(
  build: build,
  tag: 'build-$build',
  notes: 'Faster chat',
  apkAssetId: 1,
  shaAssetId: 2,
  apkSize: 10 * _mb,
);

final _r2070 = _release(2070);
final _r2071 = _release(2071);

void main() {
  late _MockUpdater updater;
  late UpdateOfferStore store;

  setUpAll(() => registerFallbackValue(_release(1)));

  setUp(() {
    updater = _MockUpdater();
    when(() => updater.postpone(any())).thenAnswer((_) async {});
    store = UpdateOfferStore(updater);
  });

  void downloadDoes(
    Future<void> Function(
      void Function(int, int)? onProgress,
      CancelToken? cancelToken,
      void Function()? onInstall,
    )
    body,
  ) {
    when(
      () => updater.downloadAndInstall(
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        onInstall: any(named: 'onInstall'),
      ),
    ).thenAnswer(
      (invocation) => body(
        invocation.namedArguments[#onProgress] as void Function(int, int)?,
        invocation.namedArguments[#cancelToken] as CancelToken?,
        invocation.namedArguments[#onInstall] as void Function()?,
      ),
    );
  }

  test('a new build is offered fresh, the same build keeps its state', () {
    store.offer(UpdateAvailable(_r2070, 2066));
    store
      ..markSheetShown()
      ..markAnnounced();

    store.offer(UpdateAvailable(_r2070, 2066));
    expect(store.sheetShown, isTrue);
    expect(store.announced, isTrue);

    store.offer(UpdateAvailable(_r2071, 2066));
    expect(store.current?.release.build, 2071);
    expect(store.sheetShown, isFalse);
    expect(store.announced, isFalse);
  });

  test('downloads in the background with its progress', () async {
    final finish = Completer<void>();
    downloadDoes((onProgress, _, _) {
      onProgress!(4 * _mb, 10 * _mb);
      return finish.future;
    });
    store.offer(UpdateAvailable(_r2070, 2066));

    final done = store.download();
    expect(store.phase, UpdatePhase.downloading);
    expect(store.busy, isTrue);
    expect(store.progress, 0.4);

    store.offer(UpdateAvailable(_r2071, 2066));
    expect(store.current?.release.build, 2070);

    finish.complete();
    expect(await done, isNull);
    expect(store.phase, UpdatePhase.idle);
    expect(store.progress, isNull);
  });

  test('installing has no progress and cannot be stopped', () async {
    final finish = Completer<void>();
    CancelToken? token;
    downloadDoes((onProgress, cancelToken, onInstall) {
      token = cancelToken;
      onProgress!(10 * _mb, 10 * _mb);
      onInstall!();
      return finish.future;
    });
    store.offer(UpdateAvailable(_r2070, 2066));

    final done = store.download();
    expect(store.phase, UpdatePhase.installing);
    expect(store.progress, isNull);
    store.cancel();
    expect(token!.isCancelled, isFalse);

    finish.complete();
    await done;
  });

  test('stopping the download is quiet', () async {
    downloadDoes((_, cancelToken, _) async {
      await cancelToken!.whenCancel;
      throw const UpdateCancelledException();
    });
    store.offer(UpdateAvailable(_r2070, 2066));

    final done = store.download();
    store.cancel();

    expect(await done, isNull);
    expect(store.busy, isFalse);
  });

  test('a failed download gives its error back', () async {
    downloadDoes((_, _, _) async => throw const UpdateIntegrityException());
    store.offer(UpdateAvailable(_r2070, 2066));

    expect(await store.download(), isA<UpdateIntegrityException>());
    expect(store.busy, isFalse);
  });

  test('one download at a time, and none without an offer', () async {
    expect(await store.download(), isNull);
    final finish = Completer<void>();
    downloadDoes((_, _, _) => finish.future);
    store.offer(UpdateAvailable(_r2070, 2066));

    final first = store.download();
    expect(await store.download(), isNull);
    finish.complete();
    await first;
    verify(
      () => updater.downloadAndInstall(
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
        onInstall: any(named: 'onInstall'),
      ),
    ).called(1);
  });

  test('"Later" postpones the build, never during a download', () async {
    final finish = Completer<void>();
    downloadDoes((_, _, _) => finish.future);
    store.offer(UpdateAvailable(_r2070, 2066));

    await store.later();
    verify(() => updater.postpone(_r2070)).called(1);

    final done = store.download();
    await store.later();
    verifyNever(() => updater.postpone(any()));
    finish.complete();
    await done;
  });

  test('"Later" postpones once per offer, never after "Update"', () async {
    downloadDoes((_, _, _) async => throw const UpdateDownloadException());
    store.offer(UpdateAvailable(_r2070, 2066));
    await store.later();
    await store.later();
    verify(() => updater.postpone(_r2070)).called(1);

    store.offer(UpdateAvailable(_r2071, 2066));
    await store.download();
    await store.later();
    verifyNever(() => updater.postpone(_r2071));
  });

  test('asking for the install permission is tracked', () {
    store.setAsking(true);
    expect(store.asking, isTrue);
    store.setAsking(false);
    expect(store.asking, isFalse);
  });
}
