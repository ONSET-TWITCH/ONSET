import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_pip_mode/actions/pip_actions_layout.dart';
import 'package:simple_pip_mode/simple_pip.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('puntito.simple_pip_mode');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final belowAndroid12 = PlatformException(
    code: 'NotImplemented',
    message: 'System Version less than Android S found',
    details: 'Expected Android S or newer.',
  );
  final refusedByAndroid = PlatformException(
    code: 'error',
    message:
        'setPictureInPictureParams: Current activity does not support '
        'picture-in-picture.',
  );

  final requests = <String, Future<bool> Function(SimplePip pip)>{
    'setAutoPipMode': (pip) => pip.setAutoPipMode(autoEnter: false),
    'enterPipMode': (pip) => pip.enterPipMode(autoEnter: true),
    'setIsPlaying': (pip) => pip.setIsPlaying(true),
    'setPipLayout': (pip) => pip.setPipActionsLayout(PipActionsLayout.media),
  };

  for (final MapEntry(key: method, value: request) in requests.entries) {
    group(method, () {
      test('answers true when Android takes it', () async {
        answer((_) => true);
        expect(await request(SimplePip()), isTrue);
        expect(calls.single.method, method);
      });

      for (final refusal in [belowAndroid12, refusedByAndroid]) {
        test('answers false when Android refuses (${refusal.code})', () async {
          answer((_) => throw refusal);
          expect(await request(SimplePip()), isFalse);
        });

        test('leaves no uncaught error when fired and forgotten '
            '(${refusal.code})', () async {
          answer((_) => throw refusal);
          final uncaught = <Object>[];
          await runZonedGuarded(() async {
            unawaited(request(SimplePip()));
            await pumpEventQueue();
          }, (error, _) => uncaught.add(error));
          expect(calls, isNotEmpty);
          expect(uncaught, isEmpty);
        });
      }

      test('still throws when no platform side answers', () async {
        messenger.setMockMethodCallHandler(channel, null);
        await expectLater(
          request(SimplePip()),
          throwsA(isA<MissingPluginException>()),
        );
      });
    });
  }
}
