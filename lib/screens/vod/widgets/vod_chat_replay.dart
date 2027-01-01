import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/irc.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/stores/vod_chat_replay_store.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/screens/vod/widgets/video_kit.dart';
import 'package:onset/screens/vod/widgets/vod_chat_message.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/motion/motion.dart';
import 'package:onset/widgets/motion/press_scale.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/onset_scrollbar.dart';
import 'package:onset/widgets/skeleton_loader.dart';
import 'package:onset/widgets/update_pill.dart';
import 'package:provider/provider.dart';

/// The chat replay pane under (or beside) the VOD player:
/// "Chat replay" with its "synced to video" pill
/// and the note about emotes, then the messages as the live chat draws
/// them.
class VodChatReplay extends StatefulWidget {
  const VodChatReplay({
    super.key,
    required this.store,
    this.showHeader = true,
    this.large = false,
    this.syncLabel,
  });

  final VodChatReplayStore store;

  /// The "Chat replay" title (hidden when the pane is an overlay).
  final bool showHeader;

  /// A tablet's side column: the 56 dp header with its hairline.
  final bool large;

  /// The pill's words ("synced to the clip" under a clip); null for the
  /// replay's own (vodReplaySynced: « synchronisé », short beside the
  /// title).
  final String? syncLabel;

  @override
  State<VodChatReplay> createState() => _VodChatReplayState();
}

class _VodChatReplayState extends State<VodChatReplay> {
  /// The note about emotes, over the top of the messages.
  var _noteShown = false;

  final _rows = Expando<(Object, VodChatMessage)>();

