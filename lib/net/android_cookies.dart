import 'dart:io' show Cookie, Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/log.dart';

/// Reads the Android WebView's cookie store.
///
/// `webview_flutter` can set cookies but not read them, and the two that matter
/// — the site's session token and Cloudflare's `cf_clearance` — are HttpOnly,
/// so `document.cookie` cannot see them from inside the page either. Android's
/// own `CookieManager.getCookie(url)` has no such restriction: it hands back
/// the exact header the WebView would send. The Kotlin side of this channel is
/// in `MainActivity`.
abstract final class AndroidCookies {
  static const _channel = MethodChannel('novelmas/cookies');

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  /// Cookies the WebView would send to [url], or an empty list.
  static Future<List<Cookie>> forUrl(Uri url) async {
    if (!isSupported) return const [];

    try {
      // The WebView writes cookies lazily; a session established seconds ago
      // may not be readable yet without this.
      await _channel.invokeMethod<void>('flush');

      final header = await _channel.invokeMethod<String>(
        'getCookieHeader',
        {'url': url.toString()},
      );
      if (header == null || header.trim().isEmpty) return const [];
      return parseHeader(header, url.host);
    } on MissingPluginException {
      // A build without the bridge — nothing to read, not a failure worth
      // shouting about.
      return const [];
    } catch (e) {
      Log.warn('cookies', 'Could not read the Android cookie store', e);
      return const [];
    }
  }

  /// Parses a `name=value; name2=value2` request header.
  ///
  /// Kept separate and public so it can be tested without an Android device:
  /// this is the part that silently loses a session when it is wrong.
  @visibleForTesting
  static List<Cookie> parseHeader(String header, String domain) {
    final cookies = <Cookie>[];
    for (final part in header.split(';')) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;

      final split = trimmed.indexOf('=');
      if (split <= 0) continue;

      final name = trimmed.substring(0, split).trim();
      final value = trimmed.substring(split + 1).trim();
      if (name.isEmpty || value.isEmpty) continue;

      try {
        cookies.add(
          Cookie(name, value)
            ..domain = domain
            ..path = '/',
        );
      } on FormatException {
        // `dart:io` rejects characters the RFC disallows but real sites still
        // emit. Drop the one cookie rather than the whole session.
        continue;
      }
    }
    return cookies;
  }
}
