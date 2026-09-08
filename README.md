# NovelMas

Offline novel downloader, PDF builder and reader for **Royal Road** and
**wtr-lab**.

Point it at a novel's page, pick a chapter range, and it fetches chapters
**one at a time with a deliberate gap between them**, stores the prose locally,
and builds it into volume PDFs with a linked contents page and real PDF
bookmarks. A built-in reader opens those and remembers your place.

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
| Linux | Full, **except** the embedded login browser — see below. |
| Windows / macOS | Should work; unverified on hardware. |
| Web | **Not supported.** Browsers block cross-origin requests to the novel sites; no client-side code can work around it. The app shows an explanation instead of loading. |

**Linux login:** `flutter_inappwebview` has no Linux implementation, and the
WebKitGTK alternatives expose no way to read HttpOnly cookies — exactly where
the session lives. So on Linux you sign in with your own browser and paste the
cookie header into an import dialog, which verifies the session before accepting
it.

**Linux keychain:** `flutter_secure_storage` needs libsecret plus a running
keyring daemon. Without one, every call throws — the app detects this, keeps
working, and tells you passwords will not be remembered.

```
sudo apt install libsecret-1-dev libsecret-1-0
```

**Android 15:** `dataSync` foreground services are capped at six hours per 24,
and cannot be started from a boot receiver. That is why progress is checkpointed
per chapter and jobs resume on next launch rather than unattended.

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
