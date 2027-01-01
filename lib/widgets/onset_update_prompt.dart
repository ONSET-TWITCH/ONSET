import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/apis/onset_update_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/services/update_push.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/utils/settings_lookup.dart';
import 'package:onset/widgets/alert_message.dart';
import 'package:onset/widgets/launch/onset_mark.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:provider/provider.dart';

Future<void> offerUpdate(
  BuildContext context,
  OnsetUpdater updater,
  UpdateAvailable update, {
  UpdateOfferStore? store,
  Future<void> Function()? waitForResume,
}) {
  final offers =
      store ?? context.read<UpdateOfferStore?>() ?? UpdateOfferStore(updater);
  offers.offer(update);
  return showUpdateSheet(context, offers, waitForResume: waitForResume);
}

Future<void> showUpdateSheet(
  BuildContext context,
  UpdateOfferStore store, {
  Future<void> Function()? waitForResume,
}) async {
  if (store.current == null) return;
  final notice = maybeSettings(context)?.updateNotice;
  store.markSheetShown();
  final colors = SettingsColors.of(context);
  final wide = context.isLandscape && !context.isLargeScreen;
  Widget sheet(UpdateSheetLayout layout) =>
      UpdateSheet(store: store, layout: layout, waitForResume: waitForResume);
  final bool? later;
  if (context.isLargeScreen || wide) {
    later = await showDialog<bool>(
      context: context,
      barrierColor: kSheetScrim,
      builder: (context) => Dialog(
        backgroundColor: colors.dialog,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        insetPadding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: wide ? 12 : 40,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OnsetTokens.radiusLarge),
          side: BorderSide(
            color: colors.cardRing,
            width: OnsetTokens.hairlineWidth,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? 720 : 540,
            maxHeight: MediaQuery.sizeOf(context).height * (wide ? 0.94 : 0.86),
          ),
          child: sheet(
            wide ? UpdateSheetLayout.wide : UpdateSheetLayout.dialog,
          ),
        ),
      ),
    );
  } else {
    later = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: colors.sheet,
      barrierColor: kSheetScrim,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OnsetTokens.radiusLarge),
        ),
      ),
      builder: (context) => sheet(UpdateSheetLayout.sheet),
    );
  }
  if ((later ?? true) && notice != UpdateNotice.badge) await store.later();
}

enum UpdateSheetLayout { sheet, dialog, wide }

class UpdateSheet extends StatelessWidget {
  const UpdateSheet({
    super.key,
    required this.store,
    this.layout = UpdateSheetLayout.sheet,
    this.waitForResume,
  });

  final UpdateOfferStore store;
  final UpdateSheetLayout layout;
  final Future<void> Function()? waitForResume;

  @override
  Widget build(BuildContext context) {
    final update = store.current;
    if (update == null) return const SizedBox.shrink();
    final l = context.l10n;
    final wide = layout == UpdateSheetLayout.wide;
    final header = _Header(
      store: store,
      compact: wide,
      onInstall: () => _install(context),
    );
    final stats = _Stats(update: update, compact: wide);
    final later = Padding(
      padding: EdgeInsets.fromLTRB(wide ? 0 : 24, 12, wide ? 0 : 24, 0),
      child: SettingsButton(
        label: l.updateLater,
        large: true,
        expand: true,
        onPressed: () => Navigator.pop(context, true),
      ),
    );
    final notes = update.release.notes.trim();
    final body = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l.updateAvailable,
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 280,
                  child: _HeaderGlow(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [header, stats, later],
                      ),
                    ),
                  ),
                ),
                VerticalDivider(
                  width: OnsetTokens.hairlineWidth,
                  thickness: OnsetTokens.hairlineWidth,
                  color: SettingsColors.of(context).hairline,
                ),
                Expanded(child: _Notes(notes: notes)),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderGlow(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      layout == UpdateSheetLayout.sheet ? 12 : 24,
                      24,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (layout == UpdateSheetLayout.sheet) const _Handle(),
                        header,
                      ],
                    ),
                  ),
                ),
                _Divided(child: stats),
                Flexible(child: _Notes(notes: notes)),
                later,
                SizedBox(
                  height:
                      24 +
                      (layout == UpdateSheetLayout.sheet
                          ? MediaQuery.paddingOf(context).bottom
                          : 0),
                ),
              ],
            ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, true);
      },
      child: body,
    );
  }

  Future<void> _install(BuildContext context) async {
    if (store.asking || store.busy) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final updater = store.updater;
    store.setAsking(true);
    try {
      if (!await updater.canInstall()) {
        if (!context.mounted) return;
        final openSettings = await confirmSettingsAction(
          context,
          title: l.updateAllowTitle,
          message: l.updateAllowMessage,
          confirm: l.updateOpenSettings,
          danger: false,
        );
        if (!openSettings) return;
        final back = (waitForResume ?? _nextResume)();
        await updater.openInstallSettings();
        await back.timeout(const Duration(minutes: 2), onTimeout: () {});
        if (!await updater.canInstall()) {
          _tell(messenger, l.updateNotAllowed);
          return;
        }
      }
    } catch (e) {
      _tell(messenger, l.updateInstallFailed);
      return;
    } finally {
      store.setAsking(false);
    }
    final error = await store.download();
    switch (error) {
      case null:
        break;
      case UpdateIntegrityException():
        _tell(messenger, l.updateCorrupted);
      case UpdateInstallException():
        _tell(messenger, l.updateInstallFailed);
      default:
        _tell(messenger, l.updateDownloadFailed);
    }
  }
}

