import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedChannelLabels {
  SavedChannelLabels._(this._key);

  static final accepted = SavedChannelLabels._('accepted_content_warnings');
  static final hidden = SavedChannelLabels._('hidden_audience_labels');

  static const sessionOnly = '#';

  static const maxChannels = 500;

  static SharedPreferences? _prefs;

  final String _key;
  final _byChannel = <String, Set<String>>{};

  static void restore(SharedPreferences prefs) {
    _prefs = prefs;
    accepted._read(prefs);
    hidden._read(prefs);
  }

  @visibleForTesting
  static void reset() {
    _prefs = null;
    accepted._byChannel.clear();
    hidden._byChannel.clear();
  }

  void _read(SharedPreferences prefs) {
    try {
      final saved = jsonDecode(prefs.getString(_key) ?? '{}');
      if (saved is! Map) return;
      for (final MapEntry(:key, :value) in saved.entries) {
        if (key is String && value is List) {
          _byChannel[key] = value.whereType<String>().toSet();
        }
      }
    } catch (e) {
      debugPrint('Saved labels not read: ${e.runtimeType}');
    }
  }

  bool covers(String channelId, Iterable<String> labels) =>
      labels.isNotEmpty &&
      (_byChannel[channelId]?.containsAll(labels) ?? false);

  void add(String channelId, Iterable<String> labels) {
    if (channelId.isEmpty || labels.isEmpty) return;
    final known = _byChannel.remove(channelId) ?? {};
    _byChannel[channelId] = known..addAll(labels);
    while (_byChannel.length > maxChannels) {
      _byChannel.remove(_byChannel.keys.first);
    }
    final prefs = _prefs;
    if (prefs == null) return;
    final saved = {
      for (final MapEntry(:key, :value) in _byChannel.entries)
        key: [
          for (final label in value)
            if (!label.startsWith(sessionOnly)) label,
        ],
    }..removeWhere((_, labels) => labels.isEmpty);
    unawaited(
      prefs.setString(_key, jsonEncode(saved)).catchError((Object _) => false),
    );
  }
}
