# <img src="assets/icon/icon.svg" alt="" width="96" align="center"> NovelMas

Offline novel downloader, PDF builder and reader for **Royal Road** and
**wtr-lab**.

Build and toolchain notes — including the CEF download and `xclip` — are in
[SETUP.md](SETUP.md).

Point it at a novel's page, pick a chapter range, and it fetches chapters
**one at a time with a deliberate gap between them**, stores the prose locally,
and builds it into volume PDFs with a linked contents page and real PDF
bookmarks. A built-in reader opens those and remembers your place.

## Screenshots

<img src="docs/screenshots/browse.webp" alt="Browse tab on a novel page" width="100%">

*Browse tab on a novel page*

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/downloads.webp" alt="Downloads" width="100%"><br>Downloads</td>
    <td width="50%"><img src="docs/screenshots/settings.webp" alt="Settings" width="100%"><br>Settings</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/ad-blocker.webp" alt="Ad blocker sheet" width="100%"><br>Ad blocker sheet</td>
    <td width="50%"></td>
  </tr>
</table>

---

## Why the queue is slow on purpose

The default 3-second gap and the strictly sequential queue are not performance
oversights — they are the reason the tool keeps working.

Both sites sit behind Cloudflare, and wtr-lab's reader endpoint can demand a
Turnstile CAPTCHA at any time. That enforcement is real and server-side: fan out
requests in parallel and you will start collecting challenges, then a block.
There is no clever way around it, so the app doesn't try — it just behaves like
a person reading quickly rather than a spider.

(For the avoidance of doubt: the app does not read `robots.txt`. That file is
advisory and aimed at indexing crawlers; it has no bearing on a user-driven
downloader fetching pages your own account can already open. It is worth a
glance only as a hint that a site takes anti-bot measures seriously.)

Downloaded text is for your own offline reading. Building yourself a copy is a
different thing from republishing one.

---

## How the download loop works

The flow is exactly one chapter at a time:

```
fetch chapter → parse & clean → save to database → checkpoint job
    → wait N seconds (idle) → fetch next chapter → …
```

- **Never concurrent.** One request per host at a time, enforced by
  `HostRateLimiter`, which serialises callers rather than trusting call sites.
- **The gap is measured from when a response *finishes***, not when the request
  started — so a slow fetch does not eat into the pause.
- **Jitter** is added upward so the cadence is not perfectly regular.
- **429/503 backs off exponentially**, honouring `Retry-After`, capped at five
  minutes. A clean response only *halves* the penalty — one lucky request is not
  evidence the limit lifted.
- **Checkpointed after every chapter**, so a crash or an Android service kill
  costs at most one chapter of progress.
- **A bot check stops the job** rather than retrying into a ban, and surfaces a
  banner offering the login browser.

## Where files land

Each novel gets its own folder, named after the novel, under the app's
documents directory:

```
library/
  Mother of Learning/
    Mother of Learning - Vol 01 (Ch 1-50).pdf
    Mother of Learning - Vol 02 (Ch 51-100).pdf
  Millennium Director/
    Millennium Director - Vol 01 (Ch 1-50).pdf
```

The folder name is derived from the title **once, at add time**, and then never
changes — so a novel that gets retitled upstream keeps its existing PDFs rather
than orphaning them. Names are stripped of characters Windows, Android and Linux
reject, capped in length, and given a `(2)` suffix if two novels share a title.
Removing a novel deletes its folder along with its rows.

## Architecture

```
lib/
  core/          failures, paths, platform capabilities, in-app log
  net/           Dio + persistent cookie jar, rate limiter, retry/backoff
  sources/       NovelSource contract, Royal Road, wtr-lab, content cleaner
  data/          drift database, repositories
  pdf/           fonts, HTML→widget layout, volume PDF builder
  queue/         sequential download manager, volume service, foreground service
  ui/            library, downloads, accounts, reader, settings
    browser/     one browse tab over two engines (WebView, CEF)
```

Adding a site is one `NovelSource` subclass plus one line in `SourceRegistry`.
Nothing in the queue, PDF builder or UI knows about a specific site.

### What was learned about each site

**Royal Road**
- The fiction page embeds the *whole* chapter list as a `window.chapters` JSON
  array — one request for a 2000-chapter serial, no pagination.
- Metadata comes from schema.org JSON-LD rather than CSS selectors.
- **Every chapter page carries an anti-theft honeypot**: an inline `<style>`
  hides one randomly-named class, and paragraphs carry random per-request class
  names. A naive `.text` grab bakes that trap paragraph into your PDF.
  `ContentCleaner` reads the page's own stylesheets and drops what they hide.
- Login is a standard ASP.NET form post with an antiforgery token pair.

**wtr-lab**
- Next.js; novel metadata lives in the `__NEXT_DATA__` island.
- **Two ids per novel**: the URL carries `raw_id`, the chapter-listing endpoint
  wants the internal `serie_id`. Mixing them silently returns another novel.
- Chapters: `GET /api/chapters/{serieId}?start=&end=`, fetched in blocks of 200.
- Content: `POST /api/reader/get`, which can answer `requireTurnstile`
  (a Cloudflare CAPTCHA), `CHAPTER_LOCKED` (gem-gated) or
  `CHAPTER_NOT_RELEASED`. Locked and unreleased chapters are skipped and listed
  in the PDF's contents; a Turnstile stops the job for the user.
- Auth is better-auth (`/api/auth/sign-in/email`).

## Logging in

Credential form first: your username and password are posted straight to the
site's own auth endpoint. Passwords go to the **OS keychain**, never the
database.

