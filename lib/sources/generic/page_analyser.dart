import 'package:html/dom.dart';

import '../content_cleaner.dart';
import 'known_layouts.dart';

/// A chapter link found on an index page.
class ChapterLink {
  const ChapterLink({
    required this.href,
    required this.title,
    this.number,
  });

  final String href;
  final String title;

  /// Parsed from the link text or href when one could be found. Used to order
  /// and to detect newest-first listings.
  final int? number;
}

/// The result of scoring a page for readable content.
class ExtractedContent {
  const ExtractedContent({
    required this.element,
    required this.score,
    required this.textLength,
  });

  final Element element;
  final double score;
  final int textLength;
}

/// Heuristic extraction for sites the app has no specific support for.
///
/// This is a best effort, not a parser. It follows the same shape as
/// Readability: find the subtree that looks most like prose by weighing text
/// volume against link density, then discount the parts of a page that are
/// structurally never the story — navigation, comments, sidebars, share
/// widgets.
///
/// It is deliberately conservative. Returning nothing is a good outcome when
/// the page is not a chapter; returning a sidebar full of "related novels"
/// as the story is much worse than admitting defeat, because the user only
/// discovers it after a rate-limited download has finished.
abstract final class PageAnalyser {
  /// Containers that could plausibly hold a chapter body.
  static const _blockTags = {
    'div', 'article', 'section', 'main', 'td', 'blockquote',
  };

  /// Class/id fragments that suggest real content.
  static const _positiveHints = [
    'chapter', 'content', 'article', 'entry', 'post', 'story', 'text',
    'readarea', 'read-content', 'novel', 'body-content', 'main-text',
  ];

  /// Class/id fragments that suggest page furniture.
  static const _negativeHints = [
    'nav', 'sidebar', 'comment', 'footer', 'header', 'menu', 'share',
    'related', 'advert', 'promo', 'banner', 'breadcrumb', 'pagination',
    'recommend', 'popular', 'widget', 'social', 'toolbar', 'meta',
  ];

  /// Below this the "content" is almost certainly a stub, a paywall notice or
  /// a navigation blurb rather than a chapter.
  static const minimumChapterLength = 400;

  // -------------------------------------------------------------- content

  /// Finds the element most likely to contain the chapter prose.
  ///
  /// Tries the known theme selectors first — most unofficial novel sites are
  /// one of a handful of WordPress themes, and matching the theme is far more
  /// reliable than scoring the DOM. Falls back to scoring only when the page
  /// is not a layout we recognise.
  ///
  /// Returns null when nothing is trustworthy enough to download.
  static ExtractedContent? findContent(Document document) {
    return _findByKnownLayout(document) ?? _findByScoring(document);
  }

  /// Matches the page against the known theme selectors.
  static ExtractedContent? _findByKnownLayout(Document document) {
    for (final selector in KnownLayouts.contentSelectors) {
      final element = document.querySelector(selector);
      if (element == null) continue;

      final length = _visibleText(element).length;
      if (length < minimumChapterLength) continue;

      // A known selector is strong evidence, so it outranks anything scoring
      // can produce.
      return ExtractedContent(
        element: element,
        score: double.maxFinite,
        textLength: length,
      );
    }
    return null;
  }

  static ExtractedContent? _findByScoring(Document document) {
    final body = document.body;
    if (body == null) return null;

    final hidden = ContentCleaner.hiddenClassNames(document);

    ExtractedContent? best;
    for (final candidate in body.querySelectorAll('*')) {
      final tag = candidate.localName?.toLowerCase();
      if (tag == null || !_blockTags.contains(tag)) continue;

      final score = _scoreContent(candidate, hidden);
      if (score == null) continue;

      if (best == null || score.score > best.score) best = score;
    }

    if (best == null || best.textLength < minimumChapterLength) return null;
    return best;
  }

