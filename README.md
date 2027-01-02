<div align="center">

<img src=".github/assets/onset-logo.png" width="120" alt="The ONSET app icon: a black ON on a lime tile">

<h1>ONSET</h1>

<p><strong>A Twitch client for Android that plays close to live.</strong></p>

<p>Live channels play in a native low-latency player that shows your delay to
the streamer, next to a chat with 7TV, BTTV and FFZ emotes.</p>

<p>
  <a href="https://github.com/ONSET-TWITCH/ONSET/releases/latest"><img alt="Download for Android" height="52" src="https://img.shields.io/badge/Download_for-Android-C8FF3D?style=for-the-badge&labelColor=0A0A0A&logo=android&logoColor=C8FF3D"></a>
  &nbsp;
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/ONSET-TWITCH/ONSET"><img alt="Get it on Obtainium" height="52" src=".github/assets/badge_obtainium.png"></a>
</p>

<p>
  <a href="https://github.com/ONSET-TWITCH/ONSET/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/ONSET-TWITCH/ONSET?style=flat-square&labelColor=0A0A0A&color=C8FF3D&label=release&display_name=release"></a>
  <img alt="Android 7.0+ arm64" src="https://img.shields.io/badge/Android-7.0%2B_arm64-C8FF3D?style=flat-square&labelColor=0A0A0A&logo=android&logoColor=white">
  <a href="LICENSE"><img alt="License: AGPL-3.0-or-later" src="https://img.shields.io/badge/License-AGPL--3.0--or--later-C8FF3D?style=flat-square&labelColor=0A0A0A"></a>
</p>

<p>
  <img src=".github/assets/screenshots/player-phone.webp" width="150" alt="A live channel playing with the latency pill reading 1.5 seconds, and a chat full of 7TV emotes">
  &nbsp;
  <img src=".github/assets/screenshots/landscape-phone.webp" width="631" alt="A phone in landscape with the chat beside the video and the video stats showing a 1.5 second latency at 1080p60">
</p>

<p><sub>Free and open source. Website: <a href="https://onsetapp.app/">onsetapp.app</a>. On iPhone or iPad? <a href="https://testflight.apple.com/join/NpNZwVgT">Join the beta on TestFlight</a>.</sub></p>

</div>

---

## Install on Android

