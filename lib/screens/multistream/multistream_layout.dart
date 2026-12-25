import 'dart:math' as math;
import 'dart:ui';

const _aspect = 16 / 9;
const _worthEnlarging = 1.15;

List<Rect> gridTiles(Size area, int count) {
  var columns = 1;
  var width = 0.0;
  for (var candidate = 1; candidate <= count; candidate++) {
    final rows = (count / candidate).ceil();
    final fitted = math.min(
      area.width / candidate,
      area.height / rows * _aspect,
    );
    if (fitted > width) (columns, width) = (candidate, fitted);
  }
  final height = width / _aspect;
  final rows = (count / columns).ceil();
  final top = (area.height - rows * height) / 2;
  return [
    for (var index = 0; index < count; index++)
      Rect.fromLTWH(
        (area.width -
                    math.min(columns, count - index ~/ columns * columns) *
                        width) /
                2 +
            index % columns * width,
        top + index ~/ columns * height,
        width,
        height,
      ),
  ];
}

List<Rect> spotlightTiles(Size area, int count, int main) {
  final others = count - 1;
  final List<Rect> rest;
  final Rect large;
  if (area.width > area.height) {
    final ratio = 1 / math.max(2, others);
    final width = math.min(area.width / (1 + ratio), area.height * _aspect);
    final height = width / _aspect;
    final left = (area.width - width * (1 + ratio)) / 2;
    large = Rect.fromLTWH(left, (area.height - height) / 2, width, height);
    final top = large.center.dy - others * height * ratio / 2;
    rest = [
      for (var index = 0; index < others; index++)
        Rect.fromLTWH(
          large.right,
          top + index * height * ratio,
          width * ratio,
          height * ratio,
        ),
    ];
  } else {
    final height = math.min(area.width / _aspect, area.height * 2 / 3);
    final width = height * _aspect;
    final below = gridTiles(Size(area.width, area.height - height), others);
    final top = below.isEmpty ? (area.height - height) / 2 : below.first.top;
    large = Rect.fromLTWH((area.width - width) / 2, top, width, height);
    rest = [for (final tile in below) tile.translate(0, height)];
  }
  return [
    for (var index = 0; index < count; index++)
      index == main ? large : rest[index < main ? index : index - 1],
  ];
}

bool canEnlarge(Size area, int count) =>
    count > 1 &&
    spotlightTiles(area, count, 0).first.width >=
        gridTiles(area, count).first.width * _worthEnlarging;
