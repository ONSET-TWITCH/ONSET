import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/base_api_client.dart' show JsonMap;
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/download_labels.dart';
import 'package:onset/screens/downloads/vod_downloader.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/download_notice.dart';
import 'package:onset/services/network_metering.dart';
import 'package:path_provider/path_provider.dart';

part 'vod_downloads_store.g.dart';

typedef VodDownloadItem = Observable<VodDownload>;

class VodDownloadsStore = VodDownloadsStoreBase with _$VodDownloadsStore;

abstract class VodDownloadsStoreBase with Store {
  VodDownloadsStoreBase({
    required this.service,
    required this.settings,
    Future<Directory> Function()? storage,
    NetworkMetering? metering,
    DownloadNotice? notice,
    @visibleForTesting
    this.retryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 15),
      Duration(seconds: 30),
      Duration(seconds: 60),
      Duration(seconds: 60),
    ],
  }) : _storage = storage ?? getApplicationSupportDirectory,
       _metering = metering ?? NetworkMetering.shared,
       _notice = notice ?? DownloadNotice.shared {
    _notice.onCancel = () {
      if (_active ?? _held case final item?) unawaited(remove(item));
    };
    reaction((_) => settings.downloadOnMobileData, (_) => _onNetwork(null));
  }

  final VodDownloadService service;
  final SettingsStore settings;
  final List<Duration> retryDelays;
  final Future<Directory> Function() _storage;
  final NetworkMetering _metering;
  final DownloadNotice _notice;
  late final _downloader = VodDownloader(service);

  static const _publishEvery = Duration(milliseconds: 300);

  final items = ObservableList<VodDownloadItem>();

  @readonly
  var _loaded = false;

  @computed
  int get usedBytes => items.fold(
    0,
    (sum, item) => sum + item.value.bytes + item.value.receiving,
  );

  late final Directory _root;
  VodDownloadItem? _active;
  VodDownload? _unshown;
  Timer? _publishTimer;
  CancelToken? _cancel;
  Future<void>? _running;
  Completer<void>? _waiting;
  StreamSubscription<bool?>? _network;
  var _working = false;
  var _workAgain = false;
  (String, int, String)? _noticed;

  Directory _folder(VodDownload download) =>
      Directory('${_root.path}/${download.folderName}');

  File _stateFile(VodDownload download) =>
      File('${_folder(download).path}/download.json');

  String videoPath(VodDownload download) =>
      '${_folder(download).path}/${download.playableName}';

  File thumbnail(VodDownload download) =>
      File('${_folder(download).path}/thumbnail.jpg');

  VodDownloadItem? find(String vodId) =>
      items.where((item) => item.value.vod.id == vodId).firstOrNull;

  late final Future<void> ready = _load();

  Future<void> _load() async {
    _root = Directory('${(await _storage()).path}/vod_downloads');
    final found = <VodDownload>[];
    if (await _root.exists()) {
      await for (final folder in _root.list()) {
        if (folder is! Directory) continue;
        try {
          final saved = await File(
            '${folder.path}/download.json',
          ).readAsString();
          final download = VodDownload.fromJson(jsonDecode(saved) as JsonMap);
          if (_folder(download).path != folder.path) {
            throw const FormatException('Moved');
          }
          found.add(download);
        } catch (e) {
          debugPrint('Unreadable download dropped: ${e.runtimeType}');
          await _drop(folder);
        }
      }
    }
    found.sort((a, b) => a.addedAt.compareTo(b.addedAt));
    runInAction(() {
      items.addAll([
        for (final download in found)
          Observable(
            download.pending
                ? download.copyWith(state: VodDownloadState.queued)
                : download,
          ),
      ]);
      _loaded = true;
    });
    unawaited(_work());
  }

  Future<void> add(Vod vod, HlsVariant variant) async {
    await ready;
    if (find(vod.id) != null) return;
    final item = Observable(
      VodDownload(
        vod: recordedVod(vod, 0),
        quality: variant.name,
        bandwidth: variant.bandwidth,
        addedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    runInAction(() => items.add(item));
    try {
      await _folder(item.value).create(recursive: true);
      _save(item.value);
    } on FileSystemException catch (e) {
      _set(
        item,
        (d) => d.copyWith(
          state: VodDownloadState.failed,
          problem: () => vodDownloadProblemOf(e),
        ),
      );
      return;
    }
    unawaited(_saveThumbnail(item));
    unawaited(_work());
  }

  Future<void> _saveThumbnail(VodDownloadItem item) async {
    final url = Uri.tryParse(item.value.vod.previewThumbnailUrl ?? '');
    if (url == null || !url.hasScheme) return;
    final file = thumbnail(item.value);
    try {
      final part = File('${file.path}.new');
      await service.save(url, part);
      await part.rename(file.path);
      _set(item, (d) => d.copyWith());
    } catch (e) {
      debugPrint('Download thumbnail failed: ${e.runtimeType}');
    }
  }

  void pause(VodDownloadItem item) {
    if (!item.value.pending) return;
    _set(item, (d) => d.copyWith(state: VodDownloadState.paused));
    if (identical(item, _active)) _cancel?.cancel();
    _settleNotice();
  }

  void resume(VodDownloadItem item) {
    if (item.value.pending || item.value.done) return;
    _set(
      item,
      (d) => d.copyWith(state: VodDownloadState.queued, problem: () => null),
    );
    unawaited(_work());
  }

  Future<void> remove(VodDownloadItem item) async {
    runInAction(() => items.remove(item));
    try {
      _stateFile(item.value).deleteSync();
    } on FileSystemException catch (e) {
      debugPrint('Download state not deleted: ${e.osError?.errorCode}');
    }
    if (identical(item, _active)) {
      _cancel?.cancel();
      await _running;
    }
    await _drop(_folder(item.value));
    _watchNetwork();
    _settleNotice();
  }

  void onAppResumed() => _onNetwork(null);

  void _onNetwork(bool? metered) {
    if (metered == true && !settings.downloadOnMobileData) {
      if (_active case final item? when item.value.pending) {
        _set(item, (d) => d.copyWith(state: VodDownloadState.waitingWifi));
        _cancel?.cancel();
      }
      return;
    }
    for (final item in items.toList()) {
      if (item.value.problem == VodDownloadProblem.network) resume(item);
    }
    if (_active case final item?) _notify(item, again: true);
    if (_waiting case final waiting? when !waiting.isCompleted) {
      waiting.complete();
    }
    unawaited(_checkActive());
    unawaited(_work());
  }

  Future<void> _checkActive() async {
    final item = _active;
    if (item == null || await _allowed() || !identical(item, _active)) return;
    _onNetwork(true);
  }

  Future<bool?> isMetered() => _metering.isMetered();

  Future<bool> _allowed() async =>
      settings.downloadOnMobileData || await isMetered() != true;

  Future<void> _work() async {
    if (_working) {
      _workAgain = true;
      return;
    }
    _working = true;
    do {
      _workAgain = false;
      while (items.any((item) => item.value.pending)) {
        final allowed = await _allowed();
        final waiting = items.where((item) => item.value.pending).toList();
        for (final item in waiting) {
          final state = allowed
              ? VodDownloadState.queued
              : VodDownloadState.waitingWifi;
          if (item.value.state != state) {
            _set(item, (d) => d.copyWith(state: state));
          }
        }
        if (!allowed || waiting.isEmpty) break;
        await (_running = _download(waiting.first));
      }
    } while (_workAgain);
    _working = false;
    _watchNetwork();
    _settleNotice();
  }

  VodDownloadItem? get _held => items
      .where(
        (item) =>
            item.value.state == VodDownloadState.waitingWifi ||
            item.value.problem == VodDownloadProblem.network,
      )
      .firstOrNull;

  void _settleNotice() {
    if (_working || _noticed == null) return;
    final held = _held?.value;
    if (held == null) {
      _noticed = null;
      unawaited(_notice.stop());
      return;
    }
    final l = L10n.current;
    final notice = (
      downloadTitle(held, l),
      (held.progress * 100).floor(),
      held.state == VodDownloadState.waitingWifi
          ? l.downloadStatusWaitingWifi
          : l.downloadStatusRetrying,
    );
    if (notice == _noticed) return;
    _noticed = notice;
    final (title, progress, text) = notice;
    unawaited(
      _notice.update(
        title: title,
        text: text,
        progress: progress,
        waiting: true,
      ),
    );
  }

  void _watchNetwork() {
    final needed = items.any(
      (item) =>
          item.value.pending ||
          item.value.problem == VodDownloadProblem.network,
    );
    if (needed) {
      _network ??= _metering.changes().listen(_onNetwork);
    } else {
      unawaited(_network?.cancel());
      _network = null;
    }
  }

  Future<void> _download(VodDownloadItem item) async {
    final cancel = _cancel = CancelToken();
    _active = item;
    _set(
      item,
      (d) => d.copyWith(state: VodDownloadState.downloading, receiving: 0),
    );
    _watchNetwork();
    try {
      for (var attempt = 0; ; attempt++) {
        final before = _latest(item).parts;
        try {
          await _downloader.run(
            _folder(item.value),
            current: () => _latest(item),
            save: (next) {
              _save(next);
              _publish(item, next.copyWith(retrying: false));
            },
            onBytes: (bytes) {
              final next = _latest(item);
              _publish(item, next.copyWith(receiving: next.receiving + bytes));
            },
            cancel: cancel,
            fresh: attempt > 0,
          );
          _set(item, (d) => d.copyWith(state: VodDownloadState.done));
          return;
        } catch (e) {
          if (cancel.isCancelled) return;
          debugPrint('Download interrupted: ${e.runtimeType}');
          if (_latest(item).parts > before) attempt = 0;
          if (!vodDownloadMayRetry(e) || attempt >= retryDelays.length) {
            _set(
              item,
              (d) => d.copyWith(
                state: VodDownloadState.failed,
                problem: () => vodDownloadProblemOf(e),
              ),
            );
            return;
          }
          _set(item, (d) => d.copyWith(retrying: true, receiving: 0));
          await _wait(retryDelays[attempt], cancel);
          final allowed = await _allowed();
          if (cancel.isCancelled) return;
          if (!allowed) {
            _set(item, (d) => d.copyWith(state: VodDownloadState.waitingWifi));
            return;
          }
        }
      }
    } finally {
      _flush(item);
      runInAction(
        () => item.value = item.value.copyWith(receiving: 0, retrying: false),
      );
      _active = null;
    }
  }

  Future<void> _wait(Duration delay, CancelToken cancel) async {
    final waiting = _waiting = Completer<void>();
    final timer = Timer(delay, () {
      if (!waiting.isCompleted) waiting.complete();
    });
    await Future.any([waiting.future, cancel.whenCancel]);
    timer.cancel();
    _waiting = null;
  }

  VodDownload _latest(VodDownloadItem item) =>
      identical(item, _active) ? _unshown ?? item.value : item.value;

  void _publish(VodDownloadItem item, VodDownload next) {
    _unshown = next;
    _publishTimer ??= Timer(_publishEvery, () => _flush(item));
  }

  void _flush(VodDownloadItem item) {
    _publishTimer?.cancel();
    _publishTimer = null;
    final next = _unshown;
    _unshown = null;
    if (next == null) return;
    runInAction(() => item.value = next);
    _notify(item);
  }

  void _set(VodDownloadItem item, VodDownload Function(VodDownload) change) {
    if (identical(item, _active)) _flush(item);
    final next = change(item.value);
    runInAction(() => item.value = next);
    try {
      _save(next);
    } on FileSystemException catch (e) {
      debugPrint('Download state not saved: ${e.osError?.errorCode}');
    }
    if (identical(item, _active)) _notify(item);
  }

  void _notify(VodDownloadItem item, {bool again = false}) {
    final download = item.value;
    if (download.state != VodDownloadState.downloading) return;
    final l = L10n.current;
    final percent = (download.progress * 100).floor();
    final notice = (
      downloadTitle(download, l),
      percent,
      download.retrying
          ? l.downloadStatusRetrying
          : l.commonPercent(value: percent),
    );
    final before = _noticed;
    if (notice == before && !again) return;
    _noticed = notice;
    final (title, progress, text) = notice;
    unawaited(
      before == null || again
          ? _notice.start(
              title: title,
              text: text,
              progress: progress,
              channelLabel: l.downloadsTitle,
              cancelLabel: l.commonCancel,
            )
          : _notice.update(title: title, text: text, progress: progress),
    );
  }

  void _save(VodDownload download) {
    if (find(download.vod.id) == null) return;
    final path = _stateFile(download).path;
    File('$path.new')
      ..writeAsStringSync(jsonEncode(download.toJson()), flush: download.done)
      ..renameSync(path);
  }

  static Future<void> _drop(Directory folder) async {
    try {
      await folder.delete(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('Download not deleted: ${e.osError?.errorCode}');
    }
  }
}
