import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:webview_cef/webview_cef.dart';

import '../../core/log.dart';
import '../../core/platform_caps.dart';

/// Brings up the Chromium Embedded Framework, which is how Linux gets an
/// embedded browser at all.
///
/// Flutter's Linux embedder has no platform-view support, so no plugin can put
/// a native browser widget into the widget tree the way Android and Windows do.
/// CEF sidesteps that entirely: it runs a full Chromium off-screen and hands
/// each frame to Flutter as a texture, which composes like any other widget.
///
/// Started once, before any browser widget is built, because `createWebView`
/// asserts on an uninitialised manager. Failure is not fatal — the browse tab
/// simply stays hidden and login falls back to driving a real Chrome.
abstract final class CefHost {
  static bool _started = false;

  static bool get started => _started;

  /// Whether this platform uses CEF for its embedded browser.
  static bool get isCefPlatform => !kIsWeb && Platform.isLinux;

  static Future<void> init() async {
    if (!isCefPlatform || _started) return;

    try {
      // No user agent override: CEF presents its own current Chrome UA, which
      // is exactly what Cloudflare expects to see, and the app adopts it after
      // the first load so headless fetches match.
      await WebviewManager().initialize();
      _started = true;
      PlatformCaps.markCefReady();
      Log.info('cef', 'Embedded browser ready');
    } catch (e) {
      Log.error(
        'cef',
        'Could not start the embedded browser; the browse tab stays hidden',
        e,
      );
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
