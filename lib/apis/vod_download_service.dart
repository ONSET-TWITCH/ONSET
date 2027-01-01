import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';

class VodUnavailableException extends ApiException {
  const VodUnavailableException(this.problem) : super('unavailable');

  final VodPlaybackProblem problem;
}

class VodDownloadService extends BaseApiClient {
  VodDownloadService(Dio dio, this._vods) : super(dio, '');

  final TwitchVodService _vods;

  Future<bool> isOpenTo(Vod vod) async {
    if (!vod.isRestricted) return true;
    try {
      await _vods.getVodUsherUrl(vodId: vod.id, ownAccessOnly: true);
      return true;
    } catch (e) {
      debugPrint('Video closed to this viewer: ${e.runtimeType}');
      return false;
    }
  }

  Future<List<HlsVariant>> qualities(String vodId, {bool fresh = false}) async {
    VodPlaybackProblem? refusal;
    for (final anonymous in [false, true]) {
      final String url;
      try {
        url = await _vods.getVodUsherUrl(
          vodId: vodId,
          forceFreshToken: fresh || anonymous,
          anonymous: anonymous,
          ownAccessOnly: true,
        );
      } on VodForbiddenException catch (e) {
        throw VodUnavailableException(e.problem);
      }
      try {
        final variants = HlsVariant.parseMasterPlaylist(await get<String>(url));
        if (variants.isNotEmpty) return variants;
        throw const NetworkException('Not a playlist');
      } on ServerException {
        rethrow;
      } on ApiException catch (e) {
        if (e.statusCode == null) rethrow;
      }
      refusal = await _vods.diagnoseVodPlaylist(url);
      if (refusal == null) {
        throw const NetworkException('Refused, then answered');
      }
      if (refusal != VodPlaybackProblem.unknown &&
          refusal != VodPlaybackProblem.tokenRejected) {
        break;
      }
    }
    throw VodUnavailableException(refusal!);
  }

  Future<void> save(
    Uri url,
    File file, {
    CancelToken? cancel,
    void Function(int bytes)? onBytes,
  }) async {
    if (url.scheme != 'https') {
      throw const VodUnavailableException(VodPlaybackProblem.unknown);
    }
    final response = await dio.getUri<ResponseBody>(
      url,
      cancelToken: cancel,
      options: Options(responseType: ResponseType.stream),
    );
    final sink = await file.open(mode: FileMode.write);
    try {
      await for (final chunk in response.data!.stream) {
        await sink.writeFrom(chunk);
        onBytes?.call(chunk.length);
      }
    } finally {
      await sink.close();
    }
  }
}
