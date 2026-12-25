import 'package:flutter/material.dart';
import 'package:onset/l10n/l10n.dart';

/// A reward a channel offers for channel points.
@immutable
class PointsReward {
  final String id;
  final String title;
  final int cost;
  final bool isEnabled;

  /// Whether redeeming asks the viewer to type something.
  final bool requiresInput;

  /// The colour the streamer chose for the reward's tile.
  final Color? backgroundColor;

  /// Artwork, when the streamer uploaded any. Twitch returns null for rewards
  /// left with the default icon.
  final String? imageUrl;

  /// Set for Twitch's built-in rewards — `CHOSEN_SUB_EMOTE_UNLOCK` and the
  /// rest — and null for a reward the streamer wrote themselves.
  ///
  /// The distinction matters because they are spent through different
  /// mutations: `redeemCommunityPointsCustomReward` takes custom rewards only,
  /// the highlighted message goes through `sendHighlightedChatMessage`, and
  /// the other built-in ones through `unlockChosenSubscriberEmote` and
  /// friends, which need an emote chosen first.
  final String? automaticType;

  final String? prompt;
  final bool isPaused;
  final bool isInStock;
  final DateTime? cooldownExpiresAt;

  const PointsReward({
    required this.id,
    required this.title,
    required this.cost,
    this.isEnabled = true,
    this.requiresInput = false,
    this.backgroundColor,
    this.imageUrl,
    this.automaticType,
    this.prompt,
    this.isPaused = false,
    this.isInStock = true,
    this.cooldownExpiresAt,
  });

  bool get isAutomatic => automaticType != null;

  /// Whether this app can currently spend on it.
  ///
  /// False for the built-in rewards other than the highlighted message: their
  /// mutations exist and were verified by name, but each needs a picker this
  /// app does not have yet. Showing them without a tap target is honest;
  /// offering one that cannot work is not.
  bool get isRedeemable => !isAutomatic || isHighlight;

  bool get isHighlight => automaticType == highlightType;

  static const highlightType = 'SEND_HIGHLIGHTED_MESSAGE';

  /// Whether [balance] is enough to redeem this.
  bool affordableWith(int? balance) => balance != null && balance >= cost;

  Duration cooldownLeft(DateTime now) {
    final ends = cooldownExpiresAt;
    if (ends == null || !ends.isAfter(now)) return Duration.zero;
    final millis = ends.difference(now).inMilliseconds;
    return Duration(seconds: (millis + 999) ~/ 1000);
  }

  bool availableAt(DateTime now) =>
      !isPaused && isInStock && cooldownLeft(now) == Duration.zero;

  static PointsReward? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    if (id is! String || title is! String) return null;

    final image = json['image'];
    return PointsReward(
      id: id,
      title: title,
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      isEnabled: json['isEnabled'] as bool? ?? true,
      requiresInput: json['isUserInputRequired'] as bool? ?? false,
      backgroundColor: _hexColor(json['backgroundColor'] as String?),
      imageUrl: image is Map<String, dynamic> ? image['url'] as String? : null,
      prompt: json['prompt'] is String ? json['prompt'] as String : null,
      isPaused: json['isPaused'] == true,
      isInStock: json['isInStock'] != false,
      cooldownExpiresAt: json['cooldownExpiresAt'] is String
          ? DateTime.tryParse(json['cooldownExpiresAt'] as String)
          : null,
    );
  }

  /// Parses one of Twitch's built-in rewards.
  ///
  /// Returns null for the power-ups. Measured on a live channel: an animated
  /// message, a gigantified emote and an on-screen celebration all come back
  /// with `cost: null`, because they are bought with bits and not with points.
  /// A null cost is therefore the discriminant between the two currencies —
  /// reading it as zero would list three free rewards that cannot be redeemed.
  static PointsReward? tryParseAutomatic(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    if (id is! String || type is! String) return null;

    final cost = (json['cost'] as num?)?.toInt();
    if (cost == null) return null;

    final image = json['defaultImage'] ?? json['image'];
    return PointsReward(
      id: id,
      title: automaticRewardTitle(type),
      cost: cost,
      isEnabled: json['isEnabled'] as bool? ?? true,
      imageUrl: image is Map<String, dynamic> ? image['url'] as String? : null,
      automaticType: type,
      requiresInput: type == highlightType,
    );
  }

  /// Twitch's own name for a built-in reward, in [l]'s language (the one
  /// on screen by default).
  ///
  /// These carry no title over the wire, so an unknown type falls back to its readable identifier rather
  /// than to a blank row.
  static String automaticRewardTitle(String type, [AppLocalizations? l]) {
    final kind = switch (type) {
      'SEND_HIGHLIGHTED_MESSAGE' => 'highlight',
      'RANDOM_SUB_EMOTE_UNLOCK' => 'randomEmote',
      'CHOSEN_SUB_EMOTE_UNLOCK' => 'chosenEmote',
      'CHOSEN_MODIFIED_SUB_EMOTE_UNLOCK' => 'modifiedEmote',
      'SINGLE_MESSAGE_BYPASS_SUB_MODE' => 'subOnlyMessage',
      _ => null,
    };
    if (kind == null) return type.toLowerCase().replaceAll('_', ' ');
    return (l ?? L10n.current).pointsAutomaticReward(type: kind);
  }

  /// Its name in [l]'s language: the streamer's title, or Twitch's name for
  /// a built-in reward.
  String titleIn(AppLocalizations l) => switch (automaticType) {
    final type? => automaticRewardTitle(type, l),
    null => title,
  };
}

