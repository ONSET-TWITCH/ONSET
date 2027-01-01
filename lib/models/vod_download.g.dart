// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vod_download.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VodDownload _$VodDownloadFromJson(Map<String, dynamic> json) => VodDownload(
  vod: _vodFromJson(json['vod'] as Map<String, dynamic>),
  quality: json['quality'] as String,
  addedAt: (json['addedAt'] as num).toInt(),
  bandwidth: (json['bandwidth'] as num?)?.toInt(),
  state:
      $enumDecodeNullable(
        _$VodDownloadStateEnumMap,
        json['state'],
        unknownValue: VodDownloadState.paused,
      ) ??
      VodDownloadState.queued,
  problem: $enumDecodeNullable(
    _$VodDownloadProblemEnumMap,
    json['problem'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  parts: (json['parts'] as num?)?.toInt() ?? 0,
  totalParts: (json['totalParts'] as num?)?.toInt() ?? 0,
  bytes: (json['bytes'] as num?)?.toInt() ?? 0,
  indexBytes: (json['indexBytes'] as num?)?.toInt() ?? 0,
  fragmentedMp4: json['fragmentedMp4'] as bool? ?? false,
);

Map<String, dynamic> _$VodDownloadToJson(VodDownload instance) =>
    <String, dynamic>{
      'vod': _vodToJson(instance.vod),
      'quality': instance.quality,
      'addedAt': instance.addedAt,
      'bandwidth': instance.bandwidth,
      'state': _$VodDownloadStateEnumMap[instance.state]!,
      'problem': _$VodDownloadProblemEnumMap[instance.problem],
      'parts': instance.parts,
      'totalParts': instance.totalParts,
      'bytes': instance.bytes,
      'indexBytes': instance.indexBytes,
      'fragmentedMp4': instance.fragmentedMp4,
    };

const _$VodDownloadStateEnumMap = {
  VodDownloadState.queued: 'queued',
  VodDownloadState.downloading: 'downloading',
  VodDownloadState.waitingWifi: 'waitingWifi',
  VodDownloadState.paused: 'paused',
  VodDownloadState.failed: 'failed',
  VodDownloadState.done: 'done',
};

const _$VodDownloadProblemEnumMap = {
  VodDownloadProblem.network: 'network',
  VodDownloadProblem.storageFull: 'storageFull',
  VodDownloadProblem.storage: 'storage',
  VodDownloadProblem.recording: 'recording',
  VodDownloadProblem.subscriberOnly: 'subscriberOnly',
  VodDownloadProblem.unavailable: 'unavailable',
};
