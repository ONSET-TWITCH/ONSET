import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/services/screen_levels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('onset/screen-levels');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<(String, Object?)> calls;
  late List<ScreenLevels> open;

  ScreenLevels levels() {
    final created = ScreenLevels();
    open.add(created);
    return created;
  }

  setUp(() {
    calls = [];
    open = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      return call.method == 'get' ? {'volume': 0.4, 'brightness': null} : null;
    });
  });

  tearDown(() async {
    for (final created in open) {
      created.dispose();
    }
    await pumpEventQueue();
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('reads the levels, null when one is not supported', () async {
    final screen = levels();
    await screen.read();
    expect(screen.volume, 0.4);
    expect(screen.brightness, isNull);
  });

  test('without the channel nothing is known and nothing throws', () async {
    messenger.setMockMethodCallHandler(channel, null);
    final screen = levels();
    await screen.read();
    expect(screen.volume, isNull);
    expect(screen.brightness, isNull);
    screen
      ..setVolume(0.5)
      ..setBrightness(0.5)
      ..releaseBrightness();
    await pumpEventQueue();
  });

  test('while a call is out only the last value waits', () async {
    final answer = Completer<void>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      if (calls.length == 1) await answer.future;
      return null;
    });
    final screen = levels()..setVolume(0.1);
    await pumpEventQueue();
    screen
      ..setVolume(0.2)
      ..setVolume(0.3)
      ..setVolume(0.4);
    answer.complete();
    await pumpEventQueue();
    expect(calls, [('setVolume', 0.1), ('setVolume', 0.4)]);
  });

  test('the brightness is given back once, and only when it was set', () async {
    final screen = levels()..releaseBrightness();
    await pumpEventQueue();
    expect(calls, isEmpty);
    screen
      ..setBrightness(0.2)
      ..releaseBrightness()
      ..releaseBrightness();
    await pumpEventQueue();
    expect(calls, [('setBrightness', 0.2), ('releaseBrightness', null)]);
  });

  test('kept from one player to the next, given back after the last', () async {
    final first = levels()..setBrightness(0.2);
    final second = levels();
    first.dispose();
    await pumpEventQueue();
    expect(calls, [('setBrightness', 0.2)]);
    second.dispose();
    await pumpEventQueue();
    expect(calls.last, ('releaseBrightness', null));
  });
}