1. **Download** `onset-arm64.apk` from the
   [latest release](https://github.com/ONSET-TWITCH/ONSET/releases/latest) (under *Assets*). It is for Android
   phones and tablets with a 64-bit ARM (arm64) processor, running Android 7.0
   or later.
2. **Open the file.** If Android asks, allow installing apps from this
   source (your browser or file manager), then tap **Install**.
3. **Open ONSET**, tap **Next**, then **Log in with Twitch** to use your
   Twitch account. You can also tap **Skip** and log in later from
   Profile.

Updates then arrive inside the app (see
[How do updates work?](#faq) in the FAQ).

No Twitch developer account, Firebase project or build tools are needed to
use the app.

## Install on iPhone and iPad (beta)

1. Install Apple's free
   [TestFlight](https://apps.apple.com/app/testflight/id899247664) app.
2. Open the [ONSET beta link](https://testflight.apple.com/join/NpNZwVgT) on your
   iPhone or iPad (iOS 15 or later), then tap **Accept** and **Install**.

## Why ONSET

The Twitch web player, embedded in an app, keeps the picture several seconds
behind the broadcast. ONSET plays live streams with the **Amazon IVS player**
instead, built on the same video technology as Twitch, and keeps it near the
live edge.

- **Native player by default.** On Android, live channels open in the IVS
  player. It speeds up slightly or jumps ahead (your choice) when it falls
  behind, and reloads if it drifts too far.
- **The web player as a fallback.** The Twitch web player stays one switch
  away in *Settings › Video*. If the native player cannot get the stream or
  fails, the channel switches to the web player on its own, so a change on
  Twitch's side does not leave you without video.
- **Latency you can see.** The player overlay shows the measured delay to the
  broadcaster (on by default); tap it for live video stats. The chat can
  follow that delay, so messages line up with the picture.
- **A head start.** The stream's playback token is requested as soon as you
  press a stream card, before the channel screen opens.
- **Your streaks and points still count.** Watching in the native player sends
  the same minute-watched signal as the official app, so your watch streaks
  stay alive and channel points keep adding up.

## New in 1.3.6

- **Download past broadcasts** and watch them offline.
- **Swipe in landscape** to change the channel, the volume or the brightness.
- **Arrange Home**: thumbnail size, hidden tabs, tags and sections, and a
  compact header.
- **Dark backgrounds**: pure black for OLED screens, or your own color.
- **Notifications** show up again on new Android installs.

## New in 1.3.5

- **Watch streaks, channel points and Drops count in more places**: the mini
  player and multistream too. Twitch counts two streams at a time.
- **A stream comes back on its own** after your connection drops, and stays
  paused if you had paused it.
- **Automatic bonus collection** also works in the mini player, in multistream
  and in the background.
- **Casting** keeps counting your watch time after you leave the stream's page.

## New in 1.3.4

A quick update:

- **Multistream fits phones and tablets**, upright or on their side. You can
  make the stream you are listening to larger than the others.
- **Small fixes arrive on their own** on Android, without a new APK.
- **The APK is a third smaller**: 64 MB instead of 97.

## New in 1.3.3

- **Multistream.** Watch up to four live channels on one screen and tap the
  one you want to hear. Open it from the multistream button in the player, or
  press and hold a live channel's card.
- **Clip trimming in the app.** After you create a clip, pick its start, its
  end and its title, then publish it. You no longer go through the twitch.tv
  editor.
- **A Drops and rewards page** in *Settings › Account*, with your progress, a
  claim button and the open campaigns.
- **The back button keeps the live stream** in the mini player while you
  browse. You can turn that off in *Settings › Video*.
- **Automatic bonus collection** for channel points. It is off until you turn
  it on in *Settings › Chat*.
- **Holiday scenes on Home**, with snow until December 31, then fireworks
  until January 3. At midnight on New Year's Eve, by your phone's own clock,
  Home plays a short show once. If you are watching a stream or a VOD, you get
  a few seconds of fireworks over the video, and the show waits for you on
  Home. *Settings › General › Holiday effects* turns all of it off, and
  nothing plays when your phone is set to reduce motion.

The full list is in the [release notes](assets/release-notes.md).

## Live rewind

A second or two after you open a live channel, a rewind button (◀◀) appears in
the player controls. Tap it and a seek bar opens over the broadcast so far, so
you can scrub back to anything you missed, not just the last few seconds.

<p align="center">
  <img src=".github/assets/live-rewind.png" width="720" alt="A live channel in ONSET with the rewind button circled in the bottom player controls">
</p>

- **Scrub anywhere in the broadcast.** Drag the bar to any point, use the
  10-second skip buttons to step through, or tap the **LIVE** chip to jump
  straight back to the live edge.
- **Chat rewinds with you.** The messages replay from the moment you scrubbed
  to, and a banner lets you flip between that replay and live chat.
- **It keeps running where you'd expect.** Rewound playback carries on in the
  background and in picture-in-picture, same as live.
- **No latency cost.** At the live edge the player is as close to live as ever;
  rewinding never adds delay, and the LIVE chip drops you right back to the
  edge.
- **Works on sub-only VODs.** Channels that keep their past broadcasts for
  subscribers can still be rewound.

## ONSET and Frosty

ONSET started as a fork of [Frosty](https://github.com/tommyxchow/frosty), an
open-source Twitch client, and keeps its chat features: 7TV, BTTV and FFZ
emotes and badges, the emote menu, autocomplete and the chatter list. On
Android, the main differences are:

- **The Amazon IVS player**, with an automatic switch to the Twitch web player
  when it cannot get the stream or fails.
- **The delay measured by that player** shows in the player, and the chat can
  follow it.
- **Live rewind**, so you can scrub back through a live stream without leaving
  the live edge behind.
- **Multistream**, with up to four live channels on one screen.
- **Clip trimming and a Drops page** inside the app.
- **Layouts for phones and for tablets**, such as Settings with the sections
  beside the page.
- **English and French.**
- **In-app updates** from this repository's releases.

Frosty is available on iOS (App Store) and on Android (Google Play). ONSET is
Android only for now and is published through this repository's releases.

## Features

<table>
<tr>
<td width="50%" valign="top">
<b>Watching</b>
<ul>
<li>Low-latency IVS player, with the Twitch web player as fallback</li>
<li>Live rewind: scrub back through a live stream and catch up</li>
<li>Multistream: up to four live channels on one screen</li>
<li>Subscriber-only VODs play without a subscription</li>
<li>Watch streaks, Drops and channel points count in every player</li>
<li>Latency pill and video stats in the overlay</li>
<li>Picture-in-picture, a floating mini player, background audio</li>
<li>Landscape and full screen, with side or overlay chat</li>
<li>Past broadcasts with chat replay, followed videos</li>
<li>Clips: watch, create, trim and publish them</li>
</ul>
</td>
<td width="50%" valign="top">
<b>Chat</b>
<ul>
<li>7TV, BetterTTV and FrankerFaceZ emotes and badges</li>
<li>Emote menu, autocomplete for emotes and mentions</li>
<li>Swipe a message to delete or time out, with the moderator's name shown</li>
<li>Viewer history: a chatter's messages, timeouts and bans in the channel</li>
<li>Deleted-message reveal, chat delay synced to the stream</li>
<li>Creator goals above chat, share your sub anniversary from chat</li>
<li>Chatter list, filters, muted keywords, hide system messages</li>
</ul>
</td>
</tr>
<tr>
<td valign="top">
<b>Discovery</b>
<ul>
<li>Following, with Continue watching and followed categories</li>
<li>Live and top streams, categories, search, channel profiles</li>
<li>Hype trains, raids, polls, predictions, channel points, whispers</li>
<li>Drops and rewards: progress, claiming, open campaigns</li>
</ul>
</td>
<td valign="top">
<b>App</b>
<ul>
<li>Phone and tablet layouts, light and dark themes, custom accent</li>
<li>Follows the system's reduce-motion setting</li>
<li>Holiday scenes on Home, with a switch to turn them off</li>
<li>Go-live and mention notifications, schedule reminders</li>
<li>In-app updates from this project's releases, installed only when you tap Update</li>
</ul>
</td>
</tr>
</table>

## Screenshots

<table>
<tr>
<td width="33%" align="center" valign="top">
<img src=".github/assets/screenshots/home-phone.webp" alt="The Following feed on a phone: Continue watching, the live channels and the navigation bar"><br>
<sub>Following</sub>
</td>
<td width="33%" align="center" valign="top">
<img src=".github/assets/screenshots/chat-phone.webp" alt="The emote menu open on the 7TV tab, with Twitch, BTTV, FFZ and GIF tabs"><br>
<sub>Emote menu</sub>
</td>
<td width="33%" align="center" valign="top">
<img src=".github/assets/screenshots/settings-phone.webp" alt="The settings: General, Video, Chat, Notifications and updates"><br>
<sub>Settings</sub>
</td>
</tr>
</table>

<table>
<tr>
<td width="50%" align="center" valign="top">
<img src=".github/assets/screenshots/home-tablet.webp" alt="The Following feed on a tablet: a live stream in large, Continue watching and the live channels"><br>
<sub>Following on a tablet</sub>
</td>
<td width="50%" align="center" valign="top">
<img src=".github/assets/screenshots/player-tablet.webp" alt="The player on a tablet with its controls, the latency pill and the chat side by side"><br>
<sub>Player on a tablet</sub>
</td>
</tr>
<tr>
<td width="50%" align="center" valign="top">
<img src=".github/assets/screenshots/browse-tablet.webp" alt="Browse on a tablet: the category grid and the Just Chatting category"><br>
<sub>Browse on a tablet</sub>
</td>
<td width="50%" align="center" valign="top">
<img src=".github/assets/screenshots/settings-tablet.webp" alt="Settings on a tablet, with the sections beside the General page"><br>
<sub>Settings on a tablet</sub>
</td>
</tr>
</table>

<sub>Real screenshots of ONSET on Android, taken on live channels.</sub>

## FAQ

**Is it safe to install?**
ONSET is open source. Each APK is built by GitHub Actions from this
repository, signed with the project's release key, and published with a
SHA-256 checksum next to it (`onset-arm64.apk.sha256`), so you can check the
file you downloaded. It is not reviewed by an app store, so only install
APKs taken from this repository's releases.

**How do updates work?**
ONSET looks for a newer build when it starts and when it comes back to the
foreground (at most every 6 hours once it is up to date), and a notification
tells you when one is published. When one exists it shows **Update available**
with its size and its release notes. The first time you tap **Update**, ONSET asks
to be allowed to install apps: tap **Open settings**, turn on *Allow from this
source*, and come back. ONSET then downloads the update while you keep
watching, checks its SHA-256 and opens Android's installer, which asks you to
confirm. **Later** hides
that build for 24 hours. A download that does not match its checksum is
deleted and never installed. Small fixes skip all of that: ONSET downloads them
by itself (about 7 MB), checks that they carry the same signature as the app,
and uses them the next time it starts. If one keeps the app from starting, ONSET
drops it and goes back to the version you installed. You can also check by hand with **Check for updates** in the
Updates section of Settings. The same section lets you get only a badge on
Profile, or turn the automatic checks off.

**Do I need a Twitch account?**
No. Tap **Skip** at the log in step and you can watch live channels, read
the chat, browse and search. Log in with your Twitch account to chat, see the
channels you follow and use the moderation tools. You can log in later from
Profile.

**Which phones are supported?**
Phones and tablets running Android 7.0 or later with a 64-bit ARM (arm64)
processor. The APK has no 32-bit build, so 32-bit ARM devices are not
supported.

**Can I get updates through Obtainium?**
Yes. Add `https://github.com/ONSET-TWITCH/ONSET` in
[Obtainium](https://github.com/ImranR98/Obtainium), or tap the *Get it on
Obtainium* badge at the top of this page. ONSET's built-in updater keeps
working either way.

**Why isn't it on the Play Store?**
ONSET is an independent open-source client. It is distributed through this
repository's GitHub releases.

**Is there an iPhone version?**
Yes, as a public beta for iPhone and iPad (iOS 15 or later). Install Apple's
free [TestFlight](https://apps.apple.com/app/testflight/id899247664) app, then
open the [ONSET beta link](https://testflight.apple.com/join/NpNZwVgT).
Updates arrive through TestFlight.

**Found a bug or have an idea?**
[Open an issue](https://github.com/ONSET-TWITCH/ONSET/issues/new/choose) and pick *Bug report* or *Feature
request*. For a bug, say which device and Android version you use and what
you did just before it happened.

**Is ONSET affiliated with Twitch?**
No. It is an independent project, not affiliated with, endorsed by or
sponsored by Twitch.

## For developers

<img alt="Flutter 3.38.4" src="https://img.shields.io/badge/Flutter-3.38.4-C8FF3D?style=flat-square&labelColor=0A0A0A&logo=flutter&logoColor=white">

<details>
<summary><b>Build from source</b></summary>

### Getting started

1. Install Flutter **3.38.4** (Dart 3.10.3). Newer releases break
   `extended_text_field` and `simple_icons`; older ones break `app_links`.
2. Register an application in the
   [Twitch developer console](https://dev.twitch.tv/console) for logging in,
   to get its **Client ID**. The app needs no client secret.
3. Set up the token proxy, a small Cloudflare Worker that hands logged-out
   viewers a Twitch app token minted for a second Twitch application nobody
   logs in to (it holds that application's secret):
   [`tool/token_proxy/README.md`](tool/token_proxy/README.md). Without it the
   app still runs, but logged-out viewers get no Twitch emotes, badges,
   browsing or search.
4. Copy `.env.example` to `.env` and fill in `CLIENT_ID` and `TOKEN_PROXY_URL`
   (the Worker's `https://` address; the VS Code launch configurations read
   the file with `--dart-define-from-file=.env`).
5. Fetch the dependencies and generate the MobX / JSON code:

   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

6. Run or build:

   ```bash
   flutter run --dart-define=CLIENT_ID=<id> --dart-define=TOKEN_PROXY_URL=<https://worker-url>
   flutter build apk --release --dart-define=CLIENT_ID=<id> --dart-define=TOKEN_PROXY_URL=<https://worker-url>
   ```

   A release build without `android/key.properties` is signed with the debug
   key.

On Android (7.0 and later) the native player is drawn into a Flutter texture.
The repository also holds a Swift bridge for the same Amazon player on iOS,
used by the beta on TestFlight. The latest iOS changes are not merged here yet.

### Firebase (optional)

No Firebase project is committed. Without configuration the app runs with
crash reports, analytics and performance traces off, and the "Share crash logs
and analytics" setting has no effect. To enable them, create your own Firebase
project with an Android app `app.onset` (and an iOS app `app.onset` if needed)
and pass:

```bash
--dart-define=FIREBASE_API_KEY=<api key>
--dart-define=FIREBASE_APP_ID_ANDROID=<1:…:android:…>
--dart-define=FIREBASE_APP_ID_IOS=<1:…:ios:…>
--dart-define=FIREBASE_MESSAGING_SENDER_ID=<project number>
--dart-define=FIREBASE_PROJECT_ID=<project id>
--dart-define=FIREBASE_STORAGE_BUCKET=<bucket>   # optional
```

Placing your `google-services.json` in `android/app/` (git-ignored) also
applies the Firebase Gradle plugins (Crashlytics mapping upload, automatic
performance traces); the dart-defines are still what starts Firebase, and
native collection stays off until the app applies the setting. The update
workflow passes the same values from the `FIREBASE_*` repository secrets when
they exist (it writes no `google-services.json`, so its builds get none of the
Gradle plugins). This repository has them for Android, so the published
builds include Firebase, sending no crash reports, analytics or performance
data until the viewer turns the setting on. They also use Firebase Cloud
Messaging to receive the notification that a new build is out.

### Signed releases and in-app updates

Each push to `main` can build a signed arm64 APK and publish it as a
`build-N` release of this repository, with its SHA-256. Builds made by that
workflow check the latest release, download the APK, verify it and hand it to
the Android installer; local builds never check. The one-time setup (signing
key, secrets, public or private repository) is in
[docs/MISES_A_JOUR.md](docs/MISES_A_JOUR.md) (in French).

</details>

<details>
<summary><b>Project structure, development and contributing</b></summary>

### Project structure

```
lib/
  apis/        HTTP services (all extend BaseApiClient)
  models/      data models, with generated .g.dart files
  screens/     one folder per feature, with its own stores/ and widgets/
  services/    playback, real-time sockets, notifications, updates
  stores/      global MobX stores
  widgets/     widgets shared by several features
android/       host app and the native IVS player bridge (Kotlin)
packages/      simple_pip_mode (vendored)
test/          mirrors lib/
tool/          developer scripts (the mark's bitmaps, README and site media)
docs/          architecture and update setup
```

The layers, the player engines and their fallback, the stores and the chat are
described in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Development

```bash
flutter analyze   # must stay clean
flutter test      # must stay green
dart run build_runner build --delete-conflicting-outputs   # after changing a store or a model
```

- State management is [MobX](https://mobx.netlify.app/): rerun `build_runner`
  after changing a store or a `@JsonSerializable` model, and commit the
  generated `.g.dart` files.
- Code style: package imports (`package:onset/...`), single quotes, trailing
  commas. Feature stores live in `lib/screens/<feature>/stores/`.
- Commits: lowercase, no prefix, one change each (for example
  `fix landscape bottom padding in chat bottom bar`).
- CI runs `flutter analyze` and `flutter test` on every pull request to
  `main`.
- README media live in `.github/assets/`. `python3 tool/readme_logo.py`
  rebuilds the animated vector logo and the static PNG from the app icon
  (`assets/icons/icon_onset.png`), `bash tool/readme_logo_anim/render.sh`
  renders the animated logo reveal (`onset-logo-light.webp` and
  `onset-logo-dark.webp`), as transparent animated WebP for the light and
  dark themes (Playwright Chromium and ffmpeg), `python3 tool/readme_shots/render.py` renders
  sample-channel screenshots from the app's widgets, and `node tool/og_image/render.js` renders the website's
  share images (`site/assets/og.png` and `og-fr.png`) and the 1280x640
  GitHub social preview (`.github/assets/social-preview.png`). Pass an
  output name, such as `node tool/og_image/render.js social-preview`, to
  render only that image.

### Contributing

Bug reports and feature requests are welcome through the issue templates.
For a pull request, keep it to one change, run `flutter analyze` and
`flutter test` first, and describe what you checked on a device. The
contributor guide, [CONTRIBUTING.md](CONTRIBUTING.md), has the commands, the
code layout and the conventions.

</details>

## Support the project

- **Star the repository.** Stars help other Android users find ONSET.
- **Report bugs and share ideas** through
  [the issue templates](https://github.com/ONSET-TWITCH/ONSET/issues/new/choose).
- **Translations.** ONSET is in English and French.
  [Open an issue](https://github.com/ONSET-TWITCH/ONSET/issues/new/choose) if you
  would like to add a language.

## Privacy

ONSET has no account system of its own. The builds published here include
Firebase, but send no crash reports, analytics or performance data unless you
turn on "Share crash logs and analytics" (off by default). They receive the
"update available" notification through Firebase Cloud Messaging. Once a day,
the app adds one to a count of devices by country and version, with no account
and no identifier; "Count this device" in Settings › Other turns it off. What the app stores and
sends is described in the [privacy policy](PRIVACY.md)
([version française](PRIVACY.fr.md)).

## Credits

- [Frosty](https://github.com/tommyxchow/frosty), the open-source Twitch
  client ONSET is based on.
- [7TV](https://7tv.app/), [BetterTTV](https://betterttv.com/) and
  [FrankerFaceZ](https://www.frankerfacez.com/) for the emotes and badges in
  the chat.
- The [Amazon IVS Player SDK](https://aws.amazon.com/ivs/) for Android
  (`com.amazonaws:ivs-player` 1.57.0), which plays live channels. It is
  proprietary and closed source, distributed under Amazon's own license terms;
  it is not covered by ONSET's license.

## License

Copyright (C) 2026 ONSET contributors. ONSET is distributed under the
[AGPL-3.0-or-later](LICENSE); see also [NOTICE](NOTICE).
ONSET is based on [Frosty](https://github.com/tommyxchow/frosty), an
open-source Twitch client by the Frosty authors, also licensed under the
AGPL-3.0-or-later. Much of ONSET's code is derived from Frosty's, with
modifications.
`packages/simple_pip_mode` is a vendored copy of the MIT-licensed
`simple_pip_mode` plugin (see its `LICENSE`).

ONSET is an independent project. It is not affiliated with, endorsed by or
sponsored by Twitch Interactive, Inc. Twitch is a trademark of Twitch
Interactive, Inc.
