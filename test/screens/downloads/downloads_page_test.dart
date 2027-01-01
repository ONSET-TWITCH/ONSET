import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show runInAction;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/hls_variant.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_download.dart';
import 'package:onset/screens/downloads/downloads_page.dart';
import 'package:onset/screens/downloads/stores/vod_downloads_store.dart';
import 'package:onset/screens/downloads/widgets/download_quality_sheet.dart';
import 'package:onset/screens/settings/widgets/settings_list_switch.dart';
import 'package:onset/screens/vod/vod_screen.dart';
import 'package:onset/screens/vod/widgets/video_card_layout.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_downloads.dart';

const _qualities = [
  HlsVariant(name: '1080p60', url: 'x', bandwidth: 8000000),
  HlsVariant(name: '160p', url: 'x', bandwidth: 290828),
  HlsVariant(name: 'Audio Only', url: 'x'),
];

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakeDownloads store,
    Widget child, {
    List<NavigatorObserver> observers = const [],
  }) {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      Provider<VodDownloadsStore>.value(
        value: store,
        child: MaterialApp(
          navigatorObservers: observers,
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  testWidgets('shows each download, its state and the space used', (
    tester,
  ) async {
    await pump(
      tester,
      FakeDownloads(downloads: everyDownload()),
      const DownloadsPage(),
    );

    expect(find.byType(VideoCardLayout), findsNWidgets(12));
    for (final text in [
      '11.5 GB',
      '42% · 734.0 MB',
      'Queued',
      'Waiting for Wi-Fi',
      'Paused · 42%',
      'Waiting for the connection…',
      'Not enough storage space. Free some up, then try again.',
      'Only subscribers can download this video.',
      '19.6 GB on this device',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('ZeratoR'), findsNWidgets(12));
    expect(find.text('3:12:00'), findsNWidgets(12));
  });

  testWidgets('nothing yet: says how to download', (tester) async {
    await pump(tester, FakeDownloads(), const DownloadsPage());

    expect(find.text('No downloads yet'), findsOneWidget);
    expect(
      find.text('Open a past broadcast, then tap “Download” in its settings.'),
      findsOneWidget,
    );
  });

  testWidgets('pauses, resumes, and cancels once confirmed', (tester) async {
    final store = FakeDownloads(
      downloads: [
        downloadFixture('1', VodDownloadState.downloading),
        downloadFixture('2', VodDownloadState.paused),
      ],
    );
    await pump(tester, store, const DownloadsPage());

    await tester.tap(find.byTooltip('Pause download'));
    await tester.tap(find.byTooltip('Resume download'));
    expect(store.calls, ['pause 1', 'resume 2']);

    await tester.tap(find.byTooltip('Cancel download').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(store.calls, hasLength(2));

    await tester.tap(find.byTooltip('Cancel download').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel download'));
    await tester.pumpAndSettle();
    expect(store.calls.last, 'remove 2');
  });

  testWidgets('progress repaints its card, not the page', (tester) async {
    final store = FakeDownloads(
      downloads: [
        downloadFixture('1', VodDownloadState.downloading),
        downloadFixture('2', VodDownloadState.done),
      ],
    );
    await pump(tester, store, const DownloadsPage());
    final other = tester.widgetList(find.byType(VideoCardLayout)).first;

    final item = store.items.first;
    runInAction(() => item.value = item.value.copyWith(parts: 50));
    await tester.pump();

    expect(find.textContaining('50%'), findsOneWidget);
    expect(
      identical(tester.widgetList(find.byType(VideoCardLayout)).first, other),
      isTrue,
    );
  });

  testWidgets('mobile data is off until allowed', (tester) async {
    final store = FakeDownloads();
    await pump(tester, store, const DownloadsPage());
    expect(store.settings.downloadOnMobileData, isFalse);

    await tester.tap(find.byType(SettingsListSwitch));
    await tester.pump();
    expect(store.settings.downloadOnMobileData, isTrue);
  });

  testWidgets('a finished one opens its file, another one the video online', (
    tester,
  ) async {
    final opened = <VodScreen>[];
    final store = FakeDownloads(
      downloads: [
        downloadFixture('1', VodDownloadState.queued),
        downloadFixture('2', VodDownloadState.done),
      ],
    );
    await pump(
      tester,
      store,
      const DownloadsPage(),
      observers: [_Opened(opened)],
    );

    await tester.tap(find.byType(VideoCardLayout).first);
    await tester.pump();
    await tester.tap(find.byType(VideoCardLayout).last);

    expect(
      [for (final s in opened) (s.vodId, s.file)],
      [('2', '/downloads/2'), ('1', null)],
    );
  });

  group('the download sheet', () {
    Future<void> open(WidgetTester tester, FakeDownloads store, Vod vod) async {
      await pump(
        tester,
        store,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => downloadVod(context, vod),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('offers each quality with its size, then adds it', (
      tester,
    ) async {
      final store = FakeDownloads();
      when(
        () => store.service.qualities('7'),
      ).thenAnswer((_) async => _qualities);
      await open(tester, store, downloadVodFixture('7'));

      expect(find.text('About 11.5 GB'), findsOneWidget);
      expect(find.text('About 418.8 MB'), findsOneWidget);
      expect(find.text('Audio only'), findsOneWidget);
      expect(find.text('Download over mobile data'), findsNothing);

      await tester.tap(find.text('160p'));
      await tester.pumpAndSettle();
      expect(store.calls, ['add 7 160p']);
      expect(find.text('Added to your downloads'), findsOneWidget);
    });

    testWidgets('on mobile data, allows it there', (tester) async {
      final store = FakeDownloads(metered: true);
      when(
        () => store.service.qualities('7'),
      ).thenAnswer((_) async => _qualities);
      await open(tester, store, downloadVodFixture('7'));

      await tester.tap(find.text('Download over mobile data'));
      expect(store.settings.downloadOnMobileData, isTrue);
    });

    testWidgets('refuses a broadcast still recording', (tester) async {
      final store = FakeDownloads();
      await open(tester, store, downloadVodFixture('7', recording: true));

      expect(
        find.text(
          'This broadcast is still recording. Download it once it ends.',
        ),
        findsOneWidget,
      );
      verifyNever(() => store.service.qualities(any()));
    });

    testWidgets('says why, and tries again without a network', (tester) async {
      final store = FakeDownloads();
      when(
        () => store.service.qualities('7'),
      ).thenThrow(const NetworkException('offline'));
      await open(tester, store, downloadVodFixture('7'));
      expect(find.text('Couldn’t reach Twitch.'), findsOneWidget);

      when(() => store.service.qualities('7')).thenThrow(
        const VodUnavailableException(VodPlaybackProblem.subscriberOnly),
      );
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(
        find.text('Only subscribers can download this video.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('a video already there opens the downloads', (tester) async {
      final store = FakeDownloads(
        downloads: [downloadFixture('1', VodDownloadState.paused)],
      );
      await open(tester, store, downloadVodFixture('1'));
      await tester.pumpAndSettle();

      expect(find.byType(DownloadsPage), findsOneWidget);
    });
  });
}

class _Opened extends NavigatorObserver {
  _Opened(this.screens);

  final List<VodScreen> screens;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is! MaterialPageRoute || previousRoute == null) return;
    final built = route.builder(navigator!.context);
    if (built is VodScreen) screens.add(built);
    Future.microtask(() => navigator?.removeRoute(route));
  }
}
