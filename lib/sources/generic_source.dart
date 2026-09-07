import 'package:dio/dio.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../core/failures.dart';
import '../core/log.dart';
import '../net/http_service.dart';
import 'challenge_detector.dart';
import 'content_cleaner.dart';
import 'generic/known_layouts.dart';
import 'generic/page_analyser.dart';
import 'generic/page_renderer.dart';
import 'novel_source.dart';

/// A best-effort source for sites the app has no specific support for.
///
/// Most unofficial novel sites are one of a small number of off-the-shelf
/// WordPress themes, so `KnownLayouts` recognises the common ones outright and
/// `PageAnalyser` scores the DOM only when the layout is unfamiliar.
///
/// It is registered last, so a site with a dedicated source never reaches it.
///
/// Two deliberate limitations:
///
/// * It cannot log in. Sessions come from browsing the site in-app, which is
///   also how a challenge gets cleared.
/// * It refuses rather than guesses. If no chapter list or no plausible body
///   is found, it fails with a message saying so, because a wrong guess is
///   only discovered after a long rate-limited download has produced a book
///   full of navigation links.
class GenericSource extends NovelSource {
  GenericSource(this._http);

  final HttpService _http;

  static const sourceId = 'generic';

  @override
  String get id => sourceId;

  @override
  String get displayName => 'Other site';

  /// Generic novels span many hosts, so there is no single home. Callers that
  /// need the real origin should use the novel's own URL — see
  /// [hostFor].
  @override
  Uri get homeUrl => Uri.parse('about:blank');

  @override
  Uri get loginPageUrl => homeUrl;

  @override
  Set<String> get sessionCookieNames => const {};

  @override
  bool get requiresLogin => false;

  /// The origin a given novel actually lives on.
  static Uri hostFor(SourceNovel novel) => Uri.parse(novel.url);

  /// Rendered HTML captured from the in-app browser, keyed by URL.
  ///
  /// This is what makes JavaScript-rendered sites work at all. Many novel
  /// sites are single-page apps: mtlbooks ships an empty `__NUXT__` payload and
  /// fetches its chapter list from an API after load, so the HTML a headless
  /// GET returns contains no chapters whatsoever. Re-fetching the URL throws
  /// away the very thing that makes the page useful.
  ///
  /// The browser has already run the scripts, cleared any bot check and signed
  /// in. Handing that rendered DOM to the analyser turns "unsupported" into
  /// "works" for a whole class of sites, with no per-site API work.
  static final Map<String, String> _snapshots = {};

  /// Stores the DOM the browser is currently displaying for [url].
  static void cacheRenderedPage(Uri url, String html) {
    if (html.trim().isEmpty) return;
    // One page at a time: these are large, and only the page the user is
    // looking at is ever needed.
    _snapshots
      ..clear()
      ..[_snapshotKey(url)] = html;
  }

  static void clearRenderedPages() => _snapshots.clear();

  static String? _snapshotFor(Uri url) => _snapshots[_snapshotKey(url)];

  /// Ignores the query and fragment: the browser may sit on a URL with
  /// tracking params while the canonical form is what gets looked up.
  static String _snapshotKey(Uri url) => '${url.host}${url.path}';

  /// Claims anything left over. Registered last, so dedicated sources win.
  @override
  bool canHandle(Uri url) =>
      (url.scheme == 'http' || url.scheme == 'https') && url.host.isNotEmpty;

  @override
  Uri? normaliseNovelUrl(Uri url) {
    if (!canHandle(url)) return null;

    // Keep the path — it is the only identity a generic novel has — but drop
    // the fragment and the usual tracking parameters.
    const noise = {
      'utm_source', 'utm_medium', 'utm_campaign', 'utm_term', 'utm_content',
      'fbclid', 'gclid', 'ref', 'referrer',
    };
    final kept = Map<String, String>.fromEntries(
      url.queryParameters.entries.where((e) => !noise.contains(e.key)),
    );

    return Uri(
      scheme: url.scheme,
      host: url.host,
      port: url.hasPort ? url.port : null,
      path: url.path,
      queryParameters: kept.isEmpty ? null : kept,
    );
  }

