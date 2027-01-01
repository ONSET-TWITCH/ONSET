import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/channel/video/quality_selection.dart';
import 'package:onset/screens/downloads/download_labels.dart';
import 'package:onset/screens/downloads/downloads_page.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/downloads/vod_downloader.dart';
import 'package:onset/services/go_live/go_live_worker.dart';
import 'package:onset/widgets/alert_message.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:provider/provider.dart';

Future<void> downloadVod(BuildContext context, Vod vod) async {
  final store = context.read<VodDownloadsStore>();
  await store.ready;
  if (!context.mounted) return;
  if (store.find(vod.id) != null) return openDownloads(context);
  final quality = await showOnsetSheet<HlsVariant>(
    context: context,
    builder: (_) => DownloadQualitySheet(vod: vod, store: store),
  );
  if (quality == null) return;
  if (Platform.isAndroid) {
    unawaited(
      GoLiveNotifications.requestPermission().catchError((Object _) => false),
    );
  }
  unawaited(store.add(vod, quality));
  if (!context.mounted) return;
  final l = context.l10n;
  final navigator = Navigator.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        content: AlertMessage(message: l.downloadAdded, centered: false),
        action: SnackBarAction(
          label: l.downloadOpenList,
          onPressed: () {
            if (navigator.mounted) openDownloads(navigator.context);
          },
        ),
      ),
    );
}

class DownloadQualitySheet extends StatefulWidget {
  const DownloadQualitySheet({
    super.key,
    required this.vod,
    required this.store,
  });

  final Vod vod;
  final VodDownloadsStore store;

  @override
  State<DownloadQualitySheet> createState() => _DownloadQualitySheetState();
}

class _DownloadQualitySheetState extends State<DownloadQualitySheet> {
  List<HlsVariant>? _qualities;
  VodDownloadProblem? _problem;
  var _metered = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    unawaited(_readMetered());
  }

  Future<void> _readMetered() async {
    final metered = await widget.store.isMetered();
    if (mounted) setState(() => _metered = metered == true);
  }

  Future<void> _load() async {
    if (widget.vod.isRecording) {
      setState(() => _problem = VodDownloadProblem.recording);
      return;
    }
    setState(() => _problem = null);
    try {
      final qualities = await widget.store.service.qualities(widget.vod.id);
      if (mounted) setState(() => _qualities = qualities);
    } catch (e) {
      debugPrint('Download qualities failed: ${e.runtimeType}');
      if (mounted) setState(() => _problem = vodDownloadProblemOf(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final problem = _problem;
    final settings = widget.store.settings;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetSectionLabel(
            l.downloadQualityTitle,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          ),
          if (problem != null) ...[
            SheetStatusLine(
              busy: false,
              message: downloadProblemLabel(problem, l),
            ),
            if (problem == VodDownloadProblem.network)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SheetButton(
                  label: l.commonTryAgain,
                  onPressed: () => unawaited(_load()),
                ),
              ),
          ] else if (_qualities case final qualities?) ...[
            for (final quality in qualities)
              SheetRow(
                label: qualityLabel(quality.name, l),
                detail: switch (expectedVodBytes(
                  quality.bandwidth,
                  widget.vod.lengthSeconds,
                )) {
                  final bytes? => l.downloadApproximateSize(
                    size: formatBytes(bytes, l),
                  ),
                  null => null,
                },
                onTap: () => Navigator.pop(context, quality),
              ),
            if (_metered)
              Observer(
                builder: (context) {
                  final on = settings.downloadOnMobileData;
                  return MergeSemantics(
                    child: SheetRow(
                      label: l.downloadMobileData,
                      detail: l.downloadMobileDataDetail,
                      trailing: OnsetSwitch(
                        value: on,
                        onChanged: (on) => settings.downloadOnMobileData = on,
                      ),
                      onTap: () => settings.downloadOnMobileData = !on,
                    ),
                  );
                },
              ),
          ] else
            const SheetStatusLine(busy: true),
        ],
      ),
    );
  }
}