  static ExtractedContent? _scoreContent(
    Element element,
    Set<String> hiddenClasses,
  ) {
    // Skip anything the page itself hides — often a honeypot or a stale
    // duplicate of the chapter.
    if (element.classes.any(hiddenClasses.contains)) return null;

    final text = _visibleText(element);
    final textLength = text.length;
    if (textLength < 200) return null;

    final linkLength = element
        .querySelectorAll('a')
        .fold<int>(0, (sum, a) => sum + _visibleText(a).length);

    final linkDensity = textLength == 0 ? 1.0 : linkLength / textLength;
    // A chapter is prose, not a list of links. Anything mostly-links is an
    // index or a sidebar.
    if (linkDensity > 0.35) return null;

    final paragraphs = element.querySelectorAll('p').length;
    final breaks = element.querySelectorAll('br').length;

    var score = textLength * (1.0 - linkDensity);

    // Real chapters are broken into paragraphs. Some older sites use <br><br>
    // instead, so both count.
    score += paragraphs * 40;
    score += (breaks ~/ 2) * 12;

    score *= _hintMultiplier(element);

    // Prefer the tightest element that still holds the text: a wrapper div
    // scores the same raw text as its child, so nudge deeper matches ahead.
    final depthPenalty = 1.0 + (_depth(element) * 0.01);
    score *= depthPenalty;

    return ExtractedContent(
      element: element,
      score: score,
      textLength: textLength,
    );
  }

  static double _hintMultiplier(Element element) {
    final signature =
        '${element.className} ${element.id} ${element.localName}'.toLowerCase();

    var multiplier = 1.0;
    for (final hint in _positiveHints) {
      if (signature.contains(hint)) {
        multiplier *= 1.35;
        break;
      }
    }
    for (final hint in _negativeHints) {
      if (signature.contains(hint)) {
        multiplier *= 0.25;
        break;
      }
    }
    return multiplier;
  }

  static int _depth(Element element) {
    var depth = 0;
    Element? node = element.parent;
    while (node != null) {
      depth++;
      node = node.parent;
    }
    return depth;
  }

  static String _visibleText(Element element) =>
      element.text.replaceAll(RegExp(r'\s+'), ' ').trim();

  // ------------------------------------------------------------- chapters

  static final _hrefPattern = RegExp(
    r'(chapter|chap[-_]?\d|/ch[-_]?\d|episode|/c\d+|volume\s*\d+.*ch)',
    caseSensitive: false,
  );

  static final _textPattern = RegExp(
    r'^\s*(chapter|chap\.?|ch\.?|episode|ep\.?|part)\s*[-–:]?\s*\d+',
    caseSensitive: false,
  );

  static final _numberPattern = RegExp(r'(\d{1,5})');

  /// Finds the chapter index on a novel page.
  ///
  /// Links are grouped by their parent container and the densest cluster wins,
  /// which keeps a "latest chapter" teaser in a sidebar from being mistaken
  /// for the real list.
  static List<ChapterLink> findChapterLinks(
    Document document, {
    required Uri pageUrl,
  }) {
    final known = _linksByKnownLayout(document, pageUrl);
    if (known.isNotEmpty) return known;

    return _linksByScoring(document, pageUrl);
  }

  /// Matches the chapter index against the known theme selectors.
  static List<ChapterLink> _linksByKnownLayout(Document document, Uri pageUrl) {
    for (final selector in KnownLayouts.chapterListSelectors) {
      final anchors = document.querySelectorAll(selector);
      if (anchors.length < 2) continue;

      final links = <ChapterLink>[];
      for (final anchor in anchors) {
        final raw = anchor.attributes['href'];
        if (raw == null || raw.isEmpty || raw.startsWith('#')) continue;

        final resolved = _resolve(pageUrl, raw);
        if (resolved == null || resolved.host != pageUrl.host) continue;

        final title = _visibleText(anchor);
        if (title.isEmpty) continue;

        links.add(
          ChapterLink(
            href: resolved.toString(),
            title: title,
            number: _chapterNumber(title, resolved.path),
          ),
        );
      }

      if (links.length >= 2) return _orderAndDedupe(links);
    }
    return const [];
  }

