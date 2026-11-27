import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart' as wf;

import '../../app_services.dart';
import '../../core/log.dart';
import 'browser_engine.dart';
import 'dark_web.dart';

/// The mobile browse surface: the system WebView, through `webview_flutter`.
///
/// Behaves like the CEF view the desktop builds embed — same URL reporting,
/// same rendered-DOM capture — so the browse tab above it does not care which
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

  @override
  void initState() {
    super.initState();

    _controller = wf.WebViewController()
      ..setJavaScriptMode(wf.JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        wf.NavigationDelegate(
          onProgress: (progress) {
            if (mounted) widget.onProgress(progress / 100);
          },
          onPageStarted: (url) {
            if (!mounted) return;
            widget.onUrlChanged(Uri.tryParse(url));
            // As early as this engine allows. There is no document-start user
            // script here, so a site that themes before first paint may flash
            // light before settling.
            _applyDarkPreference();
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
        DarkWeb.script(darken: AppServices.instance.settings.darkenSites),
      );
    } catch (e) {
      // A theming preference is never worth failing a page load over.
      Log.warn('webview', 'Could not apply the dark preference', e);
    }
  }

  @override
  Widget build(BuildContext context) => wf.WebViewWidget(controller: _controller);
}
