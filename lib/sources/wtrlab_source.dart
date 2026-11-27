import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;

import '../core/failures.dart';
import '../core/log.dart';
import '../net/http_service.dart';
import 'challenge_detector.dart';
import 'content_cleaner.dart';
import 'novel_source.dart';
import 'wtrlab_reader.dart';

/// wtr-lab.
///
/// A Next.js app, so novel metadata comes out of the `__NEXT_DATA__` island
/// rather than the DOM. Chapters come from a small JSON API.
///
/// Three quirks drive the design here:
///
/// * There are two ids for every novel. The URL carries `raw_id`; the chapter
///   listing endpoint wants the internal `serie_id`. They are not the same
///   number and mixing them silently returns another novel's chapters.
/// * The reader endpoint can answer `requireTurnstile` — a Cloudflare CAPTCHA.
///   No HTTP client can solve that, so it surfaces as a
///   [ChallengeRequiredFailure] and the queue hands off to the login WebView.
/// * Chapters can be gem-locked per account. Those are skipped, not retried.
class WtrLabSource extends NovelSource {
  WtrLabSource(this._http);

  final HttpService _http;

  static const sourceId = 'wtrlab';

  /// Blocks of chapters per listing request. Matches the site's own sectioning
  /// so a 2000-chapter novel costs ten polite calls instead of one huge one.
  static const _listingBlockSize = 200;

  final Map<String, String> _serviceByNovel = {};

  @override
  String get id => sourceId;

  @override
  String get displayName => 'WTR Lab';

  @override
  Uri get homeUrl => Uri.parse('https://wtr-lab.com');

  @override
  Uri get loginPageUrl => Uri.parse('https://wtr-lab.com/en/login');

  @override
  Set<String> get sessionCookieNames => {
        'better-auth.session_token',
        '__Secure-better-auth.session_token',
      };

  /// Most of the catalogue needs an account, and locked chapters need one with
  /// gems, so the UI should push the user to sign in before queueing a job.
  @override
  bool get requiresLogin => true;

  @override
  bool canHandle(Uri url) => url.host.endsWith('wtr-lab.com');

  @override
  Uri? normaliseNovelUrl(Uri url) {
    if (!canHandle(url)) return null;
    final segments = url.pathSegments;

    // Accepted shapes:
    //   /en/novel/<rawId>/<slug>[/chapter-N]
    //   /en/serie-<serieId>/<slug>[/chapter-N]   (redirects to the above)
    final novelIndex = segments.indexOf('novel');
    if (novelIndex >= 0 && segments.length > novelIndex + 2) {
      final rawId = segments[novelIndex + 1];
      final slug = segments[novelIndex + 2];
      if (int.tryParse(rawId) == null) return null;
      final locale = novelIndex > 0 ? segments[novelIndex - 1] : 'en';
      return Uri.https('wtr-lab.com', '/$locale/novel/$rawId/$slug');
    }

    final serieIndex = segments.indexWhere((s) => s.startsWith('serie-'));
    if (serieIndex >= 0 && segments.length > serieIndex + 1) {
      final locale = serieIndex > 0 ? segments[serieIndex - 1] : 'en';
      final id = segments[serieIndex].substring('serie-'.length);
      if (int.tryParse(id) == null) return null;
      return Uri.https(
        'wtr-lab.com',
        '/$locale/${segments[serieIndex]}/${segments[serieIndex + 1]}',
      );
    }
    return null;
  }

