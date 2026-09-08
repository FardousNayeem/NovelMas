import 'package:novelmas/net/http_service.dart';
import 'package:novelmas/sources/royalroad_source.dart';
import 'package:novelmas/sources/wtrlab_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// URL handling is pure and does not touch the network, so it can be tested
/// with an unusable HttpService — nothing here ever calls `send`.
late final RoyalRoadSource royalRoad;
late final WtrLabSource wtrLab;

void main() {
  setUpAll(() {
    royalRoad = RoyalRoadSource(_NullHttp());
    wtrLab = WtrLabSource(_NullHttp());
  });

  group('Royal Road URLs', () {
    test('recognises fiction pages only', () {
      expect(
        royalRoad.canHandle(Uri.parse('https://www.royalroad.com/fiction/123/x')),
        isTrue,
      );
      expect(
        royalRoad.canHandle(Uri.parse('https://www.royalroad.com/profile/1')),
        isFalse,
      );
      expect(
        royalRoad.canHandle(Uri.parse('https://wtr-lab.com/en/novel/1/x')),
        isFalse,
      );
    });

    test('strips a chapter suffix back to the fiction page', () {
      final normalised = royalRoad.normaliseNovelUrl(
        Uri.parse(
          'https://www.royalroad.com/fiction/123/some-title/chapter/999/ch-1',
        ),
      );
      expect(normalised.toString(), 'https://www.royalroad.com/fiction/123/some-title');
    });

    test('drops query parameters', () {
      final normalised = royalRoad.normaliseNovelUrl(
        Uri.parse('https://www.royalroad.com/fiction/123/some-title?utm=x'),
      );
      expect(normalised.toString(), 'https://www.royalroad.com/fiction/123/some-title');
    });

    test('handles a slugless URL', () {
      expect(
        royalRoad
            .normaliseNovelUrl(Uri.parse('https://www.royalroad.com/fiction/77'))
            .toString(),
        'https://www.royalroad.com/fiction/77',
      );
    });

    test('rejects a non-numeric fiction id', () {
      expect(
        royalRoad.normaliseNovelUrl(
          Uri.parse('https://www.royalroad.com/fiction/best/list'),
        ),
        isNull,
      );
    });
  });

  group('wtr-lab URLs', () {
    test('normalises the /novel/<rawId>/<slug> shape', () {
      expect(
        wtrLab
            .normaliseNovelUrl(
              Uri.parse('https://wtr-lab.com/en/novel/6503/a-title/chapter-12'),
            )
            .toString(),
        'https://wtr-lab.com/en/novel/6503/a-title',
      );
    });

    test('normalises the /serie-<id>/<slug> shape', () {
      expect(
        wtrLab
            .normaliseNovelUrl(
              Uri.parse('https://wtr-lab.com/en/serie-4769/a-title/chapter-1'),
            )
            .toString(),
        'https://wtr-lab.com/en/serie-4769/a-title',
      );
    });

    test('keeps a non-English locale', () {
      expect(
        wtrLab
            .normaliseNovelUrl(Uri.parse('https://wtr-lab.com/es/novel/1/x'))
            .toString(),
        'https://wtr-lab.com/es/novel/1/x',
      );
    });

    test('rejects a bare host with no novel in the path', () {
      expect(
        wtrLab.normaliseNovelUrl(Uri.parse('https://wtr-lab.com/en')),
        isNull,
      );
    });
  });

  group('source contracts', () {
    test('wtr-lab declares that it needs an account, Royal Road does not', () {
      // Drives whether the UI warns before queueing a job.
      expect(wtrLab.requiresLogin, isTrue);
      expect(royalRoad.requiresLogin, isFalse);
    });

    test('ids are the stable keys stored in the database', () {
      expect(royalRoad.id, 'royalroad');
      expect(wtrLab.id, 'wtrlab');
    });
  });
}

/// Stands in for HttpService without initialising it. Any accidental network
/// use in these tests will fail loudly rather than hit a real site.
class _NullHttp implements HttpService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('URL tests must not touch the network');
}
