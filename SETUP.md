# Setting up NovelMas

Everything below was verified on this machine against **Flutter 3.44.7 / Dart
3.12.2**. The README explains what the app does and why; this file is only what
you need to get it building and running, and the traps that cost time.

---

## Toolchain

```bash
flutter --version        # expects 3.44.x
flutter pub get
dart run build_runner build     # drift code generation
```

`pubspec.yaml` pins two things deliberately — leave them alone unless you mean
it:

- `pdfrx: ">=2.4.8 <2.5.0"` — 2.5.0+ requires Flutter ≥3.47.
- `flutter: ">=3.44.0"` — `webview_cef` needs ≥3.27 and `webview_flutter`
  ≥3.27; drift and pdfrx set the rest.

---

---

## The embedded browser

Two engines, split by what each platform can host:

| | Engine |
|---|---|
| Windows, macOS, Linux | CEF (`webview_cef`) |
| Android | system WebView (`webview_flutter`) |

### The first desktop build downloads CEF

Identical on Windows, macOS and Linux. The official CEF distribution is fetched
and `libcef_dll_wrapper` is compiled from source:

- **~330 MB downloaded**, extracting to **~3.1 GB** under
  `~/.pub-cache/hosted/pub.dev/webview_cef-0.6.2/third/cef`.
- Expect the first build to take several minutes. Later builds reuse it and run
  at normal speed.

Budget the disk space before you start; a failure part-way through leaves a
partial extract, easiest fixed by deleting `third/cef` and rebuilding.

### It stays resident once opened

Opening the Browse tab starts a real Chromium, and the tab is deliberately kept
alive when you switch away — otherwise every return would tear the browser down,
respawn it over several seconds and drop you back on the home page having lost
your place. So expect a handful of extra processes and a few hundred MB of RSS
from the moment Browse is first opened, and none of it before that: tabs you
have never visited are not built.

## Linux

### Packages

```bash
sudo apt install clang cmake ninja-build libgtk-3-dev pkg-config \
                 libsecret-1-dev libsecret-1-0 xclip
```

Two of those are easy to miss and fail in confusing ways:

- **`xclip`** — without it you cannot paste into the embedded browser. The
  build prints a warning about this and then carries on, so the first sign is
  usually being unable to paste a password into a login form.
- **`libsecret` + a running keyring daemon** — without them every keychain call
  throws. The app detects this, keeps working, and says on the Accounts screen
  that passwords will not be remembered.

### Chrome is still used, separately

An installed Chrome-family browser is used for two things even though the app
now embeds its own:

1. Rendering JavaScript-heavy sites headlessly for the generic source.
2. The fallback sign-in on the Accounts screen, driven over the DevTools
   Protocol.

Neither is required — both degrade to something else if no browser is found —
but installing `google-chrome` or `chromium` makes the generic source work.

### Harmless noise in the logs

These appear on every run and are plugin- or CEF-side, not the app:

```
Please customize CefSettings.root_cache_path for your application.
The 'webview_cef' channel sent a message from native to Flutter on a non-platform thread.
Not implemented reached in ... ozone/platform/wayland ...
gtk_disable_setlocale() must be called before gtk_init()
```

The `root_cache_path` one is the only one worth watching: CEF writes its cache
to a default location and `webview_cef` does not expose the setting through its
Dart `initialize()`, so it cannot be redirected from app code today.

---

## Windows

The embedded browser is CEF, the same engine the other desktops use — there is
no WebView2 Runtime to install and no `flutter_inappwebview` in the tree.

The first build downloads CEF — see **The embedded browser** above. You need a
**C++20** toolchain; CEF 149 requires it. Recent MSVC is fine, and `webview_cef`
sets the standard on its own target rather than inheriting the app's, so the
runner's `cxx_std_17` does not interfere.

Two hooks are already wired into `windows/runner/main.cpp` and must stay where
they are:

