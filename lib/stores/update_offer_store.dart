import 'package:dio/dio.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/onset_update_service.dart';
import 'package:onset/services/onset_updater.dart';

part 'update_offer_store.g.dart';

enum UpdatePhase { idle, downloading, installing }

class UpdateOfferStore = UpdateOfferStoreBase with _$UpdateOfferStore;

abstract class UpdateOfferStoreBase with Store {
  UpdateOfferStoreBase(this.updater);

  final OnsetUpdater updater;

  CancelToken? _cancelToken;
  var _settled = false;

  @readonly
  UpdateAvailable? _current;

  @readonly
  bool _sheetShown = false;

  @readonly
  bool _announced = false;

  @readonly
  UpdatePhase _phase = UpdatePhase.idle;

  @readonly
  int _received = 0;

  @readonly
  int _total = 0;

  @readonly
  bool _asking = false;

  @action
  void setAsking(bool asking) => _asking = asking;

  @computed
  bool get busy => _phase != UpdatePhase.idle;

  @computed
  double? get progress => _phase == UpdatePhase.downloading && _total > 0
      ? (_received / _total).clamp(0.0, 1.0)
      : null;

  @action
  void offer(UpdateAvailable update) {
    if (busy || _current?.release.build == update.release.build) return;
    _current = update;
    _settled = false;
    _sheetShown = false;
    _announced = false;
  }

  @action
  void markSheetShown() => _sheetShown = true;

  @action
  void markAnnounced() => _announced = true;

  Future<void> later() async {
    final offer = _current;
    if (offer == null || busy || _settled) return;
    _settled = true;
    await updater.postpone(offer.release);
  }

  Future<Object?> download() async {
    final offer = _current;
    if (offer == null || busy) return null;
    _settled = true;
    final token = CancelToken();
    _cancelToken = token;
    runInAction(() {
      _phase = UpdatePhase.downloading;
      _received = 0;
      _total = offer.release.apkSize;
    });
    Object? error;
    try {
      await updater.downloadAndInstall(
        offer.release,
        cancelToken: token,
        onProgress: (received, total) => runInAction(() {
          _received = received;
          _total = total;
        }),
        onInstall: () => runInAction(() => _phase = UpdatePhase.installing),
      );
    } on UpdateCancelledException {
      error = null;
    } catch (e) {
      error = e;
    } finally {
      if (identical(_cancelToken, token)) _cancelToken = null;
      runInAction(() => _phase = UpdatePhase.idle);
    }
    return error;
  }

  void cancel() {
    final token = _cancelToken;
    if (_phase == UpdatePhase.downloading &&
        token != null &&
        !token.isCancelled) {
      token.cancel();
    }
  }
}
