import 'dart:convert';

import 'package:novelmas/core/failures.dart';
import 'package:novelmas/net/http_service.dart';
import 'package:novelmas/sources/novel_source.dart';
import 'package:novelmas/sources/royalroad_source.dart';
import 'package:novelmas/sources/wtrlab_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exercises the real parser entry points against responses shaped like the
/// live ones.
///
/// The fixtures reproduce each site's *structure* — the tags, classes, JSON
/// keys and status codes observed on the real sites — with invented prose
/// standing in for chapter text. That keeps the tests meaningful without
/// baking anyone's novel into the repository.
void main() {
  group('RoyalRoadSource', () {
    test('reads title, author and cover from JSON-LD and meta tags', () async {
      final source = RoyalRoadSource(_FakeHttp({'*': _rrFictionPage()}));

      final novel = await source.fetchNovel(
        Uri.parse('https://www.royalroad.com/fiction/21220/a-test-fiction'),
      );

      expect(novel.sourceKey, '21220');
      expect(novel.title, 'A Test Fiction');
      expect(novel.author, 'An Author');
      expect(novel.coverUrl, 'https://cdn.invalid/cover.jpg');
      expect(novel.advertisedChapters, 3);
    });

    test('parses the whole inline chapter list in order', () async {
      final source = RoyalRoadSource(_FakeHttp({'*': _rrFictionPage()}));
      final novel = await source.fetchNovel(
        Uri.parse('https://www.royalroad.com/fiction/21220/a-test-fiction'),
      );

      final chapters = await source.fetchChapterList(novel);

      expect(chapters.map((c) => c.position), [1, 2, 3]);
      expect(chapters.first.title, 'Chapter One');
      expect(chapters.first.sourceChapterKey, '301778');
    });

    test('a bracket inside a chapter title does not truncate the list',
        () async {
      // The list is found by matching brackets, not by regexing to `];`.
      // A lazy pattern would stop at the first title containing "]".
      final page = _rrFictionPage(
        chaptersJson: '''
[{"id":1,"title":"Arc [1] Begins","slug":"a","order":0,"visible":1,"subscriptionTiers":null},
 {"id":2,"title":"Second","slug":"b","order":1,"visible":1,"subscriptionTiers":null}]''',
      );
      final source = RoyalRoadSource(_FakeHttp({'*': page}));
      final novel = await source.fetchNovel(
        Uri.parse('https://www.royalroad.com/fiction/1/x'),
      );

      final chapters = await source.fetchChapterList(novel);
      expect(chapters.length, 2);
      expect(chapters.first.title, 'Arc [1] Begins');
    });

    test('skips unpublished drafts and flags Patreon-gated chapters',
        () async {
      final page = _rrFictionPage(
        chaptersJson: '''
[{"id":1,"title":"Public","slug":"a","order":0,"visible":1,"subscriptionTiers":null},
 {"id":2,"title":"Draft","slug":"b","order":1,"visible":0,"subscriptionTiers":null},
 {"id":3,"title":"Early access","slug":"c","order":2,"visible":1,"subscriptionTiers":[7]}]''',
      );
      final source = RoyalRoadSource(_FakeHttp({'*': page}));
      final novel = await source.fetchNovel(
        Uri.parse('https://www.royalroad.com/fiction/1/x'),
      );

      final chapters = await source.fetchChapterList(novel);

      expect(chapters.length, 2, reason: 'the draft should be dropped');
      // Positions must renumber contiguously after the skip.
      expect(chapters.map((c) => c.position), [1, 2]);
      expect(chapters.last.premium, isTrue);
    });

    test('strips the hidden anti-theft paragraph from chapter prose', () async {
      // The whole reason ContentCleaner is wired into this source.
      final source = RoyalRoadSource(_FakeHttp({'*': _rrChapterPage()}));

      final content = await source.fetchChapter(
        _rrNovel(),
        const SourceChapterRef(
          position: 1,
          sourceChapterKey: '301778',
          title: 'Chapter One',
          url: 'https://www.royalroad.com/fiction/1/x/chapter/301778/a',
        ),
      );

      expect(content.title, 'Chapter One');
      expect(content.bodyHtml, contains('The first visible line.'));
      expect(content.bodyHtml, contains('The last visible line.'));
      expect(
        content.bodyHtml,
        isNot(contains('stolen')),
        reason: 'the honeypot paragraph must never reach the PDF',
      );
      expect(content.charCount, greaterThan(0));
    });

    test('a Cloudflare interstitial raises a challenge, not a parse error',
        () async {
      final source = RoyalRoadSource(
        _FakeHttp({'*': _Canned('<html><body>Just a moment...</body></html>')}),
      );

      expect(
        () => source.fetchNovel(
          Uri.parse('https://www.royalroad.com/fiction/1/x'),
        ),
        throwsA(isA<ChallengeRequiredFailure>()),
      );
    });

    test('a deleted chapter is reported as unavailable, not retried forever',
        () async {
      final source = RoyalRoadSource(
        _FakeHttp({'*': _Canned('<html></html>', status: 404)}),
      );

      await expectLater(
        source.fetchChapter(
          _rrNovel(),
          const SourceChapterRef(
            position: 1,
            sourceChapterKey: '1',
            title: 'Gone',
            url: 'https://www.royalroad.com/fiction/1/x/chapter/1/a',
          ),
        ),
        throwsA(
          isA<ChapterUnavailableFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterUnavailableReason.removed,
          ),
        ),
      );
    });
  });

  group('WtrLabSource', () {
    test('reads metadata out of the Next.js payload', () async {
      final source = WtrLabSource(_FakeHttp({'*': _wtrNovelPage()}));

      final novel = await source.fetchNovel(
        Uri.parse('https://wtr-lab.com/en/novel/6503/a-test-novel'),
      );

      expect(novel.title, 'A Test Novel');
      expect(novel.author, 'An Author');
      expect(novel.advertisedChapters, 3);
    });

    test('keeps raw_id and serie_id apart', () async {
      // The URL carries raw_id; the listing endpoint wants the internal
      // serie_id. Swapping them silently returns another novel's chapters.
      final source = WtrLabSource(_FakeHttp({'*': _wtrNovelPage()}));

      final novel = await source.fetchNovel(
        Uri.parse('https://wtr-lab.com/en/novel/6503/a-test-novel'),
      );

      expect(novel.sourceKey, '6503', reason: 'sourceKey must be raw_id');
      expect(novel.extra['serieId'], '4769');
    });

    test('requests the chapter listing with the internal serie id', () async {
      final http = _FakeHttp({
        'novel': _wtrNovelPage(),
        '/api/chapters/': _Canned(
          jsonEncode({
            'chapters': [
              {'order': 1, 'title': 'First', 'name': '第一'},
              {'order': 2, 'title': '', 'name': 'Fallback name'},
            ],
          }),
          json: true,
        ),
      });
      final source = WtrLabSource(http);

      final novel = await source.fetchNovel(
        Uri.parse('https://wtr-lab.com/en/novel/6503/a-test-novel'),
      );
      final chapters = await source.fetchChapterList(novel);

      expect(http.lastPathContaining('/api/chapters/'), contains('/4769'));
      expect(chapters.first.title, 'First');
      // Blank translated title falls back to the original, never to empty.
      expect(chapters.last.title, 'Fallback name');
    });

    test('joins the body lines into paragraphs', () async {
      final source = WtrLabSource(
        _FakeHttp({
          '/api/reader/get': _Canned(
            jsonEncode({
              'success': true,
              'chapter': {'id': 1, 'title': 'Chapter One', 'locked': false},
              'data': {
                'data': {
                  'title': 'Chapter One',
                  'body': ['Opening line.', 'Closing line.'],
                },
              },
              'tasks': <dynamic>[],
            }),
            json: true,
          ),
        }),
      );

      final content = await source.fetchChapter(
        _wtrNovel(),
        const SourceChapterRef(
          position: 1,
          sourceChapterKey: '1',
          title: 'Chapter One',
        ),
      );

      expect(content.bodyHtml, '<p>Opening line.</p><p>Closing line.</p>');
      expect(content.title, 'Chapter One');
    });

    test('a gem-locked chapter is skippable, not a hard failure', () async {
      final source = WtrLabSource(
        _FakeHttp({
          '/api/reader/get': _Canned(
            jsonEncode({
              'success': false,
              'code': 'CHAPTER_LOCKED',
              'cost': 5,
              'chapter': {'id': 1},
            }),
            json: true,
          ),
        }),
      );

      await expectLater(
        source.fetchChapter(
          _wtrNovel(),
          const SourceChapterRef(
            position: 1,
            sourceChapterKey: '1',
            title: 'Locked',
          ),
        ),
        throwsA(
          isA<ChapterUnavailableFailure>()
              .having((e) => e.reason, 'reason', ChapterUnavailableReason.locked)
              .having((e) => e.needsUser, 'needsUser', isFalse)
              .having((e) => e.message, 'message', contains('5')),
        ),
      );
    });

    test('a Turnstile demand stops the job and asks for the user', () async {
      final source = WtrLabSource(
        _FakeHttp({
          '/api/reader/get': _Canned(
            jsonEncode({'success': false, 'requireTurnstile': true}),
            json: true,
          ),
        }),
      );

      await expectLater(
        source.fetchChapter(
          _wtrNovel(),
          const SourceChapterRef(
            position: 1,
            sourceChapterKey: '1',
            title: 'Blocked',
          ),
        ),
        throwsA(
          isA<ChallengeRequiredFailure>()
              .having((e) => e.needsUser, 'needsUser', isTrue),
        ),
      );
    });

    test('an unreleased chapter is distinguished from a locked one', () async {
      final source = WtrLabSource(
        _FakeHttp({
          '/api/reader/get': _Canned(
            jsonEncode({'success': false, 'code': 'CHAPTER_NOT_RELEASED'}),
            json: true,
          ),
        }),
      );

      await expectLater(
        source.fetchChapter(
          _wtrNovel(),
          const SourceChapterRef(
            position: 9,
            sourceChapterKey: '9',
            title: 'Future',
          ),
        ),
        throwsA(
          isA<ChapterUnavailableFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterUnavailableReason.notReleased,
          ),
        ),
      );
    });

    test('an expired session surfaces as an auth failure', () async {
      final source = WtrLabSource(
        _FakeHttp({
          '/api/reader/get': _Canned(
            jsonEncode({'success': false, 'code': 'UNAUTHORIZED'}),
            json: true,
          ),
        }),
      );

      await expectLater(
        source.fetchChapter(
          _wtrNovel(),
          const SourceChapterRef(
            position: 1,
            sourceChapterKey: '1',
            title: 'x',
          ),
        ),
        throwsA(
          isA<AuthRequiredFailure>()
              .having((e) => e.needsUser, 'needsUser', isTrue),
        ),
      );
    });

    test('a removed novel reports plainly instead of crashing', () async {
      // wtr-lab answers 500 with a status-only Next.js payload.
      final source = WtrLabSource(
        _FakeHttp({
          '*': _Canned(
            '<html><body><script id="__NEXT_DATA__" '
            'type="application/json">'
            '{"props":{"pageProps":{"statusCode":410,"code":410}}}'
            '</script></body></html>',
            status: 500,
          ),
        }),
      );

      await expectLater(
        source.fetchNovel(Uri.parse('https://wtr-lab.com/en/novel/1/x')),
        throwsA(
          isA<ParseFailure>()
              .having((e) => e.message, 'message', contains('removed')),
        ),
      );
    });
  });
}