/// One side of a prediction.
@immutable
class PredictionOutcome {
  final String id;
  final String title;

  /// Twitch's own colour name — `BLUE` or `PINK`.
  final String color;

  /// Points staked on this outcome, across everyone.
  final int totalPoints;

  /// How many people backed it.
  final int totalUsers;

  const PredictionOutcome({
    required this.id,
    required this.title,
    required this.color,
    this.totalPoints = 0,
    this.totalUsers = 0,
  });

  /// The payout multiplier shown to viewers, given the whole pot.
  ///
  /// Returns null when nothing is staked yet: Twitch shows no odds at that
  /// point either, and a "1x" would wrongly suggest a break-even bet.
  double? odds(int potTotal) {
    if (totalPoints <= 0 || potTotal <= 0) return null;
    return potTotal / totalPoints;
  }

  static PredictionOutcome? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    if (id is! String || title is! String) return null;

    return PredictionOutcome(
      id: id,
      title: title,
      color: json['color'] as String? ?? 'BLUE',
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A prediction viewers can bet channel points on.
@immutable
class Prediction {
  final String id;
  final String title;

  /// `ACTIVE` while betting is open, `LOCKED` once closed, `RESOLVED` when
  /// paid out, `CANCELED` when refunded.
  final String status;

  final List<PredictionOutcome> outcomes;

  final String? creatorId;

  final String? creatorName;

  const Prediction({
    required this.id,
    required this.title,
    required this.status,
    this.outcomes = const [],
    this.creatorId,
    this.creatorName,
  });

  bool get isOpen => status == 'ACTIVE';
  bool get isLocked => status == 'LOCKED';

  /// Everything staked across all outcomes.
  int get totalPoints =>
      outcomes.fold(0, (sum, outcome) => sum + outcome.totalPoints);

  int get totalUsers =>
      outcomes.fold(0, (sum, outcome) => sum + outcome.totalUsers);

  static Prediction? tryParse(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    if (id is! String || title is! String) return null;

    final rawOutcomes = json['outcomes'];
    final creator = json['createdBy'];
    return Prediction(
      id: id,
      title: title,
      status: json['status'] as String? ?? 'ACTIVE',
      creatorId: creator is Map ? creator['id'] as String? : null,
      creatorName: creator is Map ? creator['displayName'] as String? : null,
      outcomes: rawOutcomes is List
          ? rawOutcomes
                .whereType<Map<String, dynamic>>()
                .map(PredictionOutcome.tryParse)
                .nonNulls
                .toList()
          : const [],
    );
  }
}

/// Everything the channel points panel needs for one channel.
@immutable
class CommunityPointsContext {
  /// The viewer's balance, or null when signed out — Twitch returns null for
  /// `self` rather than an error, so an absent balance is normal, not a fault.
  final int? balance;

  /// What the streamer named their points, e.g. "Tomcoins".
  final String? pointsName;

  /// The icon the streamer chose for their points.
  final String? pointsImageUrl;

  final List<PointsReward> rewards;
  final List<Prediction> predictions;

  /// The bonus chest waiting to be collected, when there is one.
  ///
  /// Twitch offers it for a couple of minutes at a time, so this is null far
  /// more often than not — an absent claim is the normal state, not a fault.
  final String? availableClaimId;

  const CommunityPointsContext({
    this.balance,
    this.pointsName,
    this.pointsImageUrl,
    this.rewards = const [],
    this.predictions = const [],
    this.availableClaimId,
  });

  bool get hasClaim => availableClaimId != null;

  /// The streamer's own points icon at a given density.
  ///
  /// Twitch hands back the 1x URL and publishes the denser copies beside it —
  /// verified on a live icon: `icon-1`, `icon-2` and `icon-4` all resolve,
  /// `icon-3` is a 404. A URL that does not match the pattern is returned
  /// untouched, and every caller falls back to a plain icon if the image fails
  /// to load, so a change in this convention costs sharpness, not the feature.
  String? pointsImageUrlAt(int scale) {
    final url = pointsImageUrl;
    if (url == null) return null;
    if (scale == 1) return url;

    return url.replaceFirst(
      RegExp(r'icon-1\.png$'),
      'icon-${scale == 4 ? 4 : 2}.png',
    );
  }

  static const empty = CommunityPointsContext();

  bool get hasAnything =>
      balance != null || rewards.isNotEmpty || predictions.isNotEmpty;

  /// The prediction worth showing: the open one, else the locked one.
  Prediction? get activePrediction {
    for (final prediction in predictions) {
      if (prediction.isOpen) return prediction;
    }
    for (final prediction in predictions) {
      if (prediction.isLocked) return prediction;
    }
    return null;
  }
}

const emoteUnlockRewardTypes = {
  'RANDOM_SUB_EMOTE_UNLOCK',
  'CHOSEN_SUB_EMOTE_UNLOCK',
  'CHOSEN_MODIFIED_SUB_EMOTE_UNLOCK',
};

bool unlocksEmotes(String? automaticType) =>
    emoteUnlockRewardTypes.contains(automaticType);

enum PointsActionStatus {
  success,

  /// Twitch demanded an integrity attestation this client does not produce.
  integrityRefused,

  /// The token was missing, expired or rejected.
  notAuthenticated,

  /// The request never reached a verdict — no network, timeout, bad status.
  network,

  /// A refusal we have not seen before. [PointsActionResult.rawCode] has it.
  unknown,

  tvSessionRefused,

  tvSessionExpired,
}

/// The outcome of spending points.
@immutable
class PointsActionResult {
  final PointsActionStatus status;

  /// Exactly what Twitch said, kept even on success (where it is null) so a
  /// surprising refusal can be read off the screen instead of the logs.
  final String? rawCode;

  const PointsActionResult(this.status, [this.rawCode]);

  static const ok = PointsActionResult(PointsActionStatus.success);

  /// The code the store answers with when another action is still running.
  /// Ours, not Twitch's: nothing was sent, so nothing was refused.
  static const busyCode = 'busy';

  static const tvSessionRefusedCode = 'tv_session_refused';

  static const tvSessionExpiredCode = 'tv_session_expired';

  bool get isSuccess => status == PointsActionStatus.success;

  bool get needsTvConnect =>
      status == PointsActionStatus.integrityRefused ||
      status == PointsActionStatus.tvSessionExpired;

  /// Classifies what [_mutate] returned.
  ///
  /// Matching is done on substrings and case-insensitively because these are
  /// human-readable server messages, not a stable code enum: the observed
  /// integrity refusal arrives as the sentence `failed integrity check`.
  ///
  /// Only refusals actually observed against the live endpoint are given a
  /// case. Inventing more would be guessing at strings we have never seen, and
  /// a wrong guess here silently relabels a real error.
  factory PointsActionResult.fromError(String? code) {
    if (code == null) return ok;

    if (code == tvSessionRefusedCode) {
      return PointsActionResult(PointsActionStatus.tvSessionRefused, code);
    }
    if (code == tvSessionExpiredCode) {
      return PointsActionResult(PointsActionStatus.tvSessionExpired, code);
    }

    final normalised = code.toLowerCase();

    if (normalised.contains('integrity')) {
      return PointsActionResult(PointsActionStatus.integrityRefused, code);
    }
    if (normalised.contains('unauthenticated') ||
        normalised.contains('unauthorized') ||
        normalised.contains('login')) {
      return PointsActionResult(PointsActionStatus.notAuthenticated, code);
    }
    if (code == 'request_failed') {
      return PointsActionResult(PointsActionStatus.network, code);
    }
    return PointsActionResult(PointsActionStatus.unknown, code);
  }

  /// What to put in front of the viewer, in [l]'s language. Twitch's own
  /// code for an unknown refusal is shown as it is.
  ///
  /// The integrity case says who refused and why rather than blaming the app:
  /// nothing is broken here, and no amount of retrying will change it.
  String text(AppLocalizations l) =>
      status == PointsActionStatus.unknown && rawCode == busyCode
      ? l.pointsBusy
      : l.pointsResult(
          status: status.name,
          reason: rawCode ?? l.pointsNoReason,
        );

  String redeemText(AppLocalizations l, {required String reward}) {
    if (isSuccess) return l.pointsRedeemed(reward: reward);
    final code = rawCode;
    return status == PointsActionStatus.unknown &&
            code != null &&
            code != busyCode
        ? l.pointsRedeemRefused(code: code)
        : text(l);
  }

  /// [text] in the language on screen.
  String get message => text(L10n.current);
}

Color? _hexColor(String? hex) {
  if (hex == null) return null;
  final cleaned = hex.replaceFirst('#', '').trim();
  if (cleaned.length != 6) return null;
  final value = int.tryParse(cleaned, radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

enum PredictionRestriction { none, moderator, regionLocked, categoryLocked }

PredictionRestriction predictionRestrictionOf(Object? raw) => switch (raw) {
  'CAN_MANAGE_PREDICTIONS' => PredictionRestriction.moderator,
  'REGION_LOCKED' => PredictionRestriction.regionLocked,
  'CATEGORY_REGION_LOCKED' => PredictionRestriction.categoryLocked,
  _ => PredictionRestriction.none,
};

@immutable
class PredictionAccess {
  final PredictionRestriction restriction;
  final bool? hasAcceptedTerms;
  final bool temporaryBadgeEnabled;

  const PredictionAccess({
    this.restriction = PredictionRestriction.none,
    this.hasAcceptedTerms,
    this.temporaryBadgeEnabled = true,
  });

  static const unknown = PredictionAccess();

  bool get isSpectator =>
      restriction == PredictionRestriction.regionLocked ||
      restriction == PredictionRestriction.categoryLocked;

  bool get needsTerms => hasAcceptedTerms == false;

  PredictionAccess withTermsAccepted() => PredictionAccess(
    restriction: restriction,
    hasAcceptedTerms: true,
    temporaryBadgeEnabled: temporaryBadgeEnabled,
  );

  PredictionAccess withRestriction(PredictionRestriction value) =>
      PredictionAccess(
        restriction: value,
        hasAcceptedTerms: hasAcceptedTerms,
        temporaryBadgeEnabled: temporaryBadgeEnabled,
      );

  static PredictionAccess fromBody(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return unknown;
    final user = data['currentUser'];
    final settings = user is Map ? user['predictionsSettings'] : null;
    final event = data['predictionEvent'];
    final self = event is Map ? event['self'] : null;
    return PredictionAccess(
      restriction: predictionRestrictionOf(
        self is Map ? self['restriction'] : null,
      ),
      hasAcceptedTerms: settings is Map
          ? settings['hasAcceptedTOS'] as bool?
          : null,
      temporaryBadgeEnabled: settings is Map
          ? settings['isTemporaryChatBadgeEnabled'] as bool? ?? true
          : true,
    );
  }
}

String predictionRefusalKind(String? code) => switch (code) {
  'MUST_ACCEPT_TOS' => 'mustAcceptTerms',
  'REGION_LOCKED' => 'regionLocked',
  'CATEGORY_REGION_LOCKED' => 'categoryLocked',
  'EVENT_MANAGER' => 'manager',
  'SPECTATOR_MODE_DUPLICATE' => 'spectatorDuplicate',
  'SPECTATOR_MODE_INELIGIBLE' => 'spectatorIneligible',
  'NOT_ENOUGH_POINTS' => 'notEnoughPoints',
  'EVENT_NOT_ACTIVE' => 'notActive',
  'MAX_POINTS_PER_EVENT' => 'maxPoints',
  'MULTIPLE_OUTCOMES' => 'multipleOutcomes',
  _ => 'other',
};
