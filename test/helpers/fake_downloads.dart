import 'dart:io';

import 'package:mobx/mobx.dart' show Observable;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';

class MockVodDownloadService extends Mock implements VodDownloadService {}

class FakeDownloads extends VodDownloadsStore {
  FakeDownloads({List<VodDownload> downloads = const [], this.metered = false})
    : super(
        service: MockVodDownloadService(),
        settings: SettingsStore.fromJson({}),
      ) {
    items.addAll([for (final download in downloads) Observable(download)]);
  }

  final calls = <String>[];
  final bool? metered;

  @override
  bool get loaded => true;

  @override
  Future<void> get ready async {}

  @override
  Future<bool?> isMetered() async => metered;

  @override
  String videoPath(VodDownload download) => '/downloads/${download.vod.id}';

  @override
  File thumbnail(VodDownload download) => File('/downloads/none.jpg');

  @override
  Future<void> add(Vod vod, HlsVariant variant) async =>
      calls.add('add ${vod.id} ${variant.name}');

  @override
  void pause(VodDownloadItem item) => calls.add('pause ${item.value.vod.id}');

  @override
  void resume(VodDownloadItem item) => calls.add('resume ${item.value.vod.id}');

  @override
  Future<void> remove(VodDownloadItem item) async =>
      calls.add('remove ${item.value.vod.id}');
}

Vod downloadVodFixture(
  String id, {
  bool recording = false,
  bool restricted = false,
}) => Vod(
  id: id,
  title: 'Soirée ranked #$id',
  lengthSeconds: 11520,
  createdAt: DateTime.utc(2026, 12, 20),
  viewCount: 1500,
  ownerId: '42',
  ownerLogin: 'zerator',
  ownerDisplayName: 'ZeratoR',
  type: VodType.archive,
  isRecording: recording,
  isRestricted: restricted,
);

VodDownload downloadFixture(
  String id,
  VodDownloadState state, {
  VodDownloadProblem? problem,
  bool retrying = false,
  int? order,
}) => VodDownload(
  vod: downloadVodFixture(id),
  quality: id == '3' ? 'Audio Only' : '1080p60',
  addedAt: order ?? int.parse(id),
  bandwidth: 8000000,
  state: state,
  problem: problem,
  parts: state == VodDownloadState.done ? 100 : 42,
  totalParts: 100,
  bytes: state == VodDownloadState.done ? 11500000000 : 734000000,
  retrying: retrying,
);

List<VodDownload> everyDownload() => [
  downloadFixture('1', VodDownloadState.done),
  downloadFixture('2', VodDownloadState.downloading),
  downloadFixture('3', VodDownloadState.queued),
  downloadFixture('4', VodDownloadState.waitingWifi),
  downloadFixture('5', VodDownloadState.paused),
  downloadFixture('6', VodDownloadState.downloading, retrying: true),
  for (final (i, problem) in VodDownloadProblem.values.indexed)
    downloadFixture('${10 + i}', VodDownloadState.failed, problem: problem),
];
