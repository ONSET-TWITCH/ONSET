<!-- ONSET release notes: one "## v1.2.0" entry per version, newest first, its date on the next line. -->

## v1.3.6

January 1, 2027

Download past broadcasts, swipe through channels in landscape and arrange Home your way. Most of this version comes from your requests.

### New

- **Download past broadcasts:** pick a quality, then watch them offline from Profile › Downloads. Downloads wait for Wi-Fi unless you allow mobile data. Videos a channel limits to its subscribers can only be downloaded by them.
- **Swipes in landscape:** left or right changes the channel, up or down sets the volume on the right side and the brightness on the left.
- **Your own Home:** in Settings › General › Home screen, pick the thumbnail size, hide the tags, tabs and sections you don’t use, and put the logo and the tabs on one line.
- **Dark backgrounds:** pure black for OLED screens, or a color you pick.
- [Android] **Quieter updates:** choose between an offer, a badge on Profile, or no automatic check. You can also turn off the release notes after an update.

### Improvements

- **Continue watching:** remove a video with a long press, or a swipe in the full list. You can also move the row below the streams, or hide it.
- The ONSET logo in the app takes your accent color.
- The Clips tab starts with recent clips from channels you follow.
- The latency pill says when Twitch’s web player is in use, and Settings › Video lists when and why it took over.
- Multistream shows a tip the first time: tap a stream to hear it.

### Fixes

- [Android] Notifications for live channels, mentions and reminders show up again on new installs.
- Full screen follows your device when you turn it over, even with rotation locked.
- Opening the notification shade in landscape no longer shrinks the stream.
- A content label you close stays closed, and the mature content warning and chat rules no longer come back every time.
- Notification settings no longer list “Other notifications” several times.

## v1.3.5

December 28, 2026

Your watch time now counts in more places, and a stream picks up by itself when your connection comes back.

### Improvements

- **Watch streaks, channel points and Drops in more places:** your time now counts in the mini player and in multistream too. Twitch counts two streams at a time, so in multistream those are the one you hear and one other.
- **The bonus chest follows you:** with automatic collection on, ONSET also collects it in the mini player, in multistream and in the background.
- A watch streak shows up as soon as Twitch counts it.
- [Android] **Casting to a TV:** your watch time keeps counting after you leave the stream’s page, and pause and play in the notification control the TV.

### Fixes

- When your connection drops, the stream waits and starts again by itself. A stream you paused stays paused.
- Opening ONSET without a connection no longer logs you out.
- After you switch accounts, the other account’s watch streak no longer shows.
- [Android] The phone stays awake while it casts, so the stream doesn’t stop when the screen turns off.

## v1.3.4

December 25, 2026

Quick update: multistream now fits your screen, the app is a third smaller, and small fixes reach you by themselves.

### New

- [Android] **Small fixes on their own:** ONSET downloads them while you use it, and they’re there the next time it starts. Nothing to install.

### Improvements

- **Multistream on phones and tablets:** streams take all the room they can, with full screen when you turn your device on its side.
- **One large stream:** make the stream you’re listening to bigger than the others, then tap another to swap.
- [Android] The app takes 64 MB to download, down from 97.

## v1.3.3

December 25, 2026

Watch up to four streams at once, trim your clips without leaving ONSET, follow your Drops in one place, and see the new year in at midnight.

### New

- **Multistream:** watch up to four live streams on one screen and tap the one you want to hear. Start it from the multistream button in the player, or press and hold a live channel’s card.
- **Trim your clips in ONSET:** right after you make a clip, choose its start, its end and its title, then publish it. The twitch.tv editor no longer opens.
- **Drops and rewards page** in `Settings › Account`: your Drops in progress, the rewards you have, and every open campaign. Claim a reward there with one tap.
- **Collect the bonus automatically:** turn it on in `Settings › Chat` and ONSET collects the bonus chest for you. It’s off by default.
- **A show for 2027:** when your phone’s own clock turns to midnight on the last day of the year, Home counts down and lights up. If you’re watching something, a few seconds of fireworks play over the video instead, and the show waits for you on Home.
- **Holiday effects** on Home until January 3: snow first, then a city under fireworks. A switch in `Settings › General` turns them off.

### Improvements

- The back button keeps the live stream playing in the mini player. You can change this in `Settings › Video`.
- The Drops card on a channel shows your progress for each reward, and whether Twitch is counting your time there.
- Watch time counts toward your streaks and Drops with every player, not only ONSET’s own.
- You can add a message when you share your watch streak, and pick emotes for the rewards that ask for text.
- [Android] The update window is new: it shows the size and the release notes, and the download carries on while you watch. A notification tells you when an update is out.

### Fixes

- The “Highlight my message” reward works.
- A highlighted message from someone who is chatting for the first time is labeled as highlighted.
- Pressing a volume key while a page closes no longer crashes ONSET.

## v1.3.2

December 19, 2026

Rewind a live stream, subscriber-only VODs play for everyone, and your watch streaks and channel points hold up in the native player.

### New

- **Live rewind:** tap the rewind button on a live stream to jump back, scrub through the recording with the seek bar, skip ten seconds at a time, and return to live when you want. Chat replays the moment you rewound to, with a banner to switch between the replay and live chat. It keeps playing in the background and in picture-in-picture, and coming back to live puts you right back at the same low latency.
- **Subscriber-only VODs open for everyone:** VODs that were locked behind a subscription now play without one.
- **Share your sub anniversary from chat:** when Twitch lets you share your resub, a card shows above the message field, with Twitch emotes in your message if you want.

### Improvements

