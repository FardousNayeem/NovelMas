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
- `flutter: ">=3.44.0"` — `webview_cef` needs ≥3.27, drift and pdfrx set the
  rest.

---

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

### The first build downloads CEF

The embedded browser on Linux is Chromium Embedded Framework. On the first
build the official CEF distribution is fetched and `libcef_dll_wrapper` is
compiled from source:

- **~330 MB downloaded**, extracting to **~3.1 GB** under
  `~/.pub-cache/hosted/pub.dev/webview_cef-0.6.2/third/cef`.
- Expect the first `flutter build linux` to take several minutes. Later builds
  reuse it and are normal speed.

Budget the disk space before you start; a failure part-way through leaves a
partial extract that is easiest to fix by deleting `third/cef` and rebuilding.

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

The embedded browser is Microsoft's **WebView2 Runtime**. It ships with Windows
11 but not dependably with Windows 10.

The app checks for it at startup and creates its own `WebViewEnvironment`
pointed at the per-user support directory. That second part is not optional:
WebView2 otherwise writes its profile to `<exe folder>\WebView2` and **takes the
whole process down** — not an exception, the process — when that folder is
read-only, which is the normal case for anything installed under Program Files.

If the runtime is missing the browse tab disappears, sign-in falls back to
driving an installed Chrome (or a manual cookie paste), and the Accounts screen
says why. To get the browse tab, install the runtime from
<https://microsoft.com/edge/webview2>.

Also needed on a machine without the Flutter dev environment: the current
**Microsoft Visual C++ 2015-2022 Redistributable (x64)**.

---

## Android

Nothing unusual. The one constraint worth knowing is that a `dataSync`
foreground service on Android 15 is capped at six hours per 24 and cannot be
started from a boot receiver — which is why download progress is checkpointed
after every chapter and jobs resume on next launch rather than running
unattended.

---

## Running

```bash
flutter run -d linux            # or -d windows, or a device id
flutter build linux --release
```

The built binary is at `build/linux/x64/release/bundle/novelmas`.

## Tests

```bash
flutter analyze                 # expected: No issues found
flutter test                    # 117 tests, 3 skipped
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
| Database, cookie jar, WebView profile | `<app support>/` |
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