If the site answers with a bot check instead, the app falls back to an embedded
browser, and copies the resulting cookies — including the HttpOnly session and
`cf_clearance` — into the download queue's cookie jar. The WebView's user agent
is adopted at the same time, because Cloudflare binds `cf_clearance` to the UA
that solved the challenge.

## Platform support

| Platform | Status |
|---|---|
| Android | Full. Foreground service keeps downloads alive when backgrounded. |
| Linux | Full, including the in-app browser. |
| Windows | Full, including the in-app browser. |
| macOS | Should work; unverified on hardware. |
| Web | **Not supported.** Browsers block cross-origin requests to the novel sites; no client-side code can work around it. The app shows an explanation instead of loading. |

**The embedded browser.** Two engines, split by what each platform can
actually host:

| | Engine |
|---|---|
| Windows, macOS, Linux | CEF (`webview_cef`) |
| Android | system WebView (`webview_flutter`) |

Desktop gets CEF because Flutter's Linux embedder has no platform-view support
at all — no plugin can put a native browser widget into the widget tree there.
CEF sidesteps that rather than working around it: a full Chromium runs
*off-screen* and each frame is handed to Flutter as a texture, so the browse tab
composes like any other widget. The same engine then runs on Windows and macOS,
so all three desktops behave identically instead of each having its own quirks.

Everything above the engine is shared. `BrowserEngine` is the seam — navigate,
read the current URL, read the rendered DOM, adopt the user agent, hand over
cookies — so the "browse, then press **Get chapters**" flow is written once and
the page you are looking at goes to the parser with its scripts already run and
its session already established.

Three consequences on desktop:

- **The first build downloads CEF** — roughly 330 MB, extracting to about 3 GB,
  with `libcef_dll_wrapper` compiled from source. Later builds reuse it.
- **On Linux, install `xclip`** (`sudo apt install xclip`). Without it you
  cannot paste into the CEF surface, which is exactly what you want when typing
  a password.
- **The browse tab stays alive once opened.** Rebuilding it on every visit would
  tear down a whole Chromium and respawn it, losing your place; keeping it costs
  a few hundred MB from the moment you first open Browse, and nothing before
  that.

**Android cookies.** `webview_flutter` can set cookies but not read them, and
the two that matter — the site's session token and Cloudflare's `cf_clearance` —
are HttpOnly, so `document.cookie` cannot see them from inside the page either.
Android's own `CookieManager.getCookie(url)` has no such restriction, so a small
method channel in `MainActivity` exposes it. That one call is the entire native
surface the app adds.

**Signing in without the browse tab.** The Accounts screen keeps a second route,
used when the embedded browser did not start: it drives an installed Chrome over
the DevTools Protocol. `Storage.getCookies` returns every cookie in the profile —
HttpOnly and `cf_clearance` included — along with the user agent that earned
them, so the session transfers just as completely. It runs in the page
renderer's own profile, so signing in there also signs in every later headless
render. Failing that, "Paste cookies instead" takes a cookie header copied from
your own browser.

**Linux keychain:** `flutter_secure_storage` needs libsecret plus a running
keyring daemon. Without one, every call throws — the app detects this, keeps
working, and tells you passwords will not be remembered.

```
sudo apt install libsecret-1-dev libsecret-1-0
```

**Android 15:** `dataSync` foreground services are capped at six hours per 24,
and cannot be started from a boot receiver. That is why progress is checkpointed
per chapter and jobs resume on next launch rather than unattended.

## Dark mode

The app itself is dark by default on every platform — it is a reading tool, and
a light chrome wrapped around a dark page is the worst of both. `system` and
`light` are still there in Settings.

Browsed pages are asked to go dark first. The browse tab states the preference
the two ways a page can hear one: `color-scheme: dark` on the root, and
`matchMedia('(prefers-color-scheme: dark)')` answering true. Sites with a dark
theme switch to it.

If the page still renders light after that, the browse tab inverts it with a
CSS filter and inverts images, video and canvases back, so photos and cover art
keep their real colours. Turn this off in Settings, under "Darken sites without
a dark theme", to see light-only sites as they are.

## Ad blocking

The browse tab blocks ads and trackers with
[adblock_plugin_flutter](https://github.com/FardousNayeem/adblock_plugin_flutter),
which reads EasyList and uBlock Origin filter lists. Navigations and pop-ups to
ad hosts are refused, and a page script handles network, cosmetic and
scriptlet rules. A built-in host list works from the first launch. The full
lists download in the background and refresh every few days.

The shield in the browse tab shows how much was blocked on the current page and
can pause blocking for a site that breaks. Settings has the on switch, the
filter lists, "Update lists now" and the paused sites. Blocker state is kept in
the app settings table.

For local work on the package, `pubspec_overrides.yaml` (git-ignored) points
the dependency at `../../Local/adblock_plugin_flutter`. Without that file the
git dependency is used.

## Fonts

Noto Sans (Latin) is bundled. The `pdf` package's built-in Helvetica is Latin-1
only, so anything outside that range renders as blank boxes.

CJK is **not** bundled — a full Noto Sans SC is around 10 MB and downloaded text
is usually already translated. If you need it, drop
`NotoSansSC-Regular.ttf` into `assets/fonts/` and it is picked up as a fallback
automatically.

## Development

```bash
flutter pub get
dart run build_runner build     # drift code generation
flutter test
flutter run -d linux            # or -d <android device>
```

After changing anything in `lib/data/db/tables.dart`, re-run `build_runner` and
bump `schemaVersion` in `app_database.dart` with a migration.