  @override
  Future<SourceNovel> fetchNovel(Uri url) async {
    final canonical = normaliseNovelUrl(url);
    if (canonical == null) {
      throw const ParseFailure('Not a wtr-lab novel URL');
    }

    final response = await _get(canonical);
    final body = _requireHtml(response, canonical);
    final nextData = _nextData(body);

    final pageProps = nextData?['props']?['pageProps'];
    final serieData = pageProps?['serie']?['serie_data'];

    if (serieData is! Map) {
      // A removed novel answers 410 with a status-only payload.
      final code = pageProps?['statusCode'] ?? pageProps?['code'];
      if (code == 410) {
        throw const ParseFailure('This novel has been removed from wtr-lab');
      }
      throw const ParseFailure(
        'Could not read novel data. wtr-lab may have changed its page shape.',
      );
    }

    final data = serieData['data'];
    final meta = data is Map ? data : const {};

    final serieId = serieData['id']?.toString();
    final rawId = serieData['raw_id']?.toString();
    if (serieId == null || rawId == null) {
      throw const ParseFailure('Novel is missing its ids');
    }

    final service = pageProps?['serie']?['default_service']?.toString();
    if (service != null && service.isNotEmpty) {
      _serviceByNovel[rawId] = service;
    }

    return SourceNovel(
      sourceId: id,
      // Key on raw_id: it is what the URL and the reader endpoint both use.
      sourceKey: rawId,
      title: (meta['title'] as String?)?.trim().isNotEmpty == true
          ? (meta['title'] as String).trim()
          : (serieData['slug']?.toString() ?? 'Untitled'),
      author: (meta['author'] as String?)?.trim() ??
          (serieData['author'] as String?)?.trim() ??
          '',
      description: (meta['description'] as String?)?.trim() ?? '',
      coverUrl: _absoluteImage(meta['image'] as String?),
      url: canonical.toString(),
      advertisedChapters: (serieData['chapter_count'] as num?)?.toInt() ?? 0,
      extra: {
        'serieId': serieId,
        'slug': serieData['slug']?.toString() ?? '',
        'service': ?service,
      },
    );
  }

  @override
  Future<List<SourceChapterRef>> fetchChapterList(SourceNovel novel) async {
    final serieId = novel.extra['serieId'];
    if (serieId == null) {
      throw const ParseFailure('Novel is missing its internal serie id');
    }

    final total = novel.advertisedChapters;
    if (total <= 0) return const [];

    final refs = <SourceChapterRef>[];

    for (var start = 1; start <= total; start += _listingBlockSize) {
      final end =
          (start + _listingBlockSize - 1).clamp(start, total).toInt();

      final url = Uri.https(
        'wtr-lab.com',
        '/api/chapters/$serieId',
        {'start': '$start', 'end': '$end'},
      );

      final response = await _http.send<dynamic>(
        () => RequestOptions(
          baseUrl: '',
          path: url.toString(),
          method: 'GET',
          responseType: ResponseType.json,
          headers: {
            'Referer': novel.url,
            'Accept': 'application/json',
          },
        ),
      );

      final payload = _asMap(response.data);
      final chapters = payload?['chapters'];
      if (chapters is! List) {
        throw const ParseFailure('Chapter listing came back in an odd shape');
      }

      for (final entry in chapters) {
        if (entry is! Map) continue;
        final order = (entry['order'] as num?)?.toInt();
        if (order == null) continue;

        // `title` is the translated heading, `name` the original. Prefer the
        // translation, fall back so a title is never blank.
        final translated = (entry['title'] as String?)?.trim();
        final original = (entry['name'] as String?)?.trim();

        refs.add(
          SourceChapterRef(
            position: order,
            sourceChapterKey: order.toString(),
            title: (translated?.isNotEmpty ?? false)
                ? translated!
                : (original?.isNotEmpty ?? false)
                    ? original!
                    : 'Chapter $order',
            url: '${novel.url}/chapter-$order',
          ),
        );
      }
    }

    refs.sort((a, b) => a.position.compareTo(b.position));
    return refs;
  }

