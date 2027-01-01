import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:onset/apis/onset_update_service.dart';
import 'package:onset/constants.dart';
import 'package:onset/models/onset_release.dart';
import 'package:onset/services/onset_installer.dart';
import 'package:onset/services/onset_patcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What an update check found.
sealed class UpdateCheck {
  const UpdateCheck();
}

/// A newer build than the installed one.
final class UpdateAvailable extends UpdateCheck {
  final OnsetRelease release;
  final int currentBuild;

  const UpdateAvailable(this.release, this.currentBuild);
}

/// The installed build is the latest one.
final class UpToDate extends UpdateCheck {
  const UpToDate();
}

final class PatchReady extends UpdateCheck {
  const PatchReady();
}

/// Nothing was asked: updates are off, checked recently, or postponed.
final class UpdateCheckSkipped extends UpdateCheck {
  const UpdateCheckSkipped();
}

/// GitHub could not be read, or holds no complete ONSET build.
final class UpdateCheckFailed extends UpdateCheck {
  const UpdateCheckFailed();
}

/// Android could not install the update.
class UpdateInstallException implements Exception {
  const UpdateInstallException();
}

/// Finds newer ONSET builds and installs them.
///
/// Only Android builds made by the update workflow (which bakes in
/// `UPDATE_REPO`) are enabled: anywhere else no request is ever made. A build
/// made while the repository is private also carries `UPDATE_TOKEN`; one made
/// while it is public has none and reads the public releases anonymously.
class OnsetUpdater {
  static const checkInterval = Duration(hours: 6);
  static const postponeFor = Duration(hours: 24);

  static const _lastCheckKey = 'onset_update_last_check';
  static const _postponedBuildKey = 'onset_update_postponed_build';
  static const _postponedAtKey = 'onset_update_postponed_at';

  final bool enabled;
  final OnsetUpdateService _service;
  final OnsetInstaller _installer;
  final OnsetPatcher _patcher;
  final int _runningPatch;
  final Future<int> Function() _currentBuild;
  final DateTime Function() _now;
  var _checked = false;
  Future<UpdateCheck>? _patching;

  OnsetUpdater({
    String token = updateToken,
    String repo = updateRepo,
    bool? isAndroid,
    OnsetUpdateService? service,
    OnsetInstaller installer = const OnsetInstaller(),
    OnsetPatcher patcher = const OnsetPatcher(),
    int runningPatch = patchNumber,
    Future<int> Function()? currentBuild,
    DateTime Function()? now,
  }) : enabled = (isAndroid ?? Platform.isAndroid) && repo.isNotEmpty,
       _service = service ?? OnsetUpdateService(token: token, repo: repo),
       _installer = installer,
       _patcher = patcher,
       _runningPatch = runningPatch,
       _currentBuild = currentBuild ?? _installedBuild,
       _now = now ?? DateTime.now;

  static Future<int> _installedBuild() async =>
      int.tryParse((await PackageInfo.fromPlatform()).buildNumber) ?? 0;

  /// The build number of the installed app.
  Future<int> currentBuild() => _currentBuild();

