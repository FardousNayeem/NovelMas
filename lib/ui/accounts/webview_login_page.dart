import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/log.dart';
import '../../core/platform_caps.dart';
import '../../net/http_service.dart';
import '../../sources/novel_source.dart';

/// An embedded browser for signing in, and for clearing the Cloudflare
/// Turnstile checks that wtr-lab's reader endpoint can demand.
///
/// The point of this screen is the cookie handoff. Whatever the user does in
/// here — password, Google button, CAPTCHA — the result is a set of cookies in
/// the WebView's own store. Those get copied into the app's Dio cookie jar so
/// the download queue inherits the session.
///
/// The user agent is copied across too. Cloudflare binds `cf_clearance` to the
/// UA that solved the challenge, so a mismatch would quietly invalidate the
/// very cookie this screen exists to obtain.
class WebViewLoginPage extends StatefulWidget {
  const WebViewLoginPage({
    super.key,
    required this.source,
    this.startUrl,
    this.title,
  });

  final NovelSource source;

  /// Defaults to the source's login page; a challenge handoff passes the URL
  /// that triggered the check instead.
  final String? startUrl;

  final String? title;

  @override
  State<WebViewLoginPage> createState() => _WebViewLoginPageState();
}

class _WebViewLoginPageState extends State<WebViewLoginPage> {
  InAppWebViewController? _controller;
  double _progress = 0;
  bool _harvesting = false;
  String _currentUrl = '';

  String get _initialUrl =>
      widget.startUrl ?? widget.source.loginPageUrl.toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Sign in to ${widget.source.displayName}'),
        bottom: _progress < 1
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(value: _progress),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller?.reload(),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _currentUrl.isEmpty ? _initialUrl : _currentUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(_initialUrl)),
              initialSettings: InAppWebViewSettings(
                // Turnstile and most login forms need both.
                javaScriptEnabled: true,
                thirdPartyCookiesEnabled: true,
                sharedCookiesEnabled: true,
                useShouldOverrideUrlLoading: false,
                transparentBackground: true,
              ),
              onWebViewCreated: (controller) => _controller = controller,
              onProgressChanged: (_, progress) =>
                  setState(() => _progress = progress / 100),
              onLoadStop: (controller, url) async {
                setState(() => _currentUrl = url?.toString() ?? '');
                await _adoptUserAgent(controller);
              },
              onReceivedError: (_, request, error) {
                Log.warn(
                  'webview',
                  'Load failed for ${request.url}: ${error.description}',
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sign in (or clear the check) above, then tap Done to hand the '
                'session to the downloader.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _harvesting ? null : _finish,
                icon: _harvesting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_harvesting ? 'Checking…' : 'Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _adoptUserAgent(InAppWebViewController controller) async {
    try {
      final ua = await controller.evaluateJavascript(
        source: 'navigator.userAgent',
      );
      if (ua is String) HttpService.adoptUserAgent(ua);
    } catch (e) {
      Log.warn('webview', 'Could not read the WebView user agent', e);
    }
  }

  /// Copies the WebView's cookies into the app's jar.
  ///
  /// This goes through the native cookie manager rather than
  /// `document.cookie`, because the session and `cf_clearance` cookies are
  /// HttpOnly and JavaScript cannot see them.
  Future<void> _finish() async {
    setState(() => _harvesting = true);
    try {
      final host = widget.source.homeUrl;
      final manager = CookieManager.instance();

      final urls = <WebUri>{
        WebUri(host.toString()),
        WebUri(_currentUrl.isEmpty ? _initialUrl : _currentUrl),
      };

      final collected = <String, io.Cookie>{};
      for (final url in urls) {
        final cookies = await manager.getCookies(url: url);
        for (final cookie in cookies) {
          final value = cookie.value?.toString() ?? '';
          if (value.isEmpty) continue;
          final entry = io.Cookie(cookie.name, value)
            ..domain = cookie.domain ?? host.host
            ..path = cookie.path ?? '/';
          collected[cookie.name] = entry;
        }
      }

      if (collected.isEmpty) {
        _report('No cookies came back from the browser. Try signing in again.');
        return;
      }

      await HttpService.instance
          .saveCookies(host, collected.values.toList(growable: false));

      Log.info(
        'webview',
        'Imported ${collected.length} cookies for ${host.host}',
      );

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      Log.error('webview', 'Cookie handoff failed', e);
      _report('Could not read the browser session: $e');
    } finally {
      if (mounted) setState(() => _harvesting = false);
    }
  }

  void _report(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Opens the embedded login and returns true when a session was imported.
///
/// On Linux there is no embedded WebView to open — `flutter_inappwebview` does
/// not ship a Linux implementation — so the caller is told to use the manual
/// cookie import instead of being shown a blank screen.
Future<bool> showWebViewLogin(
  BuildContext context, {
  required NovelSource source,
  String? startUrl,
  String? title,
}) async {
  if (!PlatformCaps.hasEmbeddedWebView) return false;

  final result = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => WebViewLoginPage(
        source: source,
        startUrl: startUrl,
        title: title,
      ),
    ),
  );
  return result ?? false;
}