  VodChatReplayStore get _store => widget.store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The header follows the status only, not each message.
        if (widget.showHeader)
          Observer(
            builder: (context) {
              final status = _store.status;
              return _ReplayHeader(
                large: widget.large,
                syncLabel:
                    status == ReplayStatus.unavailable ||
                        status == ReplayStatus.notApplicable
                    ? null
                    : widget.syncLabel ?? context.l10n.vodReplaySynced,
                noteShown: _noteShown,
                onNote: () => setState(() => _noteShown = !_noteShown),
              );
            },
          ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: Observer(builder: _body)),
              if (context.read<UpdateOfferStore?>() case final updates?
                  when context.settingsStore.updateNotice == UpdateNotice.offer)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 8,
                  child: Center(
                    child: UpdatePill(store: updates, hold: _noteShown),
                  ),
                ),
              if (_noteShown)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 4,
                  child: _EmotesNote(
                    onClose: () => setState(() => _noteShown = false),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context) {
    final store = _store;
    final settings = store.settings;
    switch (store.status) {
      case ReplayStatus.notApplicable:
        return VideoPaneNotice(message: context.l10n.vodReplayNotForUploads);
      case ReplayStatus.unavailable:
        return VideoPaneNotice(
          message: context.l10n.vodReplayUnavailable,
          onRetry: store.retry,
        );
      case ReplayStatus.loading when store.messages.isEmpty:
        return const ReplayLoading();
      case ReplayStatus.active when store.messages.isEmpty:
        return VideoPaneNotice(message: context.l10n.vodReplayNoMessages);
      case ReplayStatus.loading || ReplayStatus.active:
        break;
    }
    final messages = store.messages;
    final assets = store.assetsStore;
    final stale = (
      settings.timestampType,
      settings.emoteScale,
      settings.badgeScale,
      settings.animateEmotes,
      settings.showGifs,
      settings.animateGifs,
      settings.nameColorContrast,
      settings.launchUrlExternal,
      settings.messageSpacing,
      settings.showChatMessageDividers,
      assets.emoteToObject,
      assets.twitchBadgesToObject,
      assets.cheermotes,
      assets.userToFFZBadges.length,
      assets.userToBTTVBadges.length,
      assets.userTo7TVBadges.length,
    );
    return Stack(
      alignment: AlignmentDirectional.bottomCenter,
      children: [
        MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: settings.messageScale.textScaler),
          child: DefaultTextStyle(
            style: context.defaultTextStyle.copyWith(
              fontSize: settings.fontSize,
            ),
            child: OnsetScrollbar(
              controller: store.scrollController,
              child: ListView.builder(
                reverse: true,
                addAutomaticKeepAlives: false,
                controller: store.scrollController,
                itemCount: messages.length,
                findChildIndexCallback: (key) {
                  final index = messages.indexOf(
                    (key as ObjectKey).value! as IRCMessage,
                  );
                  return index < 0 ? null : messages.length - 1 - index;
                },
                itemBuilder: (context, index) {
                  final message = messages[messages.length - 1 - index];
                  final cached = _rows[message];
                  if (cached != null && cached.$1 == stale) return cached.$2;
                  final row = VodChatMessage(
                    key: ObjectKey(message),
                    ircMessage: message,
                    assetsStore: assets,
                    settings: settings,
                    vodCreatedAt: store.vod.createdAt,
                  );
                  _rows[message] = (stale, row);
                  return row;
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Observer(
            builder: (context) => AnimatedSwitcher(
              duration: motionDuration(
                context,
                const Duration(milliseconds: 280),
              ),
              switchInCurve: OnsetMotion.standard,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: reduceMotionOf(context)
                    ? child
                    : SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
              ),
              child: store.autoScroll
                  ? const SizedBox.shrink()
                  : ResumeScrollPill(onPressed: store.resumeScroll),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Chat replay", the synced pill and the note button: 44 dp, or 56 with a
/// hairline in a tablet's column.
class _ReplayHeader extends StatelessWidget {
  const _ReplayHeader({
    required this.large,
    required this.syncLabel,
    required this.noteShown,
    required this.onNote,
  });

  final bool large;
  final String? syncLabel;
  final bool noteShown;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final colors = FeedColors.of(context);
    final syncLabel = this.syncLabel;
    return Container(
      height: large ? 56 : 44,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      decoration: large
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colors.hairline,
                  width: OnsetTokens.hairlineWidth,
                ),
              ),
            )
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // A narrow side chat keeps the title and the note.
          final roomy = constraints.maxWidth >= 240;
          // The title first, whole when it fits, then the pill in what is
          // left (shortened only then), then the note button.
          final pill = syncLabel != null && roomy;
          final gap = large ? 10.0 : 8.0;
          final titleRoom = math.max(
            0.0,
            constraints.maxWidth - 44 - (pill ? gap : 0),
          );
          return Row(
            children: [
              Expanded(
                child: Row(
                  spacing: gap,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: titleRoom),
                      child: Text(
                        context.l10n.vodReplayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: OnsetTokens.bodyFamily,
                          fontSize: large ? 15 : 14,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ),
                    if (pill) Flexible(child: SyncedPill(label: syncLabel)),
                  ],
                ),
              ),
              Tooltip(
                message: context.l10n.vodReplayEmotesAbout,
                child: Semantics(
                  selected: noteShown,
                  child: IconButton(
                    onPressed: onNote,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: VideoGlyph(
                      VideoGlyphKind.info,
                      color: colors.secondary,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The note about emotes, in a raised card over the messages; a tap closes
/// it.
class _EmotesNote extends StatelessWidget {
  const _EmotesNote({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = FeedColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionDuration(context, const Duration(milliseconds: 220)),
      curve: OnsetMotion.standard,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, reduceMotionOf(context) ? 0 : 6 * (1 - t)),
          child: child,
        ),
      ),
      child: Semantics(
        liveRegion: true,
        child: GestureDetector(
          onTap: onClose,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: dark ? colors.raised : colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.pillBorder,
                width: OnsetTokens.hairlineWidth,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x80000000),
                  blurRadius: 30,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Text(
              context.l10n.vodReplayEmotesNote,
              style: TextStyle(
                fontFamily: OnsetTokens.bodyFamily,
                fontSize: 13,
                height: 1.45,
                color: colors.body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The replay loading: three message lines under the global sheen and
/// "Loading chat replay".
class ReplayLoading extends StatelessWidget {
  const ReplayLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = FeedColors.of(context);
    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final radius = BorderRadius.circular(6);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SkeletonLoader(
                  width: width * 0.72,
                  height: 12,
                  borderRadius: radius,
                ),
                SkeletonLoader(
                  width: width * 0.54,
                  height: 12,
                  borderRadius: radius,
                ),
                SkeletonLoader(
                  width: width * 0.64,
                  height: 12,
                  borderRadius: radius,
                ),
                Text(
                  context.l10n.vodReplayLoading,
                  style: TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 12,
                    color: colors.tertiary,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "Resume scroll": back to the newest messages.
class ResumeScrollPill extends StatelessWidget {
  const ResumeScrollPill({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = FeedColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          shadows: [
            BoxShadow(
              color: Color(0x73000000),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: _pill(context, colors, dark),
      ),
    );
  }

  Widget _pill(BuildContext context, FeedColors colors, bool dark) {
    return Material(
      color: dark ? colors.raised : colors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: dark ? OnsetTokens.hairlineStrongDark : colors.pillBorder,
          width: OnsetTokens.hairlineWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: 40,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              VideoGlyph(
                VideoGlyphKind.arrowDown,
                color: colors.text,
                size: 16,
                strokeWidth: 2,
              ),
              Text(
                context.l10n.chatResumeScroll,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
