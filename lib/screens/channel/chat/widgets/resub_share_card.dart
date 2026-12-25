import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/resub_notification.dart';
import 'package:onset/screens/channel/chat/emote_menu/emote_menu_panel.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/measured_height.dart';
import 'package:onset/widgets/motion/motion.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/motion/rolling_number.dart';
import 'package:onset/widgets/sheet/onset_panel.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';
import 'package:provider/provider.dart';

class ResubShareCard extends StatelessWidget {
  const ResubShareCard({super.key, required this.resub, this.onShare});

  final ResubNotification resub;
  final VoidCallback? onShare;

  static const shareKey = ValueKey('resub-share');

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SheetPresentation.isPanel(context)
            ? (dark ? const Color(0xFF202020) : colors.well)
            : colors.well,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.hairline,
          width: OnsetTokens.hairlineWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(
              spacing: 8,
              children: [
                SheetGlyph(
                  SheetGlyphKind.cake,
                  strokeWidth: 1.9,
                  color: SheetColors.accentOf(context),
                ),
                Expanded(
                  child: Text(
                    l.resubShareTitle(months: resub.months),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: OnsetTokens.bodyFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              l.resubShareBody,
              style: TextStyle(
                fontFamily: OnsetTokens.bodyFamily,
                fontSize: 13,
                height: 1.35,
                color: colors.body,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton(
                key: shareKey,
                onPressed: onShare,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  backgroundColor: SheetColors.accentOf(context),
                  foregroundColor: SheetColors.onAccentOf(context),
                  shape: const StadiumBorder(),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l.streakShareInChat),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> shareResubInChat(
  BuildContext context,
  ChannelEventsStore events, {
  ChatStore? chatStore,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l = context.l10n;
  final message = await showDialog<String>(
    context: context,
    builder: (_) => ResubShareDialog(chatStore: chatStore),
  );
  if (message == null) return;
  final outcome = await events.shareResub(message: message);
  if (outcome == null || messenger == null || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          outcome == ViewerActionOutcome.done
              ? l.resubSharedInChat
              : l.viewerActionResult(status: outcome.name),
        ),
      ),
    );
}

class ResubShareBanner extends StatefulWidget {
  const ResubShareBanner({super.key, required this.chatStore});

  final ChatStore chatStore;

  static const shareKey = ValueKey('resub-banner-share');
  static const dismissKey = ValueKey('resub-banner-dismiss');

  @override
  State<ResubShareBanner> createState() => _ResubShareBannerState();
}

class _ResubShareBannerState extends State<ResubShareBanner> {
  final _rolled = <String>{};
  var _height = 0.0;
  double? _reported;
  Timer? _pending;

  void _report(double height, {Duration delay = Duration.zero}) {
    if (_reported == height) return;
    final shrinks = height < (_reported ?? 0);
    _reported = height;
    _pending?.cancel();
    final chat = widget.chatStore;
    if (shrinks && delay > Duration.zero) {
      _pending = Timer(delay, () => chat.reportPromptHeight(height));
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => chat.reportPromptHeight(height),
      );
    }
  }

  @override
  void didUpdateWidget(ResubShareBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatStore == widget.chatStore) return;
    final old = oldWidget.chatStore;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => old.reportPromptHeight(0),
    );
    _pending?.cancel();
    _reported = null;
  }

  @override
  void dispose() {
    _pending?.cancel();
    _reported = null;
    _report(0);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = widget.chatStore;
    final events = context.watch<ChannelEventsStore?>();
    if (events == null || events.channelId != chat.channelId) {
      _report(0);
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: chat.textFieldFocusNode,
      builder: (context, _) => Observer(
        builder: (context) {
          final offer = events.resubNotification;
          final resub =
              events.showResubBanner &&
                  chat.settings.showCommunityHighlights &&
                  !chat.settings.dismissedResubTokens.contains(offer?.tokenId)
              ? offer
              : null;
          final open =
              resub != null &&
              !chat.textFieldFocusNode.hasFocus &&
              chat.inputText.isEmpty &&
              chat.replyingToMessage == null &&
              !chat.assetsStore.showEmoteMenu;
          _report(
            open ? _height : 0,
            delay: motionDuration(context, OnsetMotion.exit),
          );
          final reduce = reduceMotionOf(context);
          return AnimatedSwitcher(
            duration: motionDuration(context, OnsetMotion.enter),
            reverseDuration: motionDuration(context, OnsetMotion.exit),
            switchInCurve: OnsetMotion.emphasizedDecelerate,
            switchOutCurve: OnsetMotion.emphasizedAccelerate,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: reduce
                  ? child
                  : SizeTransition(
                      sizeFactor: animation,
                      axisAlignment: 1,
                      child: child,
                    ),
            ),
            child: !open
                ? const SizedBox.shrink()
                : MeasuredHeight(
                    key: ValueKey(resub.tokenId),
                    onHeight: (height) => setState(() => _height = height),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: _ResubPrompt(
                        resub: resub,
                        roll: _rolled.add(resub.tokenId),
                        onShare: () =>
                            shareResubInChat(context, events, chatStore: chat),
                        onDismiss: () =>
                            chat.settings.dismissResub(resub.tokenId),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _ResubPrompt extends StatelessWidget {
  const _ResubPrompt({
    required this.resub,
    required this.roll,
    required this.onShare,
    required this.onDismiss,
  });

  final ResubNotification resub;
  final bool roll;
  final VoidCallback onShare;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final l = context.l10n;
    final title = l.resubShareTitle(months: resub.months);
    final style = TextStyle(
      fontFamily: OnsetTokens.bodyFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: colors.text,
    );
    final count = '${resub.months}';
    final at = title.indexOf(count);
    final start = at < 0 ? 0 : title.lastIndexOf(' ', at) + 1;
    final end = at < 0 ? 0 : title.indexOf(' ', at);
    final word = title.substring(start, end < 0 ? title.length : end);
    final heading = Semantics(
      label: title,
      excludeSemantics: true,
      child: at < 0
          ? Text(title, style: style)
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title.substring(0, start)),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: MediaQuery.withNoTextScaling(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(title.substring(start, at), style: style),
                            _RollIn(
                              text: count,
                              from: roll && resub.months > 1
                                  ? '${resub.months - 1}'
                                  : count,
                              style: style,
                            ),
                            Text(
                              word.substring(at - start + count.length),
                              style: style,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TextSpan(text: title.substring(start + word.length)),
                ],
              ),
              style: style,
            ),
    );
    final tile = Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: SheetGlyph(
        SheetGlyphKind.cake,
        size: 15,
        strokeWidth: 2,
        color: colors.text,
      ),
    );
    final share = SheetButton(
      key: ResubShareBanner.shareKey,
      label: l.resubShareSend,
      onPressed: onShare,
    );
    final close = IconButton(
      key: ResubShareBanner.dismissKey,
      tooltip: l.commonHide,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(kMinInteractiveDimension),
        minimumSize: const Size.square(kMinInteractiveDimension),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: SheetGlyph(
        SheetGlyphKind.close,
        size: 14,
        strokeWidth: 2.2,
        color: colors.tertiary,
      ),
      onPressed: onDismiss,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.sheet,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: colors.ring,
              width: OnsetTokens.hairlineWidth,
            ),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline =
                constraints.maxWidth >=
                MediaQuery.textScalerOf(context).scale(340);
            final top = Row(
              children: [
                tile,
                const SizedBox(width: 9),
                Expanded(child: heading),
                if (inline) ...[const SizedBox(width: 8), share],
                const SizedBox(width: 44, height: 40),
              ],
            );
            final content = Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                12,
                5,
                4,
                inline ? 5 : 12,
              ),
              child: inline
                  ? top
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        top,
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 35,
                            top: 4,
                          ),
                          child: share,
                        ),
                      ],
                    ),
            );
            return Stack(
              children: [
                content,
                PositionedDirectional(
                  top: inline ? 3 : 1,
                  end: 0,
                  child: close,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RollIn extends StatefulWidget {
  const _RollIn({required this.text, required this.from, required this.style});

  final String text;
  final String from;
  final TextStyle style;

  @override
  State<_RollIn> createState() => _RollInState();
}

class _RollInState extends State<_RollIn> {
  late var _shown = widget.from;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_shown == widget.text) return;
    _timer = Timer(
      OnsetMotion.enter,
      () => setState(() => _shown = widget.text),
    );
  }

  @override
  void didUpdateWidget(_RollIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    _timer?.cancel();
    _shown = widget.text;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RollingNumber(
    reduceMotionOf(context) ? widget.text : _shown,
    style: widget.style,
  );
}

class ResubShareDialog extends StatefulWidget {
  const ResubShareDialog({super.key, this.chatStore, this.title});

  final ChatStore? chatStore;
  final String? title;

  static const messageKey = ValueKey('resub-share-message');
  static const sendKey = ValueKey('resub-share-send');

  @override
  State<ResubShareDialog> createState() => _ResubShareDialogState();
}

class _ResubShareDialogState extends State<ResubShareDialog> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final field = SheetTextField(
      key: ResubShareDialog.messageKey,
      controller: _message,
      hint: l.resubShareMessageHint,
      maxLength: TwitchViewerActionsService.maxResubMessageLength,
    );
    return OnsetDialog(
      title: widget.title ?? l.resubShareDialogTitle,
      content: EmoteTextField(
        chatStore: widget.chatStore,
        controller: _message,
        field: field,
      ),
      actions: [
        SheetButton(
          label: l.commonCancel,
          tone: SheetButtonTone.text,
          onPressed: () => Navigator.pop(context),
        ),
        SheetButton(
          key: ResubShareDialog.sendKey,
          label: l.resubShareSend,
          onPressed: () => Navigator.pop(context, _message.text),
        ),
      ],
    );
  }
}

class EmoteTextField extends StatefulWidget {
  const EmoteTextField({
    super.key,
    required this.chatStore,
    required this.controller,
    required this.field,
  });

