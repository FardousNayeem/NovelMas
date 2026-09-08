import 'package:novelmas/pdf/chapter_layout.dart';
import 'package:novelmas/pdf/volume_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Sample prose is invented for the test; nothing here comes from a real novel.
const _body = '''
<p>The lamp guttered twice before it caught.</p>
<p class="center">* * *</p>
<p>She said <em>nothing</em> at all, and then said <strong>everything</strong>.</p>
<blockquote>A quoted aside.</blockquote>
<h2>A section break</h2>
<hr>
<p>Line one<br>line two after a break.</p>
''';

pw.TextStyle get _bodyStyle => pw.TextStyle(font: pw.Font.helvetica(), fontSize: 11);
pw.TextStyle get _headingStyle =>
    pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 13);

void main() {
  group('ChapterLayout', () {
    test('produces a widget per block', () {
      final widgets = ChapterLayout.build(
        _body,
        body: _bodyStyle,
        heading: _headingStyle,
        paragraphSpacing: 6,
      );
      // 4 paragraphs + blockquote + heading + rule.
      expect(widgets.length, 7);
    });

    test('ignores empty and whitespace-only paragraphs', () {
      final widgets = ChapterLayout.build(
        '<p></p><p>   </p><p>Real</p>',
        body: _bodyStyle,
        heading: _headingStyle,
        paragraphSpacing: 6,
      );
      expect(widgets.length, 1);
    });

    test('returns nothing for an empty body rather than throwing', () {
      expect(
        ChapterLayout.build(
          '',
          body: _bodyStyle,
          heading: _headingStyle,
          paragraphSpacing: 6,
        ),
        isEmpty,
      );
    });

    test('keeps text from tags it does not recognise', () {
      // The cleaner should have stripped these, but a source change must
      // degrade to "prose survives", never "chapter comes out blank".
      final widgets = ChapterLayout.build(
        '<div><table><tr><td>Salvaged text</td></tr></table></div>',
        body: _bodyStyle,
        heading: _headingStyle,
        paragraphSpacing: 6,
      );
      expect(widgets, isNotEmpty);
    });
  });

  group('document generation', () {
    test('renders a real, multi-page PDF with working bookmarks', () async {
      final document = pw.Document(title: 'Test Volume');

      document.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a5,
          build: (context) => [
            for (var chapter = 1; chapter <= 6; chapter++) ...[
              pw.Outline(
                name: 'ch$chapter',
                title: 'Chapter $chapter',
                level: 0,
                child: pw.Text(
                  'Chapter $chapter',
                  style: _headingStyle,
                ),
              ),
              // Repeat the body so the document is forced past one page.
              for (var i = 0; i < 4; i++)
                ...ChapterLayout.build(
                  _body,
                  body: _bodyStyle,
                  heading: _headingStyle,
                  paragraphSpacing: 6,
                ),
            ],
          ],
        ),
      );

      final bytes = await document.save();

      // A real PDF, not an empty buffer.
      expect(bytes.length, greaterThan(1000));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');

      final text = String.fromCharCodes(bytes);
      // Note: written without a space. Assuming `/Type /Page` here is exactly
      // the mistake that made the page counter return zero.
      expect(text, contains('/Type/Page'));
      // Outlines are what the reader's chapter jump-list reads.
      expect(text, contains('/Outlines'));

      // The count reported to the library must match the page tree, and must
      // not be the zero a wrong needle would silently produce.
      final declared = int.parse(
        RegExp(r'/Type\s*/Pages\b[^>]*?/Count\s+(\d+)')
            .firstMatch(text)!
            .group(1)!,
      );
      expect(declared, greaterThan(1));
      expect(VolumePdfBuilder.countPages(bytes), declared);
    });

    test('countPages returns zero for something that is not a PDF', () {
      expect(VolumePdfBuilder.countPages('not a pdf at all'.codeUnits), 0);
    });

    test('a forward Link to an anchor defined later still resolves', () async {
      // The contents page is emitted before the chapters it points at, so
      // forward references must survive save().
      final document = pw.Document();

      document.addPage(
        pw.Page(
          build: (context) =>
              pw.Link(destination: 'ch1', child: pw.Text('Go to chapter 1')),
        ),
      );
      document.addPage(
        pw.Page(
          build: (context) => pw.Outline(
            name: 'ch1',
            title: 'Chapter 1',
            child: pw.Text('Chapter 1'),
          ),
        ),
      );

      final bytes = await document.save();
      expect(bytes.length, greaterThan(500));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });
}
