import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:native_device_orientation/native_device_orientation.dart';
import 'package:onset/l10n/l10n.dart';

/// The soft shadow under the live player's chrome (the
/// `drop-shadow(0 1px 2px rgba(0,0,0,.6))`), so its text and glyphs read
/// over a bright picture where the scrim is thin.
const kPlayerChromeShadow = [
  Shadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x99000000)),
];

final _glyphShadows = <Object, ui.Image>{};

double glyphShadowPixelRatio(BuildContext context, {required bool shadow}) =>
    shadow
    ? MediaQuery.maybeDevicePixelRatioOf(context) ??
          View.of(context).devicePixelRatio
    : 1;

void paintGlyphShadow(
  Canvas canvas, {
  required Object key,
  required double size,
  required double pixelRatio,
  required void Function(Canvas canvas, Color color, MaskFilter blur) draw,
}) {
  final scale = size / 24;
  final pad = 6 * scale + 1;
  final extent = size + pad * 2;
  final image = _glyphShadows.putIfAbsent((key, size, pixelRatio), () {
    final pixels = (extent * pixelRatio).ceil();
    final recorder = ui.PictureRecorder();
    final shadow = Canvas(recorder)
      ..scale(pixelRatio)
      ..translate(pad, pad + 1)
      ..scale(scale);
    draw(
      shadow,
      kPlayerChromeShadow.first.color,
      const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(pixels, pixels);
    picture.dispose();
    return image;
  });
  final side = image.width / pixelRatio;
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromLTWH(-pad, -pad, side, side),
    Paint()..filterQuality = FilterQuality.low,
  );
}

void setImmersiveSystemUi(bool immersive) {
  if (immersive) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  } else {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }
}

/// Rotates to landscape, picking the side that matches how the device is
/// physically tilted (falls back to allowing both).
Future<void> enterLandscape() async {
  final physicalOrientation = await NativeDeviceOrientationCommunicator()
      .orientation(useSensor: true);
  final needsSwap = Platform.isIOS;
  if (physicalOrientation == NativeDeviceOrientation.landscapeLeft) {
    SystemChrome.setPreferredOrientations([
      needsSwap
          ? DeviceOrientation.landscapeRight
          : DeviceOrientation.landscapeLeft,
    ]);
  } else if (physicalOrientation == NativeDeviceOrientation.landscapeRight) {
    SystemChrome.setPreferredOrientations([
      needsSwap
          ? DeviceOrientation.landscapeLeft
          : DeviceOrientation.landscapeRight,
    ]);
  } else {
    // Sensor can't tell which way (e.g. tablet flat on a desk): force a
    // specific landscape so the rotation actually happens (a "both
    // landscape" hint is ignored by some OEMs when auto-rotate is locked).
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
  }
}

/// Returns to portrait and then releases the orientation lock.
void exitToPortrait() {
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setPreferredOrientations([]);
}

/// Mute button and volume slider of the player settings sheet.
class VolumeRow extends StatelessWidget {
  const VolumeRow({
    super.key,
    required this.muted,
    required this.volume,
    required this.onToggleMute,
    required this.onVolumeChanged,
  });

  final bool muted;
  final double volume;
  final VoidCallback onToggleMute;
  final ValueChanged<double> onVolumeChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        IconButton(
          tooltip: muted
              ? context.l10n.liveFeedUnmute
              : context.l10n.liveFeedMute,
          icon: Icon(
            muted || volume == 0
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
          ),
          onPressed: onToggleMute,
        ),
        Expanded(
          child: Slider.adaptive(
            value: volume,
            divisions: 20,
            onChanged: onVolumeChanged,
          ),
        ),
      ],
    ),
  );
}

/// Names the tap surface over a player for screen readers: what a tap
/// does, and the double-tap gestures (named by [actions]) as actions they
/// can pick, since a double tap is how a screen reader activates.
class VideoSurfaceSemantics extends StatelessWidget {
  const VideoSurfaceSemantics({
    super.key,
    required this.controlsVisible,
    this.actions = const {},
    required this.child,
  });

  /// Whether a tap would hide the controls rather than show them.
  final bool controlsVisible;

  final Map<String, VoidCallback> actions;

  /// The gesture surface; its tap is the one described.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.playerSemantics,
      onTapHint: controlsVisible
          ? context.l10n.playerHideControls
          : context.l10n.playerShowControls,
      customSemanticsActions: {
        for (final MapEntry(key: label, value: run) in actions.entries)
          CustomSemanticsAction(label: label): run,
      },
      child: child,
    );
  }
}
