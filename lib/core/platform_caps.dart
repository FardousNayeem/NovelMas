import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// What this build can actually do.
///
/// The app targets Android, Linux, Windows and macOS. Two capabilities differ
/// per platform and the UI has to bend around them, so they are named here
/// rather than sprinkled as `Platform.isX` checks across the widget tree.
abstract final class PlatformCaps {
  /// `flutter_inappwebview` ships Android, iOS, macOS and Windows — but not
  /// Linux. Where it is missing, login falls back to opening the site in the
  /// system browser and importing the cookies by hand.
  static bool get hasEmbeddedWebView {
    if (kIsWeb) return false;
    return Platform.isAndroid ||
        Platform.isIOS ||
        Platform.isMacOS ||
        Platform.isWindows;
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
