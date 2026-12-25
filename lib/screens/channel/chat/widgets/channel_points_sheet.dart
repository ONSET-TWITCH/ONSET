import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/community_points.dart';
import 'package:onset/models/drop_campaign.dart';
import 'package:onset/models/resub_notification.dart';
import 'package:onset/models/watch_streak.dart';
import 'package:onset/screens/channel/chat/stores/chat_store.dart';
import 'package:onset/screens/channel/chat/widgets/community_goals_sheet.dart';
import 'package:onset/screens/channel/chat/widgets/community_sheet.dart';
import 'package:onset/screens/channel/chat/widgets/drops_card.dart';
import 'package:onset/screens/channel/chat/widgets/leaderboards_sheet.dart';
import 'package:onset/screens/channel/chat/widgets/points_intro.dart';
import 'package:onset/screens/channel/chat/widgets/prediction_dialogs.dart';
import 'package:onset/screens/channel/chat/widgets/resub_share_card.dart';
import 'package:onset/screens/channel/chat/widgets/reward_celebration.dart';
import 'package:onset/screens/channel/chat/widgets/viewer_rewards.dart';
import 'package:onset/screens/channel/community_highlights/widgets/highlight_countdown.dart';
import 'package:onset/screens/channel/stores/channel_events_store.dart';
import 'package:onset/screens/settings/account/twitch_tv_connect_sheet.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/image_size.dart';
import 'package:onset/utils/settings_lookup.dart';
import 'package:onset/widgets/motion/motion.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/sheet/onset_panel.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// The channel points panel: balance, what the channel offers, and any
/// prediction running.
///
/// Built for a landscape tablet, where this opens over a chat column narrow
/// enough that the message box is already collapsing: the panel is height-capped
/// and scrolls, and every label that can grow is ellipsised rather than allowed
/// to wrap the layout apart.
class ChannelPointsSheet extends StatelessWidget {
  final CommunityPointsContext points;

  /// Absent in read-only contexts, where the panel still shows everything but
  /// offers no way to spend.
  final ChannelEventsStore? store;

  final ChatStore? chatStore;

  const ChannelPointsSheet({
    super.key,
    required this.points,
    this.store,
    this.chatStore,
  });

  /// The tablet panel above the points pill.
  static const panelSize = Size(384, 562);

  static String formatPoints(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      // Thin space every three digits from the right, so a seven-figure reward
      // cost stays readable at a glance.
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final events = store;
    final panel = events == null
        ? _Panel(points: points, store: null)
        // Live, so a redeem's new balance lands without reopening the panel.
        : Observer(
            builder: (_) => _Panel(
              points: events.points,
              store: events,
              watchStreak: events.watchStreak,
              resub: events.canShareResub && !events.sharingResub
                  ? events.resubNotification
                  : null,
              bitsBalance: events.bitsBalance,
              giftedHere: events.giftedSinceJoining,
              chatStore: chatStore,
            ),
          );
    if (SheetPresentation.isPanel(context)) return panel;
    return Stack(
      children: [
        panel,
        const Positioned.fill(
          child: _SnackBarLayer(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              resizeToAvoidBottomInset: false,
            ),
          ),
        ),
      ],
    );
  }
}

class _SnackBarLayer extends SingleChildRenderObjectWidget {
  const _SnackBarLayer({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderSnackBarLayer();
}

class _RenderSnackBarLayer extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final probe = BoxHitTestResult();
    return super.hitTest(probe, position: position) &&
        probe.path.any(
          (entry) => entry.target is RenderCustomMultiChildLayoutBox,
        ) &&
        super.hitTest(result, position: position);
  }
}

class _Panel extends StatefulWidget {
  final CommunityPointsContext points;
  final ChannelEventsStore? store;

  /// The viewer's watch streak here, which Twitch shows atop this panel.
  final WatchStreak? watchStreak;

  final ResubNotification? resub;

  final int? bitsBalance;
  final int giftedHere;
  final ChatStore? chatStore;

