import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/models/vod.dart';

part 'vod_download.g.dart';

enum VodDownloadState { queued, downloading, waitingWifi, paused, failed, done }

enum VodDownloadProblem {
  network,
  storageFull,
  storage,
  recording,
  subscriberOnly,
  unavailable,
}

@immutable
@JsonSerializable()
class VodDownload {
  const VodDownload({
    required this.vod,
    required this.quality,
    required this.addedAt,
    this.bandwidth,
    this.state = VodDownloadState.queued,
    this.problem,
    this.parts = 0,
    this.totalParts = 0,
    this.bytes = 0,
    this.indexBytes = 0,
    this.fragmentedMp4 = false,
    this.receiving = 0,
    this.retrying = false,
  });

  factory VodDownload.fromJson(JsonMap json) => _$VodDownloadFromJson(json);

  JsonMap toJson() => _$VodDownloadToJson(this);

  @JsonKey(fromJson: _vodFromJson, toJson: _vodToJson)
  final Vod vod;
  final String quality;
  final int addedAt;
  final int? bandwidth;
  @JsonKey(unknownEnumValue: VodDownloadState.paused)
  final VodDownloadState state;
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final VodDownloadProblem? problem;
  final int parts;
  final int totalParts;
  final int bytes;
  final int indexBytes;
  final bool fragmentedMp4;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final int receiving;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool retrying;

  String get folderName => '${vod.id}-$addedAt';
  String get fileName => fragmentedMp4 ? 'video.mp4' : 'video.ts';
  String get playableName => fragmentedMp4 ? fileName : 'video.m3u8';

  bool get done => state == VodDownloadState.done;

  bool get pending =>
      state == VodDownloadState.queued ||
      state == VodDownloadState.downloading ||
      state == VodDownloadState.waitingWifi;

  double get progress => totalParts == 0 ? 0 : parts / totalParts;

  VodDownload copyWith({
    Vod? vod,
    VodDownloadState? state,
    VodDownloadProblem? Function()? problem,
    int? parts,
    int? totalParts,
    int? bytes,
    int? indexBytes,
    bool? fragmentedMp4,
    int? receiving,
    bool? retrying,
  }) => VodDownload(
    vod: vod ?? this.vod,
    quality: quality,
    addedAt: addedAt,
    bandwidth: bandwidth,
    state: state ?? this.state,
    problem: problem == null ? this.problem : problem(),
    parts: parts ?? this.parts,
    totalParts: totalParts ?? this.totalParts,
    bytes: bytes ?? this.bytes,
    indexBytes: indexBytes ?? this.indexBytes,
    fragmentedMp4: fragmentedMp4 ?? this.fragmentedMp4,
    receiving: receiving ?? this.receiving,
    retrying: retrying ?? this.retrying,
  );
}

int? expectedVodBytes(int? bandwidth, int seconds) =>
    bandwidth == null ? null : bandwidth * seconds ~/ 8;

Vod recordedVod(Vod vod, int seconds) => _vodFromJson({
  ..._vodToJson(vod),
  if (seconds > 0) 'lengthSeconds': seconds,
});

Vod _vodFromJson(JsonMap json) => Vod.fromGql(json);

JsonMap _vodToJson(Vod vod) => {
  'id': vod.id,
  'title': vod.title,
  'lengthSeconds': vod.lengthSeconds,
  'createdAt': vod.createdAt.toIso8601String(),
  'viewCount': vod.viewCount,
  'broadcastType': vod.type?.gqlName,
  'previewThumbnailURL': vod.previewThumbnailUrl,
  'owner': {
    'id': vod.ownerId,
    'login': vod.ownerLogin,
    'displayName': vod.ownerDisplayName,
  },
  'game': {'id': vod.gameId, 'name': vod.gameName},
  'broadcast': {'id': vod.broadcastId},
};