- `initCEFProcesses(instance)` is the **first statement** in `wWinMain`, and
  returns immediately when its result is non-negative. Chromium re-executes
  this same binary for its renderer, GPU and utility processes; if anything runs
  before this, those sub-processes start doing Flutter's startup work instead of
  Chromium's.
- `handleWndProcForCEF(...)` sits in the message loop after `DispatchMessage`,
  which is what routes keyboard input and IME composition into the browser.

A machine without the Flutter dev environment also needs the current **Microsoft
Visual C++ 2015-2022 Redistributable (x64)**.

---

## macOS

CEF here too, but macOS uses CocoaPods and Flutter generates `macos/Podfile` on
the first build, so one hook has to be added by hand afterwards. Without it the
plugin still works but falls back to single-process Chromium, which is an
unsupported mode. Add to the existing `post_install` block:

```ruby
require File.expand_path(
  'Flutter/ephemeral/.symlinks/plugins/webview_cef/macos/embed_cef_helpers.rb', __dir__)
WebviewCEF.install_helper_phase(installer)
```

The deployment target must be **12.0 or newer** — set it in `macos/Podfile`
(`platform :osx, '12.0'`) and on the Runner target — because CEF 149's framework
is built for it. `cmake` and `ninja` must be on `PATH` to build the wrapper.

macOS is unverified on hardware.

---

## Android

The embedded browser is the system WebView via `webview_flutter`, so there is
nothing to download and no native toolchain beyond the usual Android one.

The app adds exactly one piece of native code: a method channel in
`MainActivity.kt` exposing `CookieManager.getCookie(url)`. `webview_flutter` can
set cookies but not read them, and the session token and `cf_clearance` are
HttpOnly so the page cannot see them either — that call is the only way to carry
a sign-in from the browse tab into the download queue. If you touch
`MainActivity`, keep it.

The other constraint worth knowing is that a `dataSync` foreground service on
Android 15 is capped at six hours per 24 and cannot be started from a boot
receiver — which is why download progress is checkpointed after every chapter
and jobs resume on next launch rather than running unattended.

---

## Running

```bash
flutter run -d linux            # or -d windows, or a device id
flutter build linux --release
```

The built binary is at `build/linux/x64/release/bundle/novelmas`.

Closing the window is not instantaneous, deliberately: the app finishes the
chapter currently being written, stops the queue, shuts the browser down and
closes the database before exiting. Killing the process instead costs at most
the one chapter in flight — everything before it is already checkpointed.

## Tests

```bash
flutter analyze                 # expected: No issues found
flutter test                    # 122 tests, 3 skipped
```

The three skipped tests hit the live sites and are opt-in:

```bash
NOVELMAS_LIVE=1 flutter test test/live_download_test.dart
```

Be aware those make real, rate-limited requests to Royal Road and wtr-lab.

---

## Where things are

| What | Where |
|---|---|
| Generated PDFs | `<documents>/library/<Novel Name>/` |
| Database, cookie jar, browser profile | `<app support>/` |
| Activity log | in-app: **Settings → Activity log** |

The activity log is the first place to look when something misbehaves. It is
in-memory only, so it clears on restart — and framework and uncaught async
errors are routed into it, because a packaged desktop build has no console the
user ever sees.

---

## Theming

The app is dark by default on every platform; `system` and `light` are in
Settings.

Browsed pages are *asked* to render dark rather than forced — `color-scheme:
dark` plus a `matchMedia` answer, injected before the site's own scripts run.
Sites with a dark theme switch; sites without one render unchanged, which is
intended. A site that themes purely through the CSS media query and never asks
in JavaScript will stay light: only the browser engine can change that, and it
is not reachable from inside the page.

---

## After changing the database

```bash
dart run build_runner build
```

Then bump `schemaVersion` in `lib/data/db/app_database.dart` and add a
migration. Chapter bodies cost rate-limited fetches to obtain — a migration
that drops them is not recoverable without downloading the novel again.
