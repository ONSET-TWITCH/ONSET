import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/community_points.dart';

import '../fixtures/prediction_gql_payloads.dart';

void main() {
  group('PointsActionResult', () {
    test('a busy refusal says an action is already running', () {
      const busy = PointsActionResult(PointsActionStatus.unknown, 'busy');

      expect(busy.message, 'Already in progress.');
      expect(PointsActionResult.fromError('busy').message, busy.message);
    });
  });

  test('fromError classifies what Twitch says', () {
    const table = {
      'failed integrity check': PointsActionStatus.integrityRefused,
      'Integrity': PointsActionStatus.integrityRefused,
      'UNAUTHENTICATED': PointsActionStatus.notAuthenticated,
      'unauthorized': PointsActionStatus.notAuthenticated,
      'please login': PointsActionStatus.notAuthenticated,
      'request_failed': PointsActionStatus.network,
      'NOT_ENOUGH_POINTS': PointsActionStatus.unknown,
      'unknown_error': PointsActionStatus.unknown,
    };
    for (final MapEntry(:key, :value) in table.entries) {
      final result = PointsActionResult.fromError(key);
      expect(result.status, value, reason: key);
      expect(result.rawCode, key);
      expect(result.isSuccess, isFalse);
    }

    expect(PointsActionResult.fromError(null), PointsActionResult.ok);
    expect(PointsActionResult.ok.isSuccess, isTrue);
  });

  test('each outcome has its own wording', () {
    expect(PointsActionResult.ok.message, 'Done.');
    expect(
      PointsActionResult.fromError('failed integrity check').message,
      contains('anti-bot'),
    );
    expect(
      PointsActionResult.fromError('unauthorized').message,
      contains('Log in again'),
    );
    expect(
      PointsActionResult.fromError('request_failed').message,
      'Couldn’t reach Twitch. Check your balance before trying again: it may '
      'have gone through.',
    );
    expect(
      PointsActionResult.fromError('NOT_ENOUGH_POINTS').message,
      'Twitch refused: NOT_ENOUGH_POINTS',
    );
    expect(
      const PointsActionResult(PointsActionStatus.unknown).message,
      'Twitch refused: no reason given',
    );
  });

  test('a refusal through the connected Twitch session does not ask to '
      'connect one, and an expired session asks to reconnect it', () {
    final french = lookupAppLocalizations(const Locale('fr'));
    final refused = PointsActionResult.fromError(
      PointsActionResult.tvSessionRefusedCode,
    );
    final expired = PointsActionResult.fromError(
      PointsActionResult.tvSessionExpiredCode,
    );

    expect(refused.status, PointsActionStatus.tvSessionRefused);
    expect(
      refused.message,
      'Twitch refused this with the error “failed integrity check”. '
      'Try again in a few minutes.',
    );
    expect(
      refused.text(french),
      'Twitch a refusé cette action avec l’erreur '
      '«\u00a0failed integrity check\u00a0». '
      'Réessayez dans quelques minutes.',
    );
    expect(refused.needsTvConnect, isFalse);
    expect(expired.status, PointsActionStatus.tvSessionExpired);
    expect(
      expired.redeemText(L10n.english, reward: 'Hydrate'),
      'Your Twitch session expired. Reconnect it, then try again.',
    );
    expect(
      expired.text(french),
      'Votre session Twitch a expiré. Reconnectez-la, puis réessayez.',
    );
    expect(expired.needsTvConnect, isTrue);
    expect(
      PointsActionResult.fromError('failed integrity check').needsTvConnect,
      isTrue,
    );
    expect(
      PointsActionResult.fromError('unauthorized').needsTvConnect,
      isFalse,
    );
  });

  test('a redeem names its reward, words the refusals Twitch documents, '
      'and keeps any other code', () {
    final english = L10n.english;
    final french = lookupAppLocalizations(const Locale('fr'));
    String redeem(String? code, [AppLocalizations? l]) =>
        PointsActionResult.fromError(
          code,
        ).redeemText(l ?? english, reward: 'Hydrate');

    expect(redeem(null), 'Redeemed “Hydrate”');
    expect(
      redeem(null, french),
      'Récompense échangée\u00a0: «\u00a0Hydrate\u00a0»',
    );
    expect(
      redeem('MAX_PER_USER_PER_STREAM'),
      'You’ve redeemed this reward as many times as this stream allows.',
    );
    expect(
      redeem('NOT_ENOUGH_POINTS', french),
      'Vous n’avez pas assez de points pour cette récompense.',
    );
    expect(
      redeem('PROPERTIES_MISMATCH'),
      'This reward just changed. Check it, then try again.',
    );
    expect(
      redeem('PROPERTIES_MISMATCH', french),
      'Cette récompense vient de changer. Vérifiez-la, puis réessayez.',
    );
    for (final code in const [
      'NOT_FOUND',
      'FORBIDDEN',
      'NOT_ENOUGH_POINTS',
      'PROPERTIES_MISMATCH',
      'DUPLICATE_TRANSACTION',
      'TRANSACTION_IN_PROGRESS',
      'DISABLED',
      'STREAM_NOT_LIVE',
      'MAX_PER_STREAM',
      'USER_BANNED',
      'CHANNEL_SETTINGS',
      'MESSAGE_IS_COMMAND',
      'MAX_PER_USER_PER_STREAM',
      'GLOBAL_COOLDOWN',
    ]) {
      for (final l in [english, french]) {
        expect(redeem(code, l), isNot(contains(code)), reason: code);
      }
    }
    expect(redeem('SOMETHING_NEW'), 'Twitch refused: SOMETHING_NEW');
    expect(
      redeem('SOMETHING_NEW', french),
      'Twitch a refusé\u00a0: SOMETHING_NEW',
    );
    expect(redeem('busy'), 'Already in progress.');
    expect(redeem('request_failed'), contains('Check your balance'));
    expect(redeem('failed integrity check'), contains('anti-bot'));
  });

  group('PointsReward.tryParse', () {
    test('needs an id and a title', () {
      expect(PointsReward.tryParse({'title': 'x', 'cost': 1}), isNull);
      expect(PointsReward.tryParse({'id': 'x', 'cost': 1}), isNull);
      expect(PointsReward.tryParse({'id': 1, 'title': 'x'}), isNull);
    });

    test('reads a custom reward, defaulting what is missing', () {
      final reward = PointsReward.tryParse({'id': 'r', 'title': 'Hydrate'})!;

      expect(reward.cost, 0);
      expect(reward.isEnabled, isTrue);
      expect(reward.requiresInput, isFalse);
      expect(reward.backgroundColor, isNull);
      expect(reward.imageUrl, isNull);
      expect(reward.isAutomatic, isFalse);
      expect(reward.isRedeemable, isTrue);
      expect(reward.prompt, isNull);
      expect(reward.isPaused, isFalse);
      expect(reward.isInStock, isTrue);
      expect(reward.cooldownExpiresAt, isNull);
      expect(reward.availableAt(DateTime.utc(2026)), isTrue);
    });

    test('reads the prompt and the availability', () {
      final reward = PointsReward.tryParse({
        'id': 'r',
        'title': 'T',
        'prompt': 'Say hi',
        'isPaused': true,
        'isInStock': false,
        'cooldownExpiresAt': '2026-12-15T20:04:12Z',
      })!;

      expect(reward.prompt, 'Say hi');
      expect(reward.isPaused, isTrue);
      expect(reward.isInStock, isFalse);
      expect(reward.cooldownExpiresAt, DateTime.utc(2026, 12, 15, 20, 4, 12));
    });

    test('wrongly typed availability never drops the reward', () {
      final reward = PointsReward.tryParse({
        'id': 'r',
        'title': 'T',
        'prompt': 5,
        'isPaused': 'yes',
        'isInStock': null,
        'cooldownExpiresAt': 'soon',
      })!;

      expect(reward.prompt, isNull);
      expect(reward.isPaused, isFalse);
      expect(reward.isInStock, isTrue);
      expect(reward.cooldownExpiresAt, isNull);
    });

    test('a cooldown counts whole seconds up, and ends at its time', () {
      final ends = DateTime.utc(2026, 12, 15, 20, 4, 12);
      final reward = PointsReward.tryParse({
        'id': '969a0a2b-c7d6-4896-921f-5b1681ece658',
        'title': 'VlP king of the hill',
        'cost': 500000,
        'isEnabled': true,
        'isUserInputRequired': false,
        'backgroundColor': '#3E98F7',
        'image': null,
        'isPaused': false,
        'isInStock': false,
        'cooldownExpiresAt': '2026-12-15T20:04:12Z',
      })!;

      expect(
        reward.cooldownLeft(ends.subtract(const Duration(milliseconds: 1))),
        const Duration(seconds: 1),
      );
      expect(
        reward.cooldownLeft(ends.subtract(const Duration(minutes: 4))),
        const Duration(minutes: 4),
      );
      expect(
        reward.availableAt(ends.subtract(const Duration(seconds: 1))),
        isFalse,
      );
      expect(reward.cooldownLeft(ends), Duration.zero);
      expect(reward.availableAt(ends), isFalse);
      expect(
        reward.cooldownLeft(ends.add(const Duration(hours: 1))),
        Duration.zero,
      );
    });

    test('a cooled reward is available again only once Twitch puts it back '
        'in stock, since it may also have reached its stream limit', () {
      final now = DateTime.utc(2026, 12, 15, 22, 46, 34);
      expect(
        PointsReward(
          id: '8c265bad',
          title: 'T',
          cost: 1,
          isInStock: false,
          cooldownExpiresAt: DateTime.utc(2026, 12, 15, 22, 38, 20),
        ).availableAt(now),
        isFalse,
      );
      expect(
        PointsReward.tryParse({
          'id': '8c265bad',
          'title': 'T',
          'isInStock': true,
          'cooldownExpiresAt': null,
        })!.availableAt(now),
        isTrue,
      );
    });

    test('a paused or sold-out reward is not available', () {
      final now = DateTime.utc(2026);

      expect(
        const PointsReward(
          id: 'r',
          title: 'T',
          cost: 1,
          isPaused: true,
        ).availableAt(now),
        isFalse,
      );
      expect(
        const PointsReward(
          id: 'r',
          title: 'T',
          cost: 1,
          isInStock: false,
        ).availableAt(now),
        isFalse,
      );
    });

    test('reads the colour and the image', () {
      final reward = PointsReward.tryParse({
        'id': 'r',
        'title': 'T',
        'cost': 250.0,
        'isEnabled': false,
        'isUserInputRequired': true,
        'backgroundColor': '#00FF7F',
        'image': {'url': 'https://x/img.png'},
      })!;

      expect(reward.cost, 250);
      expect(reward.isEnabled, isFalse);
      expect(reward.requiresInput, isTrue);
      expect(reward.backgroundColor, const Color(0xFF00FF7F));
      expect(reward.imageUrl, 'https://x/img.png');
    });

    test('a malformed colour is no colour', () {
      for (final hex in ['#FFF', 'not-hex', '#GGGGGG', '#1234567']) {
        expect(
          PointsReward.tryParse({
            'id': 'r',
            'title': 'T',
            'backgroundColor': hex,
          })!.backgroundColor,
          isNull,
          reason: hex,
        );
      }
    });
  });

  group('PointsReward.tryParseAutomatic', () {
    test('needs an id and a type', () {
      expect(PointsReward.tryParseAutomatic({'type': 'X', 'cost': 1}), isNull);
      expect(PointsReward.tryParseAutomatic({'id': 'a', 'cost': 1}), isNull);
    });

    test('a null cost is a bits power-up and is dropped', () {
      expect(
        PointsReward.tryParseAutomatic({
          'id': 'a',
          'type': 'GIGANTIFY_AN_EMOTE',
          'cost': null,
        }),
        isNull,
      );
    });

    test('takes its title from the type and its default image', () {
      final reward = PointsReward.tryParseAutomatic({
        'id': 'a',
        'type': 'SEND_HIGHLIGHTED_MESSAGE',
        'cost': 300,
        'defaultImage': {'url': 'https://x/default.png'},
        'image': {'url': 'https://x/custom.png'},
      })!;

      expect(reward.title, 'Highlight my message');
      expect(reward.cost, 300);
      expect(reward.imageUrl, 'https://x/default.png');
      expect(reward.automaticType, 'SEND_HIGHLIGHTED_MESSAGE');
      expect(reward.isAutomatic, isTrue);
      expect(reward.isRedeemable, isTrue);
      expect(reward.requiresInput, isTrue);
    });

    test('other built-in rewards still need their picker', () {
      final reward = PointsReward.tryParseAutomatic({
        'id': 'b',
        'type': 'RANDOM_SUB_EMOTE_UNLOCK',
        'cost': 300,
      })!;

      expect(reward.isRedeemable, isFalse);
      expect(reward.requiresInput, isFalse);
    });

    test('falls back to the image without a default one', () {
      final reward = PointsReward.tryParseAutomatic({
        'id': 'a',
        'type': 'X',
        'cost': 1,
        'image': {'url': 'https://x/custom.png'},
      })!;

      expect(reward.imageUrl, 'https://x/custom.png');
    });
  });

  test('automaticRewardTitle names the known types, reads the others', () {
    expect(
      PointsReward.automaticRewardTitle('RANDOM_SUB_EMOTE_UNLOCK'),
      'Unlock a random sub emote',
    );
    expect(
      PointsReward.automaticRewardTitle('CHOSEN_SUB_EMOTE_UNLOCK'),
      'Choose an emote to unlock',
    );
    expect(
      PointsReward.automaticRewardTitle('CHOSEN_MODIFIED_SUB_EMOTE_UNLOCK'),
      'Modify a single emote',
    );
    expect(
      PointsReward.automaticRewardTitle('SINGLE_MESSAGE_BYPASS_SUB_MODE'),
      'Send a message in sub-only mode',
    );
    expect(
      PointsReward.automaticRewardTitle('SOME_NEW_THING'),
      'some new thing',
    );
  });

  test('affordableWith needs a balance at least the cost', () {
    const reward = PointsReward(id: 'r', title: 'T', cost: 100);

    expect(reward.affordableWith(null), isFalse);
    expect(reward.affordableWith(99), isFalse);
    expect(reward.affordableWith(100), isTrue);
    expect(reward.affordableWith(5000), isTrue);
  });

  test('odds are the pot over the outcome, none without stakes', () {
    const outcome = PredictionOutcome(
      id: 'o',
      title: 'Yes',
      color: 'BLUE',
      totalPoints: 1000,
    );
    const empty = PredictionOutcome(id: 'e', title: 'No', color: 'PINK');

    expect(outcome.odds(4000), 4.0);
    expect(outcome.odds(0), isNull);
    expect(empty.odds(4000), isNull);
  });

  test('activePrediction prefers the open one, then the locked one', () {
    const resolved = Prediction(id: 'r', title: 'R', status: 'RESOLVED');
    const locked = Prediction(id: 'l', title: 'L', status: 'LOCKED');
    const open = Prediction(id: 'o', title: 'O', status: 'ACTIVE');

    expect(
      const CommunityPointsContext(
        predictions: [resolved, locked, open],
      ).activePrediction,
      open,
    );
    expect(
      const CommunityPointsContext(
        predictions: [resolved, locked],
      ).activePrediction,
      locked,
    );
    expect(
      const CommunityPointsContext(predictions: [resolved]).activePrediction,
      isNull,
    );
  });

  test('pointsImageUrlAt swaps in the denser icons Twitch publishes', () {
    const context = CommunityPointsContext(
      pointsImageUrl: 'https://cdn.example/points/icon-1.png',
    );

    expect(
      context.pointsImageUrlAt(1),
      'https://cdn.example/points/icon-1.png',
    );
    expect(
      context.pointsImageUrlAt(2),
      'https://cdn.example/points/icon-2.png',
    );
    expect(
      context.pointsImageUrlAt(4),
      'https://cdn.example/points/icon-4.png',
    );
    // icon-3 does not exist on Twitch's CDN.
    expect(
      context.pointsImageUrlAt(3),
      'https://cdn.example/points/icon-2.png',
    );

    const other = CommunityPointsContext(
      pointsImageUrl: 'https://cdn.example/points/custom.png',
    );
    expect(other.pointsImageUrlAt(4), 'https://cdn.example/points/custom.png');
    expect(CommunityPointsContext.empty.pointsImageUrlAt(2), isNull);
  });

  group('prediction access', () {
    test('reads the terms and the restriction', () {
      final access = PredictionAccess.fromBody(
        predictionAccessResponse(
          hasAcceptedTerms: false,
          restriction: 'CATEGORY_REGION_LOCKED',
        ),
      );

      expect(access.needsTerms, isTrue);
      expect(access.temporaryBadgeEnabled, isFalse);
      expect(access.restriction, PredictionRestriction.categoryLocked);
      expect(access.isSpectator, isTrue);
    });

    test('a signed-out or failed read restricts nothing', () {
      final access = PredictionAccess.fromBody(
        anonymousPredictionAccessResponse,
      );

      expect(access.needsTerms, isFalse);
      expect(access.isSpectator, isFalse);
      expect(access.restriction, PredictionRestriction.none);
      expect(
        PredictionAccess.fromBody('nope').restriction,
        PredictionRestriction.none,
      );
    });

    test('maps every restriction Twitch names', () {
      expect(
        predictionRestrictionOf('CAN_MANAGE_PREDICTIONS'),
        PredictionRestriction.moderator,
      );
      expect(
        predictionRestrictionOf('REGION_LOCKED'),
        PredictionRestriction.regionLocked,
      );
      expect(
        predictionRestrictionOf('SOMETHING_NEW'),
        PredictionRestriction.none,
      );
    });

    test('accepting the terms and a learnt restriction stick', () {
      const access = PredictionAccess(hasAcceptedTerms: false);

      expect(access.withTermsAccepted().needsTerms, isFalse);
      expect(
        access.withRestriction(PredictionRestriction.regionLocked).isSpectator,
        isTrue,
      );
    });

    test('names each refusal, and leaves the rest as Twitch said it', () {
      expect(predictionRefusalKind('MUST_ACCEPT_TOS'), 'mustAcceptTerms');
      expect(predictionRefusalKind('EVENT_MANAGER'), 'manager');
      expect(
        predictionRefusalKind('SPECTATOR_MODE_DUPLICATE'),
        'spectatorDuplicate',
      );
      expect(predictionRefusalKind('request_failed'), 'other');
      expect(predictionRefusalKind(null), 'other');
    });

    test('a prediction keeps who created it', () {
      final prediction = Prediction.tryParse({
        'id': 'p',
        'title': 'T',
        'createdBy': {'id': '7', 'displayName': 'Mod'},
      })!;

      expect(prediction.creatorId, '7');
      expect(prediction.creatorName, 'Mod');
      expect(Prediction.tryParse({'id': 'p', 'title': 'T'})!.creatorId, isNull);
    });
  });
}