  const _Panel({
    required this.points,
    required this.store,
    this.watchStreak,
    this.resub,
    this.bitsBalance,
    this.giftedHere = 0,
    this.chatStore,
  });

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  Future<void> _shareStreak(ChannelEventsStore events) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final chat = widget.chatStore;
    String? message;
    if (chat != null) {
      message = await showDialog<String>(
        context: context,
        builder: (_) =>
            ResubShareDialog(chatStore: chat, title: l.streakShareDialogTitle),
      );
      if (message == null) return;
    }
    final outcome = await events.shareWatchStreak();
    final text = message?.trim() ?? '';
    if (outcome == ViewerActionOutcome.done && text.isNotEmpty) {
      chat?.sendMessage(text);
    }
    if (outcome == null || messenger == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            outcome == ViewerActionOutcome.done
                ? l.streakSharedInChat
                : l.viewerActionResult(status: outcome.name),
          ),
        ),
      );
  }

  Future<void> _claimDrop(ChannelEventsStore events, TimedDrop drop) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final result = await events.claimDrop(drop);
    if (result == null || messenger == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l.dropClaimResult(status: result.name))),
      );
  }

  Future<void> _openChests(
    BuildContext context,
    ChannelEventsStore events,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final opening = await events.openChests();
    if (opening == null || !mounted) return;
    if (opening.outcome != ViewerActionOutcome.done) {
      if (messenger == null || !messenger.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.hypeChestsOpenFailed(status: opening.outcome.name)),
            action: opening.outcome == ViewerActionOutcome.integrityRefused
                ? twitchTvConnectSnackAction(messenger.context)
                : null,
          ),
        );
      return;
    }
    unawaited(HapticFeedback.heavyImpact());
    await showOnsetSheet<void>(
      context: this.context,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => ChestRevealSheet(revealed: opening.revealed),
    );
  }

  Future<void> _claimMoment(ChannelEventsStore events) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final result = await events.claimMoment();
    if (result == null || messenger == null || !messenger.mounted) return;
    _say(
      messenger,
      l.momentClaimResult(status: result.name),
      success: result.isClaimed,
    );
  }

  SettingsStore? get _settings => maybeSettings(context);

  /// The outcome being bet on inside a tablet panel
  /// (the bet replaces the list in the same panel).
  PredictionOutcome? _betOn;

  /// The prediction [_betOn] belongs to: a bet view left open across a new
  /// prediction must not send the old outcome against the new event.
  String? _betPrediction;

  PredictionAccess _betAccess = PredictionAccess.unknown;

  String _pointsName() =>
      widget.points.pointsName ?? context.l10n.predictionPointsFallback;

  Future<void> _bet(
    ChannelEventsStore events,
    Prediction prediction,
    PredictionOutcome outcome,
  ) async {
    final access = await events.predictionAccess(prediction.id);
    if (!mounted) return;
    if (access.restriction == PredictionRestriction.moderator &&
        !await _confirmModerator(events, prediction)) {
      return;
    }
    if (!mounted) return;
    if (access.isSpectator) {
      await _predict(events, prediction, outcome, 0, access);
      return;
    }
    final balance = widget.points.balance ?? 0;
    if (SheetPresentation.isPanel(context)) {
      setState(() {
        _betOn = outcome;
        _betPrediction = prediction.id;
        _betAccess = access;
      });
      return;
    }
    final stake = await showOnsetSheet<int>(
      context: context,
      panel: true,
      builder: (context) => BetSheet(
        prediction: prediction,
        outcome: outcome,
        balance: balance,
        onBet: (stake) => Navigator.of(context).pop(stake),
      ),
    );
    if (stake == null || !mounted) return;
    await _predict(events, prediction, outcome, stake, access);
  }

  Future<bool> _confirmModerator(
    ChannelEventsStore events,
    Prediction prediction,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => PredictionModeratorDialog(
          creator: predictionCreatorOf(
            prediction,
            channelId: events.channelId,
            viewerId: events.viewerId,
          ),
          creatorName: prediction.creatorName,
        ),
      ) ==
      true;

  Future<bool> _confirmTerms(
    PredictionOutcome outcome,
    int stake,
    PredictionAccess access, {
    bool showTerms = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => PredictionTermsDialog(
          outcome: outcome.title,
          stake: stake,
          stakeLabel: ChannelPointsSheet.formatPoints(stake),
          pointsName: _pointsName(),
          restriction: access.restriction,
          showTerms: showTerms || access.needsTerms,
        ),
      ) ==
      true;

  Future<bool> _acceptTerms(
    ChannelEventsStore events,
    ScaffoldMessengerState messenger,
    PredictionAccess access,
  ) async {
    final accepted = await events.acceptPredictionTerms(
      temporaryBadgeEnabled: access.temporaryBadgeEnabled,
    );
    if (!accepted.isSuccess) _report(messenger, accepted);
    return accepted.isSuccess;
  }

  Future<bool> _predict(
    ChannelEventsStore events,
    Prediction prediction,
    PredictionOutcome outcome,
    int stake,
    PredictionAccess access,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final pointsName = _pointsName();
    if (stake == 0 || access.needsTerms) {
      if (!await _confirmTerms(outcome, stake, access)) return false;
      if (access.needsTerms && !await _acceptTerms(events, messenger, access)) {
        return false;
      }
    }
    Future<PointsActionResult> send() => events.placePrediction(
      eventId: prediction.id,
      outcomeId: outcome.id,
      points: stake,
    );
    var result = await send();
    final kind = predictionRefusalKind(result.rawCode);
    if (kind == 'regionLocked' || kind == 'categoryLocked') {
      events.rememberPredictionRestriction(
        prediction.id,
        predictionRestrictionOf(result.rawCode),
      );
    }
    if (kind == 'mustAcceptTerms' &&
        mounted &&
        await _confirmTerms(outcome, stake, access, showTerms: true) &&
        await _acceptTerms(events, messenger, access)) {
      result = await send();
    }
    if (messenger.mounted) {
      _say(
        messenger,
        predictionResultText(
          messenger.context.l10n,
          result,
          outcome: outcome.title,
          stake: stake,
          pointsName: pointsName,
        ),
        success: result.isSuccess,
        action: _tvConnectAction(messenger, result),
      );
    }
    return result.isSuccess;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final accent = SheetColors.accentOf(context);
    final points = widget.points;
    final prediction = points.activePrediction;
    final events = widget.store;
    final canSpend = events != null && points.balance != null;
    final panel = SheetPresentation.isPanel(context);

    // The outcome as it stands now (its pot moves with every bet), and only
    // while the prediction it was picked from is still open.
    final picked = _betOn;
    final betOn = picked == null || prediction?.id != _betPrediction
        ? null
        : prediction?.outcomes
              .where((outcome) => outcome.id == picked.id)
              .firstOrNull;
    if (betOn != null &&
        events != null &&
        prediction != null &&
        prediction.isOpen) {
      return BetSheet(
        prediction: prediction,
        outcome: betOn,
        balance: points.balance ?? 0,
        onBack: () => setState(() {
          _betOn = null;
          _betPrediction = null;
        }),
        onBet: (stake) async {
          final navigator = Navigator.of(context);
          final sent = await _predict(
            events,
            prediction,
            betOn,
            stake,
            _betAccess,
          );
          if (sent && mounted) navigator.pop();
        },
      );
    }

    final balanceText = points.balance == null
        ? null
        : ChannelPointsSheet.formatPoints(points.balance!);

    return ConstrainedBox(
      // Landscape leaves very little height. Without a cap the sheet grows
      // past the screen on a channel with a long reward list; with one it
      // scrolls, which is the behaviour that survives both orientations.
      constraints: BoxConstraints(
        maxHeight: panel
            ? double.infinity
            : MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The points mark, the name, the balance.
          Padding(
            padding: EdgeInsets.fromLTRB(16, panel ? 14 : 6, 16, 12),
            child: Row(
              spacing: 10,
              children: [
                if (points.pointsImageUrl != null)
                  Image.network(
                    // 4x: this one is larger than the bar's copy.
                    points.pointsImageUrlAt(4)!,
                    width: 20,
                    height: 20,
                    cacheWidth: decodeSize(context, 20),
                    errorBuilder: (_, _, _) => _PointsRing(size: 20),
                  )
                else
                  const _PointsRing(size: 20),
                Expanded(
                  child: Text(
                    (points.pointsName ?? context.l10n.pointsChannelPoints)
                        .toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SheetText.section.copyWith(color: colors.secondary),
                  ),
                ),
                if (balanceText != null)
                  Text(
                    balanceText,
                    style: SheetText.tabular(
                      TextStyle(
                        fontFamily: OnsetTokens.bodyFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.44,
                        color: accent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: !panel,
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                if (_settings case final settings?
                    when !settings.pointsIntroSeen)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: PointsIntroCard(
                      onDismiss: () => setState(
                        () =>
                            runInAction(() => settings.pointsIntroSeen = true),
                      ),
                      onLearnMore: () => showPointsEarnSheet(context),
                    ),
                  ),
                if (widget.resub case final resub? when events != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ResubShareCard(
                      resub: resub,
                      onShare: () => shareResubInChat(
                        context,
                        events,
                        chatStore: widget.chatStore,
                      ),
                    ),
                  ),
                if (events != null)
                  Observer(
                    builder: (_) => events.dropCampaigns.isEmpty
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: DropsCard(
                              campaigns: events.dropCampaigns,
                              channelId: events.channelId,
                              sessionKnown: events.dropSessionKnown,
                              session: events.dropSession,
                              inventory: events.dropsInventory,
                              claimingDropId: events.claimingDropId,
                              onClaim: (drop) => _claimDrop(events, drop),
                              onLinkAccount: (url) => launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                          ),
                  ),
                if (events != null)
                  Observer(
                    builder: (_) =>
                        events.moment == null || !events.canClaimMoments
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: CommunityMomentCard(
                              onClaim: events.claimingMoment
                                  ? null
                                  : () => _claimMoment(events),
                            ),
                          ),
                  ),
                if (events != null)
                  Observer(
                    builder: (_) => switch (events.weeklyRewards) {
                      final rewards? => Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: WeeklyRewardsCard(rewards: rewards),
                      ),
                      null => const SizedBox.shrink(),
                    },
                  ),
                if (events != null)
                  Observer(
                    builder: (_) => switch (events.legendaryCollection) {
                      final collection? => Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: HypeChestsCard(
                          collection: collection,
                          opening: events.openingChests,
                          onOpen: events.canOpenChests
                              ? () => unawaited(_openChests(context, events))
                              : null,
                          onSeeCollection: () => showOnsetSheet<void>(
                            context: context,
                            panel: true,
                            constraints: const BoxConstraints(maxWidth: 560),
                            builder: (_) =>
                                HypeChestsSheet(collection: collection),
                          ),
                        ),
                      ),
                      null => const SizedBox.shrink(),
                    },
                  ),
                if (widget.watchStreak case final streak?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: WatchStreakCard(
                      streak: streak,
                      live: events?.isChannelLive?.call() ?? true,
                      channelName:
                          events?.channelName ?? events?.channelLogin ?? '',
                      onShare:
                          events != null &&
                              events.canShareWatchStreak &&
                              !events.sharingWatchStreak
                          ? () => _shareStreak(events)
                          : null,
                    ),
                  ),

                if (widget.watchStreak == null &&
                    events != null &&
                    points.balance != null)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: StreakHelpCard(),
                  ),

                if (widget.bitsBalance != null || widget.giftedHere > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ViewerTallies(
                      bitsBalance: widget.bitsBalance,
                      giftedHere: widget.giftedHere,
                    ),
                  ),

                if (events != null && points.hasClaim)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: _ClaimButton(store: events),
                  ),

                if (points.balance == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(switch (context.read<AuthStore?>()) {
                      AuthStore(isLoggedIn: true, twitchWebToken: null) ||
                      AuthStore(
                        isLoggedIn: true,
                        webSessionExpired: true,
                      ) => context.l10n.pointsWebTokenForBalance,
                      _ => context.l10n.pointsLogInForBalance,
                    }, style: SheetText.body.copyWith(color: colors.secondary)),
                  ),

                if (prediction != null) ...[
                  SheetSectionLabel(
                    prediction.isOpen
                        ? context.l10n.pointsPredictionOpen
                        : context.l10n.pointsPredictionLocked,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  ),
                  _PredictionCard(
                    prediction: prediction,
                    // Only an open prediction takes bets. A locked one still
                    // shows its odds, which is why it is rendered at all.
                    onBet: prediction.isOpen && canSpend
                        ? (outcome) => _bet(events, prediction, outcome)
                        : null,
                  ),
                ],

                if (points.rewards.isNotEmpty) ...[
                  SheetSectionLabel(context.l10n.pointsRewards),
                  ...points.rewards.map(
                    (reward) => RewardRow(
                      reward: reward,
                      balance: points.balance,
                      store: canSpend ? events : null,
                      chatStore: widget.chatStore,
                    ),
                  ),
                ],

                if (events != null && events.hasCommunityGoals)
                  SheetRow(
                    key: const ValueKey('points-community'),
                    glyph: SheetGlyphKind.people,
                    label: context.l10n.communityTabTitle,
                    end: SheetRowEnd.chevron,
                    onTap: () => showOnsetSheet<void>(
                      context: context,
                      panel: true,
                      constraints: const BoxConstraints(maxWidth: 560),
                      builder: (sheetContext) => CommunitySheet(
                        loadChallenges: events.loadCommunityGoals,
                        loadLeaderboards: events.loadLeaderboards,
                        creatorGoals: () => events.goals,
                        contribute: events.contributeToGoal,
                        balance: () => events.points.balance,
                        onSeeAllSupporters: () => showLeaderboards(
                          sheetContext,
                          events.loadLeaderboards,
                        ),
                      ),
                    ),
                  ),
                if (events != null && events.hasCommunityGoals)
                  SheetRow(
                    key: const ValueKey('points-community-goals'),
                    glyph: SheetGlyphKind.star,
                    label: context.l10n.communityGoalsTitle,
                    end: SheetRowEnd.chevron,
                    onTap: () => showCommunityGoals(
                      context,
                      load: events.loadCommunityGoals,
                      contribute: events.contributeToGoal,
                      balance: () => events.points.balance,
                    ),
                  ),
                if (events != null && events.hasLeaderboards)
                  SheetRow(
                    key: const ValueKey('points-leaderboards'),
                    glyph: SheetGlyphKind.trophy,
                    label: context.l10n.leaderboardsTitle,
                    end: SheetRowEnd.chevron,
                    onTap: () =>
                        showLeaderboards(context, events.loadLeaderboards),
                  ),
                SheetRow(
                  key: const ValueKey('points-how-to-earn'),
                  glyph: SheetGlyphKind.coin,
                  label: context.l10n.pointsHowToEarn,
                  end: SheetRowEnd.chevron,
                  onTap: () => showPointsEarnSheet(context),
                ),
                if (points.rewards.isEmpty && prediction == null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.l10n.pointsNoRewards,
                      style: SheetText.body.copyWith(color: colors.secondary),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The generic points mark: a ring in the signal colour.
class _PointsRing extends StatelessWidget {
  const _PointsRing({required this.size, this.stroke = 2.5, this.color});

  final double size;
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: color ?? SheetColors.accentOf(context),
        width: stroke,
      ),
    ),
  );
}

/// The viewer's watch streak, worded like Twitch's channel points panel.
/// Read from Twitch, never advanced here.
class WatchStreakCard extends StatelessWidget {
  const WatchStreakCard({
    super.key,
    required this.streak,
    required this.live,
    required this.channelName,
    this.onShare,
  });

  final WatchStreak streak;
  final bool live;
  final String channelName;
  final VoidCallback? onShare;

  static const shareKey = ValueKey('watch-streak-share');
  static const helpKey = ValueKey('watch-streak-help');
  static const helpBodyKey = ValueKey('watch-streak-help-body');

  bool get _countingDown =>
      !live &&
      streak.state == WatchStreakState.suspended &&
      streak.expiresAt != null;

  @override
  Widget build(BuildContext context) => _EverySecond(
    ticking: _countingDown,
    builder: (now) => _card(context, now),
  );

  Widget _card(BuildContext context, DateTime now) {
    final colors = SheetColors.of(context);
    final copy = streak.copy(
      live: live,
      channelName: channelName,
      now: now,
      l: context.l10n,
    );
    final next = streak.threshold;
    final showProgress =
        next != null && streak.state != WatchStreakState.suspended;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? OnsetTokens.hypeText : OnsetTokens.hypeTextLight;

    // A #1A1A1A card, the green flame, the community
    // green bar towards the next milestone.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SheetPresentation.isPanel(context)
            ? (dark ? const Color(0xFF202020) : colors.well)
            : colors.well,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.hairline,
          width: OnsetTokens.hairlineWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(
              spacing: 8,
              children: [
                SheetGlyph(
                  SheetGlyphKind.flame,
                  strokeWidth: 1.9,
                  color: green,
                ),
                Expanded(
                  child: Text(
                    copy.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: OnsetTokens.bodyFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                ),
                if (showProgress)
                  Text(
                    '${streak.value}/$next',
                    style: SheetText.tabular(
                      TextStyle(
                        fontFamily: OnsetTokens.bodyFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.secondary,
                      ),
                    ),
                  ),
              ],
            ),
            if (showProgress)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (streak.value / next).clamp(0.0, 1.0),
                    minHeight: 4,
                    color: OnsetTokens.hype,
                    backgroundColor: OnsetTokens.hype.withValues(alpha: 0.2),
                  ),
                ),
              ),
            if (copy.subtitle case final subtitle?)
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 13,
                  height: 1.35,
                  color: colors.body,
                ),
              ),
            if (onShare case final share?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TextButton(
                  key: shareKey,
                  onPressed: share,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    backgroundColor: SheetColors.accentOf(context),
                    foregroundColor: SheetColors.onAccentOf(context),
                    shape: const StadiumBorder(),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontFamily: OnsetTokens.bodyFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(context.l10n.streakShareInChat),
                ),
              ),
            Text(
              context.l10n.pointsStreakNote,
              style: TextStyle(
                fontFamily: OnsetTokens.bodyFamily,
                fontSize: 12,
                height: 1.45,
                color: colors.tertiary,
              ),
            ),
            const StreakHelp(),
          ],
        ),
      ),
    );
  }
}