  @override
  Future<SourceChapterContent> fetchChapter(
    SourceNovel novel,
    SourceChapterRef ref,
  ) async {
    final rawId = int.tryParse(novel.sourceKey);
    if (rawId == null) throw const ParseFailure('Bad novel id');

    final service =
        novel.extra['service'] ?? _serviceByNovel[novel.sourceKey] ?? 'ai';

    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: 'https://wtr-lab.com/api/reader/get',
        method: 'POST',
        data: {
          'translate': service,
          'language': 'en',
          'raw_id': rawId,
          'chapter_no': ref.position,
          'retry': false,
          'force_retry': false,
        },
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Origin': 'https://wtr-lab.com',
          'Referer': ref.url ?? novel.url,
        },
      ),
    );

    final payload = _asMap(response.data);
    if (payload == null) {
      throw const ParseFailure('Reader endpoint returned no JSON');
    }

    if (payload['success'] != true) {
      throw _readerFailure(payload, ref);
    }

    // Older responses carry the text inline. Current ones carry a signed
    // content URL instead, and the text is one more request away.
    var inner = WtrLabReader.chapterData(payload);
    var paragraphs =
        inner == null ? const <String>[] : WtrLabReader.paragraphs(inner);
    final contentUrl = WtrLabReader.contentUrl(payload);
    if (paragraphs.isEmpty && contentUrl != null) {
      inner = await _fetchContent(contentUrl, ref, novel);
      paragraphs = inner == null ? const [] : WtrLabReader.paragraphs(inner);
    }

    if (paragraphs.isEmpty) {
      // A translation job that has not finished yet reports success with an
      // empty body. Worth retrying later rather than marking failed forever.
      final tasks = payload['tasks'];
      if (tasks is List && tasks.isNotEmpty) {
        throw const NetworkFailure(
          'Translation still running for this chapter',
        );
      }
      Log.warn(
        'wtrlab',
        'Chapter ${ref.position} had no text. Reader keys: '
            '${payload.keys.join(', ')}',
      );
      throw const ParseFailure('Chapter body was empty');
    }

    final html = ContentCleaner.fromParagraphs(paragraphs);
    final length = ContentCleaner.textLength(html);
    if (length == 0) throw const ParseFailure('Chapter body was empty');

    final title = WtrLabReader.title(inner);
    final chapterMeta = _asMap(payload['chapter']);
    final metaTitle = (chapterMeta?['title'] as String?)?.trim();

    return SourceChapterContent(
      title: (title?.isNotEmpty ?? false)
          ? title!
          : (metaTitle?.isNotEmpty ?? false)
              ? metaTitle!
              : ref.title,
      bodyHtml: html,
      charCount: length,
    );
  }

  /// Follows the reader's signed content URL to the chapter text.
  Future<Map<String, dynamic>?> _fetchContent(
    Uri url,
    SourceChapterRef ref,
    SourceNovel novel,
  ) async {
    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: url.toString(),
        method: 'GET',
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Referer': ref.url ?? novel.url,
        },
      ),
    );
    final payload = _asMap(response.data);
    if (payload == null) {
      throw const ParseFailure('Chapter content URL returned no JSON');
    }
    if (payload['success'] == false) {
      throw _readerFailure(payload, ref);
    }
    return WtrLabReader.chapterData(payload);
  }

  SourceFailure _readerFailure(
    Map<String, dynamic> payload,
    SourceChapterRef ref,
  ) {
    if (payload['requireTurnstile'] == true) {
      return ChallengeRequiredFailure(
        'wtr-lab wants a CAPTCHA solved before serving more chapters',
        challengeUrl: ref.url ?? homeUrl.toString(),
      );
    }

    final code = payload['code']?.toString();
    switch (code) {
      case 'CHAPTER_LOCKED':
        final cost = payload['cost'];
        return ChapterUnavailableFailure(
          cost == null
              ? 'Chapter is locked on this account'
              : 'Chapter is locked — costs $cost gems to unlock',
          reason: ChapterUnavailableReason.locked,
        );
      case 'CHAPTER_NOT_RELEASED':
        return const ChapterUnavailableFailure(
          'Chapter is listed but not published yet',
          reason: ChapterUnavailableReason.notReleased,
        );
      case 'UNAUTHORIZED':
      case 'UNAUTHENTICATED':
        return const AuthRequiredFailure(
          'wtr-lab session expired',
          sourceId: sourceId,
        );
    }

    final error = payload['error']?.toString() ?? code ?? 'unknown error';
    Log.warn('wtrlab', 'Reader rejected chapter ${ref.position}: $error');
    return NetworkFailure('wtr-lab said: $error');
  }

  @override
  Future<SourceAccount> login(String username, String password) async {
    // wtr-lab runs better-auth, whose email sign-in endpoint takes JSON and
    // sets the session cookie on the response.
    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: 'https://wtr-lab.com/api/auth/sign-in/email',
        method: 'POST',
        data: {
          'email': username,
          'password': password,
          'rememberMe': true,
        },
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Origin': 'https://wtr-lab.com',
          'Referer': loginPageUrl.toString(),
        },
      ),
      maxAttempts: 1,
    );

    final status = response.statusCode ?? 0;
    final payload = _asMap(response.data);

    if (status == 403 || payload?['requireTurnstile'] == true) {
      throw LoginFailure(
        'wtr-lab wants a browser check before signing in',
        challengeUrl: loginPageUrl.toString(),
      );
    }

    if (status >= 400) {
      final message = payload?['message']?.toString() ??
          payload?['error']?.toString() ??
          'Invalid email or password';
      throw LoginFailure(message);
    }

    final account = await currentAccount();
    if (account == null) {
      throw const LoginFailure(
        'wtr-lab accepted the credentials but no session cookie arrived',
      );
    }
    return account;
  }

  @override
  Future<SourceAccount?> currentAccount() async {
    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: 'https://wtr-lab.com/api/auth/get-session',
        method: 'GET',
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Referer': homeUrl.toString(),
        },
      ),
      maxAttempts: 1,
    );

    if ((response.statusCode ?? 0) >= 400) return null;

    final payload = _asMap(response.data);
    final user = _asMap(payload?['user']);
    if (user == null) return null;

    final name = (user['name'] ?? user['username'] ?? user['email'])?.toString();
    return SourceAccount(displayName: name);
  }

  @override
  Future<void> logout() => _http.clearHost(homeUrl);

  @override
  Future<List<SourceNovel>> search(String query) async {
    final response = await _http.send<dynamic>(
      () => RequestOptions(
        baseUrl: '',
        path: 'https://wtr-lab.com/api/search',
        method: 'POST',
        data: {'text': query, 'language': 'en'},
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Origin': 'https://wtr-lab.com',
          'Referer': homeUrl.toString(),
        },
      ),
      maxAttempts: 1,
    );

    final payload = _asMap(response.data);
    final items = payload?['data'] ?? payload?['series'] ?? payload?['results'];
    if (items is! List) return const [];

    final results = <SourceNovel>[];
    for (final entry in items) {
      if (entry is! Map) continue;
      final rawId = entry['raw_id']?.toString();
      final slug = entry['slug']?.toString();
      if (rawId == null || slug == null) continue;

      final meta = entry['data'] is Map ? entry['data'] as Map : const {};
      results.add(
        SourceNovel(
          sourceId: id,
          sourceKey: rawId,
          title: (meta['title'] as String?)?.trim() ?? slug,
          author: (meta['author'] as String?)?.trim() ?? '',
          description: (meta['description'] as String?)?.trim() ?? '',
          coverUrl: _absoluteImage(meta['image'] as String?),
          url: 'https://wtr-lab.com/en/novel/$rawId/$slug',
          advertisedChapters: (entry['chapter_count'] as num?)?.toInt() ?? 0,
          extra: {
            if (entry['id'] != null) 'serieId': entry['id'].toString(),
            'slug': slug,
          },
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
    if (ChallengeDetector.isChallenge(body: body, status: status)) {
      throw ChallengeRequiredFailure(
        'wtr-lab served a bot check',
        challengeUrl: url.toString(),
      );
    }
    // 500 with a __NEXT_DATA__ payload is how wtr-lab reports a removed novel,
    // so let those through to be decoded rather than failing here.
    if (status >= 400 && status != 500 && !body.contains('__NEXT_DATA__')) {
      throw NetworkFailure('HTTP $status from $url', statusCode: status);
    }
    return body;
  }

  static Map<String, dynamic>? _nextData(String body) {
    final document = html_parser.parse(body);
    final script = document.querySelector('script#__NEXT_DATA__');
    if (script == null) return null;
    try {
      final decoded = jsonDecode(script.text);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException catch (e) {
      Log.error('wtrlab', '__NEXT_DATA__ did not parse', e);
      return null;
    }
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  static String? _absoluteImage(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('http')) return value;
    return 'https://wtr-lab.com${value.startsWith('/') ? '' : '/'}$value';
  }
}
