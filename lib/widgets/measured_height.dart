import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Tells [onSize] the height [child] lays out at, when it changes (the
/// phone header's content, whose height the pinned header needs).
class MeasuredHeight extends SingleChildRenderObjectWidget {
  const MeasuredHeight({super.key, required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMeasuredHeight(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMeasuredHeight renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

/// The render object of [MeasuredHeight].
class RenderMeasuredHeight extends RenderProxyBox {
  RenderMeasuredHeight(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (_reported == height) return;
    _reported = height;
    // Told after the frame: the header's extent changes on the next one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
