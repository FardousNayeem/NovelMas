import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import 'log.dart';

/// What this build can actually do.
///
/// The app targets Android, Linux, Windows and macOS. Two capabilities differ
/// per platform and the UI has to bend around them, so they are named here
/// rather than sprinkled as `Platform.isX` checks across the widget tree.
abstract final class PlatformCaps {
  /// Desktop embeds Chromium directly, through CEF.
  ///
  /// `webview_flutter` has no desktop implementation, and Flutter's Linux
  /// embedder has no platform-view support at all, so an off-screen Chromium
  /// painted into a Flutter texture is the only thing that works across all
  /// three desktops — and it works the same way on each, which is worth more
  /// than the binary size it costs.
  static bool get usesCef =>
      !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

  /// Mobile uses the system WebView through `webview_flutter`.
  ///
  /// Android only, deliberately. The handoff that makes the browse tab useful
  /// needs to read HttpOnly cookies, and the only route to those is a native
  /// call — `MainActivity`'s channel on Android, and nothing on iOS, which this
  /// project does not build for. Claiming iOS here would show a browse tab that
  /// signs in and then silently hands over no session at all.
  static bool get usesSystemWebView => !kIsWeb && Platform.isAndroid;

  /// Set at boot once CEF has started. Nothing may build a browser before it.
  static bool _cefReady = false;

  static void markCefReady() => _cefReady = true;

  static String? _webViewUnavailableBecause;

  /// Whether the app can embed a browser.
  static bool get hasEmbeddedWebView =>
      usesSystemWebView || (usesCef && _cefReady);

  /// Why there is no embedded browser, in words for the user. Null when there
  /// is one.
  ///
  /// Hiding the browse tab without explaining it reads as a broken build: the
  /// tab is simply absent and nothing can be clicked.
  static String? get embeddedWebViewProblem {
    if (hasEmbeddedWebView) return null;
    return _webViewUnavailableBecause ??
        'the embedded browser engine did not start.';
  }

  /// Called at boot when the embedded browser cannot be brought up.
  static void disableEmbeddedWebView(String reason) {
    _webViewUnavailableBecause = reason;
    Log.warn('webview', 'Embedded browser unavailable — $reason');
  }

  /// Android needs a foreground service to keep downloading once the app is
  /// backgrounded. Desktop processes just keep running.
  static bool get needsForegroundService => !kIsWeb && Platform.isAndroid;

  /// Scoped storage: on Android the user picks an export folder through the
  /// system picker or shares the file out. Desktop writes straight to disk.
  static bool get hasScopedStorage => !kIsWeb && Platform.isAndroid;

  /// Flutter Web cannot run this app: the browser's same-origin policy blocks
  /// cross-origin reads of royalroad.com and wtr-lab.com, and no amount of
  /// client-side code gets around it. A web build would need a server-side
  /// proxy, which is out of scope.
  static bool get isSupported => !kIsWeb;

  static String get unsupportedReason =>
      'NovelMas cannot run on the web. Browsers block cross-origin requests to '
      'the novel sites, so downloading is impossible without a proxy server. '
      'Use the Android, Linux, Windows or macOS build.';
}
