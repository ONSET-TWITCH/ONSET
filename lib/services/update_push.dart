import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onset/constants.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/services/go_live/go_live_worker.dart';
import 'package:onset/services/notifications/notice_ids.dart';
import 'package:onset/services/notifications/notification_channels.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/services/telemetry.dart';
import 'package:shared_preferences/shared_preferences.dart';

String updateTopic(String repo) =>
    'updates-${repo.replaceAll(RegExp('[^A-Za-z0-9._~%-]'), '_')}';

StreamSubscription<RemoteMessage>? listenForUpdatePush(
  Future<void> Function() onUpdate,
) {
  if (!Platform.isAndroid || updateRepo.isEmpty || !Telemetry.enabled) {
    return null;
  }
  try {
    FirebaseMessaging.onBackgroundMessage(updatePushInBackground);
    unawaited(
      FirebaseMessaging.instance
          .subscribeToTopic(updateTopic(updateRepo))
          .catchError((Object e) => debugPrint('Update push off: $e')),
    );
    return FirebaseMessaging.onMessage.listen((message) async {
      if (!isUpdatePush(message.data)) return;
      try {
        await OnsetUpdater.forgetLastCheck();
      } catch (e) {
        debugPrint('Update push not applied: $e');
      }
      await onUpdate();
    });
  } catch (e) {
    debugPrint('Update push off: $e');
    return null;
  }
}

@pragma('vm:entry-point')
Future<void> updatePushInBackground(RemoteMessage message) async {
  if (!isUpdatePush(message.data)) return;
  try {
    await OnsetUpdater.forgetLastCheck();
  } catch (e) {
    debugPrint('Update push not applied: $e');
  }
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    if (!updateNoticeWanted(prefs.getString('settings'))) return;
    await _showUpdateNotice();
  } catch (e) {
    debugPrint('Update notice not shown: $e');
  }
}

bool isUpdatePush(Map<String, dynamic> data) =>
    int.tryParse('${data['build']}') != null;

@visibleForTesting
bool updateNoticeWanted(String? settingsJson) {
  try {
    final settings = jsonDecode(settingsJson ?? '{}');
    final notice = settings is Map ? settings['updateNotice'] : null;
    return notice != UpdateNotice.badge.name && notice != UpdateNotice.off.name;
  } on FormatException {
    return true;
  }
}

@visibleForTesting
NotificationDetails updateNoticeDetails(AppLocalizations l) =>
    NotificationDetails(
      android: AndroidNotificationDetails(
        'onset_updates',
        l.notifChannelUpdates,
        channelDescription: l.notifChannelUpdatesDescription,
      ),
    );

Future<void> _showUpdateNotice() async {
  final l = await useBackgroundLanguage(
    await SharedPreferences.getInstance(),
    PlatformDispatcher.instance.locales,
  );
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_go_live'),
    ),
  );
  final details = updateNoticeDetails(l);
  await createNotificationChannels([details]);
  await plugin.show(
    id: stableNoticeId('onset.update'),
    title: l.updatePushTitle,
    body: l.updatePushBody,
    notificationDetails: details,
  );
}
