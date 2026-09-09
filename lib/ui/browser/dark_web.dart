/// Asks browsed pages to present themselves dark.
///
/// The rule the app follows is "dark unless the site cannot do dark", which
/// rules out the obvious shortcut. Forcing darkness — inverting colours, or
/// Chromium's algorithmic darkening — wrecks sites that were never designed
/// for it: cover art goes negative, brand colours turn to mud, and text that
/// was readable stops being so.
///
/// A site that supports dark already knows how to draw itself; it just has to
/// be *asked*. So this states a preference in the two ways a page can hear one:
///
/// * `color-scheme: dark` on the root, which is what tells the engine to paint
///   the default canvas, form controls and scrollbars dark, and which sites
///   declaring `color-scheme: light dark` follow on their own.
/// * `matchMedia('(prefers-color-scheme: dark)')` answering true, which is how
///   most sites with a dark theme actually decide at runtime.
///
/// A site with no dark theme ignores both and renders exactly as it always
/// did, which is the intended outcome rather than a shortfall.
///
/// `prefers-color-scheme` in *CSS* cannot be changed from inside the page —
/// only the engine can do that — so a site that themes purely through the CSS
/// media query and never asks in JavaScript will stay light. Android gets the
/// engine-level answer too, through `algorithmicDarkeningAllowed`.
abstract final class DarkWeb {
  /// Injected before the page's own scripts run, so a site that picks its
  /// theme on first paint sees the answer in time.
  static const script = r'''
(function () {
  try {
    var apply = function () {
      var root = document.documentElement;
      if (!root) return;
      root.style.colorScheme = 'dark';
      var head = document.head || root;
      if (head && !document.querySelector('meta[name="color-scheme"][data-novelmas]')) {
        var meta = document.createElement('meta');
        meta.setAttribute('name', 'color-scheme');
        meta.setAttribute('content', 'dark');
        meta.setAttribute('data-novelmas', '1');
        head.appendChild(meta);
      }
    };

    apply();
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', apply, { once: true });
    }

    // Answer the runtime question the same way. Wrapped rather than replaced so
    // every other media query keeps its real answer.
    if (window.matchMedia && !window.__novelmasDark) {
      window.__novelmasDark = true;
      var real = window.matchMedia.bind(window);
      window.matchMedia = function (query) {
        var result = real(query);
        if (typeof query === 'string' && query.indexOf('prefers-color-scheme') !== -1) {
          var wantsDark = query.indexOf('dark') !== -1;
          try {
            Object.defineProperty(result, 'matches', {
              configurable: true,
              get: function () { return wantsDark; }
            });
          } catch (e) {
            // Some engines hand back a frozen MediaQueryList; the CSS-level
            // color-scheme hint above still stands.
          }
        }
        return result;
      };
    }
  } catch (e) {
    // Never let a theming preference break the page the user came to read.
  }
})();
''';
}
