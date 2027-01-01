import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/overlay_common.dart';

void main() {
  group('VolumeRow', () {
    Future<void> pump(
      WidgetTester tester, {
      required bool muted,
      required double volume,
      VoidCallback? onToggleMute,
      ValueChanged<double>? onVolumeChanged,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VolumeRow(
            muted: muted,
            volume: volume,
            onToggleMute: onToggleMute ?? () {},
            onVolumeChanged: onVolumeChanged ?? (_) {},
          ),
        ),
      ),
    );

    testWidgets('shows the silent icon when muted or at zero', (tester) async {
      await pump(tester, muted: true, volume: 1);
      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      expect(find.byTooltip('Unmute'), findsOneWidget);

      await pump(tester, muted: false, volume: 0);
      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      expect(find.byTooltip('Mute'), findsOneWidget);

      await pump(tester, muted: false, volume: 0.5);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    });

    testWidgets('calls back on tap and slide', (tester) async {
      var toggles = 0;
      double? volume;
      await pump(
        tester,
        muted: false,
        volume: 0.5,
        onToggleMute: () => toggles++,
        onVolumeChanged: (v) => volume = v,
      );

      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.drag(find.byType(Slider), const Offset(-1000, 0));

      expect(toggles, 1);
      expect(volume, 0);
    });
  });

  group('landscape', () {
    late List<String> calls;
    late List<String> sensor;
    late Future<Object?> Function() firstTilt;
    const events = MethodChannel('native_device_orientation_events');

    setUp(() {
      calls = [];
      sensor = [];
      firstTilt = () async => 'LandscapeRight';
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'SystemChrome.setPreferredOrientations') {
                calls.add(
                  '${call.arguments}'.replaceAll('DeviceOrientation.', ''),
                );
              }
              return null;
            })
            ..setMockMethodCallHandler(
              const MethodChannel('native_device_orientation'),
              (_) => firstTilt(),
            )
            ..setMockMessageHandler('onset/orientation', (_) async => null)
            ..setMockMethodCallHandler(events, (call) async {
              sensor.add(call.method);
              return null;
            });
      addTearDown(() {
        messenger
          ..setMockMethodCallHandler(SystemChannels.platform, null)
          ..setMockMethodCallHandler(
            const MethodChannel('native_device_orientation'),
            null,
          )
          ..setMockMessageHandler('onset/orientation', null)
          ..setMockMethodCallHandler(events, null);
      });
    });

    Future<void> tilt(
      WidgetTester tester,
      String side, {
      int heldMs = 350,
    }) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        events.name,
        const StandardMethodCodec().encodeSuccessEnvelope(side),
        (_) {},
      );
      await tester.pump(Duration(milliseconds: heldMs));
    }

    testWidgets('follows the device turned over, until portrait', (
      tester,
    ) async {
      await enterLandscape();
      await tester.pump();
      expect(calls, ['[landscapeRight]']);

      await tilt(tester, 'LandscapeRight');
      await tilt(tester, 'PortraitUp');
      await tilt(tester, 'LandscapeLeft', heldMs: 100);
      await tilt(tester, 'PortraitUp');
      expect(calls, hasLength(1));
      await tilt(tester, 'LandscapeLeft');
      expect(calls, ['[landscapeRight]', '[landscapeLeft]']);

      exitToPortrait();
      await tester.pump();
      expect(calls.skip(2), ['[portraitUp]', '[]']);
      expect(sensor, ['listen', 'cancel']);
      await tilt(tester, 'LandscapeRight');
      expect(calls, hasLength(4));
    });

    testWidgets('the system follows the device where it can', (tester) async {
      const system = MethodChannel('onset/orientation');
      final asked = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(system, (call) async {
          asked.add(call.method);
          return true;
        });
      addTearDown(() => messenger.setMockMethodCallHandler(system, null));

      await enterLandscape();
      await tester.pump();
      expect(asked, ['followLandscape']);
      expect(sensor, isEmpty);
      expect(calls, isEmpty);

      exitToPortrait();
      await tester.pump();
      expect(calls, ['[portraitUp]', '[]']);
    });

    testWidgets('the sensor stops in the background', (tester) async {
      await enterLandscape();
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(sensor, ['listen', 'cancel']);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(sensor, ['listen', 'cancel', 'listen']);

      releaseOrientation();
      await tester.pump();
      expect(sensor.last, 'cancel');
      expect(calls.last, '[]');
    });

    testWidgets('a device lying flat still turns', (tester) async {
      firstTilt = () => Completer<Object?>().future;
      unawaited(enterLandscape());
      await tester.pump(const Duration(milliseconds: 700));
      expect(calls, ['[landscapeLeft]']);
      releaseOrientation();
      await tester.pump();
    });

    testWidgets('a screen left meanwhile is never locked', (tester) async {
      final answer = Completer<Object?>();
      firstTilt = () => answer.future;
      final entering = enterLandscape();
      await tester.pump();
      releaseOrientation();
      answer.complete('LandscapeLeft');
      await entering;
      await tester.pump();
      expect(calls, ['[]']);
      expect(sensor, isEmpty);
    });
  });
}
