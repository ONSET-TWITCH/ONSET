import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/services/minute_watched_tracker.dart';

class _MockSpadeService extends Mock implements TwitchSpadeService {}

void main() {
  late _MockSpadeService spade;
  late int callCount;

  setUp(() {
    spade = _MockSpadeService();
    callCount = 0;
    when(
      () => spade.sendMinuteWatched(
        channelId: any(named: 'channelId'),
        broadcastId: any(named: 'broadcastId'),
        channelLogin: any(named: 'channelLogin'),
        viewerLogin: any(named: 'viewerLogin'),
        viewerUserId: any(named: 'viewerUserId'),
        playSessionId: any(named: 'playSessionId'),
        game: any(named: 'game'),
        gameId: any(named: 'gameId'),
      ),
    ).thenAnswer((_) {
      callCount++;
      return Future<void>.value();
    });
  });

  MinuteWatchedTracker buildTracker({
    String Function()? viewerLogin,
    String Function()? viewerUserId,
    String Function()? broadcastId,
  }) =>
      MinuteWatchedTracker(
        spadeService: spade,
        channelId: '100',
        channelLogin: 'streamer',
        viewerLogin: viewerLogin ?? () => 'viewer',
        viewerUserId: viewerUserId ?? () => '200',
        broadcastId: broadcastId ?? () => 'bcast-1',
      );

  test('start sends an event immediately', () {
    final tracker = buildTracker();
    tracker.start();
    expect(callCount, 1);
    tracker.dispose();
  });

  test('start is idempotent', () {
    final tracker = buildTracker();
    tracker.start();
    tracker.start();
    expect(callCount, 1);
    tracker.dispose();
  });

  test('stop cancels the periodic timer', () {
    final tracker = buildTracker();
    tracker.start();
    tracker.stop();
    tracker.start();
    expect(callCount, 2);
    tracker.dispose();
  });

  test('dispose prevents further events', () {
    final tracker = buildTracker();
    tracker.dispose();
    tracker.start();
    expect(callCount, 0);
  });

  test('skips event when viewer login is empty', () {
    final tracker = buildTracker(viewerLogin: () => '');
    tracker.start();
    expect(callCount, 0);
    tracker.dispose();
  });

  test('skips event when viewer user id is empty', () {
    final tracker = buildTracker(viewerUserId: () => '');
    tracker.start();
    expect(callCount, 0);
    tracker.dispose();
  });

  test('periodic timer fires after 60 seconds', () {
    fakeAsync((async) {
      final tracker = buildTracker();
      tracker.start();
      expect(callCount, 1);
      async.elapse(const Duration(seconds: 60));
      expect(callCount, 2);
      async.elapse(const Duration(seconds: 60));
      expect(callCount, 3);
      tracker.dispose();
    });
  });
}
