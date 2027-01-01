import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/vod_download.dart';

String formatBytes(int bytes, AppLocalizations l) => bytes >= 1000000000
    ? l.downloadGigabytes(value: bytes / 1000000000)
    : l.downloadMegabytes(value: bytes / 1000000);

String downloadTitle(VodDownload download, AppLocalizations l) {
  final title = download.vod.title.trim();
  return title.isEmpty ? l.videoUntitledBroadcast : title;
}

String downloadStatus(VodDownload download, AppLocalizations l) {
  final percent = (download.progress * 100).floor();
  return switch (download.state) {
    VodDownloadState.queued => l.downloadStatusQueued,
    VodDownloadState.waitingWifi => l.downloadStatusWaitingWifi,
    VodDownloadState.downloading when download.retrying =>
      l.downloadStatusRetrying,
    VodDownloadState.downloading => l.downloadStatusProgress(
      percent: percent,
      size: formatBytes(download.bytes + download.receiving, l),
    ),
    VodDownloadState.paused => l.downloadStatusPaused(percent: percent),
    VodDownloadState.failed => downloadProblemLabel(
      download.problem ?? VodDownloadProblem.unavailable,
      l,
    ),
    VodDownloadState.done => formatBytes(download.bytes, l),
  };
}

String downloadProblemLabel(VodDownloadProblem problem, AppLocalizations l) =>
    switch (problem) {
      VodDownloadProblem.network => l.downloadProblemNetwork,
      VodDownloadProblem.storageFull => l.downloadProblemStorageFull,
      VodDownloadProblem.storage => l.downloadProblemStorage,
      VodDownloadProblem.recording => l.downloadProblemRecording,
      VodDownloadProblem.subscriberOnly => l.downloadProblemSubscribers,
      VodDownloadProblem.unavailable => l.downloadProblemUnavailable,
    };
