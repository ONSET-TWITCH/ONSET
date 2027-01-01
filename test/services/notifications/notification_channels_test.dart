import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/services/go_live/go_live_worker.dart';
import 'package:onset/services/notifications/notification_channels.dart';
import 'package:onset/services/update_push.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final english = lookupAppLocalizations(const Locale('en'));
  final french = lookupAppLocalizations(const Locale('fr'));

  test('a notice creates its missing channel by itself', () {
    for (final details in [
      ...appNotificationDetails(english),
      GoLiveNotifications.detailsForNotice(english),
      GoLiveNotifications.summaryDetails(english),
      updateNoticeDetails(english),
    ]) {
      expect(
        details.android!.channelAction,
        AndroidNotificationChannelAction.createIfNotExists,
        reason: details.android!.channelId,
      );
    }
  });

  test('every channel is created, named in the language on screen', () async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final created = <String, String>{};
    var failing = false;
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'createNotificationChannel') return null;
      final arguments = call.arguments as Map;
      if (failing && arguments['id'] == 'go_live') {
        throw PlatformException(code: 'no');
      }
      created['${arguments['id']}'] = '${arguments['name']}';
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await createNotificationChannels([
      ...appNotificationDetails(french),
      updateNoticeDetails(french),
    ]);
    expect(created, {
      'go_live': 'Lives des chaînes suivies',
      'chat_mentions': 'Mentions dans le chat',
      'schedule_reminders': 'Rappels de lives',
      'onset_updates': french.notifChannelUpdates,
    });

    created.clear();
    failing = true;
    await createNotificationChannels(appNotificationDetails(english));
    expect(created.keys, ['chat_mentions', 'schedule_reminders']);
  });
}
