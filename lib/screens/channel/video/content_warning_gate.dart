import 'dart:async';

import 'package:flutter/material.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/channel/video/audience_labels.dart';
import 'package:onset/screens/channel/video/player_controller.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel/video/saved_channel_labels.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/content_labels.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:provider/provider.dart';

/// Channels whose content warning the viewer accepted, so re-entering a
/// channel, or opening one of its videos, does not ask again (the official
/// app shares its acceptances between live and VODs too). [has] knows this
/// session's; [remembers] also the ones of before, for the labels accepted
/// then: a new label asks again.
abstract final class AcceptedContentWarnings {
  static final _labels = <String, List<String>>{};

  static bool has(String userId) => _labels.containsKey(userId);
  static void add(String userId, [List<String> labels = const []]) {
    _labels[userId] = labels;
    SavedChannelLabels.accepted.add(userId, labels);
  }

  static bool remembers(String userId, Iterable<String> labels) =>
      SavedChannelLabels.accepted.covers(userId, labels);
  static List<String> labelsOf(String userId) => _labels[userId] ?? const [];

  @visibleForTesting
  static void reset() {
    _labels.clear();
  }
}

/// Whether the viewer already chose to watch [channelId]'s labelled content
/// (warnings turned off, or its warning accepted this session): only then
/// may Twitch's own warning in a web player be clicked for them.
bool contentWarningConsented({
  required bool warnMatureContent,
  required String channelId,
}) =>
    !warnMatureContent ||
    (channelId.isNotEmpty && AcceptedContentWarnings.has(channelId));

/// Covers [child] (the whole video, controls included) with Twitch's
/// mature-content warning until the viewer accepts, when the channel carries
/// content classification labels and the setting is on. Fetches the labels
/// itself (any engine) and fails open (no warning) so a hiccup never blocks
/// playback.
///
/// It always says where it stands ([onStateChanged]): [ContentGate.pending]
/// while it reads the labels, then [ContentGate.covering] or
/// [ContentGate.clear] (nothing to warn about, the setting off, a failed
/// read, or accepted), and [ContentGate.clear] when it leaves the screen
/// for good — so the player is never held by a warning that is not there.
/// Moved with a [GlobalKey] (another layout), it reports nothing new.
class ContentWarningGate extends StatefulWidget {
  const ContentWarningGate({
    super.key,
    required this.userId,
    required this.displayName,
    required this.onStateChanged,
    this.onAccepted,
    this.liveLabels,
    this.paidPromotion = false,
    required this.child,
  });

  final List<String>? liveLabels;
  final bool paidPromotion;

  final String userId;
  final String displayName;

  /// Where the warning stands, each time it changes. Never called during a
  /// build: the player it drives may notify its observers.
  final ValueChanged<ContentGate> onStateChanged;

  /// The viewer chose "Start watching", now or before a restart (consent to click Twitch's own
  /// warning in a web player too).
  final VoidCallback? onAccepted;
  final Widget child;

  @override
  State<ContentWarningGate> createState() => _ContentWarningGateState();
}

class _ContentWarningGateState extends State<ContentWarningGate> {
  List<String> _labels = const [];
  List<String> _acceptedLabels = const [];
  var _resolved = false;

  /// The last state said or about to be said.
  late ContentGate _state;

  @override
  void initState() {
    super.initState();
    _warns = context.settingsStore.warnMatureContent;
    if (!_warns || AcceptedContentWarnings.has(widget.userId)) {
      _acceptedLabels = AcceptedContentWarnings.labelsOf(widget.userId);
      _resolved = true;
      _report(ContentGate.clear);
    } else {
      _report(ContentGate.pending);
      // Never inside this build, even when the read fails at once.
      scheduleMicrotask(_load);
    }
  }

