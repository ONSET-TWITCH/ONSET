import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/apis/twitch_account_gql_service.dart';
import 'package:onset/apis/twitch_clip_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/profile_edit.dart';
import 'package:onset/screens/clips/clip_media_backend.dart';
import 'package:onset/screens/clips/stores/clip_trim_store.dart';
import 'package:onset/screens/vod/vod_time.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';

Future<bool> openClipTrim(
  BuildContext context, {
  required String slug,
  required TwitchClipService clips,
  required TwitchAccountGqlService account,
  required String authToken,
}) async {
  final published = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ClipTrimScreen(
        store: ClipTrimStore(
          backend: MediaKitClipBackend(),
          loadSource: () => clips.getClipSource(slug),
          publishCut: (title, offset, duration) => account.publishClip(
            slug: slug,
            title: title,
            offset: offset,
            duration: duration,
            authToken: authToken,
          ),
        ),
      ),
    ),
  );
  return published ?? false;
}

class ClipTrimScreen extends StatefulWidget {
  const ClipTrimScreen({super.key, required this.store});

  final ClipTrimStore store;

  static const trackKey = ValueKey('clip-trim-track');
  static const startHandleKey = ValueKey('clip-trim-start');
  static const endHandleKey = ValueKey('clip-trim-end');
  static const selectionKey = ValueKey('clip-trim-selection');
  static const publishKey = ValueKey('clip-trim-publish');

  @override
  State<ClipTrimScreen> createState() => _ClipTrimScreenState();
}

class _ClipTrimScreenState extends State<ClipTrimScreen> {
  final _title = TextEditingController();

  ClipTrimStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => store.title = _title.text);
    unawaited(
      store.load().then((_) {
        if (mounted) _title.text = store.title;
      }),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    unawaited(store.dispose());
    super.dispose();
  }

  Future<void> _publish() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l = context.l10n;
    FocusScope.of(context).unfocus();
    await store.publish();
    if (!mounted) return;
    final published = store.status == ClipTrimStatus.published;
    final reason = store.refusalReason;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            published
                ? l.clipTrimPublished
                : switch ((store.refusal, reason)) {
                    (AccountEditOutcome.signedOut, _) => l.clipTrimSignedOut,
                    (AccountEditOutcome.integrityRefused, _) =>
                      l.editProfileIntegrity,
                    (_, 'EDITING_WINDOW_EXPIRED') => l.clipTrimTooOld,
                    (_, final reason?) => l.clipTrimRefused(reason: reason),
                    _ => l.clipTrimFailed,
                  },
          ),
        ),
      );
    if (published) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = SheetColors.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.clipTrimTitle)),
      body: Observer(
        builder: (context) => switch (store.status) {
          ClipTrimStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          ClipTrimStatus.unavailable => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                l.clipTrimUnavailable,
                textAlign: TextAlign.center,
                style: SheetText.body.copyWith(color: colors.body),
              ),
            ),
          ),
          _ => SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => Observer(
                builder: (context) {
                  final timeline = <Widget>[
                    Row(
                      children: [
                        Text(
                          _time(store.start),
                          style: SheetText.body.copyWith(
                            color: colors.secondary,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l.clipTrimLength(seconds: store.length),
                            textAlign: TextAlign.center,
                            style: SheetText.body.copyWith(
                              color: colors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          _time(store.end),
                          style: SheetText.body.copyWith(
                            color: colors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _TrimTrack(store: store),
                  ];
                  final options = <Widget>[
                    SheetTextField(
                      controller: _title,
                      label: l.clipTrimTitleLabel,
                      maxLength: TwitchAccountGqlService.maxClipTitleLength,
                      counter: true,
                    ),
                    const SizedBox(height: 20),
                    SheetButton(
                      key: ClipTrimScreen.publishKey,
                      label: l.clipTrimPublish,
                      large: true,
                      expand: true,
                      onPressed: store.canPublish ? _publish : null,
                    ),
                  ];
                  final screen = MediaQuery.sizeOf(context);
                  if (isLargeScreenSize(screen) &&
                      screen.width > screen.height) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(child: _Preview(store: store)),
                                const SizedBox(height: 16),
                                ...timeline,
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: (box.maxWidth * 0.36).clamp(320.0, 440.0),
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                            children: options,
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: box.maxHeight * 0.42,
                        ),
                        child: Center(
                          heightFactor: 1,
                          child: _Preview(store: store),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...timeline,
                      const SizedBox(height: 12),
                      ...options,
                    ],
                  );
                },
              ),
            ),
          ),
        },
      ),
    );
  }
}

