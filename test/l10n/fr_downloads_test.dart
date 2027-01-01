import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/l10n/enum_labels.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/screens/downloads/downloads_page.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/downloads/widgets/download_quality_sheet.dart';
import 'package:onset/screens/downloads/widgets/vod_download_strip.dart';
import 'package:onset/screens/settings/widgets/settings_page.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_downloads.dart';
import '../helpers/l10n.dart';

const _content = ['Soirée ranked', 'ZeratoR'];

Widget _page() => Builder(
  builder: (context) => SettingsScaffold(
    title: SettingsPageId.downloads.title(context.l10n),
    body: const DownloadsPage(),
  ),
);

Widget _sheet({required bool recording}) => Scaffold(
  body: Builder(
    builder: (context) {
      final store = context.read<VodDownloadsStore>();
      when(() => store.service.qualities(any())).thenAnswer(
        (_) async => const [
          HlsVariant(name: '1080p60', url: 'x', bandwidth: 8000000),
          HlsVariant(name: 'Audio Only', url: 'x', bandwidth: 216888),
        ],
      );
      final Vod vod = downloadVodFixture('7', recording: recording);
      return DownloadQualitySheet(vod: vod, store: store);
    },
  ),
);

void main() {
  final screens = <String, (FakeDownloads Function(), Widget Function())>{
    'the downloads': (() => FakeDownloads(downloads: everyDownload()), _page),
    'no download': (FakeDownloads.new, _page),
    'the qualities': (
      () => FakeDownloads(metered: true),
      () => _sheet(recording: false),
    ),
    'the bars under a video': (
      () => FakeDownloads(downloads: everyDownload()),
      () => Scaffold(
        body: ListView(
          children: [
            for (final download in everyDownload())
              VodDownloadStrip(vodId: download.vod.id),
          ],
        ),
      ),
    ),
    'a recording': (FakeDownloads.new, () => _sheet(recording: true)),
  };

  for (final locale in sweepLocales) {
    for (final (name, size) in frenchScreenSizes) {
      for (final scale in frenchTextScales) {
        final at = '$name, text ×$scale${sweepName(locale)}';
        for (final MapEntry(key: screen, value: (store, build))
            in screens.entries) {
          testWidgets('$screen, $at', (tester) async {
            await pumpLocalized(
              tester,
              build(),
              locale: locale,
              size: size,
              textScale: scale,
              wrap: (app) =>
                  Provider<VodDownloadsStore>.value(value: store(), child: app),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            await expectFrenchThroughout(
              tester,
              '$screen, $at',
              content: _content,
            );
          });
        }

        testWidgets('cancelling a download, $at', (tester) async {
          await pumpLocalized(
            tester,
            _page(),
            locale: locale,
            size: size,
            textScale: scale,
            wrap: (app) => Provider<VodDownloadsStore>.value(
              value: FakeDownloads(downloads: everyDownload().sublist(1, 2)),
              child: app,
            ),
          );
          await tester.pump();
          final cancel = find.byTooltip(
            lookupAppLocalizations(locale).downloadCancel,
          );
          await tester.ensureVisible(cancel);
          await tester.tap(cancel);
          await tester.pumpAndSettle();
          await expectFrenchThroughout(
            tester,
            'cancelling, $at',
            content: _content,
          );
        });
      }
    }
  }
}
