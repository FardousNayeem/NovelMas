import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter_inappwebview/flutter_inappwebview.dart' as iaw;
import 'package:webview_cef/webview_cef.dart' as cef;

import '../../core/log.dart';
import '../../net/http_service.dart';
import 'webview_session.dart';

/// What the browse tab needs from whichever browser engine is embedded.
///
/// Two engines back this: `flutter_inappwebview` on Android, iOS, macOS and
/// Windows, and CEF on Linux. They share no types at all, so the tab talks to
/// this instead of branching on platform in a dozen places — and, more to the
/// point, so the "grab this page" flow is written once and behaves identically
/// wherever it runs.
abstract class BrowserEngine {
  /// Navigates the visible browser.
  Future<void> loadUrl(Uri url);

  /// The URL of the *top-level* document.
  ///
  /// Not the same as whatever the engine last reported: CEF raises its URL and
  /// load events for sub-frames too, so on an ad-heavy page the last event is
  /// usually some tracker's iframe. Taking that as the current page put an ad
  /// URL in the address bar and, worse, matched the download button against
  /// the wrong site.
  Future<Uri?> currentUrl();

  Future<void> reload();

  /// The DOM as it currently stands, scripts already run.
  ///
  /// This is the whole reason browsing beats fetching: on a single-page app a
  /// headless re-fetch of the same URL returns an empty shell, while this
  /// returns the page the reader is actually looking at.
  Future<String?> renderedHtml();

  /// Adopts the browser's user agent for headless requests, so Cloudflare sees
  /// one consistent client.
  Future<void> adoptUserAgent();

  /// Copies the browsing session into the download queue's cookie jar.
  Future<int> syncCookies(Uri saveTo);
}

/// Engine backed by `flutter_inappwebview`.
class InAppWebViewEngine implements BrowserEngine {
  InAppWebViewEngine(this._controller);

  final iaw.InAppWebViewController _controller;

  @override
  Future<void> loadUrl(Uri url) => _controller.loadUrl(
        urlRequest: iaw.URLRequest(url: iaw.WebUri(url.toString())),
      );

  @override
  Future<void> reload() => _controller.reload();

  @override
  Future<Uri?> currentUrl() async => _controller.getUrl();

  @override
  Future<String?> renderedHtml() => _controller.getHtml();

  @override
  Future<void> adoptUserAgent() => WebViewSession.adoptUserAgent(_controller);

  @override
  Future<int> syncCookies(Uri saveTo) =>
      WebViewSession.sync(saveTo, saveTo: saveTo);
}

/// Engine backed by CEF, used on Linux.
class CefEngine implements BrowserEngine {
  CefEngine(this._controller);

  final cef.WebViewController _controller;

  @override
  Future<void> loadUrl(Uri url) => _controller.loadUrl(url.toString());

  @override
  Future<void> reload() => _controller.reload();

  /// Asked of the page rather than taken from the last event, because
  /// `evaluateJavascript` runs in the main frame and an iframe cannot answer
  /// for it.
  @override
  Future<Uri?> currentUrl() async {
    try {
      final href = _asString(
        await _controller.evaluateJavascript('window.location.href'),
      );
      if (href == null || href.isEmpty) return null;
      return Uri.tryParse(href);
    } catch (e) {
      Log.warn('cef', 'Could not read the current URL', e);
      return null;
    }
  }

  @override
  Future<String?> renderedHtml() async {
    final result = await _controller
        .evaluateJavascript('document.documentElement.outerHTML');
    return _asString(result);
  }

  @override
  Future<void> adoptUserAgent() async {
    try {
      final ua = _asString(
        await _controller.evaluateJavascript('navigator.userAgent'),
      );
      if (ua != null && ua.isNotEmpty) HttpService.adoptUserAgent(ua);
    } catch (e) {
      Log.warn('cef', 'Could not read the browser user agent', e);
    }
  }

  /// CEF hands cookies back as `{domain: {name: value}}`.
  ///
  /// Asking per-URL rather than for everything matters: a browser profile
  /// accumulates cookies for dozens of ad and analytics domains, and shipping
  /// those to the novel host would be both useless and careless. The
  /// `includeHttpOnly` flag is the important one — the session token and
  /// `cf_clearance` are HttpOnly and invisible to `document.cookie`.
  @override
  Future<int> syncCookies(Uri saveTo) async {
    final dynamic raw;
    try {
      // The native visitor never reports back when the store holds nothing for
      // this URL, so this call can hang rather than return empty.
      raw = await cef.WebviewManager()
          .visitUrlCookies(saveTo.host, true)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      Log.warn('cef', 'Could not read cookies for ${saveTo.host}', e);
      return 0;
    }

    if (raw is! Map) return 0;

    final collected = <String, io.Cookie>{};
    raw.forEach((domain, entries) {
      if (entries is! Map) return;
      entries.forEach((name, value) {
        final cookie = _toCookie(
          '$name',
          '$value',
          domain: '$domain',
          fallbackDomain: saveTo.host,
        );
        if (cookie != null) collected[cookie.name] = cookie;
      });
    });

    if (collected.isEmpty) return 0;

    await HttpService.instance
        .saveCookies(saveTo, collected.values.toList(growable: false));
    Log.info('cef', 'Synced ${collected.length} cookies for ${saveTo.host}');
    return collected.length;
  }

  static io.Cookie? _toCookie(
    String name,
    String value, {
    required String domain,
    required String fallbackDomain,
  }) {
    if (name.isEmpty || value.isEmpty) return null;
    try {
      return io.Cookie(name, value)
        ..domain = domain.isEmpty ? fallbackDomain : domain
        ..path = '/';
    } on FormatException catch (e) {
      // `dart:io` rejects characters the RFC does not allow, which real sites
      // still emit. One bad cookie must not cost the whole session.
      Log.warn('cef', 'Skipped unusable cookie "$name"', e);
      return null;
    }
  }

  /// `evaluateJavascript` returns the value as the bridge encoded it, which is
  /// sometimes a bare string and sometimes a JSON-encoded one.
  static String? _asString(dynamic result) {
    if (result is! String) return null;
    if (result.length >= 2 && result.startsWith('"') && result.endsWith('"')) {
      try {
        final decoded = jsonDecode(result);
        if (decoded is String) return decoded;
      } on FormatException {
        // Not JSON after all; the raw string is the answer.
      }
    }
    return result;
  }
}
