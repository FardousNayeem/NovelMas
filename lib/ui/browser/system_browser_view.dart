import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart' as wf;

import '../../app_services.dart';
import '../../core/log.dart';
import 'browser_engine.dart';
import 'dark_web.dart';
import 'eager_images.dart';

/// The mobile browse surface: the system WebView, through `webview_flutter`.
///
/// Behaves like the CEF view the desktop builds embed, same URL reporting,
/// same rendered-DOM capture, so the browse tab above it does not care which
/// engine it is sitting on.
class SystemBrowserView extends StatefulWidget {
  const SystemBrowserView({
    super.key,
    required this.initialUrl,
    required this.onEngineReady,
    required this.onUrlChanged,
    required this.onProgress,
  });

  final Uri initialUrl;
  final ValueChanged<BrowserEngine> onEngineReady;
  final ValueChanged<Uri?> onUrlChanged;

  /// 0..1.
  final ValueChanged<double> onProgress;

  @override
  State<SystemBrowserView> createState() => _SystemBrowserViewState();
}

class _SystemBrowserViewState extends State<SystemBrowserView> {
  late final wf.WebViewController _controller;

  /// The page the user is on, so the blocker can tell a third-party frame
  /// or pop-up from the site itself.
  String? _pageUrl;

  AdblockService get _adblock => AppServices.instance.adblock;

  @override
  void initState() {
    super.initState();

    _controller = wf.WebViewController()
      ..setJavaScriptMode(wf.JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        _adblock.channelName,
        onMessageReceived: (m) =>
            _adblock.reportPageCount(int.tryParse(m.message) ?? 0),
      )
      ..setNavigationDelegate(
        wf.NavigationDelegate(
          onNavigationRequest: (request) {
            final block = _adblock.shouldBlock(
              request.url,
              isMainFrame: request.isMainFrame,
              pageUrl: _pageUrl,
            );
            if (!block) return wf.NavigationDecision.navigate;
            _adblock.countNavigationBlocked();
            return wf.NavigationDecision.prevent;
          },
          onProgress: (progress) {
            if (mounted) widget.onProgress(progress / 100);
          },
          onPageStarted: (url) {
            if (!mounted) return;
            final sameSite = _sameSite(_pageUrl, url);
            _pageUrl = url;
            _adblock.newPage(keepNavigations: sameSite);
            widget.onUrlChanged(Uri.tryParse(url));
            _applyAdblock(url);
            // As early as this engine allows. There is no document-start user
            // script here, so a site that themes before first paint may flash
            // light before settling.
            _applyDarkPreference();
            _applyEagerImages();
          },
          onUrlChange: (change) {
            final url = change.url;
            if (!mounted || url == null) return;
            widget.onUrlChanged(Uri.tryParse(url));
          },
          onPageFinished: (url) async {
            if (!mounted) return;
            widget.onProgress(1);
            widget.onUrlChanged(Uri.tryParse(url));
            // Again, in case a framework replaced the document in between.
            await _applyDarkPreference();
            await _applyEagerImages();
            // The script skips itself if onPageStarted already ran it.
            await _applyAdblock(url);
            // Cloudflare binds cf_clearance to the user agent that solved the
            // challenge, so the headless fetcher has to present the same one.
            await SystemWebViewEngine(_controller).adoptUserAgent();
          },
          onWebResourceError: (error) {
            Log.warn('webview', 'Load failed: ${error.description}');
          },
        ),
      )
      ..loadRequest(widget.initialUrl);

    widget.onEngineReady(SystemWebViewEngine(_controller));
  }

  Future<void> _applyDarkPreference() async {
    try {
      await _controller.runJavaScript(
        DarkWeb.script(
          darken: AppServices.instance.settings.darkenSites,
          siteModes: AppServices.instance.settings.siteThemes,
        ),
      );
    } catch (e) {
      // A theming preference is never worth failing a page load over.
      Log.warn('webview', 'Could not apply the dark preference', e);
    }
  }

  Future<void> _applyEagerImages() async {
    try {
      await _controller.runJavaScript(EagerImages.script);
    } catch (e) {
      Log.warn('webview', 'Could not make lazy images load', e);
    }
  }

  Future<void> _applyAdblock(String url) async {
    final script = _adblock.wrappedScriptFor(Uri.tryParse(url)?.host ?? '');
    if (script == null) return;
    try {
      await _controller.runJavaScript(script);
    } catch (e) {
      Log.warn('webview', 'Could not run the ad blocker script', e);
    }
  }

  static bool _sameSite(String? a, String b) {
    final hostA = a == null ? null : Uri.tryParse(a)?.host;
    final hostB = Uri.tryParse(b)?.host;
    if (hostA == null || hostB == null) return false;
    return siteOf(hostA) == siteOf(hostB);
  }

  @override
  Widget build(BuildContext context) =>
      wf.WebViewWidget(controller: _controller);
}
