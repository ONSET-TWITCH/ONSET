# ONSET token proxy

A tiny Cloudflare Worker that keeps every **Twitch client secret** out of the
ONSET app.

ONSET needs a Twitch "app access token" so that people who are **not logged
in** still get Twitch emotes and badges in chat, the Browse and Search tabs,
categories, and channel info in the players. Getting that token needs a
Twitch client secret, and anything inside an APK can be read back out of it.
So the token comes from this Worker, which runs in your Cloudflare
account; the app only knows the Worker's address.

The token is minted for a **second Twitch application**, "ONSET public", that
nobody ever logs in to. That matters: an app token of the application people
log in with could be used to subscribe to their private events (for example
their whispers). A token of an application nobody has authorized reaches
nobody's private data.

- `GET /app-token` returns
  `{ "access_token": "...", "expires_in": 4300000, "client_id": "..." }`.
- Every other address returns 404, every other method 405 (except the
  optional device count, at the end of this page).
- Everyone gets the same token. It is handed out while it has at least
  **7 days** left (Twitch's last about 58 days), so Twitch is asked for a new
  one only every seven weeks or so. If a new one cannot be had then, the old
  one keeps being handed out, as long as Twitch still takes it, until an
  hour before it expires.
- Every 10 minutes at most, each running copy of the Worker asks Twitch
  whether the token still works. Anyone can revoke a token they have, so if
  it was revoked the Worker stops serving it and mints another, **at most
  once a minute** for the whole world (a revoke cannot make it hammer
  Twitch).
- The secret is only ever sent to Twitch. It is never shown, returned or
  logged.

Logged-in users never ask this Worker for a token: they have their own token, from the
login application ("ONSET").

## The plan, in short

ONSET has its **own Twitch account**, used only for development, with two
applications:

| Application | Used for | Client secret |
|---|---|---|
| **ONSET** | logging in to ONSET. Its Client ID goes into the app (GitHub secret `CLIENT_ID`) | **none, ever**: logging in does not need one |
| **ONSET public** | the logged-out token, minted by this Worker | in the Worker only |

**The one rule for secrets:** the only place a client secret is ever pasted
is Cloudflare's secret fields (step 4). Never put one in GitHub, in the app,
in a file, a website, a chat or a message, and never send one to anyone,
including someone helping you: nobody else needs it. (The optional cleanup
script at the end is the single exception: it runs on your own computer.)

## What you need

- About 30 minutes. No command line, nothing to install.
- An e-mail address for the new Twitch account, and a phone with an
  authenticator app (or a phone number) for its two-factor authentication.
- A free Cloudflare account.

Cloudflare and Twitch rename buttons from time to time: if a name below is
slightly different on your screen, pick the closest one.

## Step 1. Create the ONSET Twitch account and turn on 2FA

1. Log out of Twitch (or use a private browser window) and sign up at
   <https://www.twitch.tv/signup> with a new account, used only for ONSET.
2. Turn on two-factor authentication: profile picture → **Settings** →
   **Security and Privacy** → **Two-Factor Authentication** → follow the
   steps. (Twitch requires it before an account can register applications.)

## Step 2. Register the two applications

Logged in as the ONSET account, open <https://dev.twitch.tv/console/apps>.

**ONSET** (logging in):

1. **Register Your Application**. **Name:** `ONSET` (or another name Twitch
   accepts).
2. **OAuth Redirect URLs:** `https://twitch.tv/login`, exactly (ONSET's login
   comes back to that address).
3. **Category:** Application Integration (or anything close).
   **Client Type:** Confidential. Create it.
4. **Manage** → copy its **Client ID** (for step 7). Do **not** click
   **New Secret**: this application never needs one.

**ONSET public** (the logged-out token):

1. **Register Your Application** again. **Name:** `ONSET public`.
2. **OAuth Redirect URLs:** `http://localhost`. Nobody ever logs in through
   it; Twitch just requires one.
3. **Category:** Application Integration. **Client Type:** Confidential.
   Create it.
4. **Manage** → copy its **Client ID**, then click **New Secret** and copy the
   **Client Secret**. Keep both open for step 4, and nowhere else.

## Step 3. Create the Worker and its storage

1. Sign up or log in at <https://dash.cloudflare.com>.
2. In the left menu, open **Compute (Workers)** → **Workers & Pages** →
   **Create application**.
3. Choose **Start with Hello World!** (a template). If you are asked to connect
   GitHub or GitLab, go back and pick the Hello World template instead: this
   guide does not need Git.
4. Name it `onset-token` and click **Deploy**. Cloudflare shows the Worker's
   address, something like `https://onset-token.your-name.workers.dev`.
   Write it down.
5. On the Worker's page, click **Edit code**. In the editor, select everything
   in the file on the left (`worker.js`) and delete it.
6. Open [`worker.js`](worker.js) from this folder (on GitHub: open the file,
   then click **Raw**), copy all of it, paste it into the editor, and click
   **Deploy** (top right).
7. Storage (**required**: without it the Worker answers
   `{"error":"unavailable"}` to everything, because a revoked token could not
   be noticed everywhere and each of Cloudflare's machines would mint its
   own). In the left menu, open **Storage & Databases** → **Workers KV** →
   **Create** (or **Create namespace**), name it `onset-token-cache`, create
   it.
8. Back on the Worker → **Settings** → **Bindings** → **Add** →
   **KV namespace**. **Variable name:** `TOKEN_CACHE` (exactly).
   **KV namespace:** `onset-token-cache`. Save / **Deploy**.

## Step 4. Add the Worker's two secrets ("ONSET public")

1. On the Worker's page, open **Settings** → **Variables and Secrets** → **Add**.
2. **Type:** Secret. **Variable name:** `TWITCH_CLIENT_ID`. **Value:** the
   Client ID of **ONSET public** (step 2). Save.
3. **Add** again. **Type:** Secret. **Variable name:** `TWITCH_CLIENT_SECRET`.
   **Value:** the Client Secret of **ONSET public**. Save.
4. Click **Deploy** if Cloudflare asks for it.

The names must be exactly `TWITCH_CLIENT_ID` and `TWITCH_CLIENT_SECRET`, in
capitals. Choose **Secret**, not **Text**: a secret can never be read back,
even by you. You can now close the Twitch page that shows it.

## Step 5. Check it works

Open `https://onset-token.your-name.workers.dev/app-token` (your address from
step 3, followed by `/app-token`) in a browser. You should see:

```json
{"access_token":"abc123...","expires_in":4300000,"client_id":"..."}
```

The `client_id` must be the one of **ONSET public**, not of ONSET. If you see
`{"error":"unavailable"}` instead, see **Troubleshooting** below. Opening the
address **without** `/app-token` shows `{"error":"not_found"}`: that is
normal.

## Step 6. Give the Worker's address to the build

1. On GitHub, open the ONSET repository → **Settings** → **Secrets and
   variables** → **Actions** → the **Variables** tab (not Secrets) →
   **New repository variable**.
2. **Name:** `TOKEN_PROXY_URL`. **Value:** the Worker's address **without**
   `/app-token`, for example `https://onset-token.your-name.workers.dev`.
   It must start with `https://`, and contain nothing but the address (no
   `?`, `#`, spaces or `user:password@`): the build refuses anything else,
   as the app would.

It is a variable rather than a secret because the address is inside every APK
anyway. The build stops with a clear error if it is missing.

For a build on your own computer, put the same address in `.env`
(`TOKEN_PROXY_URL=https://...`) or pass
`--dart-define=TOKEN_PROXY_URL=https://...`.

## Step 7. Give the build the ONSET Client ID

Same page, the **Secrets** tab → **New repository secret** (or edit the
existing `CLIENT_ID`) → **Name:** `CLIENT_ID`, **Value:** the Client ID of
**ONSET** (step 2, not ONSET public). A client ID is not secret, but the
workflow reads it as a repository secret.

## Step 8. Build and install

**Actions** → **ONSET update** → **Run workflow** on `main`, then install the
update when the app offers it (or by hand from the release page).

## Step 9. Test logged out

Log out (or use a device that never logged in). Open **Browse**, a category,
**Search**, then a channel's chat: Twitch emotes and badges must show, and no
"Session expired" pop-up may appear. If nothing shows, open the
`/app-token` address of step 5 to see whether the Worker answers, and check
that its `client_id` is **ONSET public**'s: the app refuses a token of the
login application "ONSET" (a Worker set up with ONSET's credentials would
expose users' private events), so a mix-up there looks like logged-out
features not working.

## Optional: rotating a client secret

Replace the **ONSET public** secret if you think it was exposed, or simply
from time to time: Twitch console (ONSET account) → **ONSET public** →
**Manage** → **New Secret**, then Cloudflare → the Worker → **Settings** →
**Variables and Secrets** → edit `TWITCH_CLIENT_SECRET` → paste the new one
→ Deploy. Nothing to rebuild: the app never has the secret. The Worker
notices the secret changed and mints a new token with it instead of serving
the cached one; an app whose stored token Twitch no longer accepts gets the
new one on its next launch, or within a minute of its next refused request.

The login application, **ONSET**, needs no secret. If one was ever created
for it and may have been exposed, click **New Secret** for it too (the new
one is never needed afterwards), then consider the cleanup below.

## Optional: cleaning up EventSub subscriptions of the login application

Anyone holding a client secret of the login application can mint app tokens
of that application and create EventSub **webhook subscriptions** or
**conduits** for the people who logged in with it, for example to receive
their whispers. Replacing the secret stops new ones; it does not delete those
that exist. ONSET itself only uses another kind (websocket), so any webhook
subscription or conduit of the login application was made by someone else.

`eventsub-cleanup.js` lists them and, if you type `DELETE`, deletes them.
Run it on your own computer, after replacing the login application's
secret:

1. Install Node.js (the "LTS" version) from <https://nodejs.org> if you do not
   have it.
2. Open a terminal (on Windows: **PowerShell**) in this folder,
   `tool/token_proxy`, and run `node eventsub-cleanup.js`.
3. It asks for that login application's Client ID, then its **new** Client
   Secret. The secret is not shown as you type. This terminal, on your own
   computer, is the only other place that secret may be typed.
4. It prints what it found. Type `DELETE` to delete it all, or anything else
   to stop.

The secret goes only to Twitch (`id.twitch.tv`), to get a temporary token that
the script revokes before it ends. Nothing is saved or sent anywhere else.

## Limits, honestly

- **The address is public**, and so is the token. Anyone who unpacks the APK
  can call the Worker and use the token. With "ONSET public", that token can
  read public Twitch data and nothing of any ONSET user. What someone could
  still do with it:
  - **Revoke it.** The Worker notices within 10 minutes and mints another, at
    most once a minute; an attacker revoking every new token would leave
    logged-out viewers without Twitch emotes, badges and browsing while they
    keep at it. Logged-in users are not affected.
  - **Use up its Twitch rate limit**, which every logged-out ONSET app shares.
  - **Get "ONSET public" suspended by Twitch** through abuse. Only logged-out
    viewing would suffer; the login application, "ONSET", is a different
    one.
- **Rate limiting.** The Worker lets each IP address (each `/64` for IPv6,
  which is what one home or phone usually has) ask 10 times a minute; more
  gets `429`. Set up from the dashboard, this count is kept separately by each
  running copy of the Worker, so it is **best effort**: it slows down one
  noisy client, it does not stop a determined one. Cloudflare's own rate
  limiter (enabled through `wrangler.toml`) is stronger, but it can only be
  added with Wrangler, not from the dashboard, and is itself approximate.
  A normal app asks on its first launch and then rarely (when its token
  expires or is refused), so legitimate use never comes near the limit.
- **Daily quota.** The free plan allows 100,000 Worker requests a day, and a
  request answered `429` **still counts**. Someone hammering the address
  could use the day's quota up; Cloudflare then answers with error 1027 until
  midnight UTC. ONSET keeps working; only logged-out viewers who need a new
  token that day go without Twitch emotes, badges and browsing. **Stay on the
  free plan**: it is a hard cap, so abuse can never cost you money. If you
  ever move to a paid plan, set a billing alert in Cloudflare first.
  Optional upgrade: with your own domain on Cloudflare, a **WAF rate limiting
  rule** on the Worker's route blocks floods before they reach the Worker and
  before they count as requests.
- **KV writes.** The free plan allows 1,000 KV writes a day. The Worker
  writes only when it tries to mint a token: one write per attempt, plus one
  for the token when it works. That is once every seven weeks or so, plus
  once per revoked token, at most once a minute. If minting keeps failing
  (for example the "ONSET public" secret was replaced at Twitch but not
  here), the attempts back off to 1, 2, 4, 8, then every 15 minutes: about
  100 writes a day while it lasts. The first success resets it, and so does
  fixing the secret in the Worker: the next request tries at once.
  Checking the token never writes, however many copies of the Worker run,
  and requests arriving at the same moment share one check and one mint.
- **If the Worker is down**, the app still starts, logging in still works, and
  logged-out features that need the token fail quietly (no login pop-ups).
  The app asks again at most once a minute, when a request is refused.

## Troubleshooting

`{"error":"unavailable"}` means the Worker has no token to give. Open the
Worker → **Logs** (enable them if asked) and reload `/app-token`:

- `the TOKEN_CACHE KV binding is missing`: step 3, points 7 and 8.
- `TWITCH_CLIENT_ID or TWITCH_CLIENT_SECRET is not set`: step 4, check the
  names (capitals, underscores).
- `Twitch answered 400` or `403`: the Client ID or Secret is wrong, or the
  secret was replaced in the Twitch console and not here.
- `Twitch could not be reached`: Twitch had a hiccup; try again later.
- `the cached token was refused by Twitch, minting another`: someone revoked
  the token, or it expired; the Worker is already replacing it. If a new one
  was minted less than a minute ago, wait a minute.

If `/app-token` works but logged-out features still don't, check that the
Worker's two secrets are **ONSET public**'s (step 4), not ONSET's: the app
refuses a token of the login application (a debug build's log says so).

The logs never contain the secret.

## For developers

- `worker.js` is the whole Worker: one file, no dependencies, so it can be
  pasted into the dashboard.
- `eventsub-cleanup.js` is the optional EventSub cleanup script (above); it
  exports `cleanup()` for its tests.
- Tests: `node --test` in this folder (Node 22.13 or newer, nothing to install).
  Twitch is a mocked `fetch`; KV and the rate limiter are in-memory fakes.
- Caching uses KV plus a copy in memory, not the Cache API: the Cache API does
  nothing on `*.workers.dev` addresses (it only works on custom domains), and
  this Worker is meant to run on one. KV is eventually consistent (changes
  can take up to a minute to reach every location), so "once a minute" and
  "every 10 minutes" are approximate across locations.
- `wrangler.toml` is only for a Wrangler or Git-integration deploy. It holds no
  secrets. A Wrangler deploy replaces dashboard bindings with the file's, so
  fill in the KV id there first.

## Optional: counting the devices that use ONSET

The same Worker can count how many devices use ONSET, by country and by
version, without knowing any of them. Once a day at most, a published build
asks `POST /usage` with its system, its version and how many days ago the
device was last counted. The Worker adds one to that day's totals and forgets
the request: no identifier is received, and no IP address is stored or logged.
Only the releases of ONSET's public repository count (`onsetRepoUrl` in
`lib/constants.dart`): a test build or a fork sends nothing.
"How many days ago" is what makes the 7 and 30 day numbers exact: a device
last counted 10 days ago is new in the last 7 days, not in the last 30.

Until this is set up, the app's request simply gets an error it ignores.

1. **Storage & Databases** → **D1 SQL database** → **Create**, name it
   `onset-usage`.
2. In its **Console** tab, paste the content of [`usage.sql`](usage.sql) and
   run it.
3. The Worker → **Settings** → **Bindings** → **Add** → **D1 database**.
   **Variable name:** `USAGE` (exactly). **Database:** `onset-usage`.
4. The Worker → **Settings** → **Variables and Secrets** → **Add**. **Type:**
   Secret. **Variable name:** `STATS_CODE`. **Value:** a long code you make
   up, 24 characters at least, only letters and digits. It opens your numbers:
   keep it to yourself.
5. The Worker → **Settings** → **Observability** → **Workers Logs**: turn
   **invocation logs** off (or the logs altogether). They are on by default in
   a new Worker and keep the IP address of each request, which the privacy
   policy says ONSET does not do. The Worker's own error lines never contain
   one.
6. **Edit code**, replace everything with the current [`worker.js`](worker.js),
   **Deploy**.

Your numbers are at `https://onset-token.your-name.workers.dev/stats/<your code>`:
`today`, `week`, `month` (devices in the last 1, 7 and 30 days), `newMonth`
(installed in the last 30 days), `total` (every device counted since the
start), `days` (the last 30 days one by one), `countries` (last 30 days) and
`versions` (yesterday). Any other code answers `{"error":"not_found"}`. To
change the code, edit the secret.

What the numbers are not:

- They count **devices**, not people: a phone and a tablet count twice, and so
  does a device whose app data was cleared.
- The address is public, so someone could send false counts. Each IP address
  can send 10 a minute, which slows it down and does not prevent it.
- Days are UTC days. The free D1 plan takes 100,000 written rows a day, and a
  count writes 2 (3 for a device's first one): about 50,000 devices a day.
