import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/services/go_live/go_live_worker.dart';
import 'package:onset/services/notifications/mention_alerts.dart';
import 'package:onset/services/notifications/schedule_reminders.dart';

List<NotificationDetails> appNotificationDetails(AppLocalizations l) => [
  GoLiveNotifications.detailsFor(l),
  MentionNotifications.detailsFor(l),
  LocalReminderPlatform.detailsFor(l),
];

Future<void> createNotificationChannels(
  Iterable<NotificationDetails> notices,
) async {
  final android = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android == null) return;
  for (final notice in notices) {
    final details = notice.android;
    if (details == null) continue;
    try {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          details.channelId,
          details.channelName,
          description: details.channelDescription,
          importance: details.importance,
        ),
      );
    } catch (e) {
      debugPrint('Notification channel not created: $e');
    }
  }
}
