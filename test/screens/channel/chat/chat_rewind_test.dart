import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/vod.dart';
import 'package:onset/models/vod_comment.dart';
import 'package:onset/screens/channel/chat/chat.dart';
import 'package:onset/screens/channel/chat/widgets/chat_bottom_bar.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/vod/stores/vod_chat_replay_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';
import 'package:onset/screens/vod/widgets/vod_chat_replay.dart';
import 'package:onset/theme.dart';
import 'package:provider/provider.dart';

import '../../../helpers/chat_widget_harness.dart';
import '../../../helpers/fake_rewind.dart';
import '../../../helpers/l10n.dart';

void main() {
  late MockRewindVodService service;
  late FakeRewindLive live;
  late SettingsStore settings;
  late List<FakeRewindVod> vods;

  setUp(() {
    service = MockRewindVodService();
    stubEligibleRewind(service);
    when(
      () => service.getComments(
        vodId: any(named: 'vodId'),
        offsetSeconds: any(named: 'offsetSeconds'),
      ),
    ).thenAnswer((_) => Completer<VodCommentPage>().future);
    live = FakeRewindLive();
    settings = SettingsStore.fromJson({});
    vods = [];
  });

  Future<(LiveRewindStore, Chat)> pump(
    WidgetTester tester, {
    String channel = 'streamer',
    Size? size,
    Locale locale = en,
  }) async {
    final chatStore = chatWidgetStore(settings: settings);
    when(() => chatStore.channelName).thenReturn(channel);
    final rewind = LiveRewindStore(
      live: live,
      vodService: service,
      createVod: (_, startAt) {
        final vod = FakeRewindVod(startAt);
        vods.add(vod);
        return vod;
      },
      createReplay: (vodId) => VodChatReplayStore(
        vod: Vod(
          id: vodId,
          title: '',
          lengthSeconds: 0,
          createdAt: DateTime.utc(2026, 12, 17),
          viewCount: 0,
          ownerId: '12345',
          ownerLogin: 'streamer',
          ownerDisplayName: 'Streamer',
          type: VodType.archive,
          isRecording: true,
        ),
        vodService: service,
        assetsStore: chatStore.assetsStore,
        settings: settings,
        headers: const {},
        ownsAssets: false,
      ),
    );
    final chat = Chat(chatStore: chatStore, onAddChat: () {});
    Widget provide(Widget app) => Provider<ChannelEventsStore?>.value(
      value: null,
      child: Provider<LiveRewindStore?>.value(value: rewind, child: app),
    );
    if (size != null) {
      await pumpLocalized(
        tester,
        Scaffold(body: chat),
        locale: locale,
        size: size,
        wrap: provide,
      );
    } else {
      await tester.pumpWidget(
        provide(
          MaterialApp(
            theme: const OnsetThemes(colorSchemeSeed: OnsetTokens.accent).dark,
            home: Scaffold(body: chat),
          ),
        ),
      );
    }
    await tester.pump(LiveRewindStoreBase.checkDelay);
    return (rewind, chat);
  }

  Future<void> rewindNow(WidgetTester tester, LiveRewindStore rewind) async {
    unawaited(rewind.rewind());
    await tester.pump();
    vods.single.status = VodPlaybackStatus.playing;
    await tester.pump();
  }

  testWidgets('rewound, the channel\'s chat replays that moment', (
    tester,
  ) async {
    final (rewind, _) = await pump(tester);
    expect(find.byType(VodChatReplay), findsNothing);
    expect(find.text('Chat replay'), findsNothing);

    await rewindNow(tester, rewind);

    expect(find.byType(VodChatReplay), findsOneWidget);
    expect(find.text('Chat replay'), findsOneWidget);
    expect(find.byType(ChatBottomBar), findsOneWidget);

    await tester.tap(find.text('Back to live'));
    await tester.pump();
    expect(rewind.mode, RewindMode.returning);

    live
      ..paused = false
      ..latencyMs = 2900;
    await tester.pump(LiveRewindStoreBase.fadeDuration);
    expect(find.byType(VodChatReplay), findsNothing);
    expect(find.text('Chat replay'), findsNothing);
    rewind.dispose();
  });

  testWidgets('the banner switches the chat to live and back', (tester) async {
    final (rewind, _) = await pump(tester);
    await rewindNow(tester, rewind);

    await tester.tap(find.text('Live chat'));
    await tester.pump();
    expect(find.byType(VodChatReplay), findsNothing);
    expect(find.text('Live chat'), findsOneWidget);
    expect(rewind.mode, RewindMode.rewound);

    await tester.tap(find.text('Chat replay'));
    await tester.pump();
    expect(find.byType(VodChatReplay), findsOneWidget);
    rewind.dispose();
  });

  testWidgets('another channel\'s chat stays live', (tester) async {
    final (rewind, _) = await pump(tester, channel: 'other');

    await rewindNow(tester, rewind);

    expect(find.byType(VodChatReplay), findsNothing);
    expect(find.text('Chat replay'), findsNothing);
    rewind.dispose();
  });

  for (final locale in [fr, en]) {
    for (final width in [170.0, 236.0, 320.0, 393.0]) {
      testWidgets(
        'the banner fits ${width.toInt()} dp in ${locale.languageCode}',
        (tester) async {
          final (rewind, _) = await pump(
            tester,
            size: Size(width, 700),
            locale: locale,
          );
          await rewindNow(tester, rewind);
          final l = lookupAppLocalizations(locale);

          Future<void> expectReachable(String label) async {
            final button = find.widgetWithText(TextButton, label);
            expect(button.hitTestable(), findsOneWidget);
            expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
            expect(tester.getRect(button).right, lessThanOrEqualTo(width));
          }

          expect(tester.takeException(), isNull);
          expect(find.text(l.vodReplayTitle), findsNothing);
          await expectReachable(l.liveRewindLiveChat);
          await expectReachable(l.liveRewindBackToLive);

          await tester.tap(find.text(l.liveRewindLiveChat));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.text(l.liveRewindLiveChat), findsNothing);
          await expectReachable(l.vodReplayTitle);
          await expectReachable(l.liveRewindBackToLive);
          rewind.dispose();
        },
      );
    }
  }

  testWidgets('a tablet\'s chat keeps the banner\'s title', (tester) async {
    final (rewind, _) = await pump(
      tester,
      size: const Size(820, 700),
      locale: fr,
    );
    await rewindNow(tester, rewind);

    expect(tester.takeException(), isNull);
    expect(find.text('Rediffusion du chat'), findsOneWidget);
    rewind.dispose();
  });
}
