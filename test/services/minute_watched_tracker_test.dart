import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show Observable, runInAction;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/models/user.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/user_store.dart';
import 'package:onset/services/minute_watched_tracker.dart';

class _MockSpadeService extends Mock implements TwitchSpadeService {}

class _MockAuthStore extends Mock implements AuthStore {}

class _MockUserStore extends Mock implements UserStore {}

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
        deviceId: any(named: 'deviceId'),
        game: any(named: 'game'),
        gameId: any(named: 'gameId'),
      ),
    ).thenAnswer((_) {
      callCount++;
      return Future<int?>.value(204);
    });
  });

  MinuteWatchedTracker buildTracker({
    String Function()? viewerLogin,
    String Function()? viewerUserId,
    String Function()? broadcastId,
    String deviceId = 'device-xyz',
    void Function(int? status)? onResult,
  }) => MinuteWatchedTracker(
    spadeService: spade,
    deviceId: deviceId,
    channelId: '100',
    channelLogin: 'streamer',
    viewerLogin: viewerLogin ?? () => 'viewer',
    viewerUserId: viewerUserId ?? () => '200',
    broadcastId: broadcastId ?? () => 'bcast-1',
    onResult: onResult,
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

  test('forwards the persistent device id on every send', () {
    final tracker = buildTracker(deviceId: 'stable-device-1');
    tracker.start();
    verify(
      () => spade.sendMinuteWatched(
        channelId: any(named: 'channelId'),
        broadcastId: any(named: 'broadcastId'),
        channelLogin: any(named: 'channelLogin'),
        viewerLogin: any(named: 'viewerLogin'),
        viewerUserId: any(named: 'viewerUserId'),
        playSessionId: any(named: 'playSessionId'),
        deviceId: 'stable-device-1',
        game: any(named: 'game'),
        gameId: any(named: 'gameId'),
      ),
    ).called(1);
    tracker.dispose();
  });

  test('two trackers share the device id while play session ids differ', () {
    final playSessionIds = <String>[];
    final deviceIds = <String>[];
    when(
      () => spade.sendMinuteWatched(
        channelId: any(named: 'channelId'),
        broadcastId: any(named: 'broadcastId'),
        channelLogin: any(named: 'channelLogin'),
        viewerLogin: any(named: 'viewerLogin'),
        viewerUserId: any(named: 'viewerUserId'),
        playSessionId: any(named: 'playSessionId'),
        deviceId: any(named: 'deviceId'),
        game: any(named: 'game'),
        gameId: any(named: 'gameId'),
      ),
    ).thenAnswer((invocation) {
      playSessionIds.add(invocation.namedArguments[#playSessionId] as String);
      deviceIds.add(invocation.namedArguments[#deviceId] as String);
      return Future<int?>.value(204);
    });

    buildTracker(deviceId: 'shared-device').start();
    buildTracker(deviceId: 'shared-device').start();

    expect(deviceIds, ['shared-device', 'shared-device']);
    expect(playSessionIds.toSet().length, 2);
  });

  test('reports the spade status through onResult', () async {
    final statuses = <int?>[];
    final tracker = buildTracker(onResult: statuses.add);
    tracker.start();
    await Future<void>.delayed(Duration.zero);
    expect(statuses, [204]);
    tracker.dispose();
  });

  test('does not report through onResult after dispose', () async {
    final statuses = <int?>[];
    final completer = Completer<int?>();
    when(
      () => spade.sendMinuteWatched(
        channelId: any(named: 'channelId'),
        broadcastId: any(named: 'broadcastId'),
        channelLogin: any(named: 'channelLogin'),
        viewerLogin: any(named: 'viewerLogin'),
        viewerUserId: any(named: 'viewerUserId'),
        playSessionId: any(named: 'playSessionId'),
        deviceId: any(named: 'deviceId'),
        game: any(named: 'game'),
        gameId: any(named: 'gameId'),
      ),
    ).thenAnswer((_) => completer.future);

    final tracker = buildTracker(onResult: statuses.add);
    tracker.start();
    tracker.dispose();
    completer.complete(204);
    await Future<void>.delayed(Duration.zero);
    expect(statuses, isEmpty);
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

  test('watch time is one event a minute, only while a stream is watched', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({'spade_device_id': 'device'});
    final auth = _MockAuthStore();
    final user = _MockUserStore();
    when(() => auth.isLoggedIn).thenReturn(true);
    when(() => auth.user).thenReturn(user);
    when(
      () => user.details,
    ).thenReturn(const UserTwitch('200', 'viewer', 'Viewer', ''));
    const live = StreamTwitch('9', 's', 'S', '1', 'Game', 'Title', 1, '', '');
    final stream = Observable<StreamTwitch?>(live);
    void watch(StreamTwitch? value) => runInAction(() => stream.value = value);

    fakeAsync((async) {
      final watchTime = WatchTime(
        spadeService: spade,
        authStore: auth,
        channelId: '100',
        channelLogin: 'streamer',
        stream: () => stream.value,
      );
      async.flushMicrotasks();
      expect(callCount, 1);
      async.elapse(const Duration(minutes: 1));
      expect(callCount, 2);

      watch(null);
      async.elapse(const Duration(minutes: 3));
      expect(callCount, 2);

      watch(live);
      expect(callCount, 3);
      async.elapse(const Duration(minutes: 1));
      expect(callCount, 4);

      watchTime.dispose();
      async.elapse(const Duration(minutes: 3));
      expect(callCount, 4);
    });
  });

  test('asks for the missing stream once a minute, signed in only', () {
    final auth = _MockAuthStore();
    var signedIn = true;
    when(() => auth.isLoggedIn).thenAnswer((_) => signedIn);
    when(() => auth.user).thenReturn(_MockUserStore());
    const live = StreamTwitch('9', 's', 'S', '1', 'Game', 'Title', 1, '', '');
    final stream = Observable<StreamTwitch?>(null);
    var asked = 0;

    fakeAsync((async) {
      final watchTime = WatchTime(
        spadeService: _MockSpadeService(),
        authStore: auth,
        channelId: '100',
        channelLogin: 'streamer',
        stream: () => stream.value,
        refreshStream: () => asked++,
      );
      async.flushMicrotasks();
      expect(asked, 0);
      async.elapse(const Duration(minutes: 2));
      expect(asked, 2);

      signedIn = false;
      async.elapse(const Duration(minutes: 2));
      expect(asked, 2);

      signedIn = true;
      runInAction(() => stream.value = live);
      async.elapse(const Duration(minutes: 2));
      expect(asked, 2);

      runInAction(() => stream.value = null);
      async.elapse(const Duration(minutes: 1));
      expect(asked, 3);

      watchTime.dispose();
      async.elapse(const Duration(minutes: 2));
      expect(asked, 3);
    });
  });
}
