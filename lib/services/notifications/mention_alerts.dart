import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/irc.dart';
import 'package:onset/services/notifications/activity_log.dart';
import 'package:onset/services/notifications/notice_ids.dart';
import 'package:onset/stores/whisper_store.dart';

/// A chat message that mentions the viewer.
typedef ChatMention = ({
  String messageId,
  String channelId,
  String channelLogin,
  String channelName,
  String fromName,
  String text,
});

/// The notice posted for a [ChatMention]: its [title] and [body] worded,
/// and who wrote where ([sender], [channelName]) for Activity to word it
/// again in the language on screen.
typedef MentionNotice = ({
  String messageId,
  String channelId,
  String channelLogin,
  String sender,
  String channelName,
  String title,
  String body,
});

/// At most one mention notice per channel in this window.
const kMentionThrottle = Duration(seconds: 30);

/// The message is cut beyond this many characters.
const kMentionMaxLength = 200;

/// The mention to notify in [message], or null: a live chat message (not
/// one of the recent messages loaded on joining) from someone else that
/// names the logged-in viewer ([ownLogin]), as the chat highlights it.
ChatMention? chatMentionOf(
  IRCMessage message, {
  required String? ownLogin,
  required String channelId,
  required String channelLogin,
  required String channelName,
}) {
  final text = message.message;
  if (ownLogin == null ||
      message.command != Command.privateMessage ||
      message.mention != true ||
      text == null ||
      message.tags['historical'] == '1' ||
      message.user?.toLowerCase() == ownLogin.toLowerCase()) {
    return null;
  }
  final from = message.tags['display-name'];
  return (
    messageId: message.tags['id'] ?? '${message.tags['tmi-sent-ts']}',
    channelId: channelId,
    channelLogin: channelLogin,
    channelName: channelName,
    fromName: from == null || from.isEmpty ? message.user ?? '' : from,
    text: text,
  );
}

/// The chat's hook: hands [message] to [alerts] when it mentions the
/// viewer and mention notices are [enabled]. Null when nothing was handed
/// over, else whether a notice was posted.
Future<bool?> alertChatMention(
  IRCMessage message, {
  required bool enabled,
  required String? ownLogin,
  required String channelId,
  required String channelLogin,
  required String channelName,
  required MentionAlerts alerts,
}) async {
  if (!enabled) return null;
  final mention = chatMentionOf(
    message,
    ownLogin: ownLogin,
    channelId: channelId,
    channelLogin: channelLogin,
    channelName: channelName,
  );
  if (mention == null) return null;
  return alerts.onMention(mention);
}

String _oneLine(String text, {int max = kMentionMaxLength}) {
  final line = whisperPreview(text);
  return line.length <= max ? line : '${line.substring(0, max)}…';
}

/// What a tapped mention notice does.
enum MentionTap {
  /// The channel is the page on screen (the app was in the background):
  /// the app comes back to the front, nothing more.
  bringToFront,

  /// The channel is open under pages that may close: back to it.
  backToChannel,

  /// The channel is open under a player or a conversation: nothing closes,
  /// an in-app notice says where the mention is.
  notice,

  /// The channel is in the mini player: it is restored.
  restoreMini,

  /// The channel is not open (closed meanwhile, the app killed): it opens.
  openChannel,
}

/// What a tapped mention notice for [login]'s chat does: whether its
/// channel is [open], and [shown] (its page on top), whether the pages
/// above it may close ([closable], see [mentionMayClose]), and the channel
/// in the mini player ([miniLogin]).
MentionTap mentionTapFor(
  String login, {
  required bool open,
  required bool shown,
  required bool closable,
  String? miniLogin,
}) {
  if (open) {
    if (shown) return MentionTap.bringToFront;
    return closable ? MentionTap.backToChannel : MentionTap.notice;
  }
  if (miniLogin?.toLowerCase() == login.toLowerCase()) {
    return MentionTap.restoreMini;
  }
  return MentionTap.openChannel;
}

/// The pages a mention may close to bring its channel back, by their
/// route names: settings, search, profiles and lists, which neither play
/// nor hold a conversation. Any other page (a channel, a VOD, a clip,
/// whispers, a dialog or a sheet, an unnamed page) is never closed.
const mentionClosablePages = {
  'Settings',
  'ReleaseNotes',
  'ChannelProfile',
  'ChannelVideos',
  'CategoryStreams',
  'TagStreams',
  '/search',
  '/followed-videos',
  '/continue-watching',
};

/// The route names of the settings' sub-pages start with this
/// (`settingsRouteName`: "Settings/general"): closable as Settings is.
const mentionClosableSettingsPrefix = 'Settings/';

