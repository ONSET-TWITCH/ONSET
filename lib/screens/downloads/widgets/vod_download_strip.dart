import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/download_labels.dart';
import 'package:onset/screens/downloads/downloads_page.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:provider/provider.dart';

class VodDownloadStrip extends StatelessWidget {
  const VodDownloadStrip({super.key, required this.vodId});

  final String vodId;

  @override
  Widget build(BuildContext context) {
    final store = context.read<VodDownloadsStore?>();
    if (store == null) return const SizedBox.shrink();
    return Observer(
      builder: (context) {
        final download = store.find(vodId)?.value;
        if (download == null) return const SizedBox.shrink();
        final l = context.l10n;
        final colors = FeedColors.of(context);
        final failed = download.state == VodDownloadState.failed;
        final starting =
            download.state == VodDownloadState.downloading &&
            download.parts == 0;
        return Material(
          color: colors.surface,
          child: InkWell(
            onTap: () => unawaited(openDownloads(context)),
            child: Semantics(
              button: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          VideoGlyph(
                            VideoGlyphKind.download,
                            color: colors.text,
                            size: 18,
                          ),
                          Expanded(
                            child: Text(
                              download.done
                                  ? l.vodDownloaded
                                  : l.vodDownloadStatus(
                                      status: downloadStatus(download, l),
                                    ),
                              style: OnsetType.tabular(
                                TextStyle(
                                  fontFamily: OnsetTokens.bodyFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                  color: failed
                                      ? SettingsColors.of(context).danger
                                      : colors.text,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!download.done)
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: starting ? null : download.progress,
                        minHeight: 4,
                        color: context.onsetColors.live,
                        backgroundColor: colors.hairline,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
