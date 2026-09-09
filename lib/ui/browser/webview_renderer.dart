import 'dart:async';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/log.dart';
import '../../sources/generic/page_renderer.dart';
import 'webview_host.dart';

/// Renders pages in an offscreen WebView so the scraper sees what a reader
/// sees.
///
/// One WebView is kept alive and reused across chapters rather than created
/// per page: spinning one up costs far more than a navigation, and reusing it
/// also keeps the session warm, so a site that checks for a consistent client
/// sees one ordinary browser working slowly through a book.
///
/// Nothing here paces itself — the caller schedules through the rate limiter,
/// so a rendered download keeps exactly the same gap as a fetched one.
class WebViewPageRenderer implements PageRenderer {
  WebViewPageRenderer({
    this.settleDelay = const Duration(milliseconds: 900),
    this.timeout = const Duration(seconds: 30),
  });

  /// Time to wait after load completes for late client-side rendering.
  ///
  /// `onLoadStop` fires when the document is ready, which on a single-page app
  /// is typically *before* the chapter has been fetched and painted.
  final Duration settleDelay;

  final Duration timeout;

  HeadlessInAppWebView? _webView;
  InAppWebViewController? _controller;

  /// One navigation at a time; the controller is a single browser tab.
  Future<void> _queue = Future<void>.value();

  @override
  Future<String?> render(Uri url) {
    final completer = Completer<String?>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await _renderOne(url));
      } catch (e) {
        Log.warn('renderer', 'Render failed for ${url.host}${url.path}', e);
        completer.complete(null);
      }
    });
    return completer.future;
  }

  Future<String?> _renderOne(Uri url) async {
    final controller = await _ensureController();
    if (controller == null) return null;

    final loaded = Completer<void>();
    _onLoadStop = () {
      if (!loaded.isCompleted) loaded.complete();
    };

    await controller.loadUrl(urlRequest: URLRequest(url: WebUri(url.toString())));

    try {
      await loaded.future.timeout(timeout);
    } on TimeoutException {
      // Read whatever rendered anyway — a partially loaded page still often
      // contains the chapter, and the extractor will reject it if not.
      Log.warn('renderer', 'Timed out waiting for ${url.path}');
    } finally {
      _onLoadStop = null;
    }

    // Give client-side rendering a moment to paint after document ready.
    await Future<void>.delayed(settleDelay);

    final html = await controller.getHtml();
    if (html == null || html.trim().isEmpty) return null;
    return html;
  }

  void Function()? _onLoadStop;

  Future<InAppWebViewController?> _ensureController() async {
    final existing = _controller;
    if (existing != null) return existing;

    final ready = Completer<InAppWebViewController>();

    final webView = HeadlessInAppWebView(
      // Shares the profile — and so the signed-in session — with the browsing
      // tab, and keeps WebView2 off the read-only folder beside the exe.
      webViewEnvironment: WebViewHost.environment,
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        // Share the cookie store with the browsing tab so a chapter renders
        // as the signed-in user.
        thirdPartyCookiesEnabled: true,
        sharedCookiesEnabled: true,
        // Nothing is displayed, so skip the work of drawing it.
        transparentBackground: true,
        blockNetworkImage: true,
        loadsImagesAutomatically: false,
      ),
      onWebViewCreated: (controller) {
        if (!ready.isCompleted) ready.complete(controller);
      },
      onLoadStop: (_, _) => _onLoadStop?.call(),
      onReceivedError: (_, _, _) => _onLoadStop?.call(),
      onReceivedHttpError: (_, _, _) => _onLoadStop?.call(),
    );

    try {
      await webView.run();
      _webView = webView;
      _controller = await ready.future.timeout(const Duration(seconds: 15));
      Log.info('renderer', 'Offscreen renderer ready');
      return _controller;
    } catch (e) {
      Log.error('renderer', 'Could not start the offscreen WebView', e);
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    _onLoadStop = null;
    _controller = null;
    await _webView?.dispose();
    _webView = null;
  }
}
