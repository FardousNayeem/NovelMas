import 'dart:io' as io;

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/log.dart';
import '../../net/http_service.dart';
import 'webview_host.dart';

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
  ///
  /// [saveTo] is where the collected cookies are filed, defaulting to the
  /// origin of [url]. The login screen passes the site's home URL, because the
  /// page the user finished on may be an identity provider on another host.
  ///
  /// Returns how many cookies were carried over.
  static Future<int> sync(Uri url, {Uri? saveTo}) async {
    final origin = Uri(scheme: url.scheme, host: url.host, path: '/');
    final target = saveTo ?? origin;

    final CookieManager manager;
    try {
      manager = WebViewHost.cookies();
    } catch (e) {
      // No embedded browser on this platform, or it failed to start. The
      // manual cookie import is the way in; there is nothing to copy here.
      Log.warn('webview', 'No WebView cookie store to read', e);
      return 0;
    }

    final collected = <String, io.Cookie>{};
    for (final source in {origin, url, target}) {
      final List<Cookie> cookies;
      try {
        cookies = await manager.getCookies(url: WebUri(source.toString()));
      } catch (e) {
        Log.warn('webview', 'Could not read cookies for $source', e);
        continue;
      }

      for (final cookie in cookies) {
        final entry = _toIoCookie(cookie, fallbackDomain: target.host);
        if (entry != null) collected[cookie.name] = entry;
      }
    }

    if (collected.isEmpty) return 0;

    await HttpService.instance
        .saveCookies(target, collected.values.toList(growable: false));
    Log.info('webview', 'Synced ${collected.length} cookies for ${target.host}');
    return collected.length;
  }

  /// Converts one WebView cookie, or returns null if it cannot be represented.
  ///
  /// `dart:io`'s `Cookie` rejects values containing characters the RFC does not
  /// allow — a comma or a space, which real sites do emit. One such cookie used
  /// to abort the entire handoff and leave the user signed out with no
  /// explanation, so a bad cookie is now dropped on its own.
  static io.Cookie? _toIoCookie(
    Cookie cookie, {
    required String fallbackDomain,
  }) {
    final value = cookie.value?.toString() ?? '';
    if (value.isEmpty) return null;
    try {
      return io.Cookie(cookie.name, value)
        ..domain = cookie.domain ?? fallbackDomain
        ..path = cookie.path ?? '/';
    } on FormatException catch (e) {
      Log.warn('webview', 'Skipped unusable cookie "${cookie.name}"', e);
      return null;
    }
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
