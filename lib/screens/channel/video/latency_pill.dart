import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/channel/video/latency_stats.dart';
import 'package:onset/screens/channel/video/player_controller.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/channel/video/stores/video_store.dart';
import 'package:onset/screens/vod/vod_time.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';

/// The latency text of the pill in [l]'s language ("2.3s", « 2,3 s »), or
/// the reconnect progress while the IVS engine is recovering from an error
/// ("↻ 2/5").
String playerLatencyLabel(PlayerController store, AppLocalizations l) =>
    switch (store) {
      IvsVideoStore(status: IvsPlaybackStatus.reconnecting) =>
        '↻ ${store.retryAttempt}/${store.maxRetryAttempts}',
      _ => switch (store.latency) {
        final latency? => displayLatency(latency, l),
        null => '—',
      },
    };

/// The latency to the broadcaster, in a pill over the top-right corner of
/// the video.
///
/// It stays where it is whether the player's controls show or not, so the
/// latency can always be read on a real device (a project rule); a tap
/// opens the IVS video stats, a long press says what it measures.
class LatencyPill extends StatelessWidget {
  const LatencyPill({
    super.key,
    required this.store,
    this.large = false,
    this.behind,
  });

  final PlayerController store;

  final Duration Function()? behind;

  /// The tablet size (28 high instead of 26).
  final bool large;

  static final _label = OnsetType.tabular(
    const TextStyle(
      fontFamily: OnsetTokens.bodyFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1,
      color: OnsetTokens.textPrimaryDark,
    ),
  );

  /// The widest the pill gets ("188.8s", « 188,8 s », "↻ 9/9"), so the
  /// controls' top row can keep its place without drawing a second pill.
  static double slotWidth(
    BuildContext context, {
    bool large = false,
    bool rewound = false,
    bool web = false,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    double measure(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _label),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final text = math.max(
      math.max(
        measure(
          _live(displayLatency('188.8s', context.l10n), context.l10n, web),
        ),
        measure('↻ 9/9'),
      ),
      rewound ? measure(context.l10n.liveRewindBehind(time: '9:59:59')) : 0.0,
    );
    // Padding, the dot and its gap, the hairline.
    return (large ? 10 : 9) * 2 + 6 + 6 + text + 1;
  }

  static String _live(String latency, AppLocalizations l, bool web) =>
      web ? l.latencyPillWeb(latency: latency) : latency;

  @override
  Widget build(BuildContext context) {
    final store = this.store;
    final web = store is VideoStore;
    final ivs = store is IvsVideoStore ? store : null;
    final height = large ? 28.0 : 26.0;
    // Its own layer: it changes every second, the video under it must not
    // repaint for that.
    return RepaintBoundary(
      child: Tooltip(
        message: ivs != null
            ? context.l10n.latencyPillTooltipStats
            : web
            ? context.l10n.latencyPillTooltipWeb
            : context.l10n.latencyPillTooltip,
        preferBelow: true,
        triggerMode: ivs != null
            ? TooltipTriggerMode.longPress
            : TooltipTriggerMode.tap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ivs?.toggleStats,
          child: Observer(
            builder: (context) {
              final l = context.l10n;
              final behind = this.behind?.call();
              final time = behind == null ? null : formatVodTime(behind);
              final label = time == null
                  ? _live(playerLatencyLabel(store, l), l, web)
                  : l.liveRewindBehind(time: time);
              return Semantics(
                button: ivs != null,
                label: time == null
                    ? l.latencyPillSemantics(latency: label)
                    : l.liveRewindBehindSemantics(time: time),
                excludeSemantics: true,
                child: Container(
                  height: height,
                  padding: EdgeInsets.symmetric(horizontal: large ? 10 : 9),
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(0, 0, 0, large ? 0.55 : 0.5),
                    borderRadius: BorderRadius.circular(height / 2),
                    border: Border.all(
                      color: Color.fromRGBO(255, 255, 255, large ? 0.16 : 0.14),
                      width: OnsetTokens.hairlineWidth,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: context.onsetColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(label, maxLines: 1, style: _label),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
