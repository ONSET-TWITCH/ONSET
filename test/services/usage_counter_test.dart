import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/services/usage_counter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements TwitchApi {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockApi api;
  late DateTime now;
  late bool enabled;
  late DateTime? installed;
  late int infoReads;

  setUp(() {
    api = _MockApi();
    now = DateTime.utc(2027, 1, 10, 12);
    enabled = true;
    installed = DateTime.utc(2027, 1, 10, 11);
    infoReads = 0;
    SharedPreferences.setMockInitialValues({});
    when(
      () => api.countDevice(
        os: any(named: 'os'),
        version: any(named: 'version'),
        gap: any(named: 'gap'),
      ),
    ).thenAnswer((_) async {});
  });

  UsageCounter counter() => UsageCounter(
    api: api,
    enabled: () => enabled,
    now: () => now,
    info: () async {
      infoReads++;
      return PackageInfo(
        appName: 'ONSET',
        packageName: 'app.onset',
        version: '1.3.4',
        buildNumber: '2010',
        installTime: installed,
      );
    },
  );

  List<int> gaps() => verify(
    () => api.countDevice(
      os: any(named: 'os'),
      version: '1.3.4',
      gap: captureAny(named: 'gap'),
    ),
  ).captured.cast<int>();

  void nothingSent() => verifyNever(
    () => api.countDevice(
      os: any(named: 'os'),
      version: any(named: 'version'),
      gap: any(named: 'gap'),
    ),
  );

  test('only the public releases count, never the lab, a fork or a local '
      'build', () {
    expect(UsageCounter.countsBuildsOf('ONSET-TWITCH/ONSET'), isTrue);
    expect(UsageCounter.countsBuildsOf('JLmehdi92/frostyv2-lab'), isFalse);
    expect(UsageCounter.countsBuildsOf('someone/ONSET'), isFalse);
    expect(UsageCounter.countsBuildsOf(''), isFalse);
  });

  test('counts once a day, however often the app comes back', () async {
    final usage = counter();
    await usage.count();
    for (var i = 0; i < 20; i++) {
      now = now.add(const Duration(minutes: 30));
      await usage.count();
    }
    expect(gaps(), [0]);
    expect(infoReads, 1);

    now = DateTime.utc(2027, 1, 11, 0, 1);
    await usage.count();
    expect(gaps(), [1]);
  });

  test('a new start on the same day counts nothing more', () async {
    await counter().count();
    expect(gaps(), [0]);
    await counter().count();
    nothingSent();
  });

  test('says how many days went by since the last count, 31 at most', () async {
    await counter().count();
    now = now.add(const Duration(days: 9));
    await counter().count();
    now = now.add(const Duration(days: 200));
    await counter().count();
    expect(gaps(), [0, 9, 31]);
  });

  test('an install older than the counter is not a new one', () async {
    installed = DateTime.utc(2026, 11, 30);
    await counter().count();
    expect(gaps(), [-1]);
  });

  test('an install with no known date is not a new one', () async {
    installed = null;
    await counter().count();
    expect(gaps(), [-1]);
  });

  test('a clock set back still counts one day, never a wrong number', () async {
    await counter().count();
    now = now.subtract(const Duration(days: 40));
    await counter().count();
    expect(gaps(), [0, 1]);
  });

  test('off: nothing is sent, read or kept', () async {
    enabled = false;
    await counter().count();
    nothingSent();
    expect(infoReads, 0);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  test('a failure is silent, and tried again an hour later at most', () async {
    when(
      () => api.countDevice(
        os: any(named: 'os'),
        version: any(named: 'version'),
        gap: any(named: 'gap'),
      ),
    ).thenThrow(const ApiException('offline'));
    final usage = counter();
    await usage.count();
    now = now.add(const Duration(minutes: 59));
    await usage.count();
    expect(gaps(), [0]);

    now = now.add(const Duration(minutes: 1));
    await usage.count();
    expect(gaps(), [0]);
  });

  test('two calls at once send one count', () async {
    final usage = counter();
    await Future.wait([usage.count(), usage.count()]);
    expect(gaps(), [0]);
  });
}
