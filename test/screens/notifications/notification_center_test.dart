import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/twitch_social_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/models/onsite_notification.dart';
import 'package:onset/screens/notifications/notification_center_screen.dart';
import 'package:onset/screens/notifications/stores/notification_center_store.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/settings/widgets/twitch_notification_settings.dart';
import 'package:onset/screens/whispers/whisper_kit.dart';
import 'package:onset/theme.dart';

import '../../fixtures/social_payloads.dart';
import '../../helpers/l10n.dart';

OnsiteNotification _n(String id, {bool read = false}) =>
    OnsiteNotification.fromJson(onsiteNotificationNode(id: id, isRead: read))!;

void main() {
  test('a processing placeholder is no notification thumbnail', () {
    final node = onsiteNotificationNode()
      ..['thumbnailURL'] =
          'https://vod-secure.twitch.tv/_404/404_processing_320x180.png';
    expect(OnsiteNotification.fromJson(node)?.thumbnailUrl, isNull);
    const real = 'https://static-cdn.jtvnw.net/cf_vods/d1/a/thumb0-320x180.jpg';
    node['thumbnailURL'] = real;
    expect(OnsiteNotification.fromJson(node)?.thumbnailUrl, real);
  });

  group('store', () {
    test('refreshes, pages without duplicates, and marks all read', () async {
      final cursors = <String?>[];
      final marked = <List<String>>[];
      final store = NotificationCenterStore(
        fetch: (cursor) async {
          cursors.add(cursor);
          return cursor == null
              ? OnsiteNotificationPage(
                  notifications: [_n('a'), _n('b', read: true)],
                  cursor: 'next',
                )
              : OnsiteNotificationPage(notifications: [_n('b'), _n('c')]);
        },
        markRead: (ids) async {
          marked.add(ids);
          return ViewerActionOutcome.done;
        },
      );

      await store.refresh();
      expect(store.unreadCount, 1);
      expect(store.hasMore, isTrue);

      await store.loadMore();
      expect(store.notifications.map((n) => n.id), ['a', 'b', 'c']);
      expect(store.hasMore, isFalse);
      expect(cursors, [null, 'next']);

      final ids = store.markAllReadLocally();
      expect(ids, ['a', 'c']);
      expect(store.unreadCount, 0);
      store.restoreUnread(ids);
      expect(store.unreadCount, 2);
      expect(marked, isEmpty);
      store.markAllReadLocally();
      expect(await store.sendRead(ids), ViewerActionOutcome.done);
      expect(marked, [
        ['a', 'c'],
      ]);
      expect(store.unreadCount, 0);
    });

    test(
      'pages that add nothing end the paging after three in a row',
      () async {
        var pages = 0;
        final store = NotificationCenterStore(
          fetch: (cursor) async {
            if (cursor == null) {
              return OnsiteNotificationPage(
                notifications: [_n('a')],
                cursor: 'c0',
              );
            }
            pages++;
            return OnsiteNotificationPage(
              notifications: [_n('a')],
              cursor: 'c$pages',
            );
          },
          markRead: (_) async => ViewerActionOutcome.done,
        );
        await store.refresh();
        await store.loadMore();
        expect(store.notifications.map((n) => n.id), ['a']);
        expect(store.hasMore, isFalse);
        expect(pages, NotificationCenterStoreBase.maxEmptyPages);
      },
    );

    test('a page of known notifications moves on to the next one', () async {
      final store = NotificationCenterStore(
        fetch: (cursor) async => switch (cursor) {
          null => OnsiteNotificationPage(
            notifications: [_n('a')],
            cursor: 'c0',
          ),
          'c0' => OnsiteNotificationPage(
            notifications: [_n('a')],
            cursor: 'c1',
          ),
          _ => OnsiteNotificationPage(notifications: [_n('b')], cursor: 'c2'),
        },
        markRead: (_) async => ViewerActionOutcome.done,
      );
      await store.refresh();
      await store.loadMore();
      expect(store.notifications.map((n) => n.id), ['a', 'b']);
      expect(store.hasMore, isTrue);
    });

    test('a page that points back to itself ends the paging', () async {
      final store = NotificationCenterStore(
        fetch: (cursor) async => OnsiteNotificationPage(
          notifications: [_n(cursor ?? 'a')],
          cursor: 'same',
        ),
        markRead: (_) async => ViewerActionOutcome.done,
      );
      await store.refresh();
      await store.loadMore();
      expect(store.hasMore, isFalse);
    });

    test('a refused mark keeps them unread; a failure says so', () async {
      final store = NotificationCenterStore(
        fetch: (_) async => null,
        markRead: (_) async => ViewerActionOutcome.failed,
      );
      await store.refresh();
      expect(store.failed, isTrue);
      expect(store.markAllReadLocally(), isEmpty);

      final unread = NotificationCenterStore(
        fetch: (_) async => OnsiteNotificationPage(notifications: [_n('a')]),
        markRead: (_) async => ViewerActionOutcome.integrityRefused,
      );
      await unread.refresh();
      final ids = unread.markAllReadLocally();
      expect(await unread.sendRead(ids), ViewerActionOutcome.integrityRefused);
      expect(unread.unreadCount, 1);
    });
  });

  testWidgets('the unread dot is the deep accent on the light theme', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: NotificationCenterRow(
          notification: _n('a'),
          when: '1h',
          colors: WhisperColors.light,
          tablet: false,
        ),
      ),
      locale: en,
      themeMode: ThemeMode.light,
    );
    final dot = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.constraints == BoxConstraints.tight(const Size(8, 8)),
    );
    expect(
      (tester.widget<Container>(dot).decoration! as BoxDecoration).color,
      OnsetColors.light.live,
    );
  });

  testWidgets('the screen lists notifications and marks them read on tap', (
    tester,
  ) async {
    final opened = <String>[];
    var marked = 0;
    final store = NotificationCenterStore(
      fetch: (_) async => OnsiteNotificationPage(notifications: [_n('a')]),
      markRead: (_) async {
        marked++;
        return ViewerActionOutcome.done;
      },
    );
    await pumpLocalized(
      tester,
      NotificationCenterScreen(
        store: store,
        onOpenChannel: opened.add,
        now: () => DateTime.utc(2026, 11, 8, 21),
      ),
      locale: en,
    );
    await tester.pumpAndSettle();

    expect(find.text('Twitch notifications'), findsOneWidget);
    expect(find.text('Friend is live: Morning run'), findsOneWidget);
    await tester.tap(find.text('Friend is live: Morning run'));
    expect(opened, ['friend']);

    await tester.tap(find.byKey(NotificationCenterScreen.markAllKey));
    await tester.pumpAndSettle();
    expect(find.text('1 notification marked as read.'), findsOneWidget);
    expect(find.byKey(NotificationCenterScreen.markAllKey), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(marked, 0);
    expect(find.byKey(NotificationCenterScreen.markAllKey), findsOneWidget);

    await tester.tap(find.byKey(NotificationCenterScreen.markAllKey));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(
      tester.element(find.byType(NotificationCenterRow)),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(marked, 1);
    expect(find.byKey(NotificationCenterScreen.markAllKey), findsNothing);
  });

  testWidgets('a short first page loads the next without a scroll', (
    tester,
  ) async {
    final cursors = <String?>[];
    final store = NotificationCenterStore(
      fetch: (cursor) async {
        cursors.add(cursor);
        return cursor == null
            ? OnsiteNotificationPage(notifications: [_n('a')], cursor: 'next')
            : OnsiteNotificationPage(notifications: [_n('b')]);
      },
      markRead: (_) async => ViewerActionOutcome.done,
    );
    await pumpLocalized(
      tester,
      NotificationCenterScreen(
        store: store,
        onOpenChannel: (_) {},
        now: () => DateTime.utc(2026, 11, 8, 21),
      ),
      locale: en,
    );
    await tester.pumpAndSettle();

    expect(cursors, [null, 'next']);
    expect(store.hasMore, isFalse);
    expect(find.byType(NotificationCenterRow), findsNWidgets(2));
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failure offers to try again', (tester) async {
    final store = NotificationCenterStore(
      fetch: (_) async => null,
      markRead: (_) async => ViewerActionOutcome.done,
    );
    await pumpLocalized(
      tester,
      NotificationCenterScreen(store: store, onOpenChannel: (_) {}),
      locale: en,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Couldn’t load your Twitch notifications.'),
      findsOneWidget,
    );
  });

  testWidgets('the entry hides without a Twitch web session', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(body: TwitchInboxEntry(onOpenChannel: (_) {})),
      locale: en,
    );
    expect(find.byKey(TwitchInboxEntry.tileKey), findsNothing);
  });

  testWidgets('settings show push and email per category', (tester) async {
    final edits = <int>[];
    final settings = Completer<List<NotificationCategorySetting>?>();
    await pumpLocalized(
      tester,
      Scaffold(
        body: ListView(
          children: [
            TwitchNotificationSettingsGroup(
              load: () => settings.future,
              onEdit: () => edits.add(1),
            ),
          ],
        ),
      ),
      locale: en,
    );
    settings.complete([
      const NotificationCategorySetting(
        category: 'live',
        platforms: {
          NotificationPlatform.push: true,
          NotificationPlatform.email: false,
        },
      ),
      const NotificationCategorySetting(
        category: 'vod_comment_reply',
        platforms: {NotificationPlatform.push: false},
      ),
      const NotificationCategorySetting(
        category: 'followeradd',
        platforms: {NotificationPlatform.email: true},
      ),
      const NotificationCategorySetting(
        category: 'livestream_reminder',
        platforms: {NotificationPlatform.push: true},
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Live channels'), findsOneWidget);
    expect(find.text('Push on · email off'), findsOneWidget);
    expect(find.byType(SettingsRow), findsNWidgets(3));
    expect(find.text('New followers'), findsOneWidget);
    expect(find.text('Push off · no email'), findsNothing);
    await tester.tap(find.byKey(TwitchNotificationSettingsGroup.editKey));
    expect(edits, [1]);
  });

  testWidgets('unreadable settings keep only the twitch.tv link', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: ListView(
          children: [
            TwitchNotificationSettingsGroup(
              load: () async => null,
              onEdit: () {},
            ),
          ],
        ),
      ),
      locale: en,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Couldn’t load your Twitch notification'),
      findsOneWidget,
    );
    expect(find.byKey(TwitchNotificationSettingsGroup.editKey), findsOneWidget);
  });
}
