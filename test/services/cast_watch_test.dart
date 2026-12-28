import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/models/user.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/user_store.dart';
import 'package:onset/services/background_audio.dart';
import 'package:onset/services/cast_bridge.dart';
import 'package:onset/services/cast_watch.dart';
import 'package:onset/stores/cast_store.dart';

import '../helpers/fake_cast_bridge.dart';

class _MockSpadeService extends Mock implements TwitchSpadeService {}

class _MockAuthStore extends Mock implements AuthStore {}

class _MockUserStore extends Mock implements UserStore {}

class _MockTwitchApi extends Mock implements TwitchApi {}

StreamTwitch _live(String channel, {String id = 'b1'}) => StreamTwitch(
  channel,
  'login$channel',
  'Name$channel',
  '1',
  'Game',
  'Title',
  10,
  '2026-12-27T19:00:00Z',
  '',
  id: id,
);

CastMedia _media(StreamTwitch? stream) => CastMedia(
  url: 'https://a/b.m3u8',
  title: 'Live',
  live: stream != null,
  stream: stream,
);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('test/cast-audio');
  late _MockSpadeService spade;
  late _MockTwitchApi api;
  late FakeCastBridge bridge;
  late CastStore cast;
  late BackgroundAudio backgroundAudio;
  late List<MethodCall> audioCalls;
  late List<(String, String)> sent;
  late int chests;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    spade = _MockSpadeService();
    api = _MockTwitchApi();
    bridge = FakeCastBridge();
    cast = CastStore(bridge: bridge);
    audioCalls = [];
    sent = [];
    chests = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(audio, (
      call,
    ) async {
      audioCalls.add(call);
      return null;
    });
    backgroundAudio = BackgroundAudio(channel: audio, supported: true);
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
    ).thenAnswer((call) async {
      sent.add((
        call.namedArguments[#channelId] as String,
        call.namedArguments[#broadcastId] as String,
      ));
      return 204;
    });
    when(
      () => api.getStream(userLogin: any(named: 'userLogin'), quiet: true),
    ).thenAnswer((_) async => _live('100'));
  });

  tearDown(() {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(audio, null);
  });

  void watch(void Function(FakeAsync async) body) => fakeAsync((async) {
    final auth = _MockAuthStore();
    final user = _MockUserStore();
    when(() => auth.isLoggedIn).thenReturn(true);
    when(() => auth.user).thenReturn(user);
    when(
      () => user.details,
    ).thenReturn(const UserTwitch('200', 'viewer', 'Viewer', ''));
    final watch = CastWatch(
      cast: cast,
      twitchApi: api,
      spadeService: spade,
      authStore: auth,
      collectBonus: (_) =>
          () async => chests++,
      backgroundAudio: backgroundAudio,
    );
    bridge.pushStatus(
      const CastStatus(CastConnection.connected, deviceName: 'TV'),
    );
    body(async);
    watch.dispose();
  });

  void castNow(FakeAsync async, StreamTwitch? stream) {
    unawaited(cast.castHere(_media(stream)));
    async.elapse(const Duration(seconds: 1));
  }

  test('a live on the TV counts every minute, and its chests too', () {
    watch((async) {
      castNow(async, _live('100'));
      async.elapse(const Duration(minutes: 3));
      expect(sent, List.filled(4, ('100', 'b1')));
      expect(chests, 4);
    });
  });

  test('a video on the TV counts nothing', () {
    watch((async) {
      castNow(async, null);
      async.elapse(const Duration(minutes: 3));
      expect(sent, isEmpty);
    });
  });

  test('stopping, or casting another live, ends the first count', () {
    watch((async) {
      castNow(async, _live('100'));
      castNow(async, _live('101', id: 'b2'));
      sent.clear();
      async.elapse(const Duration(minutes: 2));
      expect(sent, List.filled(2, ('101', 'b2')));

      unawaited(cast.stopCasting());
      async.flushMicrotasks();
      sent.clear();
      async.elapse(const Duration(minutes: 3));
      expect(sent, isEmpty);
    });
  });

  test('a new broadcast is followed, a network cut changes nothing, an ended '
      'live stops', () {
    watch((async) {
      castNow(async, _live('100'));
      when(
        () => api.getStream(userLogin: any(named: 'userLogin'), quiet: true),
      ).thenAnswer((_) async => _live('100', id: 'b2'));
      async.elapse(CastWatch.refreshInterval + const Duration(minutes: 1));
      expect(sent.last, ('100', 'b2'));

      when(
        () => api.getStream(userLogin: any(named: 'userLogin'), quiet: true),
      ).thenThrow(const NetworkException('cut'));
      async.elapse(CastWatch.refreshInterval);
      sent.clear();
      async.elapse(const Duration(minutes: 1));
      expect(sent, [('100', 'b2')]);

      when(
        () => api.getStream(userLogin: any(named: 'userLogin'), quiet: true),
      ).thenThrow(const NotFoundException('offline'));
      async.elapse(CastWatch.refreshInterval);
      sent.clear();
      async.elapse(const Duration(minutes: 5));
      expect(sent, isEmpty);
      expect(cast.casting, isNull);
    });
  });

  test(
    'leaving the app while casting keeps it running, with a way to stop',
    () {
      watch((async) {
        castNow(async, _live('100'));
        expect(audioCalls, isEmpty);

        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        async.flushMicrotasks();
        expect(audioCalls.single.method, 'show');
        expect((audioCalls.single.arguments as Map)['title'], 'Name100');

        unawaited(
          binding.defaultBinaryMessenger.handlePlatformMessage(
            audio.name,
            audio.codec.encodeMethodCall(
              const MethodCall('command', {'action': 'stop'}),
            ),
            (_) {},
          ),
        );
        async.flushMicrotasks();
        expect(bridge.disconnects, 1);
        expect(audioCalls.last.method, 'hide');
      });
    },
  );

  test('pausing the TV from the notification stops the count until it '
      'plays', () {
    watch((async) {
      castNow(async, _live('100'));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      async.flushMicrotasks();
      expect((audioCalls.last.arguments as Map)['keepAwake'], isTrue);

      void press(String action) {
        unawaited(
          binding.defaultBinaryMessenger.handlePlatformMessage(
            audio.name,
            audio.codec.encodeMethodCall(
              MethodCall('command', {'action': action}),
            ),
            (_) {},
          ),
        );
        async.flushMicrotasks();
      }

      press('pause');
      expect(bridge.commands, ['pause']);
      expect((audioCalls.last.arguments as Map)['playing'], isFalse);
      sent.clear();
      async.elapse(const Duration(minutes: 3));
      expect(sent, isEmpty);

      press('play');
      expect(bridge.commands, ['pause', 'play']);
      expect((audioCalls.last.arguments as Map)['playing'], isTrue);
      async.elapse(const Duration(minutes: 2));
      expect(sent, isNotEmpty);
      expect(bridge.disconnects, 0);
    });
  });

  test('casting another live drops the notification of the first', () {
    watch((async) {
      castNow(async, _live('100'));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      async.flushMicrotasks();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      castNow(async, _live('101'));
      expect(audioCalls.last.method, 'hide');
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      async.flushMicrotasks();
      expect((audioCalls.last.arguments as Map)['title'], 'Name101');
    });
  });

  test('a player already playing in the notification keeps it', () {
    watch((async) {
      castNow(async, _live('100'));
      unawaited(
        backgroundAudio.show(
          owner: Object(),
          title: 'Other',
          subtitle: '',
          playing: true,
          onCommand: (_) {},
        ),
      );
      async.flushMicrotasks();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      async.flushMicrotasks();
      expect(audioCalls, hasLength(1));
    });
  });

  test('nothing is shown when nothing is on the TV', () {
    watch((async) {
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      async.flushMicrotasks();
      expect(audioCalls, isEmpty);
    });
  });
}
