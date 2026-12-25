import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/main.dart';

void main() {
  testWidgets('a volume key never switches the app to keyboard highlights', (
    tester,
  ) async {
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    keepTouchHighlights();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: InkWell(onTap: () {}, child: const Text('tap'))),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeDown);
    await tester.pump();

    expect(FocusManager.instance.highlightMode, FocusHighlightMode.touch);
    expect(tester.takeException(), isNull);
  });
}
