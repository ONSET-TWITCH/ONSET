import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/screens/channel/video/ivs_video.dart';
import 'package:onset/screens/channel/video/stores/caption_store.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/stores/ivs_vod_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';

import '../../../helpers/fake_rewind.dart';

class MockIvsVideoStore extends Mock implements IvsVideoStore {}

class MockIvsVodStore extends Mock implements IvsVodStore {}

class MockCaptionStore extends Mock implements CaptionStore {}

void main() {
  late MockIvsVideoStore store;

  setUp(() {
    store = MockIvsVideoStore();
    when(() => store.textureId).thenReturn(1);
    when(() => store.fillScreen).thenReturn(false);
    when(() => store.status).thenReturn(IvsPlaybackStatus.playing);
    when(() => store.streamQuality).thenReturn('1080p60');
    when(() => store.caption).thenReturn(null);
  });

  /// The video on a 3:2 tablet screen, as in full screen.
  Future<Size> pictureSize(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 1500,
            height: 1000,
            child: IvsTextureVideo(videoStore: store),
          ),
        ),
      ),
    );
    return tester.getSize(find.byType(Texture));
  }

  testWidgets('fit keeps 16:9 with bars instead of stretching', (tester) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final size = await pictureSize(tester);

    expect(size.width, 1500);
    expect(size.height, closeTo(1500 * 9 / 16, 0.01));
  });

  testWidgets('fill keeps 16:9 and crops the sides', (tester) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => store.fillScreen).thenReturn(true);

    final size = await pictureSize(tester);

    expect(size.height, 1000);
    expect(size.width, closeTo(1000 * 16 / 9, 0.01));
  });

  group('rewound', () {
    late MockRewindVodService service;
    late MockIvsVodStore vod;
    late FakeRewindLive live;

    setUp(() {
      service = MockRewindVodService();
      stubEligibleRewind(service);
      vod = MockIvsVodStore();
      live = FakeRewindLive();
      final captions = MockCaptionStore();
      when(() => captions.caption).thenReturn(null);
      when(() => vod.textureId).thenReturn(9);
      when(() => vod.captions).thenReturn(captions);
      when(() => vod.settingsStore).thenReturn(SettingsStore.fromJson({}));
      when(() => vod.position).thenReturn(Duration.zero);
      when(() => vod.duration).thenReturn(Duration.zero);
      when(() => vod.muted).thenReturn(false);
      when(() => vod.volume).thenReturn(1);
    });

    Future<LiveRewindStore> pumpRewound(
      WidgetTester tester,
      VodPlaybackStatus status,
    ) async {
      when(() => vod.status).thenReturn(status);
      final rewind = LiveRewindStore(
        live: live,
        vodService: service,
        createVod: (_, _) => vod,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 640,
            height: 360,
            child: LiveRewindVideo(videoStore: store, rewind: rewind),
          ),
        ),
      );
      await tester.pump(LiveRewindStoreBase.checkDelay);
      await rewind.rewind();
      await tester.pump();
      return rewind;
    }

    List<int> textures(WidgetTester tester) => tester
        .widgetList<Texture>(find.byType(Texture))
        .map((texture) => texture.textureId)
        .toList();

    testWidgets('the recording is drawn only from its first frame', (
      tester,
    ) async {
      final rewind = await pumpRewound(tester, VodPlaybackStatus.loading);

      expect(rewind.mode, RewindMode.entering);
      expect(textures(tester), [1]);
      rewind.dispose();
    });

    testWidgets('back to live, the recording fades out over the playing live', (
      tester,
    ) async {
      final rewind = await pumpRewound(tester, VodPlaybackStatus.playing);
      double opacity() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

      rewind.returnToLive();
      await tester.pump();
      expect(opacity(), 1);

      live
        ..paused = false
        ..latencyMs = 2900;
      await tester.pump();
      expect(opacity(), 0);
      expect(textures(tester), [1, 9]);

      await tester.pump(LiveRewindStoreBase.fadeDuration);
      expect(rewind.mode, RewindMode.live);
      expect(textures(tester), [1]);
      rewind.dispose();
    });

    testWidgets('over the live, which stays under it', (tester) async {
      final rewind = await pumpRewound(tester, VodPlaybackStatus.playing);

      expect(rewind.mode, RewindMode.rewound);
      expect(textures(tester), [1, 9]);
      rewind.dispose();
      await tester.pump();
      expect(textures(tester), [1]);
    });
  });
}