  static List<ChapterLink> _linksByScoring(Document document, Uri pageUrl) {
    final byContainer = <Element, List<ChapterLink>>{};

    for (final anchor in document.querySelectorAll('a[href]')) {
      final raw = anchor.attributes['href'];
      if (raw == null || raw.isEmpty) continue;
      if (raw.startsWith('#') || raw.startsWith('javascript:')) continue;

      final resolved = _resolve(pageUrl, raw);
      if (resolved == null) continue;
      // Never wander off the site the user is on.
      if (resolved.host != pageUrl.host) continue;

      final title = _visibleText(anchor);
      if (title.isEmpty) continue;

      final looksLikeChapter = _hrefPattern.hasMatch(resolved.path) ||
          _textPattern.hasMatch(title);
      if (!looksLikeChapter) continue;

      final container = anchor.parent?.parent ?? anchor.parent;
      if (container == null) continue;

      // Skip links inside furniture.
      if (_isInsideFurniture(anchor)) continue;

      byContainer.putIfAbsent(container, () => []).add(
            ChapterLink(
              href: resolved.toString(),
              title: title,
              number: _chapterNumber(title, resolved.path),
            ),
          );
    }

    if (byContainer.isEmpty) return const [];

    // The densest cluster is the index; everything else is a teaser.
    final best = byContainer.entries
        .reduce((a, b) => b.value.length > a.value.length ? b : a)
        .value;

    return _orderAndDedupe(best);
  }

  static bool _isInsideFurniture(Element anchor) {
    Element? node = anchor;
    var hops = 0;
    while (node != null && hops < 6) {
      final signature = '${node.className} ${node.id}'.toLowerCase();
      for (final hint in const ['sidebar', 'related', 'recommend', 'footer']) {
        if (signature.contains(hint)) return true;
      }
      node = node.parent;
      hops++;
    }
    return false;
  }

  /// Dedupes by URL and puts the list into reading order.
  ///
  /// Many sites list newest chapter first; if the detected numbers trend
  /// downwards the list is reversed rather than trusted as-is.
  static List<ChapterLink> _orderAndDedupe(List<ChapterLink> links) {
    final seen = <String>{};
    final unique = <ChapterLink>[];
    for (final link in links) {
      if (seen.add(link.href)) unique.add(link);
    }

    final numbered = unique.where((l) => l.number != null).toList();
    if (numbered.length >= unique.length * 0.6 && numbered.length > 1) {
      // Enough of them are numbered to sort on it reliably.
      unique.sort((a, b) {
        final an = a.number, bn = b.number;
        if (an == null || bn == null) return 0;
        return an.compareTo(bn);
      });
      return unique;
    }

    // Fall back to document order, reversing if the ends suggest descending.
    if (numbered.length > 1) {
      final first = numbered.first.number!;
      final last = numbered.last.number!;
      if (first > last) return unique.reversed.toList();
    }
    return unique;
  }

  /// The next page of a paginated chapter index, if there is one.
  ///
  /// Many WordPress-based novel sites split long indexes across pages. Returns
  /// null when no next link is present — and callers must additionally stop
  /// when a fetched page yields no *new* links, because some sites accept a
  /// `?page=` parameter and then ignore it, serving page one forever.
  static Uri? findNextPage(Document document, Uri pageUrl) {
    // A declared rel=next is the only unambiguous signal.
    final rel = document.querySelector('link[rel="next"], a[rel="next"]');
    final relHref = rel?.attributes['href'];
    if (relHref != null && relHref.isNotEmpty) {
      final resolved = _resolve(pageUrl, relHref);
      if (resolved != null && resolved != pageUrl) return resolved;
    }

    // Otherwise look for a pagination control naming a higher page number.
    final current = int.tryParse(pageUrl.queryParameters['page'] ?? '1') ?? 1;
    Uri? best;
    var bestPage = current;

    for (final anchor
        in document.querySelectorAll('.pagination a, .page-numbers, nav a')) {
      final href = anchor.attributes['href'];
      if (href == null || href.isEmpty) continue;

      final resolved = _resolve(pageUrl, href);
      if (resolved == null || resolved.host != pageUrl.host) continue;

      final page = int.tryParse(resolved.queryParameters['page'] ?? '');
      if (page == null || page <= bestPage) continue;

      // Only ever step forward one page at a time; a "last page" link would
      // otherwise skip the middle of the index.
      if (page == current + 1) return resolved;
      if (best == null) {
        best = resolved;
        bestPage = page;
      }
    }
    return best;
  }

