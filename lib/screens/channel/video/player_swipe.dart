import 'dart:ui';

import 'package:onset/models/stream.dart';

enum PlayerSwipe { channel, volume, brightness }

PlayerSwipe? playerSwipeFor({
  required double x,
  required double width,
  required Offset moved,
}) {
  final Offset(:dx, :dy) = moved;
  if (dx.abs() >= dy.abs() * 1.5) return PlayerSwipe.channel;
  if (dy.abs() <= dx.abs()) return null;
  if (x < width / 3) return PlayerSwipe.brightness;
  if (x > width * 2 / 3) return PlayerSwipe.volume;
  return null;
}

StreamTwitch? channelBeside(
  String login,
  List<StreamTwitch> live, {
  required bool next,
}) {
  if (live.length < 2) return null;
  final current = live.indexWhere(
    (stream) => stream.userLogin.toLowerCase() == login.toLowerCase(),
  );
  if (current < 0) return next ? live.first : live.last;
  return live[(current + (next ? 1 : -1)) % live.length];
}