const _restockWait = Duration(seconds: 5);

class _EverySecond extends StatefulWidget {
  const _EverySecond({
    required this.ticking,
    required this.builder,
    this.until,
    this.onEnd,
  });

  final bool ticking;
  final Widget Function(DateTime now) builder;
  final DateTime? until;
  final VoidCallback? onEnd;

  @override
  State<_EverySecond> createState() => _EverySecondState();
}

class _EverySecondState extends State<_EverySecond> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_EverySecond oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticking != widget.ticking ||
        oldWidget.until != widget.until) {
      _follow();
    }
  }

  void _follow() {
    _timer?.cancel();
    _timer = widget.ticking
        ? Timer.periodic(const Duration(seconds: 1), (_) => _tick())
        : null;
  }

  void _tick() {
    setState(() {});
    final until = widget.until;
    if (until != null && !until.isAfter(clock.now())) {
      _timer?.cancel();
      _timer = Timer(_restockWait, () {
        setState(() {});
        widget.onEnd?.call();
      });
      widget.onEnd?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(clock.now());
}

class StreakHelpCard extends StatelessWidget {
  const StreakHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.well,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.hairline,
          width: OnsetTokens.hairlineWidth,
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: StreakHelp(),
      ),
    );
  }
}

class StreakHelp extends StatefulWidget {
  const StreakHelp({super.key});

