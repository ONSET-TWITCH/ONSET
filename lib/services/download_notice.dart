import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class DownloadNotice {
  DownloadNotice({
    MethodChannel channel = const MethodChannel('onset/downloads'),
  }) : _channel = channel;

  static final shared = DownloadNotice();

  final MethodChannel _channel;

  set onCancel(VoidCallback? listener) => _channel.setMethodCallHandler(
    listener == null
        ? null
        : (call) async {
            if (call.method == 'cancel') listener();
          },
  );

  Future<void> start({
    required String title,
    required String text,
    required int progress,
    required String channelLabel,
    required String cancelLabel,
  }) => _invoke('start', {
    'title': title,
    'text': text,
    'progress': progress,
    'channelLabel': channelLabel,
    'cancelLabel': cancelLabel,
  });

  Future<void> update({
    required String title,
    required String text,
    required int progress,
    bool waiting = false,
  }) => _invoke('update', {
    'title': title,
    'text': text,
    'progress': progress,
    'waiting': waiting,
  });

  Future<void> stop() => _invoke('stop');

  Future<void> _invoke(String method, [Object? arguments]) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } catch (e) {
      debugPrint('Download notice $method failed: ${e.runtimeType}');
    }
  }
}
