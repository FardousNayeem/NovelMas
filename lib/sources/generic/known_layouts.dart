/// Selector families for the themes most unofficial novel sites are built on.
///
/// These sites are not doing anything clever — there is no encryption, just a
/// small number of off-the-shelf layouts reskinned many times over. Madara (a
/// WordPress theme) accounts for a large share on its own; the
/// NovelBin/LightNovelPub family for much of the rest; plain WordPress covers
/// most of what is left.
///
/// Matching a known layout is far more reliable than scoring the DOM, so these
/// are tried first and the heuristic in `PageAnalyser` is only the fallback.
/// Order matters: the most specific selectors come first, because a Madara
/// page also has a generic `.entry-content` that holds furniture as well as
/// prose.
abstract final class KnownLayouts {
  /// Where chapter prose lives, most specific first.
  static const contentSelectors = <String>[
    // Madara (WordPress) — by far the most common.
    '.reading-content .text-left',
    '.reading-content',
    // NovelBin / ReadNovelFull / LightNovelPub family.
    '#chr-content',
    '.chr-c',
    '#chapter-content',
    '.chapter-content',
    // Common bespoke and lightly-themed variants.
    '#htmlContent',
    '.chapter-entity',
    '.article-content',
    '.text-content',
    '.content-inner',
    '#content_detail',
    '.chapter__content',
    // Generic WordPress / blog engines, last because they are the loosest.
    '.entry-content',
    'article .post-body',
    '.post-body',
    '#content',
  ];

  /// Where chapter index links live, most specific first.
  static const chapterListSelectors = <String>[
    // Madara.
    'li.wp-manga-chapter a',
    '.listing-chapters_wrap a',
    // NovelBin family.
    '.list-chapter li a',
    'ul.list-chapter a',
    '#list-chapter a',
    // Common bespoke variants.
    '.chapter-list li a',
    '#chapter-list a',
    '.chapters-list a',
    'ul.main a',
    '.su-spoiler-content a',
  ];

  /// Elements to strip from extracted content regardless of layout.
  ///
  /// These sites lean hard on injected notices, share bars and ad slots that
  /// sit *inside* the content container, so removing the wrapper is not enough.
  static const junkSelectors = <String>[
    'script',
    'style',
    'ins',
    'iframe',
    '.adsbygoogle',
    '.ads',
    '.ad-container',
    '.code-block',
    '.sharedaddy',
    '.social-share',
    '.chapter-nav',
    '.nav-links',
    '.unlock-buttons',
    '.c-ads',
    '.text-center a',
    '[id^="ezoic"]',
    '[class*="advert"]',
  ];

  /// Phrases that mark a boilerplate line the site injects into the prose.
  ///
  /// Matched case-insensitively against a whole paragraph, so a paragraph must
  /// be mostly this text to be dropped — a chapter that happens to mention a
  /// word here is not affected.
  static const boilerplatePhrases = <String>[
    'please bookmark this site',
    'bookmark this site',
    'if you find any errors',
    'report us to fix it as soon as possible',
    'read the latest chapters at',
    'translated by',
    'visit our site',
    'support us by',
    'please support the translation',
    'this chapter is updated by',
    'follow current novels on',
    'the source of this content is',
    'novel updates',
  ];

  /// True when [text] is an injected boilerplate line rather than prose.
  static bool isBoilerplate(String text) {
    final trimmed = text.trim();
    // Real prose paragraphs are longer than these notices; a long paragraph
    // that merely mentions one of the phrases is kept.
    if (trimmed.isEmpty || trimmed.length > 200) return false;

    final lower = trimmed.toLowerCase();
    for (final phrase in boilerplatePhrases) {
      if (lower.contains(phrase)) return true;
    }
    return false;
  }
}
