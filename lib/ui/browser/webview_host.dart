import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/app_paths.dart';
import '../../core/log.dart';
import '../../core/platform_caps.dart';

/// Brings the embedded browser up once, at boot, so nothing else has to guess
/// whether opening one is safe.
///
/// This exists because of Windows. There, `flutter_inappwebview` is a thin
/// wrapper over Microsoft's WebView2 Runtime, and two of its defaults take the
/// whole process down rather than throwing something Dart can catch:
///
/// * **The user data folder defaults to `<exe folder>\WebView2`.** Any normal
///   installation — Program Files, a read-only share, an extracted archive the
///   user does not own — makes that unwritable, and WebView2 aborts the
///   process the first time it tries to write there. Pointing it at the app's
///   own support directory is the documented fix, and it has to happen before
///   the first WebView is created, which is why this is a boot step and not a
///   lazy one.
/// * **The runtime may simply not be installed.** It ships with Windows 11 but
///   not reliably with Windows 10. Asking for its version first is cheap;
///   finding out by crashing is not.
///
/// On Android, iOS and macOS the system WebView needs none of this and the
/// environment stays null, which those platforms ignore. On Linux there is no
/// implementation at all, so nothing here is ever called.
abstract final class WebViewHost {
  static WebViewEnvironment? _environment;

  /// The environment every WebView in the app must be created with, or null on
  /// platforms that do not use one. Passing null is correct there.
  static WebViewEnvironment? get environment => _environment;

  /// Prepares the embedded browser, disabling it in [PlatformCaps] if it
  /// cannot be brought up. Safe to call on every platform.
  static Future<void> init() async {
    if (!PlatformCaps.hasInAppWebView) return;
    if (kIsWeb || !Platform.isWindows) return;

    final String? version;
    try {
      version = await WebViewEnvironment.getAvailableVersion();
    } catch (e) {
      PlatformCaps.disableEmbeddedWebView(
        'the WebView2 Runtime could not be queried ($e)',
      );
      return;
    }

    if (version == null || version.isEmpty) {
      PlatformCaps.disableEmbeddedWebView(
        'the Microsoft Edge WebView2 Runtime is not installed. Install it '
        'from microsoft.com/edge/webview2 to sign in inside the app; until '
        'then, sign in with your own browser and import the session.',
      );
      return;
    }

    try {
      _environment = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(
          userDataFolder: AppPaths.instance.webViewData.path,
        ),
      );
      Log.info('webview', 'WebView2 $version ready');
    } catch (e) {
      // Better a manual cookie import than a WebView2 that writes where it
      // cannot and kills the app on the first navigation.
      PlatformCaps.disableEmbeddedWebView(
        'the WebView2 environment could not be created ($e)',
      );
    }
  }

  /// The cookie store the embedded browser writes to.
  ///
  /// On Windows the manager is bound to an environment; asking for the default
  /// one hands back a store belonging to a different WebView2 profile than the
  /// login page just used, so the session would come back empty.
  static CookieManager cookies() =>
      CookieManager.instance(webViewEnvironment: _environment);

  static Future<void> dispose() async {
    final environment = _environment;
    _environment = null;
    if (environment == null) return;
    try {
      await environment.dispose();
    } catch (e) {
      Log.warn('webview', 'Could not dispose the WebView environment', e);
    }
  }
}
