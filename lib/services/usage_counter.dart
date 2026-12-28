import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsageCounter {
  UsageCounter({
    required TwitchApi api,
    required bool Function() enabled,
    DateTime Function()? now,
    Future<PackageInfo> Function()? info,
  }) : _api = api,
       _enabled = enabled,
       _now = now ?? DateTime.now,
       _info = info ?? PackageInfo.fromPlatform;

  static bool countsBuildsOf(String repo) => onsetRepoUrl.endsWith('/$repo');

  static const _lastDayKey = 'usage_last_day';
  static const _retryAfter = Duration(hours: 1);
  static final _countingSince = DateTime.utc(2026, 12, 27);

  final TwitchApi _api;
  final bool Function() _enabled;
  final DateTime Function() _now;
  final Future<PackageInfo> Function() _info;

  DateTime? _triedAt;

  Future<void> count() async {
    if (!_enabled()) return;
    final now = _now();
    final today = now.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final triedAt = _triedAt;
    if (triedAt != null && now.difference(triedAt).abs() < _retryAfter) return;
    _triedAt = now;

    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt(_lastDayKey);
      if (last != today) {
        final info = await _info();
        await _api.countDevice(
          os: Platform.isIOS ? 'ios' : 'android',
          version: info.version,
          gap: last == null
              ? (info.installTime?.isAfter(_countingSince) ?? false ? 0 : -1)
              : (today - last).clamp(1, 31),
        );
        await prefs.setInt(_lastDayKey, today);
      }
      _triedAt = null;
    } catch (e) {
      debugPrint('Device not counted: ${e.runtimeType}');
    }
  }
}
