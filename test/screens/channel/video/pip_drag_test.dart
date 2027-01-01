import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/pip_drag.dart';

void main() {
  test('a swipe from the status bar belongs to the system', () {
    const portrait = MediaQueryData(viewPadding: EdgeInsets.only(top: 40));
    expect(startsInSystemEdge(10, portrait), isTrue);
    expect(startsInSystemEdge(71, portrait), isTrue);
    expect(startsInSystemEdge(72, portrait), isFalse);
    const fullScreen = MediaQueryData();
    expect(startsInSystemEdge(20, fullScreen), isTrue);
    expect(startsInSystemEdge(60, fullScreen), isFalse);
    const gestures = MediaQueryData(
      systemGestureInsets: EdgeInsets.only(top: 48),
    );
    expect(startsInSystemEdge(70, gestures), isTrue);
  });

  test('a real swipe closes the player, a quick brush does not', () {
    expect(pipDragCommits(distance: 80, velocity: 0), isTrue);
    expect(pipDragCommits(distance: 50, velocity: 900), isTrue);
    expect(pipDragCommits(distance: 12, velocity: 3000), isFalse);
    expect(pipDragCommits(distance: 50, velocity: 300), isFalse);
  });
}
