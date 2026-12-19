import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/irc.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';

import '../../../../helpers/chat_store_harness.dart';

const _privmsg =
    '@badge-info=;badges=;color=#00FF00;display-name=Viewer;emotes=;'
    'id=msg-1;room-id=12345;tmi-sent-ts=1;user-id=55555 '
    ':viewer!viewer@viewer.tmi.twitch.tv PRIVMSG #channel :the answer';

const _clearmsg =
    '@login=viewer;room-id=12345;target-msg-id=msg-1;tmi-sent-ts=2 '
    ':tmi.twitch.tv CLEARMSG #channel :the answer';

void main() {
  late List<FakeSocket> sockets;
  late SettingsStore settings;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  ChatStore createStore() =>
      createTestChatStore(settings: settings, sockets: sockets);

  setUp(() {
    sockets = [];
    settings = SettingsStore.fromJson({})
      ..showVideo = true
      ..autoSyncChatDelay = false
      ..chatDelay = 3;
  });

  Iterable<IRCMessage> chatLines(ChatStore store) => [
    ...store.messages,
    ...store.messageBuffer,
  ].where((m) => m.tags['id'] == 'msg-1');

  test('held chat survives the connection dropping', () {
    fakeAsync((async) {
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;

      irc.receive(_privmsg);
      async.elapse(const Duration(seconds: 1));
      unawaited(irc.drop());
      async.elapse(const Duration(seconds: 1));
      store.addMessages();
      expect(chatLines(store), isEmpty, reason: 'still held');

      async.elapse(const Duration(seconds: 2));
      store.addMessages();
      expect(chatLines(store), hasLength(1));
      expect(chatLines(store).single.message, 'the answer');

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });

  test('a held deletion still deletes after the connection drops', () {
    fakeAsync((async) {
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;
      irc.receive(_privmsg);
      async.elapse(const Duration(seconds: 4));
      store.addMessages();
      expect(chatLines(store).single.command, Command.privateMessage);

      irc.receive(_clearmsg);
      async.elapse(const Duration(seconds: 1));
      unawaited(irc.drop());
      async.elapse(const Duration(seconds: 3));
      store.addMessages();

      expect(chatLines(store).single.command, Command.clearMessage);

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });

  test('a synced delay of 300 ms plus a 0.5 s margin holds chat 800 ms', () {
    fakeAsync((async) {
      settings
        ..autoSyncChatDelay = true
        ..syncedChatDelay = 0.3
        ..chatDelayMargin = 0.5;
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;

      irc.receive(_privmsg);
      async.elapse(const Duration(milliseconds: 790));
      store.addMessages();
      expect(chatLines(store), isEmpty, reason: 'still held at 790 ms');

      async.elapse(const Duration(milliseconds: 10));
      store.addMessages();
      expect(chatLines(store), hasLength(1));

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });

  for (final (name, configure) in [
    ('a manual delay', (SettingsStore s) => s),
    (
      'an auto-synced delay',
      (SettingsStore s) => s
        ..autoSyncChatDelay = true
        ..syncedChatDelay = 2,
    ),
  ]) {
    test('with $name active at connect, chat shows on its own', () {
      fakeAsync((async) {
        configure(settings);
        final store = createStore();
        async.flushMicrotasks();
        final irc = sockets.single;

        irc.receive(
          ':tmi.twitch.tv 001 justinfan888 :Welcome, GLHF!\r\n'
          ':justinfan888!justinfan888@justinfan888.tmi.twitch.tv JOIN #channel',
        );
        irc.receive(_privmsg);
        async.elapse(const Duration(seconds: 1));
        expect(chatLines(store), isEmpty, reason: 'still held');

        async.elapse(const Duration(seconds: 4));
        expect(
          store.messages.where((m) => m.tags['id'] == 'msg-1'),
          hasLength(1),
        );

        store.dispose();
        async.elapse(const Duration(seconds: 30));
      });
    });
  }

  test('with a delay active at connect, the welcome shows at once and the '
      'countdown stays below it', () {
    fakeAsync((async) {
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;

      irc.receive(':tmi.twitch.tv 001 justinfan888 :Welcome, GLHF!');
      irc.receive(_privmsg);
      async.elapse(const Duration(seconds: 1));
      final l = L10n.english;
      expect(
        store.messages.map((m) => m.message),
        containsAllInOrder([
          l.chatWelcome(name: 'Channel'),
          l.chatSyncIn(seconds: 2),
        ]),
      );
      expect(chatLines(store), isEmpty, reason: 'still held');

      async.elapse(const Duration(seconds: 3));
      expect(
        store.messages.where((m) => m.tags['id'] == 'msg-1'),
        hasLength(1),
      );

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });

  test('bypass lines leave a shared frame, held lines stay held', () {
    final split = ChatStoreBase.splitDelayedIrc(
      'PING :tmi.twitch.tv\r\n$_privmsg\r\n:tmi.twitch.tv RECONNECT\r\n',
    );

    expect(split.now, 'PING :tmi.twitch.tv\r\n:tmi.twitch.tv RECONNECT');
    expect(split.held, _privmsg);
  });

  test('a message sharing a frame with a ping still shows', () {
    fakeAsync((async) {
      settings.showVideo = false;
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;

      irc.receive('PING :tmi.twitch.tv\r\n$_privmsg');
      async.flushMicrotasks();

      expect(irc.sent, contains('PONG :tmi.twitch.tv'));
      expect(chatLines(store), hasLength(1));

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });

  test('a ping is answered at once while chat is held', () {
    fakeAsync((async) {
      final store = createStore();
      async.flushMicrotasks();
      final irc = sockets.single;
      irc.sent.clear();

      irc.receive('PING :tmi.twitch.tv');
      async.flushMicrotasks();

      expect(irc.sent, contains('PONG :tmi.twitch.tv'));

      store.dispose();
      async.elapse(const Duration(seconds: 30));
    });
  });
}