/// Whether the pages named [namesAbove] (the routes above a channel) may
/// close for a mention: every one is in [mentionClosablePages], or is a
/// settings sub-page ([mentionClosableSettingsPrefix]).
bool mentionMayClose(Iterable<String?> namesAbove) => namesAbove.every(
  (name) =>
      mentionClosablePages.contains(name) ||
      (name?.startsWith(mentionClosableSettingsPrefix) ?? false),
);

/// The Activity entry of a mention notice posted [at].
ActivityEntry mentionEntry(MentionNotice notice, DateTime at) => ActivityEntry(
  id: 'mention:${notice.channelId}:${notice.messageId}',
  kind: ActivityKind.mention,
  title: notice.title,
  body: notice.body,
  login: notice.channelLogin,
  at: at,
  params: {'sender': notice.sender, 'channel': notice.channelName},
);

/// The notification id of a channel's mention notice: one per channel, a
/// new mention replaces the last. Kept apart from the go-live ids (a
/// channel's id) and the go-live summary and problem notices (0 and 1).
int mentionNoticeId(String channelId) {
  final id = stableNoticeId('mention:$channelId');
  return id == int.tryParse(channelId) ? id ^ 1 : id;
}

/// Tells the viewer about mentions in a chat they are connected to while
/// the app is not in front (in the background, or in picture-in-picture),
/// at most once per channel per [throttle].
class MentionAlerts {
  MentionAlerts({
    required this.post,
    required this.inFront,
    this.throttle = kMentionThrottle,
    DateTime Function()? now,
    AppLocalizations Function()? words,
  }) : _now = now ?? DateTime.now,
       _words = words ?? (() => L10n.current);

  /// Off until the app sets it up (and in tests).
  static MentionAlerts shared = MentionAlerts(
    post: (_) async {},
    inFront: () => true,
  );

  /// Shows the notice (and lists it); throws when it could not be shown.
  final Future<void> Function(MentionNotice notice) post;

  /// Whether the viewer has the app in front (no notice then).
  final bool Function() inFront;

  final Duration throttle;
  final DateTime Function() _now;

  /// The language the notice is worded in (the one on screen).
  final AppLocalizations Function() _words;

  final _lastByChannel = <String, DateTime>{};

  /// True when a notice was posted for [mention].
  Future<bool> onMention(ChatMention mention) async {
    if (inFront()) return false;
    final now = _now();
    final last = _lastByChannel[mention.channelId];
    if (last != null && now.difference(last) < throttle) return false;
    _lastByChannel[mention.channelId] = now;
    final from = _oneLine(mention.fromName, max: 25);
    final channel = _oneLine(mention.channelName, max: 25);
    try {
      await post((
        messageId: mention.messageId,
        channelId: mention.channelId,
        channelLogin: mention.channelLogin,
        sender: from,
        channelName: channel,
        title: _words().notifMentionTitle(sender: from, channel: channel),
        body: _oneLine(mention.text),
      ));
      return true;
    } catch (e) {
      debugPrint('Mention notice failed: $e');
      // Not shown: the next mention may try again.
      if (_lastByChannel[mention.channelId] == now) {
        _lastByChannel.remove(mention.channelId);
      }
      return false;
    }
  }
}

/// The app is in front: resumed. Picture-in-picture is inactive, the
/// background paused or hidden.
bool appInFront() =>
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

/// The mention notifications (Twitch's "Chat Mentions" category). The
/// plugin is set up by the go-live notices at launch.
abstract final class MentionNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();

  /// How they show, in [l]'s language.
  static NotificationDetails detailsFor(AppLocalizations l) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'chat_mentions',
          l.notifChannelMentions,
          channelDescription: l.notifChannelMentionsDescription,
          groupKey: 'onset.mentions',
          category: AndroidNotificationCategory.message,
        ),
        iOS: const DarwinNotificationDetails(threadIdentifier: 'chat_mentions'),
      );

  /// Whether notices can show (Android 13+ asks; the user may block them).
  static Future<bool> allowed() async {
    if (!Platform.isAndroid) return true;
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.areNotificationsEnabled() ??
        true;
  }

  /// Posts [notice] (worded already), its channel named in [l]'s language
  /// (the one on screen by default).
  static Future<void> show(MentionNotice notice, [AppLocalizations? l]) =>
      _plugin.show(
        id: mentionNoticeId(notice.channelId),
        title: notice.title,
        body: notice.body,
        notificationDetails: detailsFor(l ?? L10n.current),
        // Not a bare login (not a go-live notice): tapping brings the chat
        // back, opening its channel only when it is not open (mentionTapFor).
        payload: 'mention:${notice.channelLogin}',
      );
}
