import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:intl/intl.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/drop_campaign.dart';
import 'package:onset/screens/settings/account/account_settings.dart';
import 'package:onset/screens/settings/account/twitch_tv_connect_sheet.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/drops_store.dart';
import 'package:onset/screens/settings/widgets/settings_glyph.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/settings/widgets/settings_list_select.dart';
import 'package:onset/screens/settings/widgets/settings_page.dart';
import 'package:onset/screens/vod/vod_time.dart';
import 'package:onset/widgets/onset_cached_network_image.dart';
import 'package:onset/widgets/twitch_web_page.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

enum DropsTab { inventory, campaigns }

void openDropsPage(BuildContext context, AuthStore authStore) =>
    openSettingsPage(
      context,
      id: SettingsPageId.drops,
      builder: (context) => DropsPage(authStore: authStore),
    );

class DropsPage extends StatefulWidget {
  const DropsPage({super.key, required this.authStore, this.store});

  final AuthStore authStore;
  final DropsStore? store;

  static ValueKey<String> claimKey(String dropId) =>
      ValueKey('drops-page-claim-$dropId');

  @override
  State<DropsPage> createState() => _DropsPageState();
}

class _DropsPageState extends State<DropsPage> {
  late final DropsStore? _store =
      widget.store ??
      switch (context.read<TwitchCommunityService?>()) {
        final community? => DropsStore(
          community: community,
          actions: context.read<TwitchViewerActionsService?>(),
          token: () => widget.authStore.twitchWebToken,
        ),
        null => null,
      };

  var _tab = DropsTab.inventory;

