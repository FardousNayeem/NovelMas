import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../core/failures.dart';
import '../core/log.dart';
import '../net/http_service.dart';
import 'challenge_detector.dart';
import 'content_cleaner.dart';
import 'novel_source.dart';

/// RoyalRoad.
///
/// Two things make this source unusually pleasant to work with, and one makes
/// it hostile:
///
/// * The fiction page embeds the *entire* chapter list as a `window.chapters`
///   JSON array — no pagination, one request for a 2000-chapter serial.
/// * It publishes schema.org JSON-LD, so title/author/description come from a
///   documented contract instead of CSS selectors that churn.
/// * But every chapter page carries an anti-theft honeypot paragraph hidden by
///   a randomly named CSS class. `ContentCleaner` is what deals with it.
class RoyalRoadSource extends NovelSource {
  RoyalRoadSource(this._http);

  final HttpService _http;

  static const sourceId = 'royalroad';

  @override
  String get id => sourceId;

  @override
  String get displayName => 'Royal Road';

  @override
  Uri get homeUrl => Uri.parse('https://www.royalroad.com');

  @override
  Uri get loginPageUrl => Uri.parse('https://www.royalroad.com/account/login');

  @override
  Set<String> get sessionCookieNames => {
        '.AspNetCore.Identity.Application',
        '.AspNet.ApplicationCookie',
      };

  /// Public fiction is readable signed-out. An account only matters for
  /// Patreon-linked early-access chapters.
  @override
  bool get requiresLogin => false;

  @override
  bool canHandle(Uri url) =>
      url.host.endsWith('royalroad.com') &&
      url.pathSegments.isNotEmpty &&
      url.pathSegments.first == 'fiction';

  @override
  Uri? normaliseNovelUrl(Uri url) {
    if (!canHandle(url)) return null;
    final segments = url.pathSegments;
    if (segments.length < 2) return null;
    final fictionId = segments[1];
    if (int.tryParse(fictionId) == null) return null;
    final slug = segments.length > 2 && segments[2] != 'chapter'
        ? segments[2]
        : null;
    // Drop any /chapter/... suffix and every query parameter.
    return Uri.https(
      'www.royalroad.com',
      slug == null ? '/fiction/$fictionId' : '/fiction/$fictionId/$slug',
    );
  }

  @override
  Future<SourceNovel> fetchNovel(Uri url) async {
    final canonical = normaliseNovelUrl(url);
    if (canonical == null) {
      throw const ParseFailure('Not a Royal Road fiction URL');
    }

    final response = await _get(canonical);
    final body = _requireHtml(response, canonical);
    final document = html_parser.parse(body);

    final ld = _jsonLdBook(document);
    final fictionId = canonical.pathSegments[1];

    final title = (ld?['name'] as String?) ??
        _meta(document, 'og:title') ??
        document.querySelector('h1')?.text.trim() ??
        'Untitled';

    final author = switch (ld?['author']) {
      {'name': final String name} => name,
      _ => document
              .querySelector('a[href^="/profile/"]')
              ?.text
              .trim() ??
          '',
    };

    // JSON-LD carries the description as escaped HTML; the meta tag is plain
    // text. Prefer the plain one for a card subtitle.
    final description = _meta(document, 'og:description') ??
        _stripTags((ld?['description'] as String?) ?? '');

    final chapters = _parseChapterJson(body);

    return SourceNovel(
      sourceId: id,
      sourceKey: fictionId,
      title: title,
      author: author,
      description: description,
      coverUrl: _meta(document, 'og:image'),
      url: canonical.toString(),
      advertisedChapters: chapters.length,
      extra: {'slug': canonical.pathSegments.length > 2 ? canonical.pathSegments[2] : ''},
    );
  }

  @override
  Future<List<SourceChapterRef>> fetchChapterList(SourceNovel novel) async {
    final url = Uri.parse(novel.url);
    final response = await _get(url);
    final body = _requireHtml(response, url);
    final refs = _parseChapterJson(body);
    if (refs.isEmpty) {
      throw const ParseFailure(
        'No chapters found on the fiction page. Royal Road may have changed '
        'its markup.',
      );
    }
    return refs;
  }