  @override
  Future<SourceNovel> fetchNovel(Uri url) async {
    final canonical = normaliseNovelUrl(url) ?? url;
    final document = await _load(canonical);

    final title = PageAnalyser.findTitle(document);
    if (title == null || title.isEmpty) {
      throw const ParseFailure('Could not find a title on that page');
    }

    final links = PageAnalyser.findChapterLinks(document, pageUrl: canonical);

    return SourceNovel(
      sourceId: id,
      // Host plus path is the only stable identity available here.
      sourceKey: '${canonical.host}${canonical.path}',
      title: title,
      author: PageAnalyser.findAuthor(document) ?? '',
      description: PageAnalyser.findDescription(document) ?? '',
      coverUrl: PageAnalyser.findCover(document, canonical),
      url: canonical.toString(),
      advertisedChapters: links.length,
    );
  }

  /// Pages of a chapter index to walk before giving up. Generous enough for a
  /// long serial, bounded so a misdetected "next" link cannot loop forever.
  static const _maxIndexPages = 60;

  @override
  Future<List<SourceChapterRef>> fetchChapterList(SourceNovel novel) async {
    final url = Uri.parse(novel.url);
    final links = await _collectIndex(url);

    if (links.isEmpty) {
      throw const ParseFailure(
        'No chapter list found on that page. Some sites load their index with '
        'JavaScript, so it is never in the page itself.',
      );
    }

    // Refuse a partial index rather than silently downloading the wrong end of
    // the book. A "latest chapters" widget looks exactly like a real index
    // apart from this mismatch.
    if (PageAnalyser.looksIncomplete(links)) {
      final highest =
          links.map((l) => l.number).whereType<int>().fold<int>(0, (a, b) => b > a ? b : a);
      throw ParseFailure(
        'Only ${links.length} chapter links found, but the numbering reaches '
        '$highest — this looks like a "latest chapters" list rather than the '
        'full index. Open the site\'s full chapter list and try again.',
      );
    }

    return [
      for (var i = 0; i < links.length; i++)
        SourceChapterRef(
          position: i + 1,
          sourceChapterKey: links[i].href,
          title: links[i].title,
          url: links[i].href,
        ),
    ];
  }

  /// Reads the chapter index, following pagination while it yields new links.
  ///
  /// Each page goes through the shared rate limiter, so a 40-page index is
  /// walked at the same polite spacing as a download.
  Future<List<ChapterLink>> _collectIndex(Uri start) async {
    final collected = <String, ChapterLink>{};
    var pageUrl = start;

    for (var page = 0; page < _maxIndexPages; page++) {
      final document = await _load(pageUrl);
      final found = PageAnalyser.findChapterLinks(document, pageUrl: pageUrl);

      final before = collected.length;
      for (final link in found) {
        collected.putIfAbsent(link.href, () => link);
      }

      // Some sites accept `?page=N` and serve page one regardless. Without
      // this the walker would refetch the same page until the cap.
      if (collected.length == before) break;

      final next = PageAnalyser.findNextPage(document, pageUrl);
      if (next == null || next == pageUrl) break;
      pageUrl = next;
    }

    final links = collected.values.toList();
    if (links.length > 1) {
      Log.info('generic', 'Index: ${links.length} chapters across pages');
    }
    return links;
  }

  @override
  Future<SourceChapterContent> fetchChapter(
    SourceNovel novel,
    SourceChapterRef ref,
  ) async {
    final target = ref.url ?? ref.sourceChapterKey;
    final document = await _load(Uri.parse(target));

    final found = PageAnalyser.findContent(document);
    if (found == null) {
      throw const ParseFailure(
        'No readable chapter text found on that page',
      );
    }

    _stripJunk(found.element);

    final hidden = ContentCleaner.hiddenClassNames(document);
    var html = ContentCleaner.clean(found.element, hiddenClasses: hidden);
    html = _dropBoilerplate(html);

    final length = ContentCleaner.textLength(html);
    if (length < PageAnalyser.minimumChapterLength) {
      throw ParseFailure(
        'Chapter text was too short to be real ($length characters). '
        'The page may be paywalled or need signing in.',
      );
    }

    return SourceChapterContent(
      title: _chapterTitle(document) ?? ref.title,
      bodyHtml: html,
      charCount: length,
    );
  }

