import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/core/failures.dart';
import 'package:novelmas/sources/wtrlab_reader.dart';

/// Shapes taken from real wtr-lab responses (November 2026), trimmed.
void main() {
  final reader = <String, dynamic>{
    'success': true,
    'chapter': {'id': 60266731, 'order': 1, 'title': 'Chapter 1 I, the God of Redemption'},
    'tasks': [],
    'content_url': '/api/v2/reader/content/v1/ai/119852/60266731/en/abc/110/1796860800/sig',
  };

  final content = <String, dynamic>{
    'success': true,
    'data': {
      'raw_id': 119852,
      'status': 4,
      'data': {
        'body': [
          'Under the gentle sunlight a young man stood looking up at the Sky.',
          '',
          'A voice sounded from the phone, and ※6⛬ nodded firmly.',
        ],
        'title': 'Chapter 1: I, the ※3⛬',
        'glossary_data': {
          'terms': [
            ['Norman Abraham', '诺曼.亚伯拉罕'],
            ['all-things extractor', '万物提取器'],
            ['Ra', '拉'],
            ['God of Redemption', '救赎之神'],
            ['Thoth', '托特'],
            ['Anubis', '阿努比斯'],
            ['Chen Mo', '陈默'],
          ],
        },
      },
    },
  };

  test('the current shape points at a content URL on wtr-lab', () {
    expect(WtrLabReader.chapterData(reader), isNull);
    expect(
      WtrLabReader.contentUrl(reader).toString(),
      'https://wtr-lab.com/api/v2/reader/content/v1/ai/119852/60266731/en/abc/110/1796860800/sig',
    );
  });

  test('content is read with glossary names filled in and blanks dropped', () {
    final data = WtrLabReader.chapterData(content)!;
    expect(WtrLabReader.paragraphs(data), [
      'Under the gentle sunlight a young man stood looking up at the Sky.',
      'A voice sounded from the phone, and Chen Mo nodded firmly.',
    ]);
    expect(WtrLabReader.title(data), 'Chapter 1: I, the God of Redemption');
  });

  test('the older inline shape still works and has no content URL', () {
    final inline = {...content, 'tasks': []};
    expect(WtrLabReader.contentUrl(inline), isNull);
    expect(WtrLabReader.paragraphs(WtrLabReader.chapterData(inline)!), hasLength(2));
  });

  test('a placeholder with no matching term is dropped, not printed', () {
    expect(WtrLabReader.applyGlossary('Hello ※99⛬ there', {}), 'Hello  there');
    expect(WtrLabReader.applyGlossary('Plain text', {0: 'x'}), 'Plain text');
  });

  test('other marker symbols after the index are handled too', () {
    expect(WtrLabReader.applyGlossary('Meet ※0〓.', {0: 'Ra'}), 'Meet Ra.');
  });

  test('a string body is split into paragraphs', () {
    expect(WtrLabReader.paragraphs({'body': 'One\n\nTwo'}), ['One', 'Two']);
  });

  test('an encrypted body fails with a clear reason', () {
    expect(
      () => WtrLabReader.paragraphs({'body': 'arr:QUJD'}),
      throwsA(isA<ParseFailure>()),
    );
  });

  test('no body at all is an empty chapter, not a crash', () {
    expect(WtrLabReader.paragraphs({}), isEmpty);
  });
}
