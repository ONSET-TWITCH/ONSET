import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/home/continue_watching/stores/continue_watching_store.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/vod/vod_screen.dart';
import 'package:onset/screens/vod/vod_time.dart';
import 'package:onset/screens/vod/widgets/vod_card.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/utils/image_size.dart';
import 'package:onset/widgets/festive/festive.dart';
import 'package:onset/widgets/festive/festive_thumb.dart';
import 'package:onset/widgets/motion/press_scale.dart';
import 'package:onset/widgets/onset_cached_network_image.dart';
import 'package:onset/widgets/profile_picture.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';
import 'package:onset/widgets/skeleton_loader.dart';

/// "2:31:04" (or "31:04" under an hour).
String formatResumeTime(int seconds) =>
    formatVodTime(Duration(seconds: seconds));

/// When a position was saved, as the shelf words it in [l]'s language
/// ("today", "yesterday", "3 days ago"); null when unknown.
String? savedWhen(DateTime? at, AppLocalizations l, {DateTime? now}) {
  if (at == null) return null;
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final day = DateUtils.dateOnly(at.toLocal());
  final days = today.difference(day).inDays;
  if (days <= 0) return l.savedToday;
  if (days == 1) return l.savedYesterday;
  if (days < 7) return l.savedDaysAgo(count: days);
  if (days < 30) return l.savedWeeksAgo(count: days ~/ 7);
  return l.savedMonthsAgo(count: days ~/ 30);
}

/// The second line of an item: the channel and when it was left.
String _subtitle(ContinueWatchingItem item, AppLocalizations l) {
  final owner = item.vod.ownerDisplayName.isNotEmpty
      ? item.vod.ownerDisplayName
      : item.vod.ownerLogin;
  final when = savedWhen(item.updatedAt, l);
  return [if (owner.isNotEmpty) owner, ?when].join(' · ');
}

void _open(BuildContext context, ContinueWatchingItem item) =>
    unawaited(VodScreen.open(context, vodId: item.vod.id, vod: item.vod));

void _remove(
  BuildContext context,
  ContinueWatchingStore store,
  ContinueWatchingItem item,
) {
  final l = context.l10n;
  unawaited(store.remove(item));
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        persist: false,
        content: Text(l.continueWatchingRemoved),
        action: SnackBarAction(
          label: l.commonUndo,
          onPressed: () => unawaited(store.restore(item)),
        ),
      ),
    );
}

Future<void> _showActions(
  BuildContext context,
  ContinueWatchingStore store,
  ContinueWatchingItem item,
) async {
  unawaited(HapticFeedback.lightImpact());
  final remove = await showOnsetSheet<bool>(
    context: context,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetRow(
          glyph: SheetGlyphKind.trash,
          label: sheet.l10n.continueWatchingRemove,
          onTap: () => Navigator.pop(sheet, true),
        ),
      ],
    ),
  );
  if (context.mounted && (remove ?? false)) _remove(context, store, item);
}

/// The title row of the shelf: "Continue watching" and "See all".
class _ShelfHeader extends StatelessWidget {
  const _ShelfHeader({required this.store});

  final ContinueWatchingStore store;