  /// True when the links found are obviously only part of the index.
  ///
  /// Learned from lnmtl: its novel page shows a "latest chapters" widget, so a
  /// naive read finds a handful of links numbered in the thousands and treats
  /// the newest chapter as chapter one. The give-away is the mismatch — if the
  /// numbering runs to 4899 and we hold 11 links, we are looking at a teaser,
  /// not an index.
  ///
  /// Reporting this as success is far worse than failing: the user queues what
  /// they think is a novel and gets its ending, mislabelled.
  static bool looksIncomplete(List<ChapterLink> links) {
    if (links.isEmpty) return false;

    final numbers =
        links.map((l) => l.number).whereType<int>().toList()..sort();
    if (numbers.isEmpty) return false;

    final highest = numbers.last;
    // The count is the whole signal. A contiguous run of the newest chapters
    // (4889-4899) spans almost no range, so comparing the internal spread
    // would miss exactly the case this exists to catch.
    //
    // Doubling gives slack for indexes that legitimately start above one or
    // skip numbers, while a highest number more than twice the count means
    // most chapters are simply not on the page.
    return highest > links.length * 2;
  }

  /// The number that follows a chapter word, e.g. `.../chapter-4899-1`.
  ///
  /// Anchored to the keyword rather than reading the last number in the path:
  /// lnmtl's URLs end `-4899-1` (chapter 4899, part 1), so taking the last
  /// number yields 1 for every chapter in the novel — which silently defeats
  /// the incomplete-index check.
  static final _pathNumberPattern = RegExp(
    r'(?:chapter|chap|episode|ep|ch|c)[-_/]?(\d{1,5})',
    caseSensitive: false,
  );

  /// A leading number in link text, with the `#4899` form sites often use.
  static final _leadingNumberPattern = RegExp(r'^\s*#?\s*(\d{1,5})');

  static int? _chapterNumber(String title, String path) {
    final fromText = _textPattern.firstMatch(title);
    if (fromText != null) {
      final digits = _numberPattern.firstMatch(fromText.group(0)!);
      if (digits != null) return int.tryParse(digits.group(1)!);
    }

    final leading = _leadingNumberPattern.firstMatch(title);
    if (leading != null) return int.tryParse(leading.group(1)!);

    final fromPath = _pathNumberPattern.firstMatch(path);
    if (fromPath != null) return int.tryParse(fromPath.group(1)!);

    // Last resort: the final number anywhere in the path.
    final matches = _numberPattern.allMatches(path).toList();
    return matches.isEmpty ? null : int.tryParse(matches.last.group(1)!);
  }

  static Uri? _resolve(Uri base, String href) {
    try {
      return base.resolve(href);
    } on FormatException {
      return null;
    }
  }

  // ------------------------------------------------------------- metadata

  /// Best-effort title, preferring OpenGraph over the document title, which
  /// usually carries the site name too.
  static String? findTitle(Document document) {
    final og = _meta(document, 'og:title');
    if (og != null) return og;

    final h1 = document.querySelector('h1')?.text.trim();
    if (h1 != null && h1.isNotEmpty) return h1;

    final title = document.querySelector('title')?.text.trim();
    if (title == null || title.isEmpty) return null;
    // Strip a trailing " - Site Name" / " | Site Name".
    return title.split(RegExp(r'\s+[|\-–—]\s+')).first.trim();
  }

  static String? findAuthor(Document document) {
    for (final selector in const [
      'meta[name="author"]',
      'meta[property="book:author"]',
      '[itemprop="author"]',
      '.author',
      '.novel-author',
    ]) {
      final element = document.querySelector(selector);
      final value = element?.attributes['content'] ?? element?.text;
      final trimmed = value?.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (trimmed != null && trimmed.isNotEmpty && trimmed.length < 120) {
        return trimmed;
      }
    }
    return null;
  }

  static String? findCover(Document document, Uri pageUrl) {
    final og = _meta(document, 'og:image');
    if (og != null) return _resolve(pageUrl, og)?.toString();

    final img = document.querySelector('.cover img, .thumbnail img, img[itemprop="image"]');
    final src = img?.attributes['src'];
    return src == null ? null : _resolve(pageUrl, src)?.toString();
  }

  static String? findDescription(Document document) =>
      _meta(document, 'og:description') ?? _meta(document, 'description');

  static String? _meta(Document document, String key) {
    final element = document.querySelector('meta[property="$key"]') ??
        document.querySelector('meta[name="$key"]');
    final content = element?.attributes['content']?.trim();
    return (content == null || content.isEmpty) ? null : content;
  }
}