  @override
  State<StreakHelp> createState() => _StreakHelpState();
}

class _StreakHelpState extends State<StreakHelp> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          key: WatchStreakCard.helpKey,
          onPressed: () => setState(() => _open = !_open),
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: EdgeInsets.zero,
            foregroundColor: colors.secondary,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: const TextStyle(
              fontFamily: OnsetTokens.bodyFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: Semantics(
            expanded: _open,
            child: Text(context.l10n.streakHelpTitle),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: _open
              ? Text(
                  context.l10n.streakHelpBody,
                  key: WatchStreakCard.helpBodyKey,
                  style: TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 12.5,
                    height: 1.45,
                    color: colors.body,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Shows the outcome of a points action.
///
/// Deliberately loud and deliberately specific: the integrity refusal is the
/// most informative answer Twitch gives, and reducing it to "failed" would
/// throw away the one thing worth knowing — that nothing is broken and that
/// retrying will not help.
/// A refusal is distinguished by wording and dwell time, not by colour: red is
/// reserved elsewhere in this design, and the accent is built on lightness
/// difference rather than hue, so a tinted background would carry no meaning.
/// Says how a points action went. [messenger] is taken before the wait:
/// the sheet or panel that started it may be gone by the answer (a tablet
/// panel closes on a rotation, even under its confirm dialog), the app's
/// messenger is not.
void _report(
  ScaffoldMessengerState messenger,
  PointsActionResult result, {
  PointsReward? redeemed,
}) {
  if (!messenger.mounted) return;
  final l = messenger.context.l10n;
  _say(
    messenger,
    redeemed == null
        ? result.text(l)
        : result.redeemText(l, reward: redeemed.titleIn(l)),
    success: result.isSuccess,
    action: _tvConnectAction(messenger, result),
  );
}

SnackBarAction? _tvConnectAction(
  ScaffoldMessengerState messenger,
  PointsActionResult result,
) => result.needsTvConnect
    ? twitchTvConnectSnackAction(messenger.context)
    : null;

void _say(
  ScaffoldMessengerState messenger,
  String text, {
  required bool success,
  SnackBarAction? action,
}) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      duration: Duration(seconds: success ? 2 : 6),
      action: action,
    ),
  );

/// The bonus chest, shown only while Twitch is actually offering one.
///
/// Whether Twitch accepts the claim from this client is genuinely unknown: the
/// integrity refusal was measured once and it is not recorded whether that
/// attempt carried a real token. The button exists so the question gets a real
/// answer instead of an assumption — and if the answer is no, the refusal says
/// so in as many words.
class _ClaimButton extends StatelessWidget {
  final ChannelEventsStore store;

  const _ClaimButton({required this.store});

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final blockedBy = store.integrityBlockedBy(claimAction);
      final colors = SheetColors.of(context);

      if (blockedBy != null) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: SheetGlyph(
                SheetGlyphKind.block,
                size: 15,
                color: colors.tertiary,
              ),
            ),
            Expanded(
              child: Text(
                blockedBy == PointsActionStatus.tvSessionRefused
                    ? context.l10n.pointsBonusBlockedTvSession
                    : context.l10n.pointsBonusBlocked,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 12,
                  height: 1.45,
                  color: colors.secondary,
                ),
              ),
            ),
          ],
        );
      }

      return SheetButton(
        label: context.l10n.pointsCollectBonus,
        expand: true,
        icon: SheetGlyph(
          SheetGlyphKind.gift,
          size: 18,
          strokeWidth: 2,
          color: store.pointsActionInFlight
              ? colors.disabledText
              : SheetColors.onAccentOf(context),
        ),
        onPressed: store.pointsActionInFlight ? null : () => _claim(context),
      );
    },
  );

  Future<void> _claim(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final overlay = Overlay.maybeOf(context);
    final box = context.findRenderObject();
    final before = store.points.balance;
    final result = await store.claimBonus();
    _report(messenger, result);
    final after = store.points.balance;
    if (!result.isSuccess || before == null || after == null) return;
    final gained = after - before;
    if (gained <= 0 || overlay == null || box is! RenderBox) return;
    if (!box.attached) return;
    _celebrate(overlay, box, gained);
  }

  static void _celebrate(OverlayState overlay, RenderBox anchor, int points) {
    final origin = anchor.localToGlobal(
      anchor.size.topCenter(Offset.zero),
      ancestor: overlay.context.findRenderObject(),
    );
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: origin.dx - 60,
        top: origin.dy - 72,
        child: IgnorePointer(
          child: PointsBurst(
            points: points,
            onDone: () {
              if (entry.mounted) entry.remove();
            },
          ),
        ),
      ),
    );
    overlay.insert(entry);
  }
}

