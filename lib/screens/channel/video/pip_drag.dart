import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const kPipTriggerDistance = 80.0;
const kPipFlickDistance = 48.0;
const kPipFlickVelocity = 600.0;
const kSystemEdge = 32.0;

bool startsInSystemEdge(double y, MediaQueryData media) =>
    y <
    math.max(media.viewPadding.top, media.systemGestureInsets.top) +
        kSystemEdge;

bool startsNearAnyEdge(Offset position, MediaQueryData media) {
  final padding = media.viewPadding;
  final gestures = media.systemGestureInsets;
  final Size(:width, :height) = media.size;
  return startsInSystemEdge(position.dy, media) ||
      position.dx < math.max(padding.left, gestures.left) + kSystemEdge ||
      position.dx >
          width - math.max(padding.right, gestures.right) - kSystemEdge ||
      position.dy >
          height - math.max(padding.bottom, gestures.bottom) - kSystemEdge;
}

bool pipDragCommits({required double distance, required double velocity}) =>
    distance >= kPipTriggerDistance ||
    (distance >= kPipFlickDistance && velocity > kPipFlickVelocity);
