import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/channel/video/latency_pill.dart';
import 'package:onset/screens/channel/video/player_controller.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/channel/video/stores/video_store.dart';

import '../../../helpers/fake_player.dart';
import '../../../helpers/fake_rewind.dart';

class MockIvsVideoStore extends Mock implements IvsVideoStore {}

class MockVideoStore extends Mock implements VideoStore {}

void main() {
  Future<void> pump(WidgetTester tester, PlayerController store) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: LatencyPill(store: store)),
          ),
        ),
      );

  group('playerLatencyLabel', () {
    test('the latency, or a dash while unknown', () {
      expect(playerLatencyLabel(FakePlayer(), L10n.english), '2.1s');
      expect(playerLatencyLabel(FakePlayer(latency: null), L10n.english), '—');
    });

    test('the reconnect attempts while the native player recovers', () {
      final ivs = MockIvsVideoStore();
      when(() => ivs.status).thenReturn(IvsPlaybackStatus.reconnecting);
      when(() => ivs.retryAttempt).thenReturn(2);
      when(() => ivs.maxRetryAttempts).thenReturn(5);
      expect(playerLatencyLabel(ivs, L10n.english), '↻ 2/5');

      when(() => ivs.status).thenReturn(IvsPlaybackStatus.playing);
      when(() => ivs.latency).thenReturn('1.9s');
      expect(playerLatencyLabel(ivs, L10n.english), '1.9s');
    });
  });

  testWidgets('follows the latency, 26 dp high', (tester) async {
    final player = FakePlayer();
    await pump(tester, player);
    expect(find.text('2.1s'), findsOneWidget);
    expect(tester.getSize(find.byType(Container).first).height, 26);
    expect(find.bySemanticsLabel('Latency 2.1s'), findsOneWidget);

    player.latencyText = '3.4s';
    await tester.pump();
    expect(find.text('3.4s'), findsOneWidget);
  });

  testWidgets('a tap opens the IVS video stats', (tester) async {
    final ivs = MockIvsVideoStore();
    when(() => ivs.status).thenReturn(IvsPlaybackStatus.playing);
    when(() => ivs.latency).thenReturn('2.0s');
    await pump(tester, ivs);

    await tester.tap(find.text('2.0s'));
    verify(ivs.toggleStats).called(1);
    expect(
      find.byTooltip(L10n.english.latencyPillTooltipStats),
      findsOneWidget,
    );
  });

  testWidgets('other engines only say what it measures', (tester) async {
    final player = FakePlayer();
    await pump(tester, player);
    expect(find.byTooltip(L10n.english.latencyPillTooltip), findsOneWidget);
    expect(find.text(L10n.english.latencyPillTooltip), findsNothing);

    // A tap explains it (no stats to open on this engine)…
    await tester.tap(find.text('2.1s'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(L10n.english.latencyPillTooltip), findsOneWidget);
    // …and asks nothing of the player.
    expect(player.calls, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('rewound, it says how far behind the live the viewer is', (
    tester,
  ) async {
    final vod = FakeRewindVod(const Duration(minutes: 10));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: LatencyPill(
              store: FakePlayer(),
              behind: () =>
                  const Duration(minutes: 12, seconds: 31) - vod.position,
            ),
          ),
        ),
      ),
    );

    expect(find.text('\u22122:31'), findsOneWidget);
    expect(find.bySemanticsLabel('2:31 behind the live edge'), findsOneWidget);
    expect(find.text('2.1s'), findsNothing);

    vod.position = const Duration(minutes: 11);
    await tester.pump();
    expect(find.text('\u22121:31'), findsOneWidget);
  });

  testWidgets('its slot has room for an hour behind the live', (tester) async {
    late double live;
    late double rewound;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            live = LatencyPill.slotWidth(context);
            rewound = LatencyPill.slotWidth(context, rewound: true);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(rewound, greaterThan(live));
  });

  testWidgets('the web player says so, in the room kept for it', (
    tester,
  ) async {
    final web = MockVideoStore();
    when(() => web.latency).thenReturn('8.2s');
    await pump(tester, web);
    expect(find.text('Web · 8.2s'), findsOneWidget);
    final pill = tester.element(find.byType(LatencyPill));
    expect(
      LatencyPill.slotWidth(pill, web: true),
      greaterThan(LatencyPill.slotWidth(pill)),
    );
    expect(
      tester.getSize(find.byType(LatencyPill)).width,
      lessThanOrEqualTo(LatencyPill.slotWidth(pill, web: true)),
    );
  });
}
