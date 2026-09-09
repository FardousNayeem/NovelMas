import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import 'log.dart';

/// What this build can actually do.
///
/// The app targets Android, Linux, Windows and macOS. Two capabilities differ
/// per platform and the UI has to bend around them, so they are named here
/// rather than sprinkled as `Platform.isX` checks across the widget tree.
abstract final class PlatformCaps {
  /// `flutter_inappwebview` ships Android, iOS, macOS and Windows — but not
  /// Linux.
  static bool get _inAppWebViewPlatform =>
      !kIsWeb &&
      (Platform.isAndroid ||
          Platform.isIOS ||
          Platform.isMacOS ||
          Platform.isWindows);

  /// Cleared at boot when the plugin exists but the engine behind it does not.
  ///
  /// Windows is the case that matters: the plugin is only a wrapper around the
  /// WebView2 Runtime, which ships with Windows 11 but is frequently absent on
  /// Windows 10. Creating a WebView without it takes the whole process down
  /// rather than throwing, so it has to be checked once, up front, and the UI
  /// has to be able to fall back.
  static bool _webViewRuntimeUsable = true;

  static String? _webViewUnavailableBecause;

  /// Why there is no embedded browser, in words for the user. Null when there
  /// is one.
  ///
  /// Hiding the browse tab without explaining it reads as a broken build: the
  /// tab is simply absent and nothing can be clicked. Both reasons are named
  /// here so the Accounts screen can say which one applies.
  static String? get embeddedWebViewProblem {
    if (hasEmbeddedWebView) return null;
    final runtime = _webViewUnavailableBecause;
    if (runtime != null) return runtime;
    if (!kIsWeb && Platform.isLinux) {
      return 'the embedded browser engine did not start.';
    }
    return null;
  }

  /// Set at boot when the CEF engine came up. Linux's only embedded browser.
  static bool _cefReady = false;

  static void markCefReady() => _cefReady = true;

  /// Whether `flutter_inappwebview` specifically is usable.
  ///
  /// Distinct from [hasEmbeddedWebView] because the two engines are not
  /// interchangeable: anything that constructs an `InAppWebView`, a
  /// `CookieManager` or a `HeadlessInAppWebView` needs *this*, and asking the
  /// broader question would hand it a Linux build that has no such classes.
  static bool get hasInAppWebView =>
      _inAppWebViewPlatform && _webViewRuntimeUsable;

  /// Whether the app can embed a browser at all, by whichever engine.
  ///
  /// Android, iOS, macOS and Windows use the system WebView through
  /// `flutter_inappwebview`; Linux uses CEF, which renders Chromium off-screen
  /// into a Flutter texture because the Linux embedder has no platform views.
  static bool get hasEmbeddedWebView => hasInAppWebView || _cefReady;

  /// Called at boot when the embedded browser cannot be brought up.
  static void disableEmbeddedWebView(String reason) {
    if (!_webViewRuntimeUsable) return;
    _webViewRuntimeUsable = false;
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
