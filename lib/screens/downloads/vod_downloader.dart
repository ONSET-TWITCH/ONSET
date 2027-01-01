import 'dart:async' show StreamIterator;
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/hls_media_playlist.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod_download.dart';

class VodStillRecordingException implements Exception {
  const VodStillRecordingException();
}

VodDownloadProblem vodDownloadProblemOf(Object error) => switch (error) {
  VodStillRecordingException() => VodDownloadProblem.recording,
  VodUnavailableException(problem: VodPlaybackProblem.subscriberOnly) =>
    VodDownloadProblem.subscriberOnly,
  VodUnavailableException() => VodDownloadProblem.unavailable,
  FileSystemException(osError: OSError(errorCode: 28 || 69 || 122)) =>
    VodDownloadProblem.storageFull,
  FileSystemException() => VodDownloadProblem.storage,
  DioException(response: Response(statusCode: != null && >= 400 && < 500)) =>
    VodDownloadProblem.unavailable,
  ApiException(kind: ApiErrorKind.unknown) => VodDownloadProblem.unavailable,
  _ => VodDownloadProblem.network,
};

bool vodDownloadMayRetry(Object error) => switch (error) {
  VodUnavailableException() ||
  VodStillRecordingException() ||
  FileSystemException() => false,
  _ => true,
};

class VodDownloader {
  const VodDownloader(this._service);

  final VodDownloadService _service;

  static const _parallel = 3;

  static Stream<String> _lines(File playlist) => playlist
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());

  Future<void> run(
    Directory folder, {
    required VodDownload Function() current,
    required void Function(VodDownload next) save,
    required void Function(int bytes) onBytes,
    required CancelToken cancel,
    bool fresh = false,
  }) async {
    final start = current();
    final variants = await Future.any([
      _service.qualities(start.vod.id, fresh: fresh),
      cancel.whenCancel.then<List<HlsVariant>>((error) => throw error),
    ]);
    final variant = variants
        .where((variant) => variant.name == start.quality)
        .firstOrNull;
    if (variant == null) {
      throw const VodUnavailableException(VodPlaybackProblem.notFound);
    }
    _check(cancel);
    final media = Uri.parse(variant.url);
    final playlist = File('${folder.path}/playlist.m3u8');
    await _service.save(media, playlist, cancel: cancel);
    final outline = await readHlsOutline(_lines(playlist));
    if (!outline.ended) throw const VodStillRecordingException();
    if (!outline.supported ||
        outline.parts == 0 ||
        outline.parts < start.parts) {
      throw const VodUnavailableException(VodPlaybackProblem.unknown);
    }
    save(
      current().copyWith(
        vod: recordedVod(start.vod, outline.seconds),
        totalParts: outline.parts,
        fragmentedMp4: outline.fragmentedMp4,
      ),
    );
    await _append(folder, media, playlist, current, save, onBytes, cancel);
    await _delete(playlist);
  }

  Future<void> _append(
    Directory folder,
    Uri media,
    File playlist,
    VodDownload Function() current,
    void Function(VodDownload next) save,
    void Function(int bytes) onBytes,
    CancelToken cancel,
  ) async {
    Future<RandomAccessFile> open(String name) =>
        File('${folder.path}/$name').open(mode: FileMode.append);
    final video = await open(current().fileName);
    final index = current().fragmentedMp4
        ? null
        : await open(current().playableName);
    final fetching =
        Queue<({HlsPart part, CancelToken token, Future<File> file})>();
    void stop() {
      for (final fetch in fetching) {
        fetch.token.cancel();
      }
    }

    cancel.whenCancel.then((_) => stop()).ignore();
    StreamIterator<HlsPart>? parts;
    try {
      if (await video.length() < current().bytes ||
          (await index?.length() ?? 0) < current().indexBytes) {
        save(current().copyWith(parts: 0, bytes: 0, indexBytes: 0));
      }
      await _cutTo(video, current().bytes);
      if (index != null) await _cutTo(index, current().indexBytes);
      var number = current().parts;
      final next = parts = StreamIterator(
        readHlsParts(_lines(playlist)).skip(number),
      );
      while (true) {
        while (fetching.length < _parallel && await next.moveNext()) {
          final part = next.current;
          final file = File('${folder.path}/part-${number++ % _parallel}');
          final token = CancelToken();
          fetching.add((
            part: part,
            token: token,
            file:
                _service
                    .save(
                      media.resolve(part.uri),
                      file,
                      cancel: token,
                      onBytes: onBytes,
                    )
                    .then((_) => file)
                  ..ignore(),
          ));
        }
        if (fetching.isEmpty) break;
        final file = await fetching.first.file;
        final part = fetching.removeFirst().part;
        var size = 0;
        await for (final chunk in file.openRead()) {
          await video.writeFrom(chunk);
          size += chunk.length;
        }
        await video.flush();
        final done = current();
        final line = _indexLines(done, part, size);
        await index?.writeString(line);
        onBytes(-size);
        save(
          current().copyWith(
            parts: done.parts + 1,
            bytes: done.bytes + size,
            indexBytes: index == null ? 0 : done.indexBytes + line.length,
          ),
        );
        _check(cancel);
      }
      await index?.writeString('#EXT-X-ENDLIST\n');
    } finally {
      stop();
      await parts?.cancel();
      for (final fetch in fetching) {
        await fetch.file.then<void>((_) {}, onError: (_) {});
      }
      await video.close();
      await index?.close();
      for (var i = 0; i < _parallel; i++) {
        await _delete(File('${folder.path}/part-$i'));
      }
    }
  }

  static Future<void> _cutTo(RandomAccessFile file, int length) async {
    await file.truncate(length);
    await file.setPosition(length);
  }

  static String _indexLines(VodDownload done, HlsPart part, int size) => [
    if (done.parts == 0) ...[
      '#EXTM3U',
      '#EXT-X-VERSION:4',
      '#EXT-X-TARGETDURATION:60',
      '#EXT-X-PLAYLIST-TYPE:VOD',
    ],
    if (part.discontinuity) '#EXT-X-DISCONTINUITY',
    '#EXTINF:${part.seconds.toStringAsFixed(3)},',
    '#EXT-X-BYTERANGE:$size@${done.bytes}',
    '${done.fileName}\n',
  ].join('\n');

  static void _check(CancelToken cancel) {
    if (cancel.cancelError case final error?) throw error;
  }

  static Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
