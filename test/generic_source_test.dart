import 'package:novelmas/net/http_service.dart';
import 'package:novelmas/sources/generic/page_analyser.dart';
import 'package:novelmas/sources/generic_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;

/// Fails loudly if anything reaches for the network. The snapshot tests exist
/// to prove the rendered DOM is used *instead of* fetching.
class _ExplodingHttp implements HttpService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('the network must not be touched here');
}

/// Fixtures reproduce the *structure* of the common novel-site themes with
/// invented prose. The refusal cases matter most: a wrong guess is only
/// discovered after a long, rate-limited download has produced a book full of
/// navigation links.
void main() {
  final page = Uri.parse('https://example-novels.test/novel/a-test/chapter-4');

  /// Long enough to clear the minimum-length guard.
  String prose([int paragraphs = 6]) => List.generate(
        paragraphs,
        (i) =>
            '<p>The lamp guttered twice before it caught, and in that moment '
            'she understood what the message had really meant. Paragraph $i '
            'continues for long enough to look like genuine chapter prose.</p>',
      ).join();

  group('known layouts', () {
    test('Madara: reads .reading-content', () {
      final doc = html_parser.parse('''
<html><body>
  <div class="entry-content">
    <div class="reading-content">
      <div class="text-left">${prose()}</div>
    </div>
  </div>
</body></html>''');

      final found = PageAnalyser.findContent(doc);
      expect(found, isNotNull);
      expect(found!.element.className, contains('text-left'));
    });

    test('NovelBin: reads #chr-content', () {
      final doc = html_parser.parse(
        '<html><body><div id="chr-content">${prose()}</div></body></html>',
      );

      final found = PageAnalyser.findContent(doc);
      expect(found, isNotNull);
      expect(found!.element.id, 'chr-content');
    });

    test('Madara chapter index is read from wp-manga-chapter', () {
      final doc = html_parser.parse('''
<html><body>
  <ul class="main version-chap">
    <li class="wp-manga-chapter"><a href="/novel/a-test/chapter-1">Chapter 1</a></li>
    <li class="wp-manga-chapter"><a href="/novel/a-test/chapter-2">Chapter 2</a></li>
    <li class="wp-manga-chapter"><a href="/novel/a-test/chapter-3">Chapter 3</a></li>
  </ul>
</body></html>''');

      final links = PageAnalyser.findChapterLinks(doc, pageUrl: page);
      expect(links.length, 3);
      expect(links.first.title, 'Chapter 1');
      expect(links.first.href, endsWith('/chapter-1'));
    });

    test('a newest-first index is put back into reading order', () {
      final doc = html_parser.parse('''
<html><body>
  <ul class="list-chapter">
    <li><a href="/c/chapter-40">Chapter 40</a></li>
    <li><a href="/c/chapter-39">Chapter 39</a></li>
    <li><a href="/c/chapter-38">Chapter 38</a></li>
  </ul>
</body></html>''');

      final links = PageAnalyser.findChapterLinks(doc, pageUrl: page);
      expect(links.map((l) => l.number), [38, 39, 40]);
    });
  });

  group('unknown layouts fall back to scoring', () {
    test('picks the prose block over a link-heavy sidebar', () {
      final doc = html_parser.parse('''
<html><body>
  <div class="sidebar">
    <a href="/a">Related novel one</a><a href="/b">Related novel two</a>
    <a href="/c">Related novel three</a><a href="/d">Related novel four</a>
  </div>
  <div class="mystery-wrapper-9f2">${prose(8)}</div>
</body></html>''');

      final found = PageAnalyser.findContent(doc);
      expect(found, isNotNull);
      expect(found!.element.className, contains('mystery'));
    });

    test('a wall of links is never treated as a chapter', () {
      final links = List.generate(
        40,
        (i) => '<a href="/chapter-$i">Chapter $i of the story</a>',
      ).join();
      final doc = html_parser.parse('<html><body><div>$links</div></body></html>');

      expect(PageAnalyser.findContent(doc), isNull);
    });
  });

  group('refuses rather than guessing', () {
    test('a navigation-only page yields no content', () {
      final doc = html_parser.parse('''
<html><body>
  <nav><a href="/">Home</a><a href="/browse">Browse</a></nav>
  <div class="footer">Copyright notice.</div>
</body></html>''');

      expect(PageAnalyser.findContent(doc), isNull);
    });

    test('a short stub is rejected as too short to be a chapter', () {
      // Paywall notices and "coming soon" stubs look structurally like prose.
      final doc = html_parser.parse(
        '<html><body><div class="chapter-content">'
        '<p>This chapter is locked.</p></div></body></html>',
      );

      expect(PageAnalyser.findContent(doc), isNull);
    });

    test('a page with no chapter links yields an empty list', () {
      final doc = html_parser.parse(
        '<html><body><p>A novel description with no index.</p></body></html>',
      );

      expect(PageAnalyser.findChapterLinks(doc, pageUrl: page), isEmpty);
    });

    test('a "latest chapters" widget is flagged as an incomplete index', () {
      // The real failure from lnmtl: a novel page shows only its newest few
      // chapters, numbered in the thousands. Treating that as the index makes
      // the last chapter look like the first.
      final links = [
        for (var n = 4899; n > 4888; n--)
          ChapterLink(href: '/c/chapter-$n', title: 'Chapter $n', number: n),
      ];

      expect(PageAnalyser.looksIncomplete(links), isTrue);
    });

    test('a part-suffixed URL yields the chapter number, not the part', () {
      // lnmtl's shape: `-chapter-4899-1` means chapter 4899, part 1. Reading
      // the last number gives 1 for every chapter and defeats the check above.
      final doc = html_parser.parse('''
<html><body><ul class="list-chapter">
  <li><a href="/chapter/a-novel-chapter-4899-1">#4899 A late chapter</a></li>
  <li><a href="/chapter/a-novel-chapter-4898-1">#4898 Another one</a></li>
</ul></body></html>''');

      final links = PageAnalyser.findChapterLinks(
        doc,
        pageUrl: Uri.parse('https://example-novels.test/novel/a-novel'),
      );

      expect(links.map((l) => l.number), [4898, 4899]);
      // And with the numbers correct, the guard now sees the mismatch.
      expect(PageAnalyser.looksIncomplete(links), isTrue);
    });

    test('a genuine full index is not flagged', () {
      final links = [
        for (var n = 1; n <= 120; n++)
          ChapterLink(href: '/c/chapter-$n', title: 'Chapter $n', number: n),
      ];

      expect(PageAnalyser.looksIncomplete(links), isFalse);
    });

    test('a short novel numbered from one is not flagged', () {
      final links = [
        for (var n = 1; n <= 6; n++)
          ChapterLink(href: '/c/chapter-$n', title: 'Chapter $n', number: n),
      ];

      expect(PageAnalyser.looksIncomplete(links), isFalse);
    });

    test('links to other hosts are never followed', () {
      final doc = html_parser.parse('''
<html><body><ul class="list-chapter">
  <li><a href="https://elsewhere.test/chapter-1">Chapter 1</a></li>
  <li><a href="https://elsewhere.test/chapter-2">Chapter 2</a></li>
</ul></body></html>''');

      expect(PageAnalyser.findChapterLinks(doc, pageUrl: page), isEmpty);
    });
  });

  group('pagination', () {
    test('follows a declared rel=next', () {
      final doc = html_parser.parse(
        '<html><head><link rel="next" href="/novel/a-test?page=2">'
        '</head><body></body></html>',
      );

      expect(
        PageAnalyser.findNextPage(doc, Uri.parse('https://x.test/novel/a-test'))
            ?.toString(),
        'https://x.test/novel/a-test?page=2',
      );
    });

    test('steps one page at a time rather than jumping to the last', () {
      // A "last page" link would otherwise skip the middle of the index.
      final doc = html_parser.parse('''
<html><body><div class="pagination">
  <a href="?page=2">2</a><a href="?page=3">3</a><a href="?page=48">Last</a>
</div></body></html>''');

      expect(
        PageAnalyser.findNextPage(doc, Uri.parse('https://x.test/n?page=1'))
            ?.queryParameters['page'],
        '2',
      );
    });

    test('returns null when there is no next page', () {
      final doc = html_parser.parse('<html><body><p>End.</p></body></html>');
      expect(
        PageAnalyser.findNextPage(doc, Uri.parse('https://x.test/n')),
        isNull,
      );
    });

    test('never follows pagination to another host', () {
      final doc = html_parser.parse(
        '<html><body><div class="pagination">'
        '<a href="https://elsewhere.test/n?page=2">2</a>'
        '</div></body></html>',
      );
      expect(
        PageAnalyser.findNextPage(doc, Uri.parse('https://x.test/n?page=1')),
        isNull,
      );
    });
  });

  group('rendered-DOM snapshots', () {
    tearDown(GenericSource.clearRenderedPages);

    test('a cached page is used instead of fetching', () async {
      // The whole point for single-page apps: the browser has already run the
      // scripts, so the network must not be touched at all.
      final source = GenericSource(_ExplodingHttp());
      final url = Uri.parse('https://spa.test/novel/a-test');

      GenericSource.cacheRenderedPage(url, '''
<html><head><meta property="og:title" content="Rendered Novel"></head>
<body><ul class="list-chapter">
  <li><a href="/novel/a-test/chapter-1">Chapter 1</a></li>
  <li><a href="/novel/a-test/chapter-2">Chapter 2</a></li>
</ul></body></html>''');

      final novel = await source.fetchNovel(url);
      expect(novel.title, 'Rendered Novel');
      expect(novel.advertisedChapters, 2);
    });

    test('ignores query and fragment when matching the snapshot', () async {
      final source = GenericSource(_ExplodingHttp());
      GenericSource.cacheRenderedPage(
        Uri.parse('https://spa.test/novel/a-test?utm_source=x'),
        '<html><head><meta property="og:title" content="Matched">'
        '</head><body></body></html>',
      );

      final novel =
          await source.fetchNovel(Uri.parse('https://spa.test/novel/a-test'));
      expect(novel.title, 'Matched');
    });
  });

  group('metadata', () {
    test('prefers OpenGraph, and strips the site name from <title>', () {
      final withOg = html_parser.parse(
        '<html><head><meta property="og:title" content="Real Title">'
        '<title>Real Title - Some Site</title></head><body></body></html>',
      );
      expect(PageAnalyser.findTitle(withOg), 'Real Title');

      final titleOnly = html_parser.parse(
        '<html><head><title>Another Title | Some Site</title></head>'
        '<body></body></html>',
      );
      expect(PageAnalyser.findTitle(titleOnly), 'Another Title');
    });

    test('resolves a relative cover against the page URL', () {
      final doc = html_parser.parse(
        '<html><head><meta property="og:image" content="/img/cover.jpg">'
        '</head><body></body></html>',
      );
      expect(
        PageAnalyser.findCover(doc, page),
        'https://example-novels.test/img/cover.jpg',
      );
    });
  });
}
