import 'dart:io' as io;

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/log.dart';
import '../../net/http_service.dart';

/// Moves a browsing session out of the WebView and into the download queue.
///
/// This is the whole point of browsing in-app: whatever the user did in the
/// WebView — password, Google button, CAPTCHA — ends as cookies in the
/// WebView's own store. Copying them into the Dio jar is what lets the
/// headless fetcher act as the same signed-in user.
abstract final class WebViewSession {
  /// Copies cookies for [url] (and its origin) into the app's cookie jar.
  ///
  /// Reads through the native cookie manager rather than `document.cookie`,
  /// because the session token and Cloudflare's `cf_clearance` are HttpOnly
  /// and invisible to JavaScript.
  static Future<int> sync(Uri url) async {
    final manager = CookieManager.instance();
    final origin = Uri(scheme: url.scheme, host: url.host, path: '/');

    final collected = <String, io.Cookie>{};
    for (final target in {origin, url}) {
      final List<Cookie> cookies;
      try {
        cookies = await manager.getCookies(url: WebUri(target.toString()));
      } catch (e) {
        Log.warn('webview', 'Could not read cookies for $target', e);
        continue;
      }

      for (final cookie in cookies) {
        final value = cookie.value?.toString() ?? '';
        if (value.isEmpty) continue;
        collected[cookie.name] = io.Cookie(cookie.name, value)
          ..domain = cookie.domain ?? url.host
          ..path = cookie.path ?? '/';
      }
    }

    if (collected.isEmpty) return 0;

    await HttpService.instance
        .saveCookies(origin, collected.values.toList(growable: false));
    Log.info(
      'webview',
      'Synced ${collected.length} cookies for ${url.host}',
    );
    return collected.length;
  }

  /// Adopts the WebView's user agent for headless requests.
  ///
  /// Cloudflare binds `cf_clearance` to the user agent that solved the
  /// challenge, so fetching with a different one silently invalidates the
  /// cookie the browser just earned.
  static Future<void> adoptUserAgent(InAppWebViewController controller) async {
    try {
      final ua = await controller.evaluateJavascript(
        source: 'navigator.userAgent',
      );
      if (ua is String && ua.isNotEmpty) HttpService.adoptUserAgent(ua);
    } catch (e) {
      Log.warn('webview', 'Could not read the WebView user agent', e);
    }
  }
}
