import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/saved_channel_labels.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(SavedChannelLabels.reset);
  tearDown(SavedChannelLabels.reset);

  Future<SharedPreferences> prefs([Map<String, Object> saved = const {}]) {
    SharedPreferences.setMockInitialValues(saved);
    return SharedPreferences.getInstance();
  }

  test('kept on the device, except the session-only ones', () async {
    final saved = await prefs();
    SavedChannelLabels.restore(saved);
    SavedChannelLabels.hidden.add('1', ['Gambling', '#paid']);
    SavedChannelLabels.hidden.add('2', ['#paid']);
    expect(SavedChannelLabels.hidden.covers('1', ['#paid']), isTrue);

    SavedChannelLabels.reset();
    SavedChannelLabels.restore(saved);
    expect(SavedChannelLabels.hidden.covers('1', ['Gambling']), isTrue);
    expect(SavedChannelLabels.hidden.covers('1', ['#paid']), isFalse);
    expect(SavedChannelLabels.hidden.covers('2', ['#paid']), isFalse);
    expect(SavedChannelLabels.accepted.covers('1', ['Gambling']), isFalse);
  });

  test('a channel keeps every label seen, no label covers nothing', () {
    SavedChannelLabels.accepted
      ..add('1', ['Gambling'])
      ..add('1', ['SexualThemes'])
      ..add('', ['Gambling']);
    expect(
      SavedChannelLabels.accepted.covers('1', ['SexualThemes', 'Gambling']),
      isTrue,
    );
    expect(SavedChannelLabels.accepted.covers('1', const []), isFalse);
    expect(SavedChannelLabels.accepted.covers('', ['Gambling']), isFalse);
  });

  test('damaged data is read as nothing', () async {
    SavedChannelLabels.restore(
      await prefs({
        'accepted_content_warnings': '{"1": 3, "2": ["Gambling"]}',
        'hidden_audience_labels': 'not json',
      }),
    );
    expect(SavedChannelLabels.accepted.covers('1', ['Gambling']), isFalse);
    expect(SavedChannelLabels.accepted.covers('2', ['Gambling']), isTrue);
    expect(SavedChannelLabels.hidden.covers('1', ['Gambling']), isFalse);
  });

  test('only the latest channels are kept', () {
    for (var i = 0; i <= SavedChannelLabels.maxChannels; i++) {
      SavedChannelLabels.accepted.add('$i', ['Gambling']);
    }
    expect(SavedChannelLabels.accepted.covers('0', ['Gambling']), isFalse);
    expect(SavedChannelLabels.accepted.covers('1', ['Gambling']), isTrue);
  });
}
