import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

typedef PatchState = ({int ready, int rejected});

class OnsetPatcher {
  static const channel = MethodChannel('onset/patches');

  const OnsetPatcher();

  Future<PatchState?> state() async {
    try {
      final state = await channel.invokeMapMethod<String, int>('state');
      if (state == null) return null;
      return (ready: state['ready'] ?? 0, rejected: state['rejected'] ?? 0);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> install(String path, int number) =>
      channel.invokeMethod<void>('install', {'path': path, 'number': number});

  Future<void> clear() => channel.invokeMethod<void>('clear');

  void confirmStart() {
    Timer(const Duration(seconds: 10), started);
    AppLifecycleListener(onPause: started);
  }

  Future<void> started() async {
    try {
      await channel.invokeMethod<void>('started');
    } catch (e) {
      debugPrint('Patch start not recorded: ${e.runtimeType}');
    }
  }
}
