import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/log.dart';
import '../../core/platform_caps.dart';
import '../../sources/novel_source.dart';
import '../../sources/generic_source.dart';
import '../../sources/source_registry.dart';
import '../controllers/library_controller.dart';
import '../library/download_range_sheet.dart';
import '../theme/tokens.dart';
import 'adblock_shield.dart';
import 'site_theme_button.dart';
import 'browser_engine.dart';
import 'cef_browser_view.dart';
import 'system_browser_view.dart';

/// Browse the novel sites in-app, then grab what you are looking at.
///
/// This is the primary way in. Signing in, clearing a CAPTCHA and finding a
/// novel are all things a browser already does well, and doing them here means
/// the download queue inherits a real session instead of the app trying to
/// reconstruct one from the outside.
///
/// The button only lights up when the page you are on is a novel page that a
/// source recognises, so it never promises something it cannot do.
class BrowserPage extends StatefulWidget {
  const BrowserPage({super.key});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  /// Toolbar height. The reload button's slot is square to it, so the
  /// left and right controls line up on the same centre line.
  static const _barHeight = 60.0;

  /// Whichever engine is embedded here, CEF on desktop, the system WebView
  /// on Android. Everything below this line is written once against the
  /// abstraction.
  BrowserEngine? _engine;

  final _urlBar = TextEditingController();
  final _urlFocus = FocusNode();

  double _progress = 0;
  Uri? _current;
  bool _working = false;

  /// Set when the current page resolves to a downloadable novel.
  ({NovelSource source, Uri url})? _match;

  /// True when only the generic fallback claimed the page, so the button is
  /// an attempt rather than a guarantee.
  bool get _isGeneric => _match?.source.id == GenericSource.sourceId;

  SourceRegistry get _sources => AppServices.instance.sources;

  /// The WebView keeps delivering progress and navigation callbacks for a
  /// frame or two after the tab is swapped away, so every one of them checks.
  void _set(VoidCallback change) {
    if (!mounted) return;
    setState(change);
  }

  @override
  void dispose() {
    _urlBar.dispose();
    _urlFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final home = _sources.dedicated.first.homeUrl;

    // Back and forward only fit beside the address bar on a wide window.
    // A phone has its own back gesture, and the shortcuts work everywhere.
    final wide = MediaQuery.sizeOf(context).width >= 600;

    return CallbackShortcuts(
      bindings: _shortcuts,
      child: Focus(autofocus: true, child: _scaffold(theme, home, wide)),
    );
  }

