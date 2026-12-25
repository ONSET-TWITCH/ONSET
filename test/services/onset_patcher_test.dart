import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/services/onset_patcher.dart';

void main() {
  late int started;

  Future<void> begin(WidgetTester tester) async {
    started = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      OnsetPatcher.channel,
      (call) async {
        if (call.method == 'started') started++;
        return null;
      },
    );
    const OnsetPatcher().confirmStart();
    await tester.pump();
  }

  testWidgets('a start counts as good once the app has held ten seconds', (
    tester,
  ) async {
    await begin(tester);
    await tester.pump(const Duration(seconds: 9));
    expect(started, 0);

    await tester.pump(const Duration(seconds: 1));
    expect(started, 1);
  });

  testWidgets('leaving the app sooner is a good start too', (tester) async {
    await begin(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(started, isPositive);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('without the Android side, nothing breaks', (tester) async {
    expect(await const OnsetPatcher().state(), isNull);
    await const OnsetPatcher().started();
  });
}
