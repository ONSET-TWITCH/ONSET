import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/emotes.dart';
import 'package:onset/models/irc.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';

import '../../../../helpers/chat_store_harness.dart';

const _welcome = ':tmi.twitch.tv 001 justinfan :Welcome, GLHF!';

const _kappa = Emote(
  name: 'Kappa',
  zeroWidth: false,
  url: 'https://example.com/kappa.png',
  type: EmoteType.twitchGlobal,
);

void main() {
  late List<FakeSocket> sockets;
  late SettingsStore settings;

  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  setUp(() {
    sockets = [];
    settings = SettingsStore.fromJson({})
      ..showRecentMessages = false
      ..autoSyncChatDelay = false
      ..chatDelay = 0
      ..show7TVEmotes = false
      ..showBTTVEmotes = false;
  });

  List<String> lines(ChatStore store) => [
    for (final line in [...store.messages, ...store.messageBuffer])
      line.message ?? '',
  ];

  List<FakeSocket> irc() =>
      sockets.where((s) => s.uri.host == 'irc-ws.chat.twitch.tv').toList();

  ChatStore open(FakeAsync async) {
    final store = createTestChatStore(settings: settings, sockets: sockets);
    final assets = store.assetsStore;
    when(() => assets.sevenTvUserId).thenReturn(null);
    when(() => assets.bttvChannelId).thenReturn(null);
    async.flushMicrotasks();
    irc().last.receive(_welcome);
    async.elapse(const Duration(seconds: 1));
    return store;
  }

  void reconnect(FakeAsync async) {
    final before = irc().length;
    unawaited(irc().last.drop());
    async.flushMicrotasks();
    expect(irc(), hasLength(before + 1));
    irc().last.receive(_welcome);
    async.elapse(const Duration(seconds: 1));
  }

  void finish(ChatStore store, FakeAsync async) {
    store.dispose();
    async.elapse(const Duration(seconds: 30));
  }

  Future<void> fetch(ChatStore store, {bool capture = false}) =>
      store.assetsStore.assetsFuture(
        channelId: any(named: 'channelId'),
        headers: any(named: 'headers'),
        onEmoteError: capture
            ? captureAny(named: 'onEmoteError')
            : any(named: 'onEmoteError'),
        onBadgeError: any(named: 'onBadgeError'),
        showTwitchEmotes: any(named: 'showTwitchEmotes'),
        showTwitchBadges: any(named: 'showTwitchBadges'),
        show7TVEmotes: any(named: 'show7TVEmotes'),
        showBTTVEmotes: any(named: 'showBTTVEmotes'),
        showBTTVBadges: any(named: 'showBTTVBadges'),
        showFFZEmotes: any(named: 'showFFZEmotes'),
        showFFZBadges: any(named: 'showFFZBadges'),
      );

  int fetches(ChatStore store) => verify(() => fetch(store)).callCount;

  final l = L10n.english;
  final welcome = l.chatWelcome(name: 'Channel');
  final reconnected = l.chatReconnected(attempts: 1, seconds: 0);

  group('a reconnect', () {
    test('says it reconnected once, without a second welcome', () {
      fakeAsync((async) {
        final store = open(async);
        expect(lines(store), containsAllInOrder([l.chatConnecting, welcome]));

        reconnect(async);
        reconnect(async);

        expect(lines(store).where((line) => line == welcome), hasLength(1));
        expect(lines(store).where((line) => line == reconnected), hasLength(2));
        finish(store, async);
      });
    });

    test('keeps the emotes and badges already loaded', () {
      fakeAsync((async) {
        final store = open(async);
        when(
          () => store.assetsStore.emoteToObject,
        ).thenReturn({_kappa.name: _kappa});
        expect(fetches(store), 1);

        reconnect(async);

        verifyNever(() => fetch(store));
        finish(store, async);
      });
    });

    test('loads the emotes again when a channel fetch failed', () {
      fakeAsync((async) {
        final store = open(async);
        when(
          () => store.assetsStore.emoteToObject,
        ).thenReturn({_kappa.name: _kappa});
        final onEmoteError =
            verify(() => fetch(store, capture: true)).captured.single
                as List<Emote> Function(dynamic);
        onEmoteError(Exception('offline'));

        reconnect(async);
        expect(fetches(store), 1);

        reconnect(async);
        verifyNever(() => fetch(store));
        finish(store, async);
      });
    });

    test('loads the emotes again when none could be loaded', () {
      fakeAsync((async) {
        final store = open(async);
        expect(fetches(store), 1);

        reconnect(async);

        expect(fetches(store), 1);
        finish(store, async);
      });
    });
  });

  group('hide system messages', () {
    test('is off by default: the connection lines show', () {
      fakeAsync((async) {
        final store = open(async);
        reconnect(async);
        expect(
          lines(store),
          containsAllInOrder([l.chatConnecting, welcome, reconnected]),
        );
        finish(store, async);
      });
    });

    test('on, the connection lines stay out of chat', () {
      settings.hideChatSystemMessages = true;
      fakeAsync((async) {
        final store = open(async);
        unawaited(irc().last.drop());
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 1));
        unawaited(irc().last.drop());
        async.elapse(const Duration(seconds: 3));
        irc().last.receive(_welcome);
        async.elapse(const Duration(seconds: 1));

        expect(lines(store), isEmpty);
        expect(store.isConnected, isTrue);
        finish(store, async);
      });
    });

    test('on, the chat still says when it cannot reconnect', () {
      settings.hideChatSystemMessages = true;
      fakeAsync((async) {
        final store = open(async);
        for (var drop = 0; drop < 6; drop++) {
          unawaited(irc().last.drop());
          async.elapse(const Duration(seconds: 10));
        }

        expect(lines(store), [l.chatDisconnected]);
        finish(store, async);
      });
    });

    test('on, a system line of ONSET stays out of chat, others show', () {
      settings.hideChatSystemMessages = true;
      fakeAsync((async) {
        final store = open(async)
          ..addLocalNotice('Drops are on', system: true)
          ..addLocalNotice('A celebration');
        async.elapse(const Duration(seconds: 1));

        expect(lines(store), ['A celebration']);
        finish(store, async);
      });
    });

    test('off, a system line of ONSET shows', () {
      fakeAsync((async) {
        final store = open(async)..addLocalNotice('Drops are on', system: true);
        async.elapse(const Duration(seconds: 1));

        expect(lines(store), contains('Drops are on'));
        finish(store, async);
      });
    });

    test('on, a room mode notice from Twitch still shows', () {
      settings.hideChatSystemMessages = true;
      fakeAsync((async) {
        final store = open(async);
        irc().last.receive(
          '@msg-id=slow_on;room-id=12345 :tmi.twitch.tv NOTICE #channel '
          ':This room is now in slow mode.',
        );
        async.elapse(const Duration(seconds: 1));

        expect(
          [...store.messages, ...store.messageBuffer].map((m) => m.command),
          contains(Command.notice),
        );
        finish(store, async);
      });
    });
  });
}
