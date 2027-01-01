import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PlayerSwitchReason { refused, noPlayer, playback, connection, manual }

@immutable
class PlayerSwitch {
  const PlayerSwitch({
    required this.at,
    required this.channel,
    required this.reason,
    this.detail = '',
  });

  static PlayerSwitch? fromJson(Object? json) {
    if (json is! Map) return null;
    final {'at': at, 'channel': channel, 'reason': reason} = {
      'at': json['at'],
      'channel': json['channel'],
      'reason': PlayerSwitchReason.values.asNameMap()[json['reason']],
    };
    if (at is! int || channel is! String || reason is! PlayerSwitchReason) {
      return null;
    }
    final detail = json['detail'];
    return PlayerSwitch(
      at: DateTime.fromMillisecondsSinceEpoch(at),
      channel: channel,
      reason: reason,
      detail: detail is String ? detail : '',
    );
  }

  final DateTime at;
  final String channel;
  final PlayerSwitchReason reason;
  final String detail;

  Map<String, Object> toJson() => {
    'at': at.millisecondsSinceEpoch,
    'channel': channel,
    'reason': reason.name,
    if (detail.isNotEmpty) 'detail': detail,
  };
}

abstract final class PlayerSwitchLog {
  static const _key = 'player_switches';
  static const maxEntries = 30;

  static Future<List<PlayerSwitch>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(prefs.getString(_key) ?? '[]');
      return [
        if (saved is List)
          for (final entry in saved) ?PlayerSwitch.fromJson(entry),
      ];
    } catch (e) {
      debugPrint('Player switches unreadable: ${e.runtimeType}');
      return const [];
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> add(PlayerSwitch entry) async {
    try {
      final entries = [entry, ...await read()].take(maxEntries);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode([for (final entry in entries) entry.toJson()]),
      );
    } catch (e) {
      debugPrint('Player switch not kept: ${e.runtimeType}');
    }
  }
}
