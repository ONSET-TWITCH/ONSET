import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/channel/video/captions.dart';
import 'package:onset/screens/channel/video/ivs_surface.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel/video/quality_selection.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/vod/stores/ivs_vod_store.dart';
import 'package:onset/screens/vod/widgets/vod_video.dart';
import 'package:onset/theme.dart';

/// Renders the IVS player into a Flutter [Texture] (instead of a SurfaceView)
/// so it can be dragged and animated smoothly. The texture is owned by the
/// [IvsVideoStore] (created as soon as the stream is opened), so the same live
/// player can move between the channel screen and the mini player without
/// reloading.
class IvsTextureVideo extends StatelessWidget {
  final IvsVideoStore videoStore;

  const IvsTextureVideo({super.key, required this.videoStore});

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final id = videoStore.textureId;
        if (id == null) {
          return const ColoredBox(
            color: Colors.black,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        // Keep the 16:9 aspect ratio (never distort the picture) and either
        // fit it inside the box (letterbox bars) or fill the box (cropping a
        // little off the edges), per the fill-screen toggle. Sized explicitly
        // in real pixels — a FittedBox around a Texture renders black.
        final fill = videoStore.fillScreen;
        final busy =
            videoStore.status == IvsPlaybackStatus.loading ||
            videoStore.status == IvsPlaybackStatus.reconnecting;
        final picture = ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const aspect = 16 / 9;
              final boxW = constraints.maxWidth;
              final boxH = constraints.maxHeight;
              final boxNarrowerThanVideo = boxW / boxH < aspect;
              // contain → limited by the tighter side; cover → by the looser.
              final limitByWidth = fill
                  ? !boxNarrowerThanVideo
                  : boxNarrowerThanVideo;
              final width = limitByWidth ? boxW : boxH * aspect;
              final height = limitByWidth ? boxW / aspect : boxH;
              // OverflowBox lets the (centered) video exceed the box when
              // filling so the cropped edges aren't clamped away. Its minimums
              // are zeroed: the Stack below passes tight constraints, which
              // would otherwise stretch a fitted picture over the bars.
              return OverflowBox(
                minWidth: 0,
                minHeight: 0,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: IvsSurface(id: id),
                ),
              );
            },
          ),
        );
        // Always the same Stack so toggling the spinner never rebuilds the
        // Texture subtree.
        return Stack(
          fit: StackFit.expand,
          children: [
            picture,
            if (busy) const Center(child: CircularProgressIndicator()),
            if (busy && videoStore.noNetwork) const _NoNetworkNote(),
            if (videoStore.streamQuality == kAudioOnlyQuality)
              const Center(child: _AudioOnlyBadge()),
            if (videoStore.caption case final caption?)
              Positioned(
                left: 16,
                right: 16,
                bottom: 24,
                child: IgnorePointer(
                  child: Center(
                    child: CaptionText(
                      text: caption,
                      size: videoStore.settingsStore.captionSize,
                      background: videoStore.settingsStore.captionBackground,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NoNetworkNote extends StatelessWidget {
  const _NoNetworkNote();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 72, 16, 0),
      child: Center(
        child: Text(
          context.l10n.apiErrorNetwork,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            shadows: [Shadow(color: Color(0xCC000000), blurRadius: 6)],
          ),
        ),
      ),
    ),
  );
}

class LiveRewindVideo extends StatelessWidget {
  const LiveRewindVideo({
    super.key,
    required this.videoStore,
    required this.rewind,
  });

  final IvsVideoStore videoStore;
  final LiveRewindStore rewind;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IvsTextureVideo(videoStore: videoStore),
        Observer(
          builder: (_) => switch (rewind.vod) {
            final IvsVodStore vod when rewind.vodVisible => AnimatedOpacity(
              opacity: rewind.fading ? 0 : 1,
              duration: LiveRewindStoreBase.fadeDuration,
              child: VodVideo(store: vod, fillScreen: videoStore.fillScreen),
            ),
            _ => const SizedBox.shrink(),
          },
        ),
      ],
    );
  }
}

/// Shown over the last picture while only the sound plays
/// (the picture goes, the sound goes on).
class _AudioOnlyBadge extends StatelessWidget {
  const _AudioOnlyBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(OnsetTokens.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const PlayerGlyph(
            PlayerGlyphKind.headphones,
            color: OnsetTokens.textPrimaryDark,
            size: 15,
          ),
          Text(
            context.l10n.livePlayerAudioOnly,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: OnsetTokens.textPrimaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
