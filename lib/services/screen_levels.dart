import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ScreenLevels {
  ScreenLevels() {
    _open.add(this);
  }

  static const _channel = MethodChannel('onset/screen-levels');
  static final _open = <ScreenLevels>{};
  static var _brightnessHeld = false;

  double? volume;
  double? brightness;

  final _wanted = <String, double>{};
  var _sending = false;

  Future<void> read() async {
    final levels = await _invoke('get');
    if (levels is! Map) return;
    volume = (levels['volume'] as num?)?.toDouble();
    brightness = (levels['brightness'] as num?)?.toDouble();
  }

  void setVolume(double value) {
    volume = value;
    _send('setVolume', value);
  }

  void setBrightness(double value) {
    brightness = value;
    _brightnessHeld = true;
    _send('setBrightness', value);
  }

  void releaseBrightness() {
    _wanted.remove('setBrightness');
    if (!_brightnessHeld) return;
    _brightnessHeld = false;
    unawaited(_invoke('releaseBrightness'));
  }

  void dispose() {
    _open.remove(this);
    if (_open.isEmpty) releaseBrightness();
  }

  void _send(String method, double value) {
    _wanted[method] = value;
    if (!_sending) unawaited(_flush());
  }

  Future<void> _flush() async {
    _sending = true;
    while (_wanted.isNotEmpty) {
      final method = _wanted.keys.first;
      await _invoke(method, _wanted.remove(method));
    }
    _sending = false;
  }

  Future<Object?> _invoke(String method, [double? value]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, value);
    } on MissingPluginException {
      return null;
    } catch (e) {
      debugPrint('Screen levels $method failed: ${e.runtimeType}');
      return null;
    }
  }
}