Future<void> _nextResume() {
  final resumed = Completer<void>();
  late final AppLifecycleListener listener;
  listener = AppLifecycleListener(
    onResume: () {
      listener.dispose();
      resumed.complete();
    },
  );
  return resumed.future;
}

void _tell(ScaffoldMessengerState? messenger, String message) {
  messenger?.showSnackBar(
    SnackBar(content: AlertMessage(message: message, centered: false)),
  );
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: SettingsColors.of(context).handle,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

class _HeaderGlow extends StatelessWidget {
  const _HeaderGlow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.topLeft,
        radius: 1.2,
        colors: [
          SettingsColors.accentOf(context).withValues(alpha: 0.2),
          SettingsColors.accentOf(context).withValues(alpha: 0),
        ],
      ),
    ),
    child: child,
  );
}

class _Divided extends StatelessWidget {
  const _Divided({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(
      color: SettingsColors.of(context).hairline,
      width: OnsetTokens.hairlineWidth,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: side, bottom: side),
      ),
      child: child,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.store,
    required this.compact,
    required this.onInstall,
  });

  final UpdateOfferStore store;
  final bool compact;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final tile = compact ? 64.0 : 88.0;
    return Row(
      spacing: compact ? 14 : 18,
      children: [
        ExcludeSemantics(
          child: OnsetMarkTile(size: tile, radius: tile * 0.25),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'ONSET',
                  style: TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: compact ? 22 : 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    height: 1.1,
                    color: colors.text,
                  ),
                ),
              ),
              Text(
                l.updateTagline,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 13.5,
                  color: colors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Observer(
                builder: (context) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: store.busy
                      ? _Progress(store: store)
                      : _UpdateButton(
                          onPressed: store.asking ? null : onInstall,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpdateButton extends StatelessWidget {
  const _UpdateButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = SettingsColors.accentOf(context);
    final label = context.l10n.updateNow;
    return Semantics(
      button: true,
      onTap: onPressed,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: onPressed == null ? accent.withValues(alpha: 0.5) : accent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                  color: SettingsColors.onAccentOf(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.store});

  final UpdateOfferStore store;

  @override
  Widget build(BuildContext context) => Observer(builder: _build);

  Widget _build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final accent = SettingsColors.accentOf(context);
    final l = context.l10n;
    final progress = store.progress;
    final installing = store.phase == UpdatePhase.installing;
    final total = store.total;
    return Row(
      spacing: 10,
      children: [
        Semantics(
          button: !installing,
          onTap: installing ? null : store.cancel,
          label: installing ? l.updateInstalling : l.updateStop,
          value: progress == null
              ? null
              : l.updatePercent(percent: (progress * 100).floor()),
          excludeSemantics: true,
          child: InkResponse(
            onTap: installing ? null : store.cancel,
            radius: 24,
            child: SizedBox.square(
              dimension: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.square(
                    dimension: 34,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 3,
                      strokeCap: StrokeCap.round,
                      color: accent,
                      backgroundColor: colors.switchOff,
                    ),
                  ),
                  if (!installing)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 1,
            children: [
              Text(
                installing || progress == null
                    ? (installing ? l.updateInstalling : l.updateDownloading)
                    : l.updatePercent(percent: (progress * 100).floor()),
                style: OnsetType.tabular(
                  TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
              if (!installing && total > 0)
                Text(
                  l.updateProgress(
                    received: _megabytes(store.received),
                    total: _megabytes(total),
                  ),
                  style: OnsetType.tabular(
                    TextStyle(
                      fontFamily: OnsetTokens.bodyFamily,
                      fontSize: 12,
                      color: colors.secondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.update, required this.compact});

  final UpdateAvailable update;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final accent = SettingsColors.accentOf(context);
    final size = update.release.apkSize;
    final cells = [
      (l.updateStatInstalled, '${update.currentBuild}', null),
      (l.updateStatNew, '${update.release.build}', accent),
      if (size > 0)
        (l.updateStatSize, l.updateSize(megabytes: _megabytes(size)), null),
    ];
    final colors = SettingsColors.of(context);
    final divider = VerticalDivider(
      width: OnsetTokens.hairlineWidth,
      thickness: OnsetTokens.hairlineWidth,
      color: colors.hairline,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (label, value, color)) in cells.indexed) ...[
            if (i > 0) divider,
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: compact ? 8 : 12),
                child: Column(
                  spacing: 2,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: OnsetTokens.bodyFamily,
                        fontSize: 11,
                        letterSpacing: 0.4,
                        color: colors.tertiary,
                      ),
                    ),
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      style: OnsetType.tabular(
                        TextStyle(
                          fontFamily: OnsetTokens.bodyFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: color ?? colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Notes extends StatefulWidget {
  const _Notes({required this.notes});

  final String notes;

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final body = TextStyle(
      fontFamily: OnsetTokens.bodyFamily,
      fontSize: 15,
      height: 1.45,
      color: colors.body,
    );
    final heading = body.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: colors.text,
    );
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0, 0.9, 1],
        colors: [Colors.black, Colors.black, Colors.transparent],
      ).createShader(bounds),
      child: Scrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                l.releaseNotesWhatsNew,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: colors.tertiary,
                ),
              ),
              if (widget.notes.isNotEmpty)
                MarkdownBody(
                  data: widget.notes,
                  softLineBreak: true,
                  imageBuilder: (_, _, alt) =>
                      alt == null || alt.isEmpty ? const SizedBox() : Text(alt),
                  styleSheet: MarkdownStyleSheet(
                    p: body,
                    listBullet: body.copyWith(
                      color: SettingsColors.accentOf(context),
                    ),
                    strong: body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                    em: body.copyWith(fontStyle: FontStyle.italic),
                    a: body.copyWith(color: colors.text),
                    code: body.copyWith(fontSize: 13),
                    h1: heading,
                    h2: heading,
                    h3: heading,
                    h4: heading,
                    h5: heading,
                    h6: heading,
                    blockSpacing: 10,
                    listIndent: 20,
                  ),
                ),
              Text(
                l.updateChecked,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 12.5,
                  height: 1.4,
                  color: colors.tertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

double _megabytes(int bytes) => bytes / (1024 * 1024);

/// Removes already installed downloads when the screen starts, then looks
/// for an update and offers it, again each time the app comes back to the
/// foreground. Does nothing without an [OnsetUpdater] provided above the
/// screen, and only cleans up when it is not enabled.
mixin OnsetUpdateChecks<T extends StatefulWidget> on State<T> {
  OnsetUpdater? _updater;
  AppLifecycleListener? _updateLifecycle;
  StreamSubscription<Object?>? _updatePush;
  var _updateBusy = false;

  @override
  void initState() {
    super.initState();
    final updater = context.read<OnsetUpdater?>();
    if (updater == null) return;
    unawaited(updater.removeInstalledDownloads());
    if (!updater.enabled) return;
    _updater = updater;
    _updateLifecycle = AppLifecycleListener(onResume: _checkForUpdate);
    _updatePush = listenForUpdatePush(_checkForUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  Future<void> _checkForUpdate() async {
    final updater = _updater;
    if (updater == null ||
        _updateBusy ||
        !mounted ||
        updateNotice == UpdateNotice.off) {
      return;
    }
    _updateBusy = true;
    UpdateAvailable? found;
    try {
      final result = await updater.check(
        ignorePostponed: updateNotice == UpdateNotice.badge,
      );
      if (result is UpdateAvailable) found = result;
    } catch (e) {
      // An update is never worth an error screen: the next resume retries.
      debugPrint('Update check failed: ${e.runtimeType}');
    } finally {
      _updateBusy = false;
    }
    if (found == null || !mounted) return;
    final store = context.read<UpdateOfferStore?>();
    if (store == null) {
      try {
        await beforeUpdateOffer();
        if (mounted) await offerUpdate(context, updater, found);
      } catch (e) {
        debugPrint('Update offer failed: ${e.runtimeType}');
      }
      return;
    }
    store.offer(found);
    await offerPendingUpdate();
  }

  var _offering = false;

  bool get canOfferUpdateNow => true;

  UpdateNotice get updateNotice => UpdateNotice.offer;

  Future<void> offerPendingUpdate() async {
    final store = context.read<UpdateOfferStore?>();
    if (store == null || store.current == null || _offering || !mounted) {
      return;
    }
    _offering = true;
    try {
      await beforeUpdateOffer();
      if (!mounted ||
          store.current == null ||
          store.sheetShown ||
          store.busy ||
          updateNotice != UpdateNotice.offer ||
          !canOfferUpdateNow) {
        return;
      }
      await showUpdateSheet(context, store);
    } catch (e) {
      debugPrint('Update offer failed: ${e.runtimeType}');
    } finally {
      _offering = false;
    }
  }

  /// Waited for before the offer opens: a screen with a sheet of its own to
  /// show first (Home's one-time language question) completes it once
  /// that sheet is closed, so the two never stack.
  Future<void> beforeUpdateOffer() async {}

  @override
  void dispose() {
    unawaited(_updatePush?.cancel());
    _updateLifecycle?.dispose();
    super.dispose();
  }
}