  /// Pulls the `window.chapters = [...]` array out of the page's inline script.
  ///
  /// Scanning for the matching bracket rather than regexing to `];` matters:
  /// chapter titles legitimately contain `]`, and a greedy or lazy pattern
  /// truncates the list at the first such title.
  List<SourceChapterRef> _parseChapterJson(String body) {
    const marker = 'window.chapters';
    final markerIndex = body.indexOf(marker);
    if (markerIndex < 0) return const [];

    final start = body.indexOf('[', markerIndex);
    if (start < 0) return const [];

    final end = _matchingBracket(body, start);
    if (end < 0) return const [];

    final List<dynamic> raw;
    try {
      raw = jsonDecode(body.substring(start, end + 1)) as List<dynamic>;
    } on FormatException catch (e) {
      Log.error('royalroad', 'Chapter JSON did not parse', e);
      return const [];
    }

    final refs = <SourceChapterRef>[];
    var position = 0;
    for (final entry in raw) {
      if (entry is! Map) continue;
      // `visible: 0` chapters are drafts the author has unpublished.
      if (entry['visible'] == 0) continue;

      final chapterId = entry['id'];
      if (chapterId == null) continue;

      position++;
      refs.add(
        SourceChapterRef(
          position: position,
          sourceChapterKey: chapterId.toString(),
          title: (entry['title'] as String?)?.trim().isNotEmpty == true
              ? (entry['title'] as String).trim()
              : 'Chapter $position',
          url: _chapterUrl(entry),
          // A non-null subscriptionTiers means Patreon early access.
          premium: entry['subscriptionTiers'] != null,
        ),
      );
    }
    return refs;
  }

  String? _chapterUrl(Map<dynamic, dynamic> entry) {
    final explicit = entry['url'];
    if (explicit is String && explicit.isNotEmpty) {
      return explicit.startsWith('http')
          ? explicit
          : 'https://www.royalroad.com$explicit';
    }
    return null;
  }