- Watch streaks and channel points now count when you watch in ONSET’s own player. It sends the same minute-watched signal as the official app, so your streaks stay alive and your channel points keep adding up.
- Creator goals show the moment you open a channel, on one compact line above chat with their progress bar.
- On a tablet in landscape, chat can sit beside the video instead of over it, so nothing covers the stream.
- The channel points list now says why a reward can’t be redeemed: paused, not enough points, on cooldown with a countdown, or sold out for this stream.
- When Twitch refuses a reward or an action, ONSET explains why in plain words instead of showing Twitch’s error code.
- Typing @ in chat suggests the streamer first, even before they’ve written anything.

### Fixes

- Rewards that have a description no longer fail with a “properties_mismatch” error.
- The connection that brings polls, predictions, goals and channel points no longer gets cut by Twitch over and over.
- 7TV name paints, badges and personal emotes show again in busy chats.
- Emote suggestions no longer lag one keystroke behind after a mention.
- A long resub message with emojis is no longer cut in the middle of an emoji.

## v1.3.1

December 15, 2026

Chat can now hide its system lines, and the accent colour you pick reaches the whole app. Video also stays smooth under the player controls.

### New

- **Hide system messages** in `Settings › Chat › Alerts`: hides the chat’s connection, reconnection and welcome lines, and Drops announcements. Errors still show.

### Improvements

- Video stays smooth while the player controls are on screen.
- When chat reconnects, it no longer reloads every emote and badge, so it comes back faster and doesn’t post a second welcome line.

### Fixes

- The accent colour you pick now shows on every button, switch, loading spinner and highlight, in both themes.
- In the light theme, text and badges on a custom accent colour stay readable.
- Chat no longer drops a message that arrives at the same moment as Twitch’s connection check.
- Videos that Twitch is still processing show ONSET’s placeholder instead of a broken thumbnail.
- [Android] When you leave a stream or close the app, the player lets go of the video cleanly, which prevents a rare crash in the background.
- With crash reports on, a dropped internet connection is no longer sent as a crash.

## v1.3.0

December 11, 2026

Moderating from chat is quicker: swipe a message to act on it, see which moderator did what, and read a viewer’s history in the channel.

### New

- **Swipe to moderate:** as a moderator, swipe a message left to delete it, or right to time out its author.
  - Pick the timeout length in the mod tools, or turn swiping off there.
  - After a timeout, tap “Undo” to lift it.
  - Chat holds still while you swipe, so the message stays under your finger.
  - A tip in the message’s long-press menu shows both swipes until your first one.
- The long-press menu of a message now lets moderators ban its author, with an optional reason, or time them out for the length they pick.
- **Moderator names:** above a moderated message, moderators see who acted on it, like “Deleted by Mira”, “Timed out for 10 min by Mira”, or “Banned by Mira”, with the reason when one was given.
- **Viewer history:** on a viewer’s card, moderators can scroll back through the messages they sent in this channel, and see how many messages, timeouts, and bans they have there.
  - It uses the Twitch session from `Settings › Account`.
- **Times on the user card** in `Settings › Chat`: messages on a viewer’s card show when they were sent, with the date between days.

### Improvements

- When a moderator times out or bans someone whose message is still in chat, the name above that message replaces Twitch’s separate line.
- Clearing the chat shows one line that names the moderator.

### Fixes

- A moderator action you take no longer shows up two or three times in chat.

## v1.2.0

November 28, 2026

Live video stays closer to live, chat lines up with the stream more precisely, and the app runs smoother.

### New

- **Chat margin** in `Settings › Chat`: hold chat a little longer than the video is behind live, so messages never arrive before the moment they react to.
- [Android] The video stats now count slow frames.

### Improvements

- [Android] After the video stalls, the delay now returns to its target on its own.
- [Android] The sound no longer cuts out while the video catches up with live.
- Chat is now synced to the stream to the tenth of a second.
- Player buttons respond instantly in landscape.
- The player settings sheet opens without stutter.
- The blurred glass effect pauses while a sheet or page covers it, saving work.
- Images use less memory and load faster, especially on phones with little memory.
- Smoother scrolling in chat, whispers, and profiles.

### Fixes

- Lists no longer stop loading or repeat channels when Twitch sends duplicate pages.
- A profile stays on screen when reloading it fails.
- Live channel updates keep reconnecting after a long loss of connection.
- Rows, pills, and banners fit on small phones with large text.

## v1.1.0

November 1, 2026

ONSET now speaks French, and the chat keyboard opens smoothly.

### New

- **French:** the whole app is available in French. Pick English or French on first launch, or anytime in `Settings › General`.

### Improvements

- The keyboard now slides up smoothly when you tap the chat field, with less work for the app on every frame.
- Clearer, more consistent English across the app.

### Fixes

- Tapping a name on some older chat lines no longer closes the app.

## v1.0.0

October 29, 2026

The first release of ONSET: a new design for phones and tablets, and live video with far less delay.

### New

- [Android] **Low-latency player:** streams play in the Amazon IVS player, built on the same video technology as Twitch, and the latency shows in the player.
  - Turn it off in `Settings › Video` to use the Twitch web player.
- **Noir & Signal:** every screen redesigned, with its own layout on tablets.
- Home, Browse, Activity, and Profile in one navigation bar, with Following, Live, and Clips on Home.
- A first-launch setup: log in with Twitch, then pick a theme and an accent color.
- Raids: an incoming raid is pinned above chat, and an outgoing raid shows where the channel is heading.

### Improvements

- **Celebrations on video** in `Settings › Chat`: play them over the video, or keep it clear with a line in chat.
- Settings were reorganized: Notifications has its own page, and About is now at the end of Other.

### Fixes

- On tablets, the video takes the whole column again when the info area under it has no room.