  @override
  Widget build(BuildContext context) {
    final colors = FeedColors.of(context);
    return Row(
      children: [
        Expanded(child: FeedSectionTitle(context.l10n.continueWatchingTitle)),
        TextButton(
          onPressed: () => ContinueWatchingScreen.open(context, store),
          style: TextButton.styleFrom(
            foregroundColor: colors.secondary,
            minimumSize: const Size(44, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: const TextStyle(
              fontFamily: OnsetTokens.bodyFamily,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          child: Text(context.l10n.commonSeeAll),
        ),
      ],
    );
  }
}

/// The thumbnail of an item with its progress bar (3 px, signal over
/// white 18 %) and, [resumeLabel], "Resume at 2:31:04".
class _ResumeThumbnail extends StatelessWidget {
  const _ResumeThumbnail({
    required this.item,
    required this.radius,
    this.resumeLabel = false,
  });

  final ContinueWatchingItem item;
  final double radius;
  final bool resumeLabel;

  @override
  Widget build(BuildContext context) {
    final url = item.vod.previewThumbnailUrl;
    final borderRadius = BorderRadius.circular(radius);
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: borderRadius,
          child: ColoredBox(
            color: FeedColors.of(context).well,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (url != null && url.isNotEmpty)
                  LayoutBuilder(
                    builder: (context, constraints) => OnsetCachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      memCacheWidth: imagePixelWidth(
                        constraints.maxWidth,
                        MediaQuery.devicePixelRatioOf(context),
                      ),
                      placeholder: (context, url) =>
                          SkeletonLoader(borderRadius: borderRadius),
                      errorWidget: (context, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                if (resumeLabel) ...[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x8C000000)],
                        stops: [0.55, 1],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 8,
                    bottom: 11,
                    child: OverlayPill(
                      height: 22,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            size: 12,
                            color: OverImage.text,
                          ),
                          Text(
                            context.l10n.continueWatchingResumeAt(
                              time: formatResumeTime(item.positionSec),
                            ),
                            style: OnsetType.tabular(
                              const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: OverImage.text,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                InsetHairline(borderRadius: borderRadius),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 3,
                  child: ColoredBox(
                    color: const Color(0x2EFFFFFF),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: item.progress,
                      child: ColoredBox(color: context.onsetColors.live),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        FestiveThumbDecor(id: 'vod-${item.vod.id}', radius: radius),
      ],
    );
  }
}

/// Following's "Continue watching" on a phone: a row of
/// 244 dp cards, each the video with its progress, "Resume at …", the
/// channel's picture, title, channel and when it was left. Nothing when
/// there is nothing to resume.
class ContinueWatchingShelf extends StatelessWidget {
  const ContinueWatchingShelf({super.key, required this.store});

  final ContinueWatchingStore store;

  static const cardWidth = 244.0;
  static const thumbnailHeight = 137.0;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final items = store.items;
        if (items.isEmpty) return const SizedBox.shrink();
        final padding = MediaQuery.paddingOf(context);
        final colors = FeedColors.of(context);
        return Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: OnsetSpacing.gutterPhone + padding.left,
                  right: 8 + padding.right,
                ),
                child: _ShelfHeader(store: store),
              ),
              SizedBox(
                // The two lines under the picture grow with the text size.
                height:
                    thumbnailHeight +
                    9 +
                    MediaQuery.textScalerOf(context).scale(40),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: FestiveScope.of(context) != null
                      ? Clip.none
                      : Clip.hardEdge,
                  padding: EdgeInsets.only(
                    left: OnsetSpacing.gutterPhone + padding.left,
                    right: OnsetSpacing.gutterPhone + padding.right,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return SizedBox(
                      width: cardWidth,
                      child: Semantics(
                        onLongPressHint: context.l10n.continueWatchingRemove,
                        child: PressScale(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _open(context, item),
                          onLongPress: () =>
                              unawaited(_showActions(context, store, item)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 9,
                            children: [
                              SizedBox(
                                height: thumbnailHeight,
                                child: _ResumeThumbnail(
                                  item: item,
                                  radius: 14,
                                  resumeLabel: true,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 9,
                                children: [
                                  if (item.vod.ownerLogin.isNotEmpty)
                                    ProfilePicture(
                                      userLogin: item.vod.ownerLogin,
                                      radius: 13,
                                    ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 2,
                                      children: [
                                        Text(
                                          item.vod.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: colors.text,
                                          ),
                                        ),
                                        Text(
                                          _subtitle(item, context.l10n),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: colors.secondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Following's "Continue watching" beside the tablet's hero:
/// the latest [rows] videos as 210 x 118 rows with
/// "Resume at … · channel".
class ContinueWatchingColumn extends StatelessWidget {
  const ContinueWatchingColumn({super.key, required this.store, this.rows = 2});

  final ContinueWatchingStore store;
  final int rows;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final items = store.items.take(rows).toList();
        if (items.isEmpty) return const SizedBox.shrink();
        final colors = FeedColors.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            _ShelfHeader(store: store),
            for (final item in items)
              Semantics(
                onLongPressHint: context.l10n.continueWatchingRemove,
                child: PressScale(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _open(context, item),
                  onLongPress: () =>
                      unawaited(_showActions(context, store, item)),
                  child: Row(
                    spacing: 14,
                    children: [
                      SizedBox(
                        width: 210,
                        height: 118,
                        child: _ResumeThumbnail(item: item, radius: 14),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              item.vod.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                            Text(
                              '${context.l10n.continueWatchingResumeAt(time: formatResumeTime(item.positionSec))}'
                              ' · ${_subtitle(item, context.l10n)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OnsetType.tabular(
                                TextStyle(
                                  fontSize: 13,
                                  color: colors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Every video of the shelf ("See all"), with its progress.
class ContinueWatchingScreen extends StatelessWidget {
  const ContinueWatchingScreen({super.key, required this.store});

  static const routeName = '/continue-watching';

  final ContinueWatchingStore store;

  static Future<void> open(BuildContext context, ContinueWatchingStore store) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: routeName),
          builder: (context) => ContinueWatchingScreen(store: store),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.continueWatchingTitle)),
      body: RefreshIndicator.adaptive(
        onRefresh: store.load,
        child: Observer(
          builder: (context) {
            final items = store.items;
            if (items.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Text(
                      context.l10n.continueWatchingEmpty,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: FeedColors.of(context).secondary,
                      ),
                    ),
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 8,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final remove = context.l10n.continueWatchingRemove;
                return Semantics(
                  customSemanticsActions: {
                    CustomSemanticsAction(label: remove): () =>
                        _remove(context, store, item),
                  },
                  child: Dismissible(
                    key: ValueKey(item.vod.id),
                    background: const _RemoveGround(
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    secondaryBackground: const _RemoveGround(
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                    onDismissed: (_) => _remove(context, store, item),
                    child: VodCard(
                      vod: item.vod,
                      showChannel: true,
                      progress: item.progress,
                      onTap: () => _open(context, item),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _RemoveGround extends StatelessWidget {
  const _RemoveGround({required this.alignment});

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: OnsetTokens.danger.withValues(alpha: 0.18),
    child: Align(
      alignment: alignment,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: SheetGlyph(SheetGlyphKind.trash, color: OnsetTokens.danger),
      ),
    ),
  );
}

/// The shelf's skeleton: the title, then two
/// cards.
class ContinueWatchingSkeleton extends StatelessWidget {
  const ContinueWatchingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OnsetSpacing.gutterPhone + padding.left,
        6,
        0,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          const SkeletonLoader(width: 150, height: 16),
          SizedBox(
            height: ContinueWatchingShelf.thumbnailHeight + 36,
            child: ClipRect(
              child: OverflowBox(
                alignment: AlignmentDirectional.centerStart,
                maxWidth: double.infinity,
                child: Row(
                  spacing: 12,
                  children: [
                    for (var i = 0; i < 2; i++)
                      SizedBox(
                        width: ContinueWatchingShelf.cardWidth,
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 9,
                          children: [
                            SkeletonLoader(
                              height: ContinueWatchingShelf.thumbnailHeight,
                              borderRadius: BorderRadius.all(
                                Radius.circular(14),
                              ),
                            ),
                            Row(
                              spacing: 9,
                              children: [
                                SkeletonLoader(
                                  width: 26,
                                  height: 26,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(13),
                                  ),
                                ),
                                SkeletonLoader(width: 160, height: 12),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