  static int _matchingBracket(String source, int openIndex) {
    var depth = 0;
    var inString = false;
    var escaped = false;

    for (var i = openIndex; i < source.length; i++) {
      final char = source[i];

      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (char == r'\') {
          escaped = true;
        } else if (char == '"') {
          inString = false;
        }
        continue;
      }

      switch (char) {
        case '"':
          inString = true;
        case '[':
          depth++;
        case ']':
          depth--;
          if (depth == 0) return i;
      }
    }
    return -1;
  }

  @override
  Future<SourceChapterContent> fetchChapter(
    SourceNovel novel,
    SourceChapterRef ref,
  ) async {
    final url = Uri.parse(
      ref.url ??
          'https://www.royalroad.com/fiction/${novel.sourceKey}/'
              '${novel.extra['slug'] ?? 'x'}/chapter/${ref.sourceChapterKey}',
    );

    final response = await _get(url);
    final status = response.statusCode ?? 0;

    if (status == 404 || status == 410) {
      throw const ChapterUnavailableFailure(
        'Chapter no longer exists',
        reason: ChapterUnavailableReason.removed,
      );
    }

    final body = _requireHtml(response, url);
    final document = html_parser.parse(body);

    final content = document.querySelector('.chapter-inner.chapter-content') ??
        document.querySelector('.chapter-content');

    if (content == null) {
      // Patreon-gated chapters render a paywall notice instead of prose.
      if (ref.premium || body.contains('This chapter is available to')) {
        throw const ChapterUnavailableFailure(
          'Early-access chapter — needs a linked Patreon subscription',
          reason: ChapterUnavailableReason.locked,
        );
      }
      if (_looksLikeChallenge(body)) {
        throw ChallengeRequiredFailure(
          'Royal Road served a bot check',
          challengeUrl: url.toString(),
        );
      }
      throw const ParseFailure('Chapter body not found');
    }

    final hidden = ContentCleaner.hiddenClassNames(document);
    final cleaned = ContentCleaner.clean(content, hiddenClasses: hidden);
    final length = ContentCleaner.textLength(cleaned);

    if (length == 0) {
      throw const ParseFailure('Chapter body was empty after cleaning');
    }

    final title = document
            .querySelector('h1.font-white')
            ?.text
            .trim()
            .replaceAll(RegExp(r'\s+'), ' ') ??
        ref.title;

    return SourceChapterContent(
      title: title.isEmpty ? ref.title : title,
      bodyHtml: cleaned,
      charCount: length,
    );
  }

  @override
  Future<SourceAccount> login(String username, String password) async {
    // ASP.NET antiforgery: the token in the form and the token in the cookie
    // must be a matching pair, so the GET has to happen through the same jar.
    final loginPage = await _get(loginPageUrl);
    final pageBody = _requireHtml(loginPage, loginPageUrl);
    final document = html_parser.parse(pageBody);

    final form = document.querySelector('form.form-login-details') ??
        document.querySelector('form[method=post]');
    final token = form
        ?.querySelector('input[name=__RequestVerificationToken]')
        ?.attributes['value'];

    if (token == null || token.isEmpty) {
      if (_looksLikeChallenge(pageBody)) {
        throw LoginFailure(
          'Royal Road served a bot check on the login page',
          challengeUrl: loginPageUrl.toString(),
        );
      }
      throw const LoginFailure('Could not read the login form');
    }

    final response = await _http.send<String>(
      () => RequestOptions(
        baseUrl: '',
        path: loginPageUrl.toString(),
        method: 'POST',
        data: {
          '__RequestVerificationToken': token,
          'Email': username,
          'Password': password,
          'Remember': 'true',
          'ReturnUrl': '',
        },
        contentType: Headers.formUrlEncodedContentType,
        // Capture the 302 ourselves: the session cookie rides on the redirect
        // response, and following it would let a failure look like a success.
        followRedirects: false,
        validateStatus: (s) => s != null && s < 500,
        responseType: ResponseType.plain,
        headers: {'Referer': loginPageUrl.toString()},
      ),
      maxAttempts: 1,
    );

    final status = response.statusCode ?? 0;
    final redirected = status == 302 || status == 301;

    if (!redirected) {
      final body = response.data ?? '';
      if (_looksLikeChallenge(body)) {
        throw LoginFailure(
          'Royal Road wants a browser check before signing in',
          challengeUrl: loginPageUrl.toString(),
        );
      }
      throw const LoginFailure('Invalid email address or password');
    }

    final account = await currentAccount();
    if (account == null) {
      throw const LoginFailure(
        'Royal Road accepted the form but no session cookie arrived',
      );
    }
    return account;
  }

  @override
  Future<SourceAccount?> currentAccount() async {
    final hasCookie = await _http.hasCookieNamed(homeUrl, sessionCookieNames);
    if (!hasCookie) return null;

    final response = await _get(homeUrl);
    final body = response.data;
    if (body is! String) return null;

    final document = html_parser.parse(body);
    // The account menu only renders for a signed-in visitor.
    final profileLink = document.querySelector('a[href^="/profile/"]');
    final signedIn = document.querySelector('a[href*="/account/logout"]') != null;
    if (!signedIn) return null;

    return SourceAccount(displayName: profileLink?.text.trim());
  }

  @override
  Future<void> logout() => _http.clearHost(homeUrl);

  @override
  Future<List<SourceNovel>> search(String query) async {
    final url = Uri.https(
      'www.royalroad.com',
      '/fictions/search',
      {'title': query},
    );
    final response = await _get(url);
    final body = response.data;
    if (body is! String) return const [];

    final document = html_parser.parse(body);
    final results = <SourceNovel>[];

    for (final item in document.querySelectorAll('.fiction-list-item')) {
      final link = item.querySelector('a[href^="/fiction/"]');
      final href = link?.attributes['href'];
      if (href == null) continue;

      final uri = normaliseNovelUrl(Uri.parse('https://www.royalroad.com$href'));
      if (uri == null) continue;

      final image = item.querySelector('img')?.attributes['src'];
      results.add(
        SourceNovel(
          sourceId: id,
          sourceKey: uri.pathSegments[1],
          title: link?.text.trim() ?? 'Untitled',
          description:
              item.querySelector('.fiction-description')?.text.trim() ?? '',
          coverUrl: image,
          url: uri.toString(),
        ),
      );
    }
    return results;
  }

  Future<Response<dynamic>> _get(Uri url) => _http.send<dynamic>(
        () => RequestOptions(
          baseUrl: '',
          path: url.toString(),
          method: 'GET',
          responseType: ResponseType.plain,
          headers: {'Referer': homeUrl.toString()},
        ),
      );

  String _requireHtml(Response<dynamic> response, Uri url) {
    final status = response.statusCode ?? 0;
    final body = response.data;

    if (body is! String || body.isEmpty) {
      throw NetworkFailure('Empty response from $url', statusCode: status);
    }
    if (_looksLikeChallenge(body, status: status)) {
      throw ChallengeRequiredFailure(
        'Royal Road served a bot check',
        challengeUrl: url.toString(),
      );
    }
    if (status >= 400) {
      throw NetworkFailure('HTTP $status from $url', statusCode: status);
    }
    return body;
  }

  static bool _looksLikeChallenge(String body, {int status = 200}) =>
      ChallengeDetector.isChallenge(body: body, status: status);

  static Map<String, dynamic>? _jsonLdBook(Document document) {
    for (final script
        in document.querySelectorAll('script[type="application/ld+json"]')) {
      try {
        final decoded = jsonDecode(script.text);
        final candidates = decoded is List ? decoded : [decoded];
        for (final candidate in candidates) {
          if (candidate is Map<String, dynamic> &&
              (candidate['@type'] == 'Book' ||
                  candidate['@type'] == 'CreativeWork')) {
            return candidate;
          }
        }
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  static String? _meta(Document document, String property) {
    final element = document.querySelector('meta[property="$property"]') ??
        document.querySelector('meta[name="$property"]');
    final content = element?.attributes['content']?.trim();
    return (content == null || content.isEmpty) ? null : content;
  }

  static String _stripTags(String input) => input
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
