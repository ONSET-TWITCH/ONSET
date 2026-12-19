import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/resub_notification.dart';

import '../fixtures/community_gql_payloads.dart';

void main() {
  test('reads the shareable resub with its months and token', () {
    final resub = ResubNotification.tryParse(resubNotificationResponse);

    expect(resub, isNotNull);
    expect(resub!.months, 14);
    expect(resub.tokenId, 'token-1');
    expect(resub.isGift, isFalse);
  });

  test('nothing to share for an anonymous or empty answer', () {
    expect(
      ResubNotification.tryParse(anonymousResubNotificationResponse),
      isNull,
    );
    expect(ResubNotification.tryParse(noResubNotificationResponse), isNull);
    expect(ResubNotification.tryParse({'errors': []}), isNull);
    expect(ResubNotification.tryParse('nonsense'), isNull);
  });

  Map<String, Object?> withToken(String token) => {
    'data': {
      'user': {
        'self': {
          'resubNotification': {'months': 3, 'token': token},
        },
      },
    },
  };

  test('keeps any token Twitch sends, base64 included', () {
    expect(
      ResubNotification.tryParse(withToken('aGk+L3Rva2Vu/x=='))?.tokenId,
      'aGk+L3Rva2Vu/x==',
    );
  });

  test('refuses an empty or oversized token', () {
    expect(ResubNotification.tryParse(withToken('')), isNull);
    expect(ResubNotification.tryParse(withToken('a' * 257)), isNull);
  });
}