  @override
  void initState() {
    super.initState();
    _store?.refresh();
  }

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    await _store?.refresh();
  }

  Future<void> _open(Uri url, String title) async {
    if (url.host == 'twitch.tv' || url.host.endsWith('.twitch.tv')) {
      await TwitchWebPage.open(context, title: title, url: url);
    } else {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _claim(DropCampaign campaign, TimedDrop drop) async {
    final store = _store;
    if (store == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    final result = await store.claim(drop);
    if (result == null || messenger == null || !messenger.mounted) return;
    final link = campaign.accountLinkUrl;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.dropClaimResult(status: result.name)),
          action: switch (result) {
            DropClaimResult.integrityRefused => twitchTvConnectSnackAction(
              messenger.context,
            ),
            DropClaimResult.needsAccountLink when link != null =>
              SnackBarAction(
                label: l.dropsLinkAccount,
                onPressed: () => _open(link, campaign.name),
              ),
            _ => null,
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = _store;
    if (store == null || store.signedOut) {
      return SettingsGroupsView(
        children: [
          SettingsCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                Text(
                  l.dropsSignInForProgress,
                  style: SettingsText.body.copyWith(
                    color: SettingsColors.of(context).body,
                  ),
                ),
                SettingsButton(
                  label: l.commonConnectWithTwitch,
                  tone: SettingsButtonTone.primary,
                  onPressed: () async {
                    await openLogin(context);
                    if (!mounted) return;
                    setState(() {});
                    await _store?.refresh();
                  },
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Observer(
      builder: (context) {
        final waiting = store.loading && !store.loaded;
        return SettingsGroupsView(
          onRefresh: _refresh,
          children: [
            SettingsGroup(
              children: [
                SettingsListSelect<DropsTab>(
                  groupLabel: l.dropsTabsLabel,
                  value: _tab,
                  values: DropsTab.values,
                  labelOf: (tab) => switch (tab) {
                    DropsTab.inventory => l.dropsTabInventory,
                    DropsTab.campaigns => l.dropsTabCampaigns,
                  },
                  onChanged: (tab) => setState(() => _tab = tab),
                ),
              ],
            ),
            if (waiting)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator.adaptive()),
              )
            else if (_tab == DropsTab.inventory)
              ..._inventory(context, store)
            else
              ..._campaigns(context, store),
            SettingsGroup(
              children: [
                SettingsRow(
                  glyph: SettingsGlyphKind.dice,
                  title: l.dropsOpenOnTwitch,
                  end: SettingsRowEnd.external,
                  onTap: () =>
                      openTwitchAccountPage(context, TwitchAccountPage.drops),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Widget> _inventory(BuildContext context, DropsStore store) {
    final l = context.l10n;
    final inventory = store.inventory;
    if (inventory == null) {
      return [_message(context, SettingsGlyphKind.error, l.dropsLoadFailed)];
    }
    return [
      _section(
        context,
        l.dropsInProgress,
        inventory.inProgress.isEmpty
            ? _message(context, SettingsGlyphKind.dice, l.dropsNoneInProgress)
            : _grid([
                for (final campaign in inventory.inProgress)
                  _ProgressCard(
                    campaign: campaign,
                    claimingDropId: store.claimingDropId,
                    onClaim: (drop) => _claim(campaign, drop),
                    onLink: (url) => _open(url, campaign.name),
                  ),
              ]),
      ),
      if (inventory.obtained.isEmpty)
        _section(
          context,
          l.dropsObtained,
          _message(context, SettingsGlyphKind.sparkle, l.dropsNoneObtained),
        )
      else
        SettingsGroup(
          title: l.dropsObtained,
          children: [
            for (final reward in inventory.obtained)
              _RewardRow(
                reward: reward,
                onTap: switch (reward.accountLinkUrl) {
                  final link? when !reward.isConnected => () => _open(
                    link,
                    reward.name,
                  ),
                  _ => null,
                },
              ),
          ],
        ),
    ];
  }

  List<Widget> _campaigns(BuildContext context, DropsStore store) {
    final l = context.l10n;
    final campaigns = store.campaigns;
    if (campaigns == null) {
      return [_message(context, SettingsGlyphKind.error, l.dropsLoadFailed)];
    }
    if (campaigns.isEmpty) {
      return [_message(context, SettingsGlyphKind.dice, l.dropsNoCampaigns)];
    }
    return [
      _grid([
        for (final campaign in campaigns)
          _CampaignCard(
            campaign: campaign,
            onTap: switch (campaign.isAccountConnected == false
                ? campaign.accountLinkUrl ?? campaign.detailsUrl
                : campaign.detailsUrl ?? campaign.accountLinkUrl) {
              final url? => () => _open(url, campaign.name),
              null => null,
            },
          ),
      ]),
    ];
  }

  static Widget _section(BuildContext context, String title, Widget child) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [SettingsSectionLabel(title), child],
      );

  static Widget _grid(List<Widget> children) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final columns = (constraints.maxWidth / 340).floor().clamp(1, 3);
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );

  static Widget _message(
    BuildContext context,
    SettingsGlyphKind glyph,
    String text,
  ) {
    final colors = SettingsColors.of(context);
    return SettingsCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 12,
        children: [
          SettingsGlyph(glyph, color: colors.secondary),
          Expanded(
            child: Text(
              text,
              style: SettingsText.body.copyWith(color: colors.body),
            ),
          ),
        ],
      ),
    );
  }
}

String _date(BuildContext context, DateTime date) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(date.toLocal());

class _Thumb extends StatelessWidget {
  const _Thumb(this.url, {required this.width, required this.height});

  final Uri? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: SettingsColors.of(context).tile);
    final url = this.url;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: width,
          height: height,
          child: url == null
              ? placeholder
              : OnsetCachedNetworkImage(
                  imageUrl: url.toString(),
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => placeholder,
                  errorWidget: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.campaign,
    required this.claimingDropId,
    required this.onClaim,
    required this.onLink,
  });

  final DropCampaign campaign;
  final String? claimingDropId;
  final ValueChanged<TimedDrop> onClaim;
  final ValueChanged<Uri> onLink;

  @override
  Widget build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final ends = campaign.endAt;
    final link = campaign.accountLinkUrl;
    return SettingsCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              _Thumb(
                campaign.imageUrl ?? campaign.boxArtUrl,
                width: 44,
                height: 44,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      campaign.name,
                      style: SettingsText.row.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      [
                        if (campaign.gameName.isNotEmpty) campaign.gameName,
                        if (ends != null)
                          l.dropsEndsOn(date: _date(context, ends)),
                      ].join(' · '),
                      style: SettingsText.detail.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          for (final drop in campaign.drops) _drop(context, drop),
          if (campaign.isAccountConnected == false && link != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SettingsButton(
                label: l.dropsLinkAccount,
                onPressed: () => onLink(link),
              ),
            ),
        ],
      ),
    );
  }

  Widget _drop(BuildContext context, TimedDrop drop) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final state = drop.state;
    final percent = (drop.fraction * 100).floor();
    final detail = switch (state) {
      DropState.claimed => l.dropsClaimed,
      DropState.locked => l.dropsLocked,
      _ when drop.requiredMinutes > 0 && drop.requiredMinutes % 60 == 0 =>
        l.dropsWatchHours(percent: percent, hours: drop.requiredMinutes ~/ 60),
      _ when drop.requiredMinutes > 0 => l.dropsWatchMinutes(
        percent: percent,
        minutes: drop.requiredMinutes,
      ),
      _ when drop.requiredSubs > 0 => l.dropsSubsProgress(
        current: drop.progress?.subs ?? 0,
        total: drop.requiredSubs,
      ),
      _ => null,
    };
    final claiming = claimingDropId == drop.id;
    return Row(
      spacing: 12,
      children: [
        _Thumb(drop.rewardImageUrl, width: 36, height: 36),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: [
              Text(
                drop.rewardName,
                style: SettingsText.row.copyWith(
                  color: colors.text,
                  fontSize: 14,
                ),
              ),
              Semantics(
                label: drop.rewardName,
                value: l.dropsProgressValue(percent: percent),
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: drop.fraction,
                      minHeight: 4,
                      color: SettingsColors.accentOf(context),
                      backgroundColor: colors.hairline,
                    ),
                  ),
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: SettingsText.detail.copyWith(color: colors.secondary),
                ),
            ],
          ),
        ),
        if (state == DropState.claimable)
          claiming
              ? Semantics(
                  label: l.dropsClaimName(name: drop.rewardName),
                  child: const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : Semantics(
                  container: true,
                  button: true,
                  label: l.dropsClaimName(name: drop.rewardName),
                  excludeSemantics: true,
                  onTap: claimingDropId == null ? () => onClaim(drop) : null,
                  child: SettingsButton(
                    key: DropsPage.claimKey(drop.id),
                    label: l.dropsClaim,
                    tone: SettingsButtonTone.primary,
                    onPressed: claimingDropId == null
                        ? () => onClaim(drop)
                        : null,
                  ),
                ),
      ],
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.reward, required this.onTap});

  final DropReward reward;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final awarded = reward.lastAwardedAt;
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: colors.pressed,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
        child: Row(
          spacing: 12,
          children: [
            _Thumb(reward.imageUrl, width: 44, height: 44),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    reward.name,
                    style: SettingsText.row.copyWith(color: colors.text),
                  ),
                  Text(
                    [
                      if (reward.gameName.isNotEmpty) reward.gameName,
                      if (awarded != null) formatTimeAgo(awarded, l),
                    ].join(' · '),
                    style: SettingsText.detail.copyWith(
                      color: colors.secondary,
                    ),
                  ),
                  if (!reward.isConnected)
                    Text(
                      l.dropsConnectionRequired,
                      style: SettingsText.detail.copyWith(
                        color: SettingsColors.accentOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              SettingsGlyph(
                SettingsGlyphKind.external,
                size: 17,
                color: colors.tertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign, required this.onTap});

  final DropCampaign campaign;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = SettingsColors.of(context);
    final l = context.l10n;
    final starts = campaign.startAt;
    final ends = campaign.endAt;
    return SettingsCard(
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: colors.pressed,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 12,
            children: [
              _Thumb(
                campaign.boxArtUrl ?? campaign.imageUrl,
                width: 54,
                height: 72,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      campaign.name,
                      style: SettingsText.row.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (campaign.gameName.isNotEmpty)
                      Text(
                        campaign.gameName,
                        style: SettingsText.detail.copyWith(color: colors.body),
                      ),
                    if (starts != null && ends != null)
                      Text(
                        l.dropsCampaignDates(
                          start: _date(context, starts),
                          end: _date(context, ends),
                        ),
                        style: SettingsText.detail.copyWith(
                          color: colors.secondary,
                        ),
                      )
                    else if (ends != null)
                      Text(
                        l.dropsEndsOn(date: _date(context, ends)),
                        style: SettingsText.detail.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                    if (switch (campaign.offer) {
                          CommunityDropsOffer(
                            kind: CommunityDropsOfferKind.watch,
                            :final amount,
                          ) =>
                            l.dropsRequirementWatch(minutes: amount),
                          CommunityDropsOffer(
                            kind: CommunityDropsOfferKind.subs,
                            :final amount,
                          ) =>
                            l.dropsRequirementSubs(count: amount),
                          _ => null,
                        }
                        case final requirement?)
                      Text(
                        requirement,
                        style: SettingsText.detail.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (onTap != null)
                SettingsGlyph(
                  SettingsGlyphKind.external,
                  size: 17,
                  color: colors.tertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