  /// Removes ad slots, share bars and navigation that sit *inside* the content
  /// container, which dropping the wrapper alone would not catch.
  static void _stripJunk(Element content) {
    for (final selector in KnownLayouts.junkSelectors) {
      for (final node in content.querySelectorAll(selector)) {
        node.remove();
      }
    }
  }

  /// Drops whole paragraphs that are site boilerplate rather than prose.
  static String _dropBoilerplate(String html) {
    final paragraph = RegExp(r'<p[^>]*>(.*?)</p>', dotAll: true);
    return html.replaceAllMapped(paragraph, (match) {
      final inner = match.group(1) ?? '';
      final text = inner.replaceAll(RegExp(r'<[^>]*>'), ' ');
      return KnownLayouts.isBoilerplate(text) ? '' : match.group(0)!;
    });
  }

  static String? _chapterTitle(Document document) {
    for (final selector in const [
      '.chapter-title',
      '#chapter-heading',
      '.entry-title',
      'h1',
      'h2',
    ]) {
      final text = document.querySelector(selector)?.text.trim();
      if (text != null && text.isNotEmpty && text.length < 200) {
        return text.replaceAll(RegExp(r'\s+'), ' ');
      }
    }
    return null;
  }

  @override
  Future<SourceAccount> login(String username, String password) async {
    // Every unofficial site has a different login form. Rather than guess,
    // point at the browser, which handles this by definition.
    throw const LoginFailure(
      'Sign in to this site on the Browse tab. The session carries over '
      'automatically.',
    );
  }

  @override
  Future<SourceAccount?> currentAccount() async => null;

  @override
  Future<void> logout() async {}

  Future<Document> _load(Uri url) async {
    // 1. What the browsing tab is already showing, if this is that page.
    final snapshot = _snapshotFor(url);
    if (snapshot != null) {
      Log.debug('generic', 'Using rendered DOM for ${url.host}${url.path}');
      return html_parser.parse(snapshot);
    }

    // 2. Render it offscreen. This is what makes single-page sites work
    //    without reverse-engineering anyone's API: the browser runs the
    //    scripts and the extractor reads the result. Scheduled through the
    //    rate limiter so a rendered chapter is paced exactly like a fetched
    //    one.
    final renderer = PageRendering.renderer;
    if (renderer != null) {
      final rendered = await _http.rateLimiters
          .forUri(url)
          .schedule(() => renderer.render(url));
      if (rendered != null && rendered.trim().isNotEmpty) {
        Log.debug('generic', 'Rendered ${url.host}${url.path}');
        return html_parser.parse(rendered);
      }
      Log.warn('generic', 'Render returned nothing; falling back to fetch');
    }

    // 3. Plain fetch. Correct for server-rendered sites, and the only option
    //    on platforms without a WebView.
    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: url.toString(),
        method: 'GET',
        responseType: ResponseType.plain,
        headers: {'Referer': '${url.scheme}://${url.host}/'},
      ),
    );

    final status = response.statusCode ?? 0;
    final body = response.data;

    if (body is! String || body.isEmpty) {
      throw NetworkFailure('Empty response from $url', statusCode: status);
    }
    if (ChallengeDetector.isChallenge(body: body, status: status)) {
      throw ChallengeRequiredFailure(
        'That site served a bot check',
        challengeUrl: url.toString(),
      );
    }
    if (status >= 400) {
      throw NetworkFailure('HTTP $status from $url', statusCode: status);
    }

    Log.debug('generic', 'Loaded ${url.host}${url.path}');
    return html_parser.parse(body);
  }
}
