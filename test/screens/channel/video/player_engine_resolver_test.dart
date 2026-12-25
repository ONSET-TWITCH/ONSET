import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/player_engine_resolver.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';

void main() {
  group('resolvePlayerEngine', () {
    test('keeps the chosen engine where IVS has a native player', () {
      for (final engine in PlayerEngine.values) {
        expect(
          resolvePlayerEngine(setting: engine, hasIvs: true, forceWeb: false),
          engine,
        );
      }
    });

    test('never uses IVS where it has no native player', () {
      expect(
        resolvePlayerEngine(
          setting: PlayerEngine.ivs,
          hasIvs: false,
          forceWeb: false,
        ),
        PlayerEngine.twitchWeb,
      );
    });

    test('keeps mpv and web where IVS has no native player', () {
      expect(
        resolvePlayerEngine(
          setting: PlayerEngine.nativeLowLatency,
          hasIvs: false,
          forceWeb: false,
        ),
        PlayerEngine.nativeLowLatency,
      );
      expect(
        resolvePlayerEngine(
          setting: PlayerEngine.twitchWeb,
          hasIvs: false,
          forceWeb: false,
        ),
        PlayerEngine.twitchWeb,
      );
    });

    test('forceWeb always wins', () {
      for (final engine in PlayerEngine.values) {
        for (final android in [true, false]) {
          expect(
            resolvePlayerEngine(
              setting: engine,
              hasIvs: android,
              forceWeb: true,
            ),
            PlayerEngine.twitchWeb,
          );
        }
      }
    });
  });
}