// ---------------------------------------------------------------- fixtures

SourceNovel _rrNovel() => const SourceNovel(
      sourceId: 'royalroad',
      sourceKey: '1',
      title: 'A Test Fiction',
      url: 'https://www.royalroad.com/fiction/1/x',
      extra: {'slug': 'x'},
    );

SourceNovel _wtrNovel() => const SourceNovel(
      sourceId: 'wtrlab',
      sourceKey: '6503',
      title: 'A Test Novel',
      url: 'https://wtr-lab.com/en/novel/6503/a-test-novel',
      extra: {'serieId': '4769', 'service': 'ai'},
    );

/// Mirrors the real fiction page: JSON-LD block, og:image, and the whole
/// chapter list inline as `window.chapters`.
_Canned _rrFictionPage({String? chaptersJson}) => _Canned('''
<html><head>
<meta property="og:image" content="https://cdn.invalid/cover.jpg">
<meta property="og:description" content="A short blurb.">
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"Book","name":"A Test Fiction",
 "description":"<p>A short blurb.</p>",
 "author":{"@type":"Person","name":"An Author"}}
</script>
</head><body>
<h1 class="font-white">A Test Fiction</h1>
<script>
window.chapters = ${chaptersJson ?? '''
[{"id":301778,"title":"Chapter One","slug":"one","order":0,"visible":1,"subscriptionTiers":null},
 {"id":301781,"title":"Chapter Two","slug":"two","order":1,"visible":1,"subscriptionTiers":null},
 {"id":301784,"title":"Chapter Three","slug":"three","order":2,"visible":1,"subscriptionTiers":null}]'''};
window.chapterOptions = [];
</script>
</body></html>
''');

