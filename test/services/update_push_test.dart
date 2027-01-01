import 'package:flutter_test/flutter_test.dart';
import 'package:onset/services/onset_updater.dart';
import 'package:onset/services/update_push.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('updateTopic', () {
    test('names one topic per repository, in the characters FCM allows', () {
      expect(
        updateTopic('JLmehdi92/frostyv2-lab'),
        'updates-JLmehdi92_frostyv2-lab',
      );
      expect(updateTopic('ONSET-TWITCH/ONSET'), 'updates-ONSET-TWITCH_ONSET');
    });

    test('keeps the lab and the public release apart', () {
      expect(
        updateTopic('JLmehdi92/frostyv2-lab'),
        isNot(updateTopic('ONSET-TWITCH/ONSET')),
      );
    });

    test('matches the topic the build workflow sends to', () {
      expect(updateTopic('a b/c+d'), 'updates-a_b_c_d');
    });
  });

  test('forgetLastCheck lets the next check ask GitHub again', () async {
    SharedPreferences.setMockInitialValues({
      'onset_update_last_check': 1,
      'onset_update_postponed_build': 2042,
    });
    await OnsetUpdater.forgetLastCheck();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('onset_update_last_check'), isNull);
    expect(prefs.getInt('onset_update_postponed_build'), 2042);
  });

  test('a badge only, or no checks: no notification either', () {
    expect(updateNoticeWanted(null), isTrue);
    expect(updateNoticeWanted('{}'), isTrue);
    expect(updateNoticeWanted('oops'), isTrue);
    expect(updateNoticeWanted('{"updateNotice": "offer"}'), isTrue);
    expect(updateNoticeWanted('{"updateNotice": "badge"}'), isFalse);
    expect(updateNoticeWanted('{"updateNotice": "off"}'), isFalse);
  });

  test('only a message that names a build is an update push', () {
    expect(isUpdatePush({'build': '2042'}), isTrue);
    expect(isUpdatePush({}), isFalse);
    expect(isUpdatePush({'build': 'soon'}), isFalse);
  });
}