  final ChatStore? chatStore;
  final TextEditingController controller;
  final Widget field;

  static const emotesKey = ValueKey('emote-text-field-emotes');

  @override
  State<EmoteTextField> createState() => _EmoteTextFieldState();
}

class _EmoteTextFieldState extends State<EmoteTextField> {
  var _emotesOpen = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return switch (widget.chatStore) {
      null => widget.field,
      final chatStore => Observer(
        builder: (context) {
          final emotes = chatStore.assetsStore.userEmoteSectionToEmotes;
          if (emotes.isEmpty) return widget.field;
          final colors = SheetColors.of(context);
          final accent = SheetColors.accentOf(context);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 4,
                children: [
                  Expanded(child: widget.field),
                  Semantics(
                    selected: _emotesOpen,
                    child: IconButton(
                      key: EmoteTextField.emotesKey,
                      tooltip: l.chatEmoteMenu,
                      style: IconButton.styleFrom(
                        fixedSize: const Size(44, 44),
                        minimumSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                        backgroundColor: _emotesOpen
                            ? accent.withValues(alpha: 0.14)
                            : null,
                      ),
                      icon: SheetGlyph(
                        SheetGlyphKind.emote,
                        color: _emotesOpen ? accent : colors.secondary,
                      ),
                      onPressed: () =>
                          setState(() => _emotesOpen = !_emotesOpen),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: motionDuration(
                  context,
                  const Duration(milliseconds: 200),
                ),
                alignment: Alignment.topCenter,
                child: _emotesOpen
                    ? SizedBox(
                        height: 220,
                        child: EmoteMenuPanel(
                          chatStore: chatStore,
                          twitchEmotes: emotes,
                          onEmote: (emote) => chatStore.addEmote(
                            emote,
                            into: widget.controller,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          );
        },
      ),
    };
  }
}
