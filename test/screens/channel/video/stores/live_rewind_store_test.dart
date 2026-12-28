import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show autorun;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/vod/stores/vod_chat_replay_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';

import '../../../../helpers/fake_rewind.dart';

class _MockReplay extends Mock implements VodChatReplayStore {}

void main() {
  late MockRewindVodService service;
  late FakeRewindLive live;
  late DateTime now;
  late List<FakeRewindVod> vods;
  late List<String> unavailable;
  late List<(String, _MockReplay)> replays;

  setUp(() {
    service = MockRewindVodService();
    live = FakeRewindLive();
    now = DateTime.utc(2026, 12, 17, 17);
    vods = [];
    unavailable = [];
    replays = [];
    stubEligibleRewind(service);
  });

  LiveRewindStore build() {
    final store = LiveRewindStore(
      live: live,
      vodService: service,
      createVod: (vodId, startAt) {
        expect(vodId, '2961346106');
        final vod = FakeRewindVod(startAt);
        vods.add(vod);
        return vod;
      },
      now: () => now,
      createReplay: (vodId) {
        final replay = _MockReplay();
        replays.add((vodId, replay));
        return replay;
      },
    );
    store.onUnavailable = () => unavailable.add('unavailable');
    return store;
  }

  void advance(FakeAsync async, Duration by) {
    now = now.add(by);
    async.elapse(by);
  }

  LiveRewindStore eligibleStore(FakeAsync async) {
    final store = build();
    advance(async, LiveRewindStoreBase.checkDelay);
    expect(store.eligible, isTrue);
    return store;
  }

  LiveRewindStore rewoundStore(FakeAsync async) {
    final store = eligibleStore(async);
    store.rewind();
    async.flushMicrotasks();
    vods.single.status = VodPlaybackStatus.playing;
    expect(store.mode, RewindMode.rewound);
    live.calls.clear();
    return store;
  }

  void liveBack(FakeAsync async) {
    live.paused = false;
    live.latencyMs = 2900;
    advance(async, LiveRewindStoreBase.fadeDuration);
  }

  group('eligibility', () {
    test('asked once per broadcast, after the first frame', () {
      fakeAsync((async) {
        live.latencyMs = null;
        final store = build();
        async.flushMicrotasks();
        verifyNever(() => service.getLiveArchive(any()));
        expect(store.eligible, isFalse);

        live.latencyMs = 2500;
        async.flushMicrotasks();
        live.latencyMs = 2400;
        advance(
          async,
          LiveRewindStoreBase.checkDelay - const Duration(seconds: 1),
        );
        verifyNever(() => service.getLiveArchive(any()));
        advance(async, const Duration(seconds: 1));

        verify(() => service.getLiveArchive('streamer')).called(1);
        verify(() => service.openRecordingPlaylist(rewindUsherUrl)).called(1);
        expect(store.eligible, isTrue);
        store.dispose();
      });
    });

    test('a refused, missing or unreadable video offers nothing', () {
      fakeAsync((async) {
        when(
          () => service.getVodUsherUrl(vodId: '2961346106'),
        ).thenThrow(const VodForbiddenException('vod_manifest_restricted'));
        final refused = build();
        advance(async, LiveRewindStoreBase.checkDelay);
        expect(refused.eligible, isFalse);
        advance(async, const Duration(minutes: 30));
        // Forbidden VODs now retry (they may become available).
        verify(() => service.getLiveArchive('streamer')).called(greaterThan(0));
        refused.dispose();

        when(
          () => service.getVodUsherUrl(vodId: '2961346106'),
        ).thenAnswer((_) async => rewindUsherUrl);
        when(
          () => service.openRecordingPlaylist(rewindUsherUrl),
        ).thenAnswer((_) async => null);
        final closed = build();
        advance(async, LiveRewindStoreBase.checkDelay);
        expect(closed.eligible, isFalse);
        closed.dispose();

        when(
          () => service.getLiveArchive('streamer'),
        ).thenAnswer((_) async => const LiveArchive(streamId: '319796132854'));
        final noVods = build();
        advance(async, LiveRewindStoreBase.checkDelay);
        expect(noVods.eligible, isFalse);
        noVods.dispose();
      });
    });

    test('a new broadcast is asked again', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        when(() => service.getLiveArchive('streamer')).thenAnswer(
          (_) async => const LiveArchive(streamId: '400', vodId: '500'),
        );
        when(
          () => service.getVodUsherUrl(vodId: '500'),
        ).thenThrow(const VodForbiddenException(null));

        live.streamId = '400';
        advance(async, LiveRewindStoreBase.checkDelay);

        expect(store.eligible, isFalse);
        verify(() => service.getLiveArchive('streamer')).called(2);
        store.dispose();
      });
    });

    test('a stream with no recording yet is asked again, less often', () {
      fakeAsync((async) {
        when(
          () => service.getLiveArchive('streamer'),
        ).thenAnswer((_) async => const LiveArchive(streamId: '319796132854'));
        final store = build();
        advance(async, LiveRewindStoreBase.checkDelay);
        expect(store.eligible, isFalse);
        verify(() => service.getLiveArchive('streamer')).called(1);

        advance(async, LiveRewindStoreBase.retryDelay);
        verify(() => service.getLiveArchive('streamer')).called(1);

        stubEligibleRewind(service);
        advance(async, LiveRewindStoreBase.retryDelay);
        expect(store.eligible, isFalse);
        advance(async, LiveRewindStoreBase.retryDelay);

        verify(() => service.getLiveArchive('streamer')).called(1);
        expect(store.eligible, isTrue);
        advance(async, const Duration(minutes: 30));
        verifyNever(() => service.getLiveArchive(any()));
        store.dispose();
      });
    });

    test('a failed request is tried again', () {
      fakeAsync((async) {
        when(
          () => service.getLiveArchive('streamer'),
        ).thenThrow(Exception('offline'));
        final store = build();
        advance(async, LiveRewindStoreBase.checkDelay);
        expect(store.eligible, isFalse);

        stubEligibleRewind(service);
        advance(async, LiveRewindStoreBase.retryDelay);

        expect(store.eligible, isTrue);
        store.dispose();
      });
    });

    test('nothing is asked or created while the viewer stays live', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        advance(async, const Duration(minutes: 10));

        verify(() => service.getLiveArchive('streamer')).called(1);
        verifyNever(() => service.recordingLength(any()));
        expect(vods, isEmpty);
        expect(live.calls, isEmpty);
        store.dispose();
      });
    });
  });

  group('rewinding', () {
    test('starts 10 s behind what the live shows, kept off the end', () {
      fakeAsync((async) {
        live.latencyMs = 15000;
        final store = eligibleStore(async);

        store.rewind();
        expect(store.mode, RewindMode.entering);
        async.flushMicrotasks();

        final vod = vods.single;
        expect(
          vod.startAt,
          rewindLength +
              LiveRewindStoreBase.recordingLag -
              const Duration(seconds: 15) -
              LiveRewindStoreBase.rewindStep,
        );
        expect(vod.picked, ['720p60']);
        expect(store.vodVisible, isFalse);
        expect(live.calls, isEmpty);
        store.dispose();
      });
    });

    test('never starts inside the end guard', () {
      fakeAsync((async) {
        live.latencyMs = 3000;
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        expect(
          vods.single.startAt,
          rewindLength - LiveRewindStoreBase.endGuard,
        );
        store.dispose();
      });
    });

    test('the live hands over on the recording\'s first frame', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();
        vods.single.status = VodPlaybackStatus.buffering;
        expect(store.mode, RewindMode.entering);

        vods.single.status = VodPlaybackStatus.playing;

        expect(store.mode, RewindMode.rewound);
        expect(store.vodVisible, isTrue);
        expect(live.calls, ['suppress:true:watching', 'pausePlay']);
        expect(live.paused, isTrue);
        store.dispose();
      });
    });

    test('a muted live opens a muted recording', () {
      fakeAsync((async) {
        live.muted = true;
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        expect(vods.single.muteToggles, 1);
        store.dispose();
      });
    });

    test('a refused recording leaves the live as it was', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        vods.single.status = VodPlaybackStatus.problem;

        expect(store.mode, RewindMode.live);
        expect(store.eligible, isFalse);
        expect(vods.single.disposed, isTrue);
        expect(unavailable, hasLength(1));
        expect(live.calls, ['reassertAutoPip']);
        store.dispose();
      });
    });

    test('going back before the recording plays gives auto-PiP back', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        store.returnToLive();

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(live.calls, ['reassertAutoPip']);
        store.dispose();
      });
    });

    test('a recording that never plays gives up', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        advance(async, LiveRewindStoreBase.enterTimeout);

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(unavailable, hasLength(1));
        store.dispose();
      });
    });

    test('no length, no rewind', () {
      fakeAsync((async) {
        when(
          () => service.recordingLength(rewindMediaUrl),
        ).thenAnswer((_) async => null);
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();

        expect(store.mode, RewindMode.live);
        expect(vods, isEmpty);
        expect(unavailable, hasLength(1));
        store.dispose();
      });
    });
  });

  group('while rewound', () {
    test('the bar runs from the start to the live edge, in real time', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;
        final live0 = store.liveEdge;
        expect(store.behindLive, live0 - vod.startAt);

        advance(async, const Duration(seconds: 30));
        vod.position = vod.startAt + const Duration(seconds: 30);

        expect(store.liveEdge, live0 + const Duration(seconds: 30));
        expect(store.behindLive, live0 - vod.startAt);
        store.dispose();
      });
    });

    test('skips back and forth, and back to live past the end', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;
        final start = vod.startAt;

        store.skip(-LiveRewindStoreBase.rewindStep);
        expect(vod.seeks.last, start - LiveRewindStoreBase.rewindStep);
        store.skip(LiveRewindStoreBase.rewindStep);
        expect(vod.seeks.last, start);
        expect(store.mode, RewindMode.rewound);

        store.skip(LiveRewindStoreBase.rewindStep);

        expect(store.mode, RewindMode.returning);
        expect(live.calls, ['silenced:true', 'suppress:false', 'resumeAtLive']);
        store.dispose();
      });
    });

    test('seeking to the live edge goes back to live', () {
      fakeAsync((async) {
        final store = rewoundStore(async);

        store.seekTo(Duration.zero);
        expect(vods.single.seeks.last, Duration.zero);

        store.seekTo(store.liveEdge);
        expect(store.mode, RewindMode.returning);
        store.dispose();
      });
    });

    test('the length is read again now and then, never by the clock', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final edge = store.liveEdge;
        when(
          () => service.recordingLength(rewindMediaUrl),
        ).thenAnswer((_) async => rewindLength + const Duration(minutes: 1));

        advance(async, LiveRewindStoreBase.lengthRefresh);
        async.flushMicrotasks();
        expect(store.liveEdge, edge + LiveRewindStoreBase.lengthRefresh);

        when(
          () => service.recordingLength(rewindMediaUrl),
        ).thenAnswer((_) async => rewindLength + const Duration(minutes: 3));
        advance(async, LiveRewindStoreBase.lengthRefresh);
        async.flushMicrotasks();

        expect(
          store.liveEdge,
          rewindLength +
              const Duration(minutes: 3) +
              LiveRewindStoreBase.recordingLag -
              const Duration(seconds: 3),
        );
        store.dispose();
      });
    });

    test('a broadcast that ends keeps the recording on screen', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final edge = store.liveEdge;

        live.streamId = null;
        advance(async, const Duration(minutes: 1));

        expect(store.mode, RewindMode.rewound);
        expect(store.liveEdge, edge);

        store.returnToLive();
        expect(store.mode, RewindMode.live);
        expect(live.calls, ['suppress:false', 'reassertAutoPip']);
        expect(vods.single.disposed, isTrue);
        store.dispose();
      });
    });

    test('the live edge moves on while the recording is paused', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final edges = <Duration>[];
        final stop = autorun((_) => edges.add(store.liveEdge));

        advance(async, const Duration(seconds: 3));

        expect(edges, hasLength(4));
        expect(edges.last - edges.first, const Duration(seconds: 3));
        stop();
        store.dispose();
      });
    });

    test('a broadcast back on air after a drop goes on as before', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        live.streamId = null;
        advance(async, const Duration(minutes: 1));
        final edge = store.liveEdge;

        live.streamId = '319796132854';
        advance(async, const Duration(seconds: 10));

        expect(store.mode, RewindMode.rewound);
        expect(store.liveEdge, edge + const Duration(seconds: 10));

        store.returnToLive();
        expect(store.mode, RewindMode.returning);
        expect(live.calls, contains('resumeAtLive'));
        store.dispose();
      });
    });

    test('a new broadcast behind another screen drops without playing', () {
      fakeAsync((async) {
        final store = rewoundStore(async)..covered = true;

        live.streamId = '999';
        async.flushMicrotasks();

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(live.calls, isNot(contains('resumeAtLive')));
        expect(live.calls, isNot(contains('suppress:false')));
        expect(live.calls, isNot(contains('reassertAutoPip')));
        store.dispose();
      });
    });

    test('a recording that fails behind another screen drops silently', () {
      fakeAsync((async) {
        final store = rewoundStore(async)..covered = true;

        vods.single.status = VodPlaybackStatus.failed;
        async.flushMicrotasks();

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(live.calls, isNot(contains('resumeAtLive')));
        expect(live.calls, isNot(contains('suppress:false')));
        store.dispose();
      });
    });

    test(
      'the session keeps its recording while eligibility is checked again',
      () {
        fakeAsync((async) {
          final store = rewoundStore(async);
          expect(store.vodId, '2961346106');
          when(
            () => service.getLiveArchive('streamer'),
          ).thenAnswer((_) async => throw Exception('offline'));

          live.streamId = null;
          advance(async, const Duration(minutes: 1));
          live.streamId = '319796132854';
          advance(async, LiveRewindStoreBase.checkDelay);

          expect(store.mode, RewindMode.rewound);
          expect(store.vodId, '2961346106');

          store.returnToLive();
          liveBack(async);
          expect(store.vodId, isNull);
          store.dispose();
        });
      },
    );

    test('a new broadcast sends the viewer back to live', () {
      fakeAsync((async) {
        final store = rewoundStore(async);

        live.streamId = '999';
        async.flushMicrotasks();

        expect(store.mode, RewindMode.returning);
        store.dispose();
      });
    });
  });

  group('chat replay', () {
    test('follows the recording from its first frame', () {
      fakeAsync((async) {
        final store = eligibleStore(async);
        store.rewind();
        async.flushMicrotasks();
        expect(store.replay, isNull);

        vods.single.status = VodPlaybackStatus.playing;
        final (vodId, replay) = replays.single;
        expect(vodId, '2961346106');
        expect(store.replay, same(replay));
        verify(() => replay.onPositionSecond(vods.single.startAt.inSeconds));

        vods.single.position += const Duration(seconds: 1);
        verify(
          () => replay.onPositionSecond(vods.single.startAt.inSeconds + 1),
        );
        store.dispose();
      });
    });

    test('stays until the live plays, then goes', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final replay = replays.single.$2;

        store.returnToLive();
        expect(store.replay, same(replay));
        verifyNever(replay.dispose);

        liveBack(async);
        expect(store.replay, isNull);
        verify(replay.dispose).called(1);
        store.dispose();
      });
    });
  });

  test('says when the player in front changed, once each way', () {
    fakeAsync((async) {
      final store = eligibleStore(async);
      final settled = <RewindMode>[];
      store.onSettled = () => settled.add(store.mode);

      store.rewind();
      async.flushMicrotasks();
      expect(settled, isEmpty);
      vods.single.status = VodPlaybackStatus.playing;
      expect(settled, [RewindMode.rewound]);

      store.returnToLive();
      expect(settled, [RewindMode.rewound]);
      liveBack(async);
      expect(settled, [RewindMode.rewound, RewindMode.live]);
      store.dispose();
    });
  });

  group('back to live', () {
    test('the recording stays on top until the live plays', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;

        store.returnToLive();
        expect(store.vodVisible, isTrue);
        expect(vod.disposed, isFalse);

        live.paused = false;
        expect(store.fading, isFalse);
        live.latencyMs = 2900;
        expect(store.fading, isTrue);
        expect(store.vodVisible, isTrue);
        expect(vod.disposed, isFalse);

        advance(async, LiveRewindStoreBase.fadeDuration);

        expect(store.mode, RewindMode.live);
        expect(store.fading, isFalse);
        expect(store.vodVisible, isFalse);
        expect(vod.disposed, isTrue);
        expect(live.calls, [
          'silenced:true',
          'suppress:false',
          'resumeAtLive',
          'silenced:false',
          'reassertAutoPip',
        ]);
        store.dispose();
      });
    });

    test('a live that plays without a new latency still fades in', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        store.returnToLive();
        live.paused = false;

        advance(async, LiveRewindStoreBase.frameGrace);
        expect(store.fading, isTrue);
        advance(async, LiveRewindStoreBase.fadeDuration);

        expect(store.mode, RewindMode.live);
        store.dispose();
      });
    });

    test('a live slow to come back is asked again, then shown anyway', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        store.returnToLive();

        advance(async, LiveRewindStoreBase.returnTimeout);
        expect(store.mode, RewindMode.returning);
        expect(vods.single.disposed, isFalse);
        expect(
          live.calls.where((call) => call == 'resumeAtLive'),
          hasLength(2),
        );

        advance(async, LiveRewindStoreBase.returnTimeout);

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(live.calls.last, 'reassertAutoPip');
        store.dispose();
      });
    });

    test('nearing the end of the recording starts the way back', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;
        vod.nativeDuration = vod.startAt + const Duration(seconds: 8);
        vod.position = vod.startAt + const Duration(seconds: 1);
        vod.nativeDuration = vod.startAt + const Duration(seconds: 10);

        vod.position = vod.startAt + const Duration(seconds: 3);
        expect(store.mode, RewindMode.rewound);

        vod.position = vod.startAt + const Duration(seconds: 5);
        expect(store.mode, RewindMode.returning);
        store.dispose();
      });
    });

    test('a length the player never updates is not trusted', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;
        vod.nativeDuration = vod.startAt + LiveRewindStoreBase.endGuard;

        for (var second = 1; second <= 30; second++) {
          advance(async, const Duration(seconds: 1));
          vod.position = vod.startAt + Duration(seconds: second);
        }
        expect(store.mode, RewindMode.rewound);

        store.skip(-LiveRewindStoreBase.rewindStep);
        store.skip(LiveRewindStoreBase.rewindStep);
        expect(store.mode, RewindMode.rewound);
        expect(vod.seeks.last, vod.startAt + const Duration(seconds: 30));
        store.dispose();
      });
    });

    test('a length that stopped growing is dropped after a while', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        final vod = vods.single;
        vod.nativeDuration = vod.startAt + const Duration(seconds: 12);
        vod.position = vod.startAt;
        vod.nativeDuration = vod.startAt + const Duration(seconds: 14);
        vod.position = vod.startAt + const Duration(seconds: 1);

        advance(async, LiveRewindStoreBase.nativeStale);
        vod.position = vod.startAt + const Duration(seconds: 9);

        expect(store.mode, RewindMode.rewound);
        store.dispose();
      });
    });

    test('the end of the recording goes back to live', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        vods.single.status = VodPlaybackStatus.ended;

        expect(store.mode, RewindMode.returning);
        store.dispose();
      });
    });

    test('leaving the screen drops to live at once', () {
      fakeAsync((async) {
        final store = rewoundStore(async);

        store.dropToLive();

        expect(store.mode, RewindMode.live);
        expect(vods.single.disposed, isTrue);
        expect(live.calls, [
          'suppress:false',
          'resumeAtLive',
          'reassertAutoPip',
        ]);
        store.dispose();
      });
    });

    test('a player that takes the live over drops without resuming it', () {
      fakeAsync((async) {
        final store = rewoundStore(async);

        store.dropToLive(resume: false);

        expect(store.mode, RewindMode.live);
        expect(live.calls, ['suppress:false', 'reassertAutoPip']);
        store.dispose();
      });
    });

    test('the sound chosen while rewound carries back to the live', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        vods.single
          ..toggleMute()
          ..volume = 0.5;

        store.returnToLive();
        liveBack(async);

        expect(live.volume, 0.5);
        expect(live.muted, isTrue);
        expect(live.calls, contains('toggleMute'));
        store.dispose();
      });
    });

    test('rewinding again after coming back', () {
      fakeAsync((async) {
        final store = rewoundStore(async);
        store.returnToLive();
        liveBack(async);

        store.rewind();
        async.flushMicrotasks();

        expect(vods, hasLength(2));
        expect(store.mode, RewindMode.entering);
        store.dispose();
      });
    });
  });

  test('dispose releases the recording and the live', () {
    fakeAsync((async) {
      final store = rewoundStore(async);

      store.dispose();

      expect(vods.single.disposed, isTrue);
      expect(live.calls, ['suppress:false']);
    });
  });
}