  /// Says where it stands, after the frame being built, unless something
  /// newer was said meanwhile (labels read in the same frame).
  void _report(ContentGate gate) {
    _state = gate;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _state == gate) widget.onStateChanged(gate);
    });
  }

  /// Says it now (not in a build).
  void _say(ContentGate gate) {
    _state = gate;
    widget.onStateChanged(gate);
  }

  Future<void> _load() async {
    List<String> labels = const [];
    try {
      final channel = await context.read<TwitchApi>().getChannel(
        userId: widget.userId,
      );
      // Ids: the warning names them in the language on screen.
      labels = contentLabelIds(channel.contentClassificationLabels);
    } catch (_) {
      // Fail open: a channel we cannot read is not blocked.
    }
    if (!mounted) return;
    setState(() {
      _labels = labels;
      _resolved = true;
    });
    if (AcceptedContentWarnings.remembers(widget.userId, labels)) {
      return _accept();
    }
    _say(labels.isNotEmpty ? ContentGate.covering : ContentGate.clear);
  }

  void _accept() {
    AcceptedContentWarnings.add(widget.userId, _labels);
    setState(() {
      _acceptedLabels = _labels;
      _labels = const [];
    });
    widget.onAccepted?.call();
    _say(ContentGate.clear);
  }

  var _warns = true;

  List<String> get _audienceLabelIds =>
      _warns ? contentLabelIds(widget.liveLabels ?? _acceptedLabels) : const [];

  Widget? _audienceLabels() {
    if (!_resolved || _labels.isNotEmpty) return null;
    final ids = _audienceLabelIds;
    final shown = [...ids, if (widget.paidPromotion) paidPromotionLabel()];
    if (shown.isEmpty ||
        SavedChannelLabels.hidden.covers(widget.userId, shown)) {
      return null;
    }
    return AudienceLabels(
      labelIds: ids,
      paidPromotion: widget.paidPromotion,
      onDismiss: () =>
          setState(() => SavedChannelLabels.hidden.add(widget.userId, shown)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showWarning = _resolved && _labels.isNotEmpty;
    final audience = _audienceLabels();
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (audience != null)
          PositionedDirectional(
            start: 12,
            end: 12,
            bottom: 64,
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: audience,
            ),
          ),
        // Last, so it sits above the player and its controls.
        if (showWarning)
          Positioned.fill(
            child: ContentWarningCover(
              displayName: widget.displayName,
              labels: contentLabelNames(_labels, context.l10n),
              onAccept: _accept,
            ),
          ),
      ],
    );
  }
}

/// Twitch's mature-content warning, opaque over a player (live or VOD):
/// worded like the official app's ("Just one second…"), with the labels,
/// "Start watching" and "Go back".
class ContentWarningCover extends StatelessWidget {
  const ContentWarningCover({
    super.key,
    required this.displayName,
    required this.labels,
    required this.onAccept,
    this.onBack,
  });

  final String displayName;

  /// Readable label names (empty: not known, the line is left out).
  final List<String> labels;
  final VoidCallback onAccept;

  /// "Go back" (default: the page goes back).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    // Opaque: over a player it also swallows taps so the controls
    // underneath cannot be reached before accepting
    // (the ground, not a scrim, with the player paused behind it).
    final l = context.l10n;
    return SizedBox.expand(
      child: ColoredBox(
        color: OnsetTokens.backgroundDark,
        // A portrait 16:9 player is short: the whole card shrinks to fit so
        // its buttons stay on screen (and tappable) instead of scrolling.
        child: LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: (constraints.maxWidth - 48).clamp(160.0, 480.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PlayerGlyph(
                      PlayerGlyphKind.eyeOff,
                      color: OnsetTokens.textPrimaryDark,
                      size: 30,
                      strokeWidth: 1.7,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.contentWarningTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.16,
                        color: OnsetTokens.textPrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayName.isEmpty
                          ? l.contentWarningAudience
                          : l.contentWarningAudienceOf(name: displayName),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: OnsetTokens.textBodyDark,
                      ),
                    ),
                    if (labels.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        l.contentWarningMayContain(labels: labels.join(', ')),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: OnsetTokens.textSecondaryDark,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    // Side by side; one above the other on a very small player.
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: onAccept,
                          style: FilledButton.styleFrom(
                            backgroundColor: context.onsetColors.accent,
                            foregroundColor: OnsetTokens.backgroundDark,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontFamily: OnsetTokens.bodyFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: Text(l.contentWarningStart),
                        ),
                        OutlinedButton(
                          onPressed:
                              onBack ?? () => Navigator.maybePop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: OnsetTokens.raisedDark,
                            foregroundColor: OnsetTokens.textPrimaryDark,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            side: const BorderSide(
                              color: Color(0x24FFFFFF),
                              width: OnsetTokens.hairlineWidth,
                            ),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontFamily: OnsetTokens.bodyFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: Text(l.contentWarningBack),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
