import 'package:flutter_test/flutter_test.dart';
import 'package:onset/services/player_switch_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

PlayerSwitch _entry(int i) => PlayerSwitch(
  at: DateTime.fromMillisecondsSinceEpoch(1000 * i),
  channel: 'channel$i',
  reason: PlayerSwitchReason.values[i % PlayerSwitchReason.values.length],
  detail: i.isEven ? 'ERROR $i' : '',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the newest first, with its reason and detail', () async {
    await PlayerSwitchLog.add(_entry(1));
    await PlayerSwitchLog.add(_entry(2));
    final entries = await PlayerSwitchLog.read();
    expect(entries.map((e) => e.channel), ['channel2', 'channel1']);
    expect(entries.first.reason, _entry(2).reason);
    expect(entries.first.detail, 'ERROR 2');
    expect(entries.first.at, _entry(2).at);
  });

  test('only the last ones are kept', () async {
    for (var i = 0; i < PlayerSwitchLog.maxEntries + 5; i++) {
      await PlayerSwitchLog.add(_entry(i));
    }
    expect(await PlayerSwitchLog.read(), hasLength(PlayerSwitchLog.maxEntries));
  });

  test('cleared', () async {
    await PlayerSwitchLog.add(_entry(1));
    await PlayerSwitchLog.clear();
    expect(await PlayerSwitchLog.read(), isEmpty);
  });

  test('damaged data is skipped', () async {
    SharedPreferences.setMockInitialValues({
      'player_switches':
          '[1, {"at": 5}, {"at": 5, "channel": "a", "reason": "?"}, '
          '{"at": 5, "channel": "a", "reason": "manual"}]',
    });
    expect(await PlayerSwitchLog.read(), hasLength(1));
    SharedPreferences.setMockInitialValues({'player_switches': 'nope'});
    expect(await PlayerSwitchLog.read(), isEmpty);
  });
}
