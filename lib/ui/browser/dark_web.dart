import 'dart:convert';

/// Makes browsed pages dark.
///
/// Two steps, gentlest first:
///
/// 1. Ask. `color-scheme: dark` on the root tells the engine to paint the
///    default canvas, form controls and scrollbars dark, and
///    `matchMedia('(prefers-color-scheme: dark)')` answering true is how most
///    sites with a dark theme decide at runtime. A site that has a dark theme
///    draws it itself, which always looks better than anything forced.
/// 2. Darken. If the page still renders light after asking, it has no dark
///    theme (or themes only through the CSS media query, which a page script
///    cannot change). It is then inverted with a filter, and images, video
///    and frames are inverted back so cover art and photos keep their real
///    colours. This is the "filter" mode of Dark Reader, and the only kind of
///    darkening both CEF and the Android WebView can be given from a script.
///
/// The check reads computed styles, which a filter does not change, so it
/// gives the same answer before and after darkening and re-runs when the site
/// switches its own theme (a class or style change on the root).
///
/// [darken] false keeps step 1 only, for anyone who prefers sites exactly as
/// their authors made them.
///
/// [siteModes] holds the choice made with the browser's dark/light button,
/// keyed by site (`royalroad.com`). `light` leaves that site untouched,
/// `dark` asks and darkens whatever [darken] says. Sites not listed follow
/// [darken].
abstract final class DarkWeb {
  static String script({
    required bool darken,
    Map<String, String> siteModes = const {},
  }) =>
      '''
(function () {
  var DARKEN = $darken;
  var MODES = ${jsonEncode(siteModes)};
$_siteMode
$_body
})();
''';

  /// Picks the mode for the site in the address bar, also inside its frames.
  static const _siteMode = r'''
  var siteOf = function (host) {
    var l = String(host || '').toLowerCase().split('.');
    if (l.length <= 2) return l.join('.');
    var sld = l[l.length - 2];
    var three = sld.length <= 3 && ['co', 'com', 'net', 'org', 'gov', 'ac', 'edu', 'or', 'ne', 'go'].indexOf(sld) !== -1;
    return l.slice(l.length - (three ? 3 : 2)).join('.');
  };
  var topHost = location.hostname;
  try { topHost = window.top.location.hostname; } catch (e) {}
  var mode = MODES[siteOf(topHost)];
  if (mode === 'light') return;
  if (mode === 'dark') DARKEN = true;
''';

  static const _body = r'''
  try {
    var forced = false;
    var STYLE_ID = 'novelmas-darken';
    var MEDIA = 'img, video, picture, canvas, iframe, embed, object, svg image, ' +
      '[style*="background-image"]';

    var apply = function () {
      var root = document.documentElement;
      if (!root) return;
      // A darkened page asks for light controls: they come out dark once the
      // filter inverts them.
      root.style.colorScheme = forced ? 'light' : 'dark';
      var head = document.head || root;
      var meta = document.querySelector('meta[name="color-scheme"][data-novelmas]');
      if (!meta && head) {
        meta = document.createElement('meta');
        meta.setAttribute('name', 'color-scheme');
        meta.setAttribute('data-novelmas', '1');
        head.appendChild(meta);
      }
      if (meta) meta.setAttribute('content', forced ? 'light' : 'dark');
    };

    var parse = function (value) {
      var m = /rgba?\(([^)]+)\)/.exec(value || '');
      if (!m) return null;
      var p = m[1].split(/[\s,\/]+/).filter(Boolean).map(parseFloat);
      return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 };
    };
    var luminance = function (c) { return (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) / 255; };
    var backgroundOf = function (el) {
      for (; el && el.nodeType === 1; el = el.parentElement) {
        var c = parse(getComputedStyle(el).backgroundColor);
        if (c && c.a > 0.5) return c;
      }
      return null;
    };

    // Light when most sampled points sit on a light background, or, with no
    // background anywhere, when the text is dark (made for a white canvas).
    var looksLight = function () {
      var body = document.body;
      if (!body) return false;
      var w = window.innerWidth, h = window.innerHeight;
      var points = [[0.5, 0.5], [0.25, 0.3], [0.75, 0.3], [0.5, 0.15], [0.3, 0.75], [0.7, 0.75]];
      var light = 0, dark = 0;
      for (var i = 0; i < points.length; i++) {
        var el = document.elementFromPoint(points[i][0] * w, points[i][1] * h);
        var bg = backgroundOf(el);
        if (!bg) continue;
        if (luminance(bg) > 0.55) light++; else dark++;
      }
      if (light + dark > 0) return light > dark;
      var text = parse(getComputedStyle(body).color);
      return !!text && luminance(text) < 0.45;
    };

    var pageBackground = function () {
      var root = document.documentElement;
      var c = parse(getComputedStyle(root).backgroundColor);
      if (c && c.a > 0.5) return getComputedStyle(root).backgroundColor;
      c = document.body && parse(getComputedStyle(document.body).backgroundColor);
      if (c && c.a > 0.5) return getComputedStyle(document.body).backgroundColor;
      return '#ffffff';
    };

    var setForced = function (on) {
      var style = document.getElementById(STYLE_ID);
      if (on && !style) {
        style = document.createElement('style');
        style.id = STYLE_ID;
        // The root gets an explicit background so the canvas is inverted too
        // instead of showing through as white.
        style.textContent =
          'html { filter: invert(1) hue-rotate(180deg) !important; background-color: ' +
          pageBackground() + ' !important; }\n' +
          MEDIA.split(', ').map(function (s) { return 'html ' + s; }).join(', ') +
          ' { filter: invert(1) hue-rotate(180deg) !important; }\n' +
          // Media inside media would be turned back twice.
          MEDIA.split(', ').map(function (s) { return '[style*="background-image"] ' + s; }).join(', ') +
          ', picture img { filter: none !important; }';
        (document.head || document.documentElement).appendChild(style);
      } else if (!on && style) {
        style.remove();
      }
      if (forced !== on) {
        forced = on;
        apply();
      }
    };

    var evaluate = function () {
      if (!DARKEN || window.top !== window) return;
      // Measured without the filter in place, so the answer is the site's own.
      var wasForced = forced;
      if (wasForced) setForced(false);
      setForced(looksLight());
    };

    apply();
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', function () { apply(); evaluate(); }, { once: true });
    } else {
      evaluate();
    }
    window.addEventListener('load', evaluate, { once: true });
    // Sites that pick a theme from a script after load.
    setTimeout(evaluate, 1200);

    if (DARKEN && window.MutationObserver && !window.__novelmasDarkWatch) {
      window.__novelmasDarkWatch = true;
      var pending = 0;
      var watch = new MutationObserver(function () {
        if (pending) return;
        pending = setTimeout(function () { pending = 0; evaluate(); }, 250);
      });
      var observe = function () {
        watch.observe(document.documentElement, { attributes: true, attributeFilter: ['class', 'data-theme', 'data-bs-theme'] });
        if (document.body) watch.observe(document.body, { attributes: true, attributeFilter: ['class', 'data-theme'] });
      };
      if (document.body) observe(); else document.addEventListener('DOMContentLoaded', observe, { once: true });
    }

    // Answer the runtime question the same way. Wrapped rather than replaced
    // so every other media query keeps its real answer.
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
            // Some engines hand back a frozen MediaQueryList. The color-scheme
            // hint above still stands.
          }
        }
        return result;
      };
    }
  } catch (e) {
    // Never let a theming preference break the page the user came to read.
  }
''';
}
