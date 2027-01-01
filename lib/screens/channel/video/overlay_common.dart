import 'dart:async';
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

const _orientation = MethodChannel('onset/orientation');
const _tiltTimeout = Duration(milliseconds: 600);
const _tiltHold = Duration(milliseconds: 300);

var _landscapeRequest = 0;
DeviceOrientation? _landscapeSide;
StreamSubscription<NativeDeviceOrientation>? _tilt;
Timer? _tiltHeld;
AppLifecycleListener? _tiltLifecycle;

DeviceOrientation? _sideOf(NativeDeviceOrientation tilt) => switch (tilt) {
  NativeDeviceOrientation.landscapeLeft =>
    Platform.isIOS
        ? DeviceOrientation.landscapeRight
        : DeviceOrientation.landscapeLeft,
  NativeDeviceOrientation.landscapeRight =>
    Platform.isIOS
        ? DeviceOrientation.landscapeLeft
        : DeviceOrientation.landscapeRight,
  _ => null,
};

void _turnTo(DeviceOrientation? side) {
  if (side == null || side == _landscapeSide) return;
  _landscapeSide = side;
  SystemChrome.setPreferredOrientations([side]);
}

void _followTilt() {
  _tilt ??= NativeDeviceOrientationCommunicator()
      .onOrientationChanged(useSensor: true)
      .listen((tilt) {
        _tiltHeld?.cancel();
        _tiltHeld = Timer(_tiltHold, () => _turnTo(_sideOf(tilt)));
      }, onError: (Object _) {});
}

void _stopFollowingTilt() {
  _tiltHeld?.cancel();
  unawaited(_tilt?.cancel());
  _tilt = null;
}

Future<bool> _systemFollowsLandscape() async {
  try {
    return await _orientation.invokeMethod<bool>('followLandscape') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// Rotates to landscape, on the side the device is physically tilted to,
/// and follows it when it is turned over, even with auto-rotate locked. The
/// system does it on Android; elsewhere the tilt sensor is read here, and a
/// device lying flat takes the left side.
Future<void> enterLandscape() async {
  final request = ++_landscapeRequest;
  if (await _systemFollowsLandscape() || request != _landscapeRequest) return;
  var tilt = NativeDeviceOrientation.unknown;
  try {
    tilt = await NativeDeviceOrientationCommunicator()
        .orientation(useSensor: true)
        .timeout(_tiltTimeout);
  } catch (e) {
    debugPrint('Tilt unavailable: ${e.runtimeType}');
  }
  if (request != _landscapeRequest) return;
  _turnTo(_sideOf(tilt) ?? DeviceOrientation.landscapeLeft);
  _tiltLifecycle ??= AppLifecycleListener(
    onStateChange: (state) => state == AppLifecycleState.resumed
        ? _followTilt()
        : _stopFollowingTilt(),
  );
  _followTilt();
}

/// Returns to portrait and then releases the orientation lock.
void exitToPortrait() {
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  releaseOrientation();
}

void releaseOrientation() {
  _landscapeRequest++;
  _landscapeSide = null;
  _stopFollowingTilt();
  _tiltLifecycle?.dispose();
  _tiltLifecycle = null;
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
