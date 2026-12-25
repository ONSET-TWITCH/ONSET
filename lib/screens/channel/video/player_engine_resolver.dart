import 'package:onset/screens/settings/stores/settings_store.dart';

/// Picks the player engine that can actually run on this platform.
///
/// The Amazon IVS engine has a native player on Android and iOS only, so any
/// other platform uses the Twitch web player instead of spinning forever.
/// [forceWeb] is set after a runtime fallback.
PlayerEngine resolvePlayerEngine({
  required PlayerEngine setting,
  required bool hasIvs,
  required bool forceWeb,
}) {
  if (forceWeb) return PlayerEngine.twitchWeb;
  if (setting == PlayerEngine.ivs && !hasIvs) return PlayerEngine.twitchWeb;
  return setting;
}