/// Mirrors a real chapter page, honeypot included: an inline style hiding one
/// randomly named class, and paragraphs carrying random class names.
_Canned _rrChapterPage() => _Canned('''
<html><head>
<style>
  .cjY1NDc3MDJkMTgyZTRlYWQ4Y2M4ZTQ1NWFiNTI4NzA3 {
      display: none;
      speak: never;
  }
</style>
</head><body>
<h1 style="margin-top: 10px" class="font-white break-word">Chapter One</h1>
<div class="chapter-inner chapter-content">
  <p class="cnMyNmYxZTAxYTY3YzRjNDA5ZjMy">The first visible line.</p>
  <p class="cjY1NDc3MDJkMTgyZTRlYWQ4Y2M4ZTQ1NWFiNTI4NzA3">This chapter was stolen from another site.</p>
  <p class="cnMxYzhkZTFhYjYyMTQ0MDhiNGNj">The last visible line.</p>
</div>
</body></html>
''');

_Canned _wtrNovelPage() => _Canned('''
<html><body>
<script id="__NEXT_DATA__" type="application/json">
${jsonEncode({
      'props': {
        'pageProps': {
          'serie': {
            'default_service': 'ai',
            'serie_data': {
              'id': 4769,
              'raw_id': 6503,
              'slug': 'a-test-novel',
              'chapter_count': 3,
              'author': 'An Author',
              'data': {
                'title': 'A Test Novel',
                'author': 'An Author',
                'description': 'A short blurb.',
                'image': '/images/cover.jpg',
              },
            },
          },
        },
      },
    })}
</script>
</body></html>
''');

// ------------------------------------------------------------- fake transport

class _Canned {
  const _Canned(this.body, {this.status = 200, this.json = false});

  final String body;
  final int status;
  final bool json;
}

/// Stands in for [HttpService], returning canned responses matched by a
/// substring of the request path. Nothing here touches the network.
class _FakeHttp implements HttpService {
  _FakeHttp(this._routes);

  final Map<String, _Canned> _routes;
  final List<String> requestedPaths = [];

  String lastPathContaining(String fragment) => requestedPaths.lastWhere(
        (p) => p.contains(fragment),
        orElse: () => '',
      );

  @override
  Future<Response<T>> send<T>(
    RequestOptions Function() build, {
    int maxAttempts = 4,
  }) async {
    final options = build();
    requestedPaths.add(options.path);

    final canned = _routes.entries
            .firstWhere(
              (e) => e.key != '*' && options.path.contains(e.key),
              orElse: () => MapEntry('*', _routes['*'] ?? const _Canned('')),
            )
            .value;

    final data = canned.json ? jsonDecode(canned.body) : canned.body;

    return Response<T>(
      requestOptions: options,
      statusCode: canned.status,
      data: data as T,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Not needed by these tests');
}
