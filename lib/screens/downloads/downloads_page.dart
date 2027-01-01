import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/channel/video/quality_selection.dart';
import 'package:onset/screens/downloads/download_labels.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/settings/widgets/settings_glyph.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/settings/widgets/settings_list_switch.dart';
import 'package:onset/screens/settings/widgets/settings_page.dart';
import 'package:onset/screens/vod/vod_screen.dart';
import 'package:onset/screens/vod/vod_time.dart';
import 'package:onset/screens/vod/widgets/video_card_layout.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/screens/vod/widgets/video_kit.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:provider/provider.dart';

Future<void> openDownloads(BuildContext context) => openSettingsPage(
  context,
  id: SettingsPageId.downloads,
  builder: (_) => const DownloadsPage(),
);

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<VodDownloadsStore>();
    final l = context.l10n;
    return Observer(
      builder: (context) {
        final items = store.items.reversed.toList();
        return SettingsGroupsView(
          children: [
            SettingsGroup(
              children: [
                Observer(
                  builder: (_) => SettingsListSwitch(
                    title: l.downloadMobileData,
                    subtitle: Text(l.downloadMobileDataDetail),
                    value: store.settings.downloadOnMobileData,
                    onChanged: (on) => store.settings.downloadOnMobileData = on,
                  ),
                ),
              ],
            ),
            if (!store.loaded)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: VideoListEmpty(
                  message: l.downloadsEmpty,
                  hint: l.downloadsEmptyDetail,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Observer(
                    builder: (context) => Text(
                      l.downloadsUsed(size: formatBytes(store.usedBytes, l)),
                      style: OnsetType.tabular(
                        SettingsText.detail.copyWith(
                          color: SettingsColors.of(context).secondary,
                        ),
                      ),
                    ),
                  ),
                  for (final item in items)
                    _DownloadCard(
                      key: ObjectKey(item),
                      item: item,
                      store: store,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _DownloadCard extends StatelessWidget {
  const _DownloadCard({super.key, required this.item, required this.store});

  final VodDownloadItem item;
  final VodDownloadsStore store;

  void _open(BuildContext context) {
    final download = item.value;
    unawaited(
      VodScreen.open(
        context,
        vodId: download.vod.id,
        vod: download.vod,
        file: download.done ? store.videoPath(download) : null,
      ),
    );
  }

  Future<void> _remove(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      barrierColor: kSheetScrim,
      builder: (context) {
        final l = context.l10n;
        return OnsetDialog(
          title: item.value.done
              ? l.downloadDeleteTitle
              : l.downloadCancelTitle,
          message: l.downloadDeleteBody,
          actions: [
            SheetButton(
              label: l.commonBack,
              tone: SheetButtonTone.text,
              onPressed: () => Navigator.pop(context),
            ),
            SheetButton(
              label: item.value.done ? l.downloadDelete : l.downloadCancel,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );
    if (sure == true) unawaited(store.remove(item));
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final download = item.value;
      final vod = download.vod;
      final l = context.l10n;
      final colors = FeedColors.of(context);
      final thumbnail = store.thumbnail(download);
      final failed = download.state == VodDownloadState.failed;
      return VideoCardLayout(
        sidePadding: 0,
        thumbnailUrl: null,
        thumbnailFile: thumbnail.existsSync() ? thumbnail : null,
        fallback: (glyph: VideoGlyphKind.camera, label: null),
        lengthLabel: formatVodTime(vod.duration),
        progress: download.done ? null : download.progress,
        title: downloadTitle(download, l),
        subtitle: vod.ownerDisplayName.isEmpty
            ? vod.ownerLogin
            : vod.ownerDisplayName,
        details: qualityLabel(download.quality, l),
        onTap: () => _open(context),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              downloadStatus(download, l),
              style: OnsetType.tabular(
                TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 12.5,
                  height: 1.3,
                  color: failed
                      ? SettingsColors.of(context).danger
                      : colors.secondary,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (download.pending)
                  _CardButton(
                    tooltip: l.downloadPause,
                    icon: VideoGlyph(VideoGlyphKind.pause, color: colors.text),
                    onPressed: () => store.pause(item),
                  )
                else if (!download.done)
                  _CardButton(
                    tooltip: l.downloadResume,
                    icon: VideoGlyph(
                      failed ? VideoGlyphKind.replay : VideoGlyphKind.download,
                      color: colors.text,
                    ),
                    onPressed: () => store.resume(item),
                  ),
                _CardButton(
                  tooltip: download.done ? l.downloadDelete : l.downloadCancel,
                  icon: SettingsGlyph(
                    SettingsGlyphKind.trash,
                    size: 20,
                    color: colors.secondary,
                  ),
                  onPressed: () => unawaited(_remove(context)),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: icon,
  );
}
