/// Loads `loading="lazy"` images straight away.
///
/// Chromium starts a lazy image only once its layout box nears the viewport,
/// which it learns from the compositor's frame updates. An embedded engine
/// that paints off screen (CEF hands frames to a Flutter texture, the Android
/// WebView sits in a platform view) does not always deliver those, so a lazy
/// image can wait forever while every other image loads. WTR-LAB marks every
/// novel cover lazy, which left the browse tab with blank covers.
///
/// Switching an image to eager starts its load at once, also for one that is
/// already waiting. Images added later (client rendering, infinite scroll)
/// are caught by a MutationObserver. Safe to run more than once per page.
abstract final class EagerImages {
  static const script = r'''
(function () {
  try {
    var eager = function (img) {
      if (img.loading === 'lazy' || img.getAttribute('loading') === 'lazy') img.loading = 'eager';
    };
    var sweep = function (root) {
      if (!root || root.nodeType !== 1) return;
      if (root.tagName === 'IMG') eager(root);
      if (root.querySelectorAll) root.querySelectorAll('img[loading="lazy"]').forEach(eager);
    };
    sweep(document.documentElement);
    if (window.__novelmasEagerImages || !window.MutationObserver) return;
    window.__novelmasEagerImages = true;
    new MutationObserver(function (muts) {
      for (var i = 0; i < muts.length; i++) {
        var m = muts[i];
        if (m.type === 'attributes') { if (m.target.tagName === 'IMG') eager(m.target); }
        else m.addedNodes.forEach(sweep);
      }
    }).observe(document, { childList: true, subtree: true, attributes: true, attributeFilter: ['loading'] });
  } catch (e) {
    // Images still load the slow way. Never break the page over it.
  }
})();
''';
}
