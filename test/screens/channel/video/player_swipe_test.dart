import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/pip_drag.dart';
import 'package:onset/screens/channel/video/player_swipe.dart';

StreamTwitch _stream(String id) =>
    StreamTwitch(id, 'c$id', 'C$id', '1', 'Game', 'Title', 10, '', '');

void main() {
  PlayerSwipe? swipe(double x, Offset moved) =>
      playerSwipeFor(x: x, width: 900, moved: moved);

  test('up and down: brightness on the left, volume on the right', () {
    expect(swipe(100, const Offset(3, -20)), PlayerSwipe.brightness);
    expect(swipe(100, const Offset(3, 20)), PlayerSwipe.brightness);
    expect(swipe(800, const Offset(-3, -20)), PlayerSwipe.volume);
    expect(swipe(800, const Offset(-3, 20)), PlayerSwipe.volume);
  });

  test('up and down in the middle is left to the other gestures', () {
    expect(swipe(300, const Offset(0, 20)), isNull);
    expect(swipe(450, const Offset(0, 20)), isNull);
    expect(swipe(600, const Offset(0, -20)), isNull);
  });

  test('sideways changes the channel anywhere, a slanted swipe does not', () {
    for (final x in [100.0, 450.0, 800.0]) {
      expect(swipe(x, const Offset(20, 5)), PlayerSwipe.channel);
      expect(swipe(x, const Offset(-20, 5)), PlayerSwipe.channel);
      expect(swipe(x, const Offset(20, 17)), isNull);
    }
    expect(swipe(450, const Offset(14, 20)), isNull);
  });

  test('a swipe from any edge of the screen belongs to the system', () {
    const media = MediaQueryData(
      size: Size(900, 400),
      viewPadding: EdgeInsets.only(left: 40),
      systemGestureInsets: EdgeInsets.only(right: 24, bottom: 16),
    );
    expect(startsNearAnyEdge(const Offset(71, 200), media), isTrue);
    expect(startsNearAnyEdge(const Offset(73, 200), media), isFalse);
    expect(startsNearAnyEdge(const Offset(845, 200), media), isTrue);
    expect(startsNearAnyEdge(const Offset(843, 200), media), isFalse);
    expect(startsNearAnyEdge(const Offset(450, 20), media), isTrue);
    expect(startsNearAnyEdge(const Offset(450, 353), media), isTrue);
    expect(startsNearAnyEdge(const Offset(450, 351), media), isFalse);
  });

  group('the channel beside', () {
    final live = [_stream('1'), _stream('2'), _stream('3')];

    test('follows the list and goes round at its ends', () {
      expect(channelBeside('C2', live, next: true)?.userId, '3');
      expect(channelBeside('c2', live, next: false)?.userId, '1');
      expect(channelBeside('c3', live, next: true)?.userId, '1');
      expect(channelBeside('c1', live, next: false)?.userId, '3');
    });

    test('from a channel out of the list, its first or last', () {
      expect(channelBeside('other', live, next: true)?.userId, '1');
      expect(channelBeside('other', live, next: false)?.userId, '3');
    });

    test('nothing with fewer than two channels', () {
      expect(channelBeside('c1', const [], next: true), isNull);
      expect(channelBeside('other', [_stream('1')], next: true), isNull);
    });
  });
}
