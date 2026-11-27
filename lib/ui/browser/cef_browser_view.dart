import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart';
import 'package:flutter/material.dart';
import 'package:webview_cef/webview_cef.dart' as cef;

import '../../app_services.dart';
import '../../core/log.dart';
import 'browser_engine.dart';
import 'dark_web.dart';
import 'eager_images.dart';

/// The Linux browse surface: a Chromium rendered off-screen by CEF and
/// composed into the widget tree as a texture.
///
/// Behaves like the `InAppWebView` the other platforms embed, same URL
/// reporting, same rendered-DOM capture, so the browse tab above it does not
/// care which engine it is sitting on.
class CefBrowserView extends StatefulWidget {
  const CefBrowserView({
    super.key,
    required this.initialUrl,
    required this.onEngineReady,
    required this.onUrlChanged,
    required this.onLoadingChanged,
  });

  final Uri initialUrl;
  final ValueChanged<BrowserEngine> onEngineReady;
  final ValueChanged<Uri?> onUrlChanged;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<CefBrowserView> createState() => _CefBrowserViewState();
}

class _CefBrowserViewState extends State<CefBrowserView> {
  cef.WebViewController? _controller;
  CefEngine? _engine;
  String? _error;

  AdblockService get _adblock => AppServices.instance.adblock;

  /// Host of the page last loaded, for the site-specific blocker rules.
  String _host = '';

  /// The page script reports counts on `window[channel].postMessage`, but
  /// webview_cef binds a channel as a bare function and only on the page
  /// that was open when it was registered. This gives every document an
  /// object with `postMessage` that forwards to CEF, and ignores the plugin
  /// overwriting it.
  String get _channelShim {
    final name = _adblock.channelName;
    return '''
try {
  if (typeof external !== 'undefined' && external.JavaScriptChannel) {
    const ch = { postMessage: (m) => external.JavaScriptChannel('$name', String(m)) };
    Object.defineProperty(globalThis, '$name', { get: () => ch, set: () => {} });
  }
} catch (e) {}
''';
  }

  /// Sequences overlapping URL queries. Only the newest answer counts.
  int _urlToken = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final dark = DarkWeb.script(
      darken: AppServices.instance.settings.darkenSites,
      siteModes: AppServices.instance.settings.siteThemes,
    );
    final controller = cef.WebviewManager().createWebView(
      loading: const Center(child: CircularProgressIndicator()),
      injectUserScripts: _userScripts(dark),
    );

    controller.setWebviewListener(
      cef.WebviewEventsListener(
        // Both of these fire for sub-frames as well as the page, so neither
        // URL is trustworthy on its own, every event just prompts a fresh
        // question to the main frame.
        onUrlChanged: (_) => _reportMainFrameUrl(),
        onLoadStart: (_, _) {
          if (!mounted) return;
          _adblock.newPage();
          widget.onLoadingChanged(true);
        },
        onLoadEnd: (engineController, _) async {
          if (!mounted) return;
          widget.onLoadingChanged(false);
          await _reportMainFrameUrl();
          // Site-specific rules, now that the host is known. The generic ones
          // already ran at load start.
          final script = _adblock.wrappedScriptFor(_host);
          if (script != null) await engineController.executeJavaScript(script);
          // Cloudflare binds cf_clearance to the user agent that solved the
          // challenge, so the headless fetcher has to present the same one.
          await CefEngine(engineController).adoptUserAgent();
        },
      ),
    );

    try {
      await controller.initialize(widget.initialUrl.toString());
    } catch (e) {
      Log.error('cef', 'Could not create the browser view', e);
      if (mounted) setState(() => _error = '$e');
      return;
    }

    if (!mounted) {
      await controller.dispose();
      return;
    }

    try {
      await controller.setJavaScriptChannels({
        cef.JavascriptChannel(
          name: _adblock.channelName,
          onMessageReceived: (m) => _adblock.reportPageCount(
            int.tryParse(m.message.replaceAll('"', '')) ?? 0,
          ),
        ),
      });
    } catch (e) {
      // Counts only. Blocking works without them.
      Log.warn('cef', 'Could not register the ad blocker channel', e);
    }

    final engine = CefEngine(controller);
    setState(() {
      _controller = controller;
      _engine = engine;
    });
    widget.onEngineReady(engine);
    await _reportMainFrameUrl();
  }

  /// Asks the top-level document where it is, and reports that.
  ///
  /// Ad iframes load constantly and each one raises events, so answers are
  /// sequenced: a slow reply from an earlier query must not overwrite a newer
  /// one and send the address bar backwards.
  Future<void> _reportMainFrameUrl() async {
    final engine = _engine;
    if (engine == null || !mounted) return;

    final token = ++_urlToken;
    final url = await engine.currentUrl();
    if (!mounted || token != _urlToken || url == null) return;
    _host = url.host;
    widget.onUrlChanged(url);
  }

  /// Stated before the site's own scripts run, and again once the document
  /// is up in case a framework replaced the root element in between. The
  /// blocker's generic rules go in at load start too.
  cef.InjectUserScripts _userScripts(String dark) {
    final scripts = cef.InjectUserScripts()
      ..add(cef.UserScript(dark, cef.ScriptInjectTime.LOAD_START))
      ..add(cef.UserScript(EagerImages.script, cef.ScriptInjectTime.LOAD_START));
    final generic = _adblock.wrappedScriptFor('');
    if (generic != null) {
      scripts
        ..add(cef.UserScript(_channelShim, cef.ScriptInjectTime.LOAD_START))
        ..add(cef.UserScript(generic, cef.ScriptInjectTime.LOAD_START));
    }
    return scripts
      ..add(cef.UserScript(dark, cef.ScriptInjectTime.LOAD_END))
      // Again at load end: a load-start run can land on the outgoing page.
      ..add(cef.UserScript(EagerImages.script, cef.ScriptInjectTime.LOAD_END));
  }

  @override
  void dispose() {
    // Each view owns a real Chromium browser. Leaking one leaks a process.
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public_off, size: 40),
              const SizedBox(height: 12),
              Text(
                'The embedded browser could not start.\n$error',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    final controller = _controller;
    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return controller.webviewWidget;
  }
}