  /// Keyboard shortcuts as in a desktop browser.
  Map<ShortcutActivator, VoidCallback> get _shortcuts => {
    const SingleActivator(LogicalKeyboardKey.keyL, control: true): _focusUrl,
    const SingleActivator(LogicalKeyboardKey.keyL, meta: true): _focusUrl,
    const SingleActivator(LogicalKeyboardKey.f5): _reload,
    const SingleActivator(LogicalKeyboardKey.keyR, control: true): _reload,
    const SingleActivator(LogicalKeyboardKey.keyR, meta: true): _reload,
    const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): _back,
    const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): _forward,
  };

  void _focusUrl() {
    _urlFocus.requestFocus();
    _urlBar.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _urlBar.text.length,
    );
  }

  void _reload() => _engine?.reload();
  void _back() => _engine?.goBack();
  void _forward() => _engine?.goForward();

  Future<void> _copyLink() async {
    final link = _current?.toString() ?? _urlBar.text.trim();
    if (link.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) _say('Link copied');
  }

  Widget _scaffold(ThemeData theme, Uri home, bool wide) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _barHeight,
        titleSpacing: 0,
        leadingWidth: wide ? _barHeight + 2 * 44 : _barHeight,
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (wide) ...[
              IconButton(
                tooltip: 'Back (Alt+Left)',
                onPressed: _back,
                icon: const Icon(Icons.arrow_back),
              ),
              IconButton(
                tooltip: 'Forward (Alt+Right)',
                onPressed: _forward,
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
            SizedBox(
              width: _barHeight,
              child: Center(
                child: IconButton(
                  tooltip: 'Reload page (F5)',
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            ),
          ],
        ),
        title: _UrlBar(
          controller: _urlBar,
          focusNode: _urlFocus,
          onSubmit: _go,
          onCopy: _copyLink,
        ),
        actions: [
          const SizedBox(width: Gap.sm),
          SiteThemeButton(host: _current?.host ?? ''),
          AdblockShieldButton(host: _current?.host ?? ''),
          const SizedBox(width: Gap.sm),
        ],
        // Always 2px tall, so the page below does not shift when a load
        // starts or ends.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _progress > 0 && _progress < 1
              ? LinearProgressIndicator(value: _progress, minHeight: 2)
              : const SizedBox(height: 2),
        ),
      ),
      body: Column(
        children: [
          _SiteBar(
            sources: _sources.dedicated,
            onPick: (source) => _go(source.homeUrl.toString()),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                AppServices.instance.settings.darkenSitesChanged,
                AppServices.instance.settings.siteThemesChanged,
                AppServices.instance.adblock,
              ]),
              builder: (context, _) => _browser(home),
            ),
          ),
        ],
      ),
      floatingActionButton: _match == null
          ? null
          : Builder(
              builder: (context) {
                final foreground = _isGeneric
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onPrimary;
                return FloatingActionButton.extended(
                  onPressed: _working ? null : _grab,
                  backgroundColor: _isGeneric
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.primary,
                  foregroundColor: foreground,
                  // Icon and text share one fixed-width row, so the button
                  // keeps its size and stays centred when it switches to the
                  // spinner while reading.
                  label: SizedBox(
                    width: 148,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox.square(
                          dimension: 20,
                          child: Center(
                            child: _working
                                ? SizedBox.square(
                                    dimension: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: foreground,
                                    ),
                                  )
                                : Icon(
                                    _isGeneric
                                        ? Icons.auto_fix_high
                                        : Icons.download,
                                    size: 20,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // A recognised site is a promise. An unknown one is an
                        // attempt. Saying so up front beats a confident button
                        // that fails.
                        Text(
                          _working
                              ? 'Reading…'
                              : _isGeneric
                              ? 'Try this page'
                              : 'Get chapters',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  /// The browse surface itself, one widget per engine.
  Widget _browser(Uri home) {
    // Page scripts are fixed when a view is created, so a settings change
    // rebuilds the view on the page the user was already on.
    final key = ValueKey(_viewKey);
    final start = _current ?? home;
    if (PlatformCaps.usesCef) {
      return CefBrowserView(
        key: key,
        initialUrl: start,
        onEngineReady: (engine) => _engine = engine,
        onUrlChanged: _onUrlChanged,
        // CEF reports start and end rather than a percentage, so the bar is
        // indeterminate-ish: full or hidden.
        onLoadingChanged: (loading) =>
            _set(() => _progress = loading ? 0.4 : 1),
      );
    }

    return SystemBrowserView(
      key: key,
      initialUrl: start,
      onEngineReady: (engine) => _engine = engine,
      onUrlChanged: _onUrlChanged,
      onProgress: (value) => _set(() => _progress = value),
    );
  }

  /// The rule count is part of it because on desktop the ad block script is
  /// fixed when the view is made, and on first run that happens before the
  /// filter lists have downloaded. The page reloads once when they arrive.
  int get _viewKey => Object.hash(
    AppServices.instance.adblock.version,
    AppServices.instance.adblock.networkRuleCount,
    AppServices.instance.settings.darkenSites,
    AppServices.instance.settings.siteThemesChanged.value,
  );

  void _onUrlChanged(Uri? url) {
    if (url == null) return;
    final text = url.toString();
    _urlBar.text = text;

    final parsed = Uri.tryParse(text);
    // resolve() already normalises locale prefixes, chapter suffixes and
    // tracking params down to a canonical novel URL, so the button lights up
    // on a chapter page too.
    final match = parsed == null ? null : _sources.resolve(text);

    _set(() {
      _current = parsed;
      _match = match;
    });
  }

  Future<void> _go(String input) async {
    var text = input.trim();
    if (text.isEmpty) return;
    if (!text.startsWith('http')) text = 'https://$text';
    final url = Uri.tryParse(text);
    if (url == null) return;
    await _engine?.loadUrl(url);
  }

  /// Hands the page you are looking at to the downloader.
  Future<void> _grab() async {
    final match = _match;
    if (match == null) return;

    _set(() => _working = true);
    try {
      // Carry the browsing session across first, or the headless fetch runs
      // signed-out and every chapter comes back locked.
      final synced = await _engine?.syncCookies(_current ?? match.url) ?? 0;
      if (synced == 0) {
        Log.warn('browser', 'No cookies to carry over, fetching signed-out');
      }

      // Hand over the DOM as rendered, scripts already run. On a single-page
      // app a headless re-fetch of this same URL returns a shell with no
      // chapters in it, so this is the difference between working and not.
      await _captureRenderedPage();

      final library = Get.find<LibraryController>();
      final novelId = await library.addFromUrl(match.url.toString());

      if (!mounted) return;
      if (novelId == null) {
        _say(library.statusMessage.value);
        return;
      }

      final novel = await AppServices.instance.library.novelById(novelId);
      final chapters = await AppServices.instance.library.chapters(novelId);
      if (!mounted || novel == null) return;

      if (chapters.isEmpty) {
        _say('No chapters found on that page');
        return;
      }

      final request = await showDownloadRangeSheet(
        context,
        novel: novel,
        chapters: chapters,
        defaultDelayMs: AppServices.instance.settings.delayMs,
      );
      if (request == null || !mounted) return;

      await library.queueDownload(
        novel,
        start: request.start,
        end: request.end,
        delayMs: request.delayMs,
      );
      if (!mounted) return;
      _say(
        'Queued ${request.count} chapters from "${novel.title}". '
        'Watch progress in Downloads.',
      );
    } catch (e) {
      Log.error('browser', 'Grab failed', e);
      if (mounted) _say('$e');
    } finally {
      _set(() => _working = false);
    }
  }

  /// Copies the live DOM out of the WebView for the analyser to read.
  Future<void> _captureRenderedPage() async {
    final url = _current;
    final engine = _engine;
    if (url == null || engine == null) return;

    try {
      final html = await engine.renderedHtml();
      if (html == null || html.trim().isEmpty) {
        Log.warn('browser', 'WebView returned no HTML, falling back to fetch');
        return;
      }
      GenericSource.cacheRenderedPage(url, html);
    } catch (e) {
      // Not fatal: the source falls back to fetching the URL itself, which
      // still works on server-rendered sites.
      Log.warn('browser', 'Could not read the rendered page', e);
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _UrlBar extends StatelessWidget {
  const _UrlBar({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.onCopy,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmit;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(Corner.pill);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onSubmitted: onSubmit,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.go,
        style: theme.textTheme.bodyMedium,
        maxLines: 1,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          isDense: true,
          hintText: PlatformCaps.usesCef
              ? 'Search or paste a link (Ctrl+L)'
              : 'Search or paste a link',
          contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg),
          prefixIcon: Icon(
            Icons.lock_outline,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: IconButton(
            tooltip: 'Copy link',
            onPressed: onCopy,
            icon: const Icon(Icons.content_copy, size: 16),
          ),
          border: border(Colors.transparent),
          enabledBorder: border(Colors.transparent),
          focusedBorder: border(theme.colorScheme.primary, 1.5),
        ),
      ),
    );
  }
}

/// Shortcuts to the supported sites, so the first tap is never a typed URL.
class _SiteBar extends StatelessWidget {
  const _SiteBar({required this.sources, required this.onPick});

  final List<NovelSource> sources;
  final ValueChanged<NovelSource> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              itemCount: sources.length,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
              itemBuilder: (context, i) => Center(
                child: ActionChip(
                  avatar: const Icon(Icons.public, size: 16),
                  label: Text(sources[i].displayName),
                  onPressed: () => onPick(sources[i]),
                ),
              ),
            ),
          ),
          // On a phone the chips need the whole row.
          if (MediaQuery.sizeOf(context).width >= 600)
            Padding(
              padding: const EdgeInsets.only(right: Gap.lg, left: Gap.sm),
              child: Text(
                'Sign in here, then tap Get chapters',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