/// Twitch's prediction colours, for an outcome.
Color _outcomeColor(
  BuildContext context,
  PredictionOutcome outcome,
  int index,
) => switch (outcome.color.toUpperCase()) {
  'BLUE' => const Color(0xFF387AFF),
  'PINK' => const Color(0xFFF5009B),
  _ => index.isEven ? const Color(0xFF387AFF) : const Color(0xFFF5009B),
};

class _PredictionCard extends StatelessWidget {
  final Prediction prediction;

  /// Null when betting is not on offer — locked, signed out, or no store.
  final ValueChanged<PredictionOutcome>? onBet;

  const _PredictionCard({required this.prediction, required this.onBet});

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final total = prediction.totalPoints;
    final onBet = this.onBet;
    final duration = motionDuration(context, const Duration(milliseconds: 420));

    // The outcomes reach 8 dp past the text on each side (the tap
    // area is wider than the column, the text lines up with it).
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            child: Text(
              prediction.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: OnsetTokens.bodyFamily,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: colors.text,
              ),
            ),
          ),
          for (final (index, outcome) in prediction.outcomes.indexed)
            Builder(
              builder: (context) {
                final odds = outcome.odds(total);
                final share = total <= 0 ? 0.0 : outcome.totalPoints / total;
                final color = _outcomeColor(context, outcome, index);
                final body = Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              outcome.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: OnsetTokens.bodyFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                          ),
                          Text(
                            odds == null
                                ? '—'
                                : context.l10n.pointsOdds(
                                    odds: localDecimal(odds.toStringAsFixed(2)),
                                  ),
                            style: SheetText.tabular(
                              TextStyle(
                                fontFamily: OnsetTokens.bodyFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.body,
                              ),
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          height: 4,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ColoredBox(color: colors.hairline),
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween(end: share.clamp(0.0, 1.0)),
                                duration: duration,
                                curve: OnsetMotion.standard,
                                builder: (context, value, _) =>
                                    FractionallySizedBox(
                                      widthFactor: value,
                                      heightFactor: 1,
                                      child: ColoredBox(color: color),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        context.l10n.pointsOutcomeTotals(
                          points: ChannelPointsSheet.formatPoints(
                            outcome.totalPoints,
                          ),
                          count: outcome.totalUsers,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SheetText.tabular(
                          TextStyle(
                            fontFamily: OnsetTokens.bodyFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: colors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: onBet == null
                      ? body
                      : Semantics(
                          button: true,
                          label: odds == null
                              ? context.l10n.pointsBetOnUnknown(
                                  title: outcome.title,
                                )
                              : context.l10n.pointsBetOn(
                                  title: outcome.title,
                                  odds: localDecimal(odds.toStringAsFixed(2)),
                                ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onBet(outcome),
                              child: ExcludeSemantics(child: body),
                            ),
                          ),
                        ),
                );
              },
            ),
          if (onBet != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
              child: Text(
                context.l10n.pointsTapToBet,
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 11.5,
                  color: colors.tertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Picks a stake for one outcome (the bet sheet; inside the panel on a
/// tablet, with a way back to the list).
///
/// Presets rather than a free slider: this opens over a narrow landscape chat
/// column where a drag target would be both cramped and easy to misfire, and
/// the amounts people actually bet cluster on round numbers anyway. The exact
/// field is there for everything else.
class BetSheet extends StatefulWidget {
  final Prediction prediction;
  final PredictionOutcome outcome;
  final int balance;

  /// Called with the stake when the viewer bets.
  final ValueChanged<int> onBet;

  /// Back to the list (a tablet's panel); null in a sheet.
  final VoidCallback? onBack;

  const BetSheet({
    super.key,
    required this.prediction,
    required this.outcome,
    required this.balance,
    required this.onBet,
    this.onBack,
  });

  @override
  State<BetSheet> createState() => _BetSheetState();
}

class _BetSheetState extends State<BetSheet> {
  /// Twitch's own floor, and the amount worth risking to learn whether the
  /// mutation passes the integrity check at all.
  static const _minimumStake = 10;

  static const _presets = [10, 100, 1000, 10000];

  late int _stake = _minimumStake;
  late final _controller = TextEditingController(text: '$_minimumStake');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setStake(int value) {
    final clamped = value.clamp(_minimumStake, widget.balance);
    setState(() => _stake = clamped);
    _controller.text = '$clamped';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final affordable = widget.balance >= _minimumStake;
    final index = widget.prediction.outcomes.indexOf(widget.outcome);
    final color = _outcomeColor(context, widget.outcome, index);
    final panel = widget.onBack != null;

    // Payout is quoted against the pot as it stands, which is what Twitch
    // shows too — it moves with every other bet, so this is an indication and
    // labelled as one rather than a promise.
    final projectedPot = widget.prediction.totalPoints + _stake;
    final projectedOutcome = widget.outcome.totalPoints + _stake;
    final odds = projectedOutcome <= 0 ? null : projectedPot / projectedOutcome;
    final canBet = _stake >= _minimumStake && _stake <= widget.balance;

    final label = Text(
      context.l10n.pointsBetHeading,
      style: SheetText.section.copyWith(color: colors.secondary),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: panel ? 0 : MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: panel
              ? double.infinity
              : MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: ListView(
          shrinkWrap: !panel,
          padding: EdgeInsets.fromLTRB(16, panel ? 6 : 8, 16, 18),
          children: [
            if (widget.onBack case final back?)
              Row(
                children: [
                  Transform.translate(
                    offset: const Offset(-12, 0),
                    child: IconButton(
                      tooltip: context.l10n.commonBack,
                      onPressed: back,
                      style: IconButton.styleFrom(
                        fixedSize: const Size(44, 44),
                        padding: EdgeInsets.zero,
                      ),
                      icon: SheetGlyph(
                        SheetGlyphKind.chevronLeft,
                        size: 22,
                        strokeWidth: 2,
                        color: colors.text,
                      ),
                    ),
                  ),
                  label,
                ],
              )
            else
              label,
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                spacing: 8,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.outcome.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SheetText.title.copyWith(color: colors.text),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.l10n.pointsBalance(
                  points: ChannelPointsSheet.formatPoints(widget.balance),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SheetText.tabular(
                  TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 13,
                    color: colors.secondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (!affordable)
              Text(
                context.l10n.pointsNeedAtLeast(points: _minimumStake),
                style: SheetText.body.copyWith(color: colors.secondary),
              )
            else ...[
              Semantics(
                container: true,
                label: context.l10n.pointsStake,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in _presets)
                      if (preset <= widget.balance)
                        SheetChoicePill(
                          label: ChannelPointsSheet.formatPoints(preset),
                          large: true,
                          tabular: true,
                          selected: _stake == preset,
                          onSelected: () => _setStake(preset),
                        ),
                    SheetChoicePill(
                      label: context.l10n.pointsMax,
                      large: true,
                      selected: _stake == widget.balance,
                      onSelected: () => _setStake(widget.balance),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SheetTextField(
                controller: _controller,
                label: context.l10n.pointsField,
                keyboardType: TextInputType.number,
                // A pasted "1,500" or "2e3" is not a stake.
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                fill: colors.field,
                textStyle: SheetText.tabular(
                  TextStyle(
                    fontFamily: OnsetTokens.bodyFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
                // An empty or unreadable field is no stake: keeping the
                // last one would leave "Bet 500" armed over a blank field.
                onChanged: (value) =>
                    setState(() => _stake = int.tryParse(value.trim()) ?? 0),
              ),
              const SizedBox(height: 10),
              Text(
                odds == null
                    ? context.l10n.pointsNoOdds
                    : context.l10n.pointsPaysAbout(
                        odds: localDecimal(odds.toStringAsFixed(2)),
                      ),
                style: TextStyle(
                  fontFamily: OnsetTokens.bodyFamily,
                  fontSize: 12,
                  height: 1.45,
                  color: colors.secondary,
                ),
              ),
              const SizedBox(height: 16),
              SheetButton(
                label: _stake > 0
                    ? context.l10n.pointsBetAmount(
                        points: ChannelPointsSheet.formatPoints(_stake),
                        count: _stake,
                      )
                    : context.l10n.pointsBet,
                large: true,
                expand: true,
                onPressed: canBet ? () => widget.onBet(_stake) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A reward: its tile, title and cost; dimmed and not
/// tappable when out of reach.
class RewardRow extends StatelessWidget {
  final PointsReward reward;
  final int? balance;

  /// Null when redeeming is not on offer.
  final ChannelEventsStore? store;
  final ChatStore? chatStore;

  const RewardRow({
    super.key,
    required this.reward,
    required this.balance,
    required this.store,
    this.chatStore,
  });

  /// What a tap does; null when the reward cannot be redeemed from here.
  VoidCallback? onTapFor(BuildContext context) =>
      store?.pointsActionInFlight == true ? null : _action(context);

  VoidCallback? _action(BuildContext context) {
    final events = store;
    // Out of reach means no tap target: offering one that can only fail is
    // worse than offering none.
    if (events == null ||
        !reward.affordableWith(balance) ||
        !reward.availableAt(clock.now())) {
      return null;
    }
    if (needsEmoteChoice(reward) && events.canUnlockEmotes) {
      return () => _chooseAndUnlock(context, events);
    }
    if (!reward.isRedeemable) return null;
    return () => _confirmAndRedeem(context, events);
  }

  String? _unavailable(AppLocalizations l, DateTime now) {
    if (reward.isPaused) return l.pointsRewardPaused;
    if (balance case final balance? when balance < reward.cost) {
      final missing = reward.cost - balance;
      return l.pointsRewardMissing(
        count: missing,
        points: ChannelPointsSheet.formatPoints(missing),
      );
    }
    final left = reward.cooldownLeft(now);
    if (left > Duration.zero) {
      return l.pointsRewardCooldown(time: formatTimeLeft(left));
    }
    if (!reward.isInStock && !_restocking(now)) return l.pointsRewardSoldOut;
    return null;
  }

  bool _restocking(DateTime now) {
    final ended = reward.cooldownExpiresAt;
    return ended != null && now.isBefore(ended.add(_restockWait));
  }

  @override
  Widget build(BuildContext context) => _EverySecond(
    ticking:
        reward.cooldownLeft(clock.now()) > Duration.zero ||
        (!reward.isInStock && _restocking(clock.now())),
    until: reward.cooldownExpiresAt,
    onEnd: store?.refreshPoints,
    builder: (now) => store == null
        ? _row(context, now)
        : Observer(builder: (context) => _row(context, now)),
  );

  Widget _row(BuildContext context, DateTime now) {
    final colors = SheetColors.of(context);
    final affordable = reward.affordableWith(balance);
    final unavailable = _unavailable(context.l10n, now);
    final action = _action(context);
    final onTap = store?.pointsActionInFlight == true ? null : action;
    final panel = SheetPresentation.isPanel(context);
    // Dimmed when out of reach, so the list reads at a glance rather than
    // needing the numbers compared one by one.
    final costColor = affordable ? colors.text : colors.tertiary;

    final dim = !affordable || !reward.availableAt(now);
    final fade = motionDuration(
      context,
      dim ? OnsetMotion.exit : OnsetMotion.enter,
    );
    Widget dimmed(Widget child) => AnimatedOpacity(
      opacity: dim ? 0.5 : 1,
      duration: fade,
      curve: OnsetMotion.standard,
      child: child,
    );

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: panel ? 56 : 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  dimmed(
                    Container(
                      width: panel ? 34 : 36,
                      height: panel ? 34 : 36,
                      decoration: BoxDecoration(
                        color: reward.backgroundColor ?? colors.raised,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: reward.imageUrl == null
                          ? null
                          : Image.network(
                              reward.imageUrl!,
                              fit: BoxFit.cover,
                              cacheWidth: decodeSize(context, panel ? 34 : 36),
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        dimmed(
                          Text(
                            reward.titleIn(context.l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: OnsetTokens.bodyFamily,
                              fontSize: panel ? 14 : 14.5,
                              fontWeight: FontWeight.w500,
                              color: colors.text,
                            ),
                          ),
                        ),
                        dimmed(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              _PointsRing(
                                size: panel ? 10 : 11,
                                stroke: 1.8,
                                color: costColor,
                              ),
                              Text(
                                ChannelPointsSheet.formatPoints(reward.cost),
                                style: SheetText.tabular(
                                  TextStyle(
                                    fontFamily: OnsetTokens.bodyFamily,
                                    fontSize: panel ? 12 : 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: costColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedSize(
                          duration: fade,
                          curve: OnsetMotion.standard,
                          alignment: AlignmentDirectional.topStart,
                          child: AnimatedSwitcher(
                            duration: fade,
                            switchInCurve: OnsetMotion.standard,
                            switchOutCurve: OnsetMotion.standard,
                            layoutBuilder: (current, previous) =>
                                Stack(children: [...previous, ?current]),
                            child: unavailable == null
                                ? const SizedBox(width: double.infinity)
                                : Text(
                                    unavailable,
                                    key: const ValueKey('unavailable'),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: SheetText.tabular(
                                      TextStyle(
                                        fontFamily: OnsetTokens.bodyFamily,
                                        fontSize: panel ? 12 : 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: colors.secondary,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (store?.redeemingRewardId == reward.id)
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    AnimatedOpacity(
                      opacity: action == null ? 0 : 1,
                      duration: fade,
                      curve: OnsetMotion.standard,
                      child: SheetGlyph(
                        SheetGlyphKind.chevronRight,
                        size: 18,
                        strokeWidth: 2,
                        color: colors.tertiary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _chooseAndUnlock(
    BuildContext context,
    ChannelEventsStore events,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final emoteId = await showOnsetSheet<String>(
      context: context,
      panel: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (sheetContext) => EmoteUnlockSheet(
        reward: reward,
        load: events.loadUnlockableEmotes,
        onUnlock: (id) => Navigator.of(sheetContext).pop(id),
      ),
    );
    if (emoteId == null) return;
    final result = await events.unlockChosenEmote(reward, emoteId);
    if (!messenger.mounted) return;
    if (result.isSuccess) {
      _say(messenger, messenger.context.l10n.emoteUnlockDone, success: true);
    } else {
      _report(messenger, result, redeemed: reward);
    }
  }

  Future<void> _confirmAndRedeem(
    BuildContext context,
    ChannelEventsStore events,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    final input = await showDialog<String?>(
      context: context,
      builder: (_) => _RedeemDialog(reward: reward, chatStore: chatStore),
    );

    // Null means dismissed. The dialog returns an empty string for a reward
    // that takes no text, which is a confirmation, not a cancellation.
    if (input == null) return;

    final result = await events.redeemReward(
      reward,
      userInput: input.isEmpty ? null : input,
    );
    _report(messenger, result, redeemed: reward);
  }
}

/// Confirms a redemption, and collects the viewer's text when the reward asks
/// for one.
///
/// A confirmation step rather than a bare tap because this spends a real
/// balance and there is no undo on Twitch's side.
class _RedeemDialog extends StatefulWidget {
  final PointsReward reward;
  final ChatStore? chatStore;

  const _RedeemDialog({required this.reward, this.chatStore});

  /// The longest reward message sent: past it a chat line is unreadable.
  static const maxMessageLength = 200;

  @override
  State<_RedeemDialog> createState() => _RedeemDialogState();
}

class _RedeemDialogState extends State<_RedeemDialog> {
  late final _controller = TextEditingController()
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needsInput = widget.reward.requiresInput;
    final prompt = widget.reward.prompt?.trim() ?? '';
    final colors = SheetColors.of(context);

    return OnsetDialog(
      title: widget.reward.titleIn(context.l10n),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: widget.reward.backgroundColor ?? colors.raised,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: widget.reward.imageUrl == null
            ? null
            : Image.network(
                widget.reward.imageUrl!,
                fit: BoxFit.cover,
                cacheWidth: decodeSize(context, 40),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
      ),
      message: context.l10n.pointsSpend(
        points: ChannelPointsSheet.formatPoints(widget.reward.cost),
      ),
      content: needsInput || prompt.isNotEmpty
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (prompt.isNotEmpty)
                  Text(
                    prompt,
                    style: SheetText.body.copyWith(color: colors.body),
                  ),
                if (needsInput)
                  EmoteTextField(
                    chatStore: widget.chatStore,
                    controller: _controller,
                    field: SheetTextField(
                      controller: _controller,
                      label: context.l10n.pointsYourMessage,
                      autofocus: true,
                      maxLength: _RedeemDialog.maxMessageLength,
                      counter: true,
                    ),
                  ),
              ],
            )
          : null,
      actions: [
        SheetButton(
          label: context.l10n.commonCancel,
          tone: SheetButtonTone.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SheetButton(
          label: context.l10n.pointsRedeem,
          // Twitch rejects an empty prompt on a reward that requires one, so
          // the button waits rather than sending a request that cannot work.
          onPressed:
              needsInput && _controller.text.trim().isEmpty ||
                  _controller.text.characters.length >
                      _RedeemDialog.maxMessageLength
              ? null
              : () => Navigator.of(context).pop(_controller.text.trim()),
        ),
      ],
    );
  }
}

class ViewerTallies extends StatelessWidget {
  const ViewerTallies({super.key, this.bitsBalance, this.giftedHere = 0});

  final int? bitsBalance;
  final int giftedHere;

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final l = context.l10n;
    final style = SheetText.body.copyWith(color: colors.secondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        if (bitsBalance case final bits?)
          Row(
            key: const ValueKey('viewer-bits'),
            spacing: 6,
            children: [
              SheetGlyph(SheetGlyphKind.coin, color: colors.secondary),
              Flexible(
                child: Text(
                  l.pointsBitsBalance(
                    bits: ChannelPointsSheet.formatPoints(bits),
                  ),
                  style: style,
                ),
              ),
            ],
          ),
        if (giftedHere > 0)
          Row(
            key: const ValueKey('viewer-gifts'),
            spacing: 6,
            children: [
              SheetGlyph(SheetGlyphKind.gift, color: colors.secondary),
              Flexible(
                child: Text(
                  l.pointsGiftedHere(count: giftedHere),
                  style: style,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