  /// Looks for a newer build. Unless [force]d, asks GitHub at most every
  /// [checkInterval] after finding the installed build up to date, and keeps
  /// a build the viewer postponed quiet for [postponeFor] (unless
  /// [ignorePostponed]).
  Future<UpdateCheck> check({
    bool force = false,
    bool ignorePostponed = false,
  }) async {
    if (!enabled) return const UpdateCheckSkipped();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final now = _now();

    final firstOfPatch = _runningPatch > 0 && !_checked;
    _checked = true;
    if (!force && !firstOfPatch) {
      final last = prefs.getInt(_lastCheckKey);
      if (last != null && _since(last, now) < checkInterval) {
        return const UpdateCheckSkipped();
      }
    }

    final OnsetRelease? release;
    try {
      release = await _service.latest();
    } on UpdateNotVisibleException {
      // A tokenless build cannot see a private repository's releases: there
      // is nothing to offer, and asking again at every resume would only
      // spend the anonymous rate limit.
      await prefs.setInt(_lastCheckKey, now.millisecondsSinceEpoch);
      return const UpToDate();
    } on UpdateRateLimitedException {
      // GitHub's anonymous limit is per address: retrying at every resume
      // would only keep it spent. Wait the usual interval instead.
      await prefs.setInt(_lastCheckKey, now.millisecondsSinceEpoch);
      return const UpdateCheckFailed();
    }
    if (release == null) return const UpdateCheckFailed();

    final current = await _currentBuild();
    if (release.build <= current) {
      final UpdateCheck patched;
      try {
        patched = release.build == current
            ? await (_patching ??= _patch(
                release.patch,
              ).whenComplete(() => _patching = null))
            : const UpToDate();
      } on UpdateDownloadException {
        return const UpdateCheckFailed();
      }
      // Only an up-to-date answer quiets the next checks: a newer build that
      // was not installed (the process can die while Android's "install
      // unknown apps" page is open) is offered again at the next start.
      await prefs.setInt(_lastCheckKey, now.millisecondsSinceEpoch);
      return patched;
    }

    if (!force &&
        !ignorePostponed &&
        prefs.getInt(_postponedBuildKey) == release.build) {
      final postponedAt = prefs.getInt(_postponedAtKey);
      if (postponedAt != null && _since(postponedAt, now) < postponeFor) {
        return const UpdateCheckSkipped();
      }
    }
    return UpdateAvailable(release, current);
  }

  Future<UpdateCheck> _patch(OnsetPatch? wanted) async {
    final state = await _patcher.state();
    if (state == null) return const UpToDate();
    try {
      if (wanted == null || wanted.number <= state.rejected) {
        if (state.ready > 0) await _patcher.clear();
        return const UpToDate();
      }
      if (wanted.number != state.ready) {
        final file = await _service.downloadPatch(wanted);
        await _patcher.install(file.path, wanted.number);
      }
    } on PlatformException catch (e) {
      debugPrint('Patch refused: ${e.code}');
      return const UpdateCheckFailed();
    }
    return wanted.number == _runningPatch
        ? const UpToDate()
        : const PatchReady();
  }

  /// Deletes downloaded APKs that are already installed (or older), so an
  /// applied update does not keep its tens of megabytes in the cache. Runs in
  /// every build: one installed by hand over a downloaded update has it too.
  Future<void> removeInstalledDownloads() async {
    try {
      await _service.removeDownloadsUpTo(await _currentBuild());
    } catch (e) {
      debugPrint('Update cleanup failed: ${e.runtimeType}');
    }
  }

  static Future<void> forgetLastCheck() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastCheckKey);
  }

  /// The viewer chose "Later" for [release].
  Future<void> postpone(OnsetRelease release) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_postponedBuildKey, release.build);
    await prefs.setInt(_postponedAtKey, _now().millisecondsSinceEpoch);
  }

  /// Whether ONSET may install apps ("Install unknown apps").
  Future<bool> canInstall() => _installer.canInstall();

  /// Opens the system page that lets ONSET install apps.
  Future<void> openInstallSettings() => _installer.openInstallSettings();

  /// Downloads and verifies [release], calls [onInstall], then hands it to
  /// the system installer and waits for its answer (when the update succeeds
  /// Android replaces the app, which usually stops before that).
  ///
  /// Throws the download errors of [OnsetUpdateService.download],
  /// [UpdateCancelledException] when the viewer dismisses the installer, or
  /// [UpdateInstallException].
  Future<void> downloadAndInstall(
    OnsetRelease release, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
    void Function()? onInstall,
  }) async {
    final file = await _service.download(
      release,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    onInstall?.call();
    try {
      await _installer.install(file.path);
    } on PlatformException catch (e) {
      if (e.code == OnsetInstaller.abortedCode) {
        throw const UpdateCancelledException();
      }
      throw const UpdateInstallException();
    } on MissingPluginException {
      throw const UpdateInstallException();
    }
  }

  /// The time since [millis]. A clock set back reads as long ago, so a check
  /// or a postponement can never stay quiet for good.
  static Duration _since(int millis, DateTime now) {
    final elapsed = now.difference(DateTime.fromMillisecondsSinceEpoch(millis));
    return elapsed.isNegative ? postponeFor : elapsed;
  }
}
