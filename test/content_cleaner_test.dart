import 'package:novelmas/sources/content_cleaner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;

void main() {
  group('hidden-class detection', () {
    test('finds a class hidden by display:none', () {
      final document = html_parser.parse('''
        <html><head><style>
          .cjY1NDc3MDJk { display: none; speak: never; }
        </style></head><body><div id="c"><p>Real</p></div></body></html>
      ''');

      expect(
        ContentCleaner.hiddenClassNames(document),
        contains('cjY1NDc3MDJk'),
      );
    });

    test('also catches visibility:hidden and zero opacity', () {
      final document = html_parser.parse('''
        <style>
          .a { visibility: hidden; }
          .b { opacity: 0; }
          .c { font-size: 0; }
          .visible { color: red; }
        </style>
      ''');

      final hidden = ContentCleaner.hiddenClassNames(document);
      expect(hidden, containsAll(<String>['a', 'b', 'c']));
      expect(hidden, isNot(contains('visible')));
    });

    test('ignores compound selectors rather than over-matching', () {
      // Dropping everything with class "note" because `.wrap .note` is hidden
      // would throw away real prose. A false positive is far worse than a miss.
      final document = html_parser.parse(
        '<style>.wrap .note { display: none; }</style>',
      );
      expect(ContentCleaner.hiddenClassNames(document), isEmpty);
    });
  });

  group('clean', () {
    test('drops the honeypot paragraph the page hides', () {
      final document = html_parser.parse('''
        <html><head><style>.trap{display:none;}</style></head>
        <body><div class="chapter-content">
          <p class="rs1">First line.</p>
          <p class="trap">If you are reading this it was stolen.</p>
          <p class="rs2">Second line.</p>
        </div></body></html>
      ''');

      final content = document.querySelector('.chapter-content')!;
      final cleaned = ContentCleaner.clean(
        content,
        hiddenClasses: ContentCleaner.hiddenClassNames(document),
      );

      expect(cleaned, contains('First line.'));
      expect(cleaned, contains('Second line.'));
      expect(cleaned, isNot(contains('stolen')));
    });

    test('strips inline-hidden and aria-hidden nodes too', () {
      final document = html_parser.parse('''
        <div id="c">
          <p>Keep.</p>
          <p style="display: none">Drop inline.</p>
          <p aria-hidden="true">Drop aria.</p>
        </div>
      ''');

      final cleaned = ContentCleaner.clean(document.querySelector('#c')!);
      expect(cleaned, contains('Keep.'));
      expect(cleaned, isNot(contains('Drop')));
    });

    test('removes scripts, ads and other furniture', () {
      final document = html_parser.parse('''
        <div id="c">
          <script>track();</script>
          <ins class="adsbygoogle"></ins>
          <p>Prose.</p>
        </div>
      ''');

      final cleaned = ContentCleaner.clean(document.querySelector('#c')!);
      expect(cleaned, contains('Prose.'));
      expect(cleaned, isNot(contains('track')));
      expect(cleaned, isNot(contains('adsbygoogle')));
    });

    test('normalises b/i to strong/em and keeps centring', () {
      final document = html_parser.parse('''
        <div id="c">
          <p style="text-align: center"><b>Bold</b> and <i>slanted</i></p>
        </div>
      ''');

      final cleaned = ContentCleaner.clean(document.querySelector('#c')!);
      expect(cleaned, contains('<strong>Bold</strong>'));
      expect(cleaned, contains('<em>slanted</em>'));
      expect(cleaned, contains('class="center"'));
    });

    test('escapes markup that appears in the prose itself', () {
      final document = html_parser.parse(
        '<div id="c"><p>Use &lt;fireball&gt; &amp; run</p></div>',
      );

      final cleaned = ContentCleaner.clean(document.querySelector('#c')!);
      expect(cleaned, contains('&lt;fireball&gt;'));
      expect(cleaned, contains('&amp;'));
    });
  });

  group('fromParagraphs', () {
    test('wraps plain lines and drops blank ones', () {
      final html = ContentCleaner.fromParagraphs(['One', '  ', '', 'Two']);
      expect(html, '<p>One</p><p>Two</p>');
    });

    test('escapes angle brackets from the source', () {
      expect(
        ContentCleaner.fromParagraphs(['a < b']),
        '<p>a &lt; b</p>',
      );
    });
  });

  group('textLength', () {
    test('counts prose, not tags', () {
      expect(ContentCleaner.textLength('<p><strong>abc</strong></p>'), 3);
    });

    test('is zero for markup with no text', () {
      expect(ContentCleaner.textLength('<p></p><hr>'), 0);
    });
  });
}
