import 'package:flutter/material.dart';
import 'package:onset/theme.dart';

/// Twitch API client ID.
const clientId = String.fromEnvironment('CLIENT_ID');

/// ONSET's token proxy (tool/token_proxy/), which hands logged-out viewers
/// a Twitch app access token: it holds the client secret, so the APK carries
/// none. Must be `https://`. Empty in a build without one: logged-out
/// features that need Helix then fail quietly, and the rest of the app,
/// logging in included, works.
const tokenProxyUrl = String.fromEnvironment('TOKEN_PROXY_URL');

/// Read-only GitHub token for in-app updates, set by the update workflow
/// only while the repository is private. Empty in a build made while it is
/// public (which reads the public releases anonymously) and in local builds.
const updateToken = String.fromEnvironment('UPDATE_TOKEN');

/// The `owner/name` repository whose releases carry ONSET updates. Empty in
/// local builds, which then never look for updates.
const updateRepo = String.fromEnvironment('UPDATE_REPO');

const patchNumber = int.fromEnvironment('PATCH_NUMBER');

const patchSuffix = patchNumber > 0 ? '.$patchNumber' : '';

/// ONSET's public source code, linked from Settings › About ("Source code").
/// Empty hides the row.
const onsetRepoUrl = 'https://github.com/ONSET-TWITCH/ONSET';

/// BTTV emotes with zero width to allow for overlaying other emotes.
const zeroWidthEmotes = [
  'SoSnowy',
  'IceCold',
  'SantaHat',
  'TopHat',
  'ReinDeer',
  'CandyCane',
  'cvMask',
  'cvHazmat',
];

/// Regex for matching strings that contain lower or upper case English characters.
final regexEnglish = RegExp(r'[a-zA-Z]');

/// Regex for matching strings that contain only numeric characters.
final regexNumbersOnly = RegExp(r'^\d+$');

/// Regex for matching URLs and file names in text.
final regexLink = RegExp(
  r'(?<![A-Za-z0-9_.-])' // left boundary
  r'(?:' // ───────── URL ─────────
  r'(?:www\.)?' // optional www.
  r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+'
  r'[A-Za-z]{2,63}' // TLD
  r'(?::\d{1,5})?' // optional :port
  r'(?:/[^\s]*)?' // optional path / query / hash
  r'|' // ───── file names ──────
  r'[A-Za-z0-9_-]+\.(?:' // bare `doom.exe`, `logo.png`, …
  r'exe|png|jpe?g|gif|bmp|webp|mp4|avi|zip|rar|pdf'
  r')'
  r')'
  r'(?![A-Za-z0-9-])', // right boundary
  caseSensitive: false,
);

/// Standard corner radius for card thumbnails and box art.
///
/// Deliberately the small radius, not [OnsetTokens.radiusCard]: thumbnails and
/// box art sit directly on the background, not inside a Material card, so the
/// tighter corner is what reads right at list density.
const kCardBorderRadius = BorderRadius.all(
  Radius.circular(OnsetTokens.radiusSmall),
);

/// The default badge width and height.
const defaultBadgeSize = 18.0;

/// The default emote width and height when none are provided.
const defaultEmoteSize = 28.0;

/// Available named chat colors for Twitch users.
const chatColorNames = [
  'blue',
  'blue_violet',
  'cadet_blue',
  'chocolate',
  'coral',
  'dodger_blue',
  'firebrick',
  'golden_rod',
  'green',
  'hot_pink',
  'orange_red',
  'red',
  'sea_green',
  'spring_green',
  'yellow_green',
];

/// Color values for the named chat colors.
const Map<String, Color> chatColorValues = {
  'blue': Color(0xFF0000FF),
  'blue_violet': Color(0xFF8A2BE2),
  'cadet_blue': Color(0xFF5F9EA0),
  'chocolate': Color(0xFFD2691E),
  'coral': Color(0xFFFF7F50),
  'dodger_blue': Color(0xFF1E90FF),
  'firebrick': Color(0xFFB22222),
  'golden_rod': Color(0xFFDAA520),
  'green': Color(0xFF008000),
  'hot_pink': Color(0xFFFF69B4),
  'orange_red': Color(0xFFFF4500),
  'red': Color(0xFFFF0000),
  'sea_green': Color(0xFF2E8B57),
  'spring_green': Color(0xFF00FF7F),
  'yellow_green': Color(0xFF9ACD32),
};

/// Public Client-ID of the Twitch website (not a secret), for anonymous
/// Twitch GQL and realtime requests.
const kTwitchWebClientId = 'kimne78kx3ncx6brgo4mv6wki5h1ko';

const kTwitchGqlUrl = 'https://gql.twitch.tv/gql';

const kTwitchTvClientId = 'ue6666qo983tsx6so1t0vnawi233wa';
