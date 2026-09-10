import 'package:webview_cef/webview_cef.dart';

import '../../core/log.dart';
import '../../core/platform_caps.dart';

/// Brings up the Chromium Embedded Framework, the embedded browser on every
/// desktop platform.
///
/// Flutter's Linux embedder has no platform-view support, so no plugin can put
/// a native browser widget into the widget tree there at all. CEF sidesteps
/// that entirely — it runs a full Chromium off-screen and hands each frame to
/// Flutter as a texture, which composes like any other widget — and it does so
/// identically on Windows and macOS, so all three desktops run one engine
/// instead of three.
///
/// Started once, before any browser widget is built, because `createWebView`
/// asserts on an uninitialised manager. Failure is not fatal — the browse tab
/// simply stays hidden and login falls back to driving an installed Chrome.
abstract final class CefHost {
  static bool _started = false;

  static bool get started => _started;

  static Future<void> init() async {
    if (!PlatformCaps.usesCef || _started) return;

    try {
      // No user agent override: CEF presents its own current Chrome UA, which
      // is exactly what Cloudflare expects to see, and the app adopts it after
      // the first load so headless fetches match.
      await WebviewManager().initialize();
      _started = true;
      PlatformCaps.markCefReady();
      Log.info('cef', 'Embedded browser ready');
    } catch (e) {
      // Carries the actual reason to the Accounts screen. Without this the
      // user is told only that "the engine did not start", which is not
      // something they can act on.
      PlatformCaps.disableEmbeddedWebView('CEF did not start ($e)');
    }
  }

  static Future<void> shutdown() async {
    if (!_started) return;
    _started = false;
    try {
      await WebviewManager().quit();
    } catch (e) {
      Log.warn('cef', 'Could not shut the embedded browser down cleanly', e);
    }
  }
}