String _time(double seconds) =>
    formatVodTime(Duration(seconds: seconds.round()));

class _Preview extends StatelessWidget {
  const _Preview({required this.store});

  final ClipTrimStore store;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Observer(
      builder: (context) => Semantics(
        button: true,
        label: store.playing ? l.playerPause : l.playerPlay,
        child: GestureDetector(
          onTap: store.togglePlay,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    store.backend.buildVideo(fill: false),
                    if (!store.playing)
                      const Center(
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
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

class _TrimTrack extends StatelessWidget {
  const _TrimTrack({required this.store});

  final ClipTrimStore store;

  static const _height = 56.0;
  static const _handle = 44.0;
  static const _step = 0.5;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final accent = SheetColors.accentOf(context);
    final colors = SheetColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Observer(
          builder: (context) {
            final total = store.clipLength <= 0 ? 1.0 : store.clipLength;
            final span = width - _handle * 2;
            double x(double seconds) => _handle + seconds / total * span;
            double seconds(double dx) => dx / span * total;
            final left = x(store.start);
            final right = x(store.end);
            final playhead = x(store.position.clamp(store.start, store.end));

            void atLimit() {
              final length = store.length;
              if (length <= TwitchAccountGqlService.minClipSeconds + 0.05 ||
                  length >= TwitchAccountGqlService.maxClipSeconds - 0.05) {
                unawaited(HapticFeedback.selectionClick());
              }
            }

            Widget handle(
              Key key,
              String label,
              double Function() read,
              void Function(double to) moveTo, {
              required ({double min, double max}) range,
              required bool barOnRight,
            }) {
              final at = read();
              final line = x(at);
              return Positioned(
                left: barOnRight ? line - _handle : line,
                top: 0,
                bottom: 0,
                width: _handle,
                child: Semantics(
                  label: label,
                  slider: true,
                  value: _time(at),
                  increasedValue: _time(math.min(at + 1, range.max)),
                  decreasedValue: _time(math.max(at - 1, range.min)),
                  onIncrease: range.max - at >= _step
                      ? () => moveTo(at + 1)
                      : null,
                  onDecrease: at - range.min >= _step
                      ? () => moveTo(at - 1)
                      : null,
                  child: GestureDetector(
                    key: key,
                    behavior: HitTestBehavior.opaque,
                    dragStartBehavior: DragStartBehavior.down,
                    onHorizontalDragStart: (_) =>
                        unawaited(HapticFeedback.lightImpact()),
                    onHorizontalDragUpdate: (details) {
                      moveTo(read() + seconds(details.delta.dx));
                      atLimit();
                    },
                    child: Align(
                      alignment: barOnRight
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 6,
                        height: _height - 16,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            final roomAfter = store.clipLength - store.end;
            String moment(double by) =>
                '${_time(store.start + by)} – ${_time(store.end + by)}';

            return SizedBox(
              key: ClipTrimScreen.trackKey,
              height: _height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    left: _handle,
                    right: _handle,
                    top: 8,
                    bottom: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.secondary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Positioned(
                    left: left,
                    width: right - left,
                    top: 8,
                    bottom: 8,
                    child: Semantics(
                      label: l.clipTrimSelection,
                      value: moment(0),
                      increasedValue: moment(math.min(1, roomAfter)),
                      decreasedValue: moment(-math.min(1.0, store.start)),
                      onIncrease: roomAfter >= _step
                          ? () => store.shift(1)
                          : null,
                      onDecrease: store.start >= _step
                          ? () => store.shift(-1)
                          : null,
                      child: GestureDetector(
                        key: ClipTrimScreen.selectionKey,
                        behavior: HitTestBehavior.opaque,
                        dragStartBehavior: DragStartBehavior.down,
                        onHorizontalDragUpdate: (details) =>
                            store.shift(seconds(details.delta.dx)),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.22),
                            border: Border.all(color: accent, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: playhead - 1,
                    width: 2,
                    top: 4,
                    bottom: 4,
                    child: const IgnorePointer(
                      child: ColoredBox(color: Colors.white),
                    ),
                  ),
                  handle(
                    ClipTrimScreen.startHandleKey,
                    l.clipTrimStart,
                    () => store.start,
                    store.setStart,
                    range: store.startRange,
                    barOnRight: true,
                  ),
                  handle(
                    ClipTrimScreen.endHandleKey,
                    l.clipTrimEnd,
                    () => store.end,
                    store.setEnd,
                    range: store.endRange,
                    barOnRight: false,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
