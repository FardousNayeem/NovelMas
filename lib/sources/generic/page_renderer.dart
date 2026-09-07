/// Renders a page the way a browser would, scripts and all.
///
/// Plain HTTP is not enough for a large share of novel sites: they are
/// single-page apps that ship an empty shell and fetch chapters from an API
/// after load. Reverse-engineering each site's API does not generalise — every
/// site is a fresh puzzle, and several sit behind a bot check as well.
///
/// Rendering does generalise. A browser already knows how to run the scripts,
/// hold the session and satisfy the challenge, so the extractor gets the same
/// DOM the reader sees regardless of how the site is built.
///
/// Implementations live in the UI layer because they need a WebView; this
/// abstraction keeps the sources free of that dependency and lets platforms
/// without one (Linux) fall back to fetching.
abstract class PageRenderer {
  /// Loads [url] in a real browser context and returns the rendered HTML.
  ///
  /// Returns null when the page could not be rendered, so callers fall back to
  /// a plain fetch rather than failing.
  Future<String?> render(Uri url);

  /// Releases whatever the renderer is holding.
  Future<void> dispose();
}

/// The renderer the app is currently using, if any.
///
/// Installed at startup on platforms that have a WebView. Left null elsewhere,
/// in which case sources fetch over HTTP and simply do not support JavaScript
/// rendered sites.
abstract final class PageRendering {
  static PageRenderer? _renderer;

  static PageRenderer? get renderer => _renderer;

  static bool get available => _renderer != null;

  static void install(PageRenderer renderer) => _renderer = renderer;

  static Future<void> uninstall() async {
    await _renderer?.dispose();
    _renderer = null;
  }
}
