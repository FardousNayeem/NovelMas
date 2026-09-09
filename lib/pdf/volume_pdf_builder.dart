import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/app_paths.dart';
import '../core/log.dart';
import '../data/db/app_database.dart';
import '../data/repos/library_repo.dart';
import 'chapter_layout.dart';
import 'pdf_fonts.dart';

class BuiltVolume {
  const BuiltVolume({
    required this.path,
    required this.pageCount,
    required this.byteSize,
    required this.chapterCount,
  });

  final String path;
  final int pageCount;
  final int byteSize;
  final int chapterCount;
}

class VolumePdfOptions {
  const VolumePdfOptions({
    this.fontSize = 11.5,
    this.pageFormatName = 'a5',
  });

  final double fontSize;
  final String pageFormatName;

  PdfPageFormat get pageFormat => switch (pageFormatName) {
        'a4' => PdfPageFormat.a4,
        'letter' => PdfPageFormat.letter,
        _ => PdfPageFormat.a5,
      };
}

/// Renders one volume — a contiguous run of downloaded chapters — into a
/// single PDF with a cover page, a linked table of contents and real PDF
/// bookmarks.
class VolumePdfBuilder {
  const VolumePdfBuilder();

  /// Builds the PDF for [volume] from [chapters].
  ///
  /// Only chapters with a stored body are included; a volume with gaps still
  /// builds, and the missing entries are called out in the contents so the
  /// reader is not left wondering where chapter 37 went.
  Future<BuiltVolume> build({
    required NovelRow novel,
    required VolumeRow volume,
    required List<ChapterRow> chapters,
    VolumePdfOptions options = const VolumePdfOptions(),
  }) async {
    final fonts = await PdfFonts.load();
    final ready = chapters
        .where((c) => c.status == ChapterStatus.downloaded && c.body != null)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    if (ready.isEmpty) {
      throw StateError('Volume ${volume.number} has no downloaded chapters');
    }

    final document = pw.Document(
      title: '${novel.title} — Volume ${volume.number}',
      author: novel.author.isEmpty ? null : novel.author,
      creator: 'NovelMas',
      subject: 'Chapters ${volume.startPosition}-${volume.endPosition}',
      theme: fonts.theme(options.fontSize),
    );

    final format = options.pageFormat;
    final bodyStyle = pw.TextStyle(
      font: fonts.regular,
      fontSize: options.fontSize,
      lineSpacing: options.fontSize * 0.45,
      fontFallback: fonts.fallbacks,
    );
    final chapterTitleStyle = pw.TextStyle(
      font: fonts.bold,
      fontSize: options.fontSize + 5,
      fontFallback: fonts.fallbacks,
    );
    final headingStyle = pw.TextStyle(
      font: fonts.bold,
      fontSize: options.fontSize + 1.5,
      fontFallback: fonts.fallbacks,
    );

    _addCoverAndContents(
      document,
      novel: novel,
      volume: volume,
      chapters: chapters,
      ready: ready,
      format: format,
      fonts: fonts,
      options: options,
    );

    // One MultiPage for the whole volume rather than one per chapter: it lets
    // a short chapter share a page with the next one's heading only when
    // there is genuinely room, and keeps the page numbering continuous.
    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: _margins(format),
        header: (context) => _runningHeader(
          context,
          novel.title,
          bodyStyle.copyWith(fontSize: options.fontSize - 2.5),
        ),
        footer: (context) => _footer(
          context,
          bodyStyle.copyWith(fontSize: options.fontSize - 2.5),
        ),
        build: (context) => [
          for (final chapter in ready)
            ..._chapterWidgets(
              chapter,
              bodyStyle: bodyStyle,
              titleStyle: chapterTitleStyle,
              headingStyle: headingStyle,
              spacing: options.fontSize * 0.55,
            ),
        ],
      ),
    );

    final bytes = await document.save();

    final dir = AppPaths.instance.novelDir(novel.folderName);
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, _fileName(novel, volume)));
    await file.writeAsBytes(bytes, flush: true);

    final pageCount = countPages(bytes);
    Log.info(
      'pdf',
      'Built volume ${volume.number} of "${novel.title}" — '
          '${ready.length} chapters, $pageCount pages, '
          '${(bytes.length / 1024).round()} KB',
    );

    return BuiltVolume(
      path: file.path,
      pageCount: pageCount,
      byteSize: bytes.length,
      chapterCount: ready.length,
    );
  }

  List<pw.Widget> _chapterWidgets(
    ChapterRow chapter, {
    required pw.TextStyle bodyStyle,
    required pw.TextStyle titleStyle,
    required pw.TextStyle headingStyle,
    required double spacing,
  }) {
    return [
      // Outline gives both the bookmark in the viewer's sidebar and the named
      // destination the contents page links to.
      pw.Outline(
        name: _anchor(chapter.position),
        title: '${chapter.position}. ${chapter.title}',
        level: 0,
        child: pw.Container(
          width: double.infinity,
          margin: pw.EdgeInsets.only(top: spacing * 3, bottom: spacing * 2),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Chapter ${chapter.position}',
                style: bodyStyle.copyWith(
                  fontSize: (bodyStyle.fontSize ?? 11) - 2,
                  color: PdfColors.grey600,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(chapter.title, style: titleStyle),
              pw.SizedBox(height: 4),
              pw.Divider(thickness: 0.6, color: PdfColors.grey400),
            ],
          ),
        ),
      ),
      ...ChapterLayout.build(
        chapter.body ?? '',
        body: bodyStyle,
        heading: headingStyle,
        paragraphSpacing: spacing,
      ),
    ];
  }

  void _addCoverAndContents(
    pw.Document document, {
    required NovelRow novel,
    required VolumeRow volume,
    required List<ChapterRow> chapters,
    required List<ChapterRow> ready,
    required PdfPageFormat format,
    required PdfFonts fonts,
    required VolumePdfOptions options,
  }) {
    final missing = chapters
        .where((c) => c.status != ChapterStatus.downloaded)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    final label = pw.TextStyle(
      font: fonts.regular,
      fontSize: options.fontSize - 1.5,
      color: PdfColors.grey700,
      fontFallback: fonts.fallbacks,
    );

    document.addPage(
      pw.Page(
        pageFormat: format,
        margin: _margins(format),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              novel.title,
              style: pw.TextStyle(
                font: fonts.bold,
                fontSize: options.fontSize + 12,
                fontFallback: fonts.fallbacks,
              ),
            ),
            if (novel.author.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text(novel.author, style: label.copyWith(fontSize: options.fontSize)),
            ],
            pw.SizedBox(height: 24),
            pw.Text(
              'Volume ${volume.number}',
              style: pw.TextStyle(
                font: fonts.bold,
                fontSize: options.fontSize + 6,
                fontFallback: fonts.fallbacks,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Chapters ${volume.startPosition}–${volume.endPosition}'
              '  ·  ${ready.length} included',
              style: label,
            ),
            pw.Spacer(),
            pw.Divider(thickness: 0.5, color: PdfColors.grey400),
            pw.SizedBox(height: 6),
            pw.Text('Downloaded from ${_hostOf(novel.url)}', style: label),
            pw.Text(
              'Generated by NovelMas on ${_today()} for offline reading',
              style: label,
            ),
          ],
        ),
      ),
    );

    // A manual contents list rather than `pw.TableOfContent`: that widget
    // reads the document outline, which is only populated once the content
    // pages have been laid out — so at the front of the document it would come
    // out empty. Links resolve by anchor name at save time, so forward
    // references are fine.
    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: _margins(format),
        build: (context) => [
          pw.Header(
            level: 0,
            text: 'Contents',
            textStyle: pw.TextStyle(
              font: fonts.bold,
              fontSize: options.fontSize + 5,
              fontFallback: fonts.fallbacks,
            ),
          ),
          pw.SizedBox(height: 8),
          for (final chapter in ready)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Link(
                destination: _anchor(chapter.position),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(
                      width: 34,
                      child: pw.Text(
                        '${chapter.position}.',
                        style: label.copyWith(color: PdfColors.grey600),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        chapter.title,
                        style: pw.TextStyle(
                          font: fonts.regular,
                          fontSize: options.fontSize - 0.5,
                          fontFallback: fonts.fallbacks,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (missing.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Divider(thickness: 0.5, color: PdfColors.grey400),
            pw.SizedBox(height: 6),
            pw.Text(
              'Not included in this volume',
              style: pw.TextStyle(
                font: fonts.bold,
                fontSize: options.fontSize - 0.5,
                fontFallback: fonts.fallbacks,
              ),
            ),
            pw.SizedBox(height: 4),
            for (final chapter in missing)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(
                  '${chapter.position}. ${chapter.title} '
                  '— ${_missingReason(chapter)}',
                  style: label,
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _missingReason(ChapterRow chapter) => switch (chapter.status) {
        ChapterStatus.locked => 'locked on this account',
        ChapterStatus.notReleased => 'not published yet',
        ChapterStatus.failed => chapter.lastError ?? 'download failed',
        ChapterStatus.skipped => 'skipped',
        _ => 'not downloaded',
      };

  static pw.Widget _runningHeader(
    pw.Context context,
    String title,
    pw.TextStyle style,
  ) {
    if (context.pageNumber == 1) return pw.SizedBox();
    return pw.Container(
      alignment: pw.Alignment.centerLeft,
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(title, style: style.copyWith(color: PdfColors.grey600)),
    );
  }

  static pw.Widget _footer(pw.Context context, pw.TextStyle style) =>
      pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 8),
        child: pw.Text(
          '${context.pageNumber}',
          style: style.copyWith(color: PdfColors.grey600),
        ),
      );

  static pw.EdgeInsets _margins(PdfPageFormat format) {
    // A5 is read on a phone, so it gets tighter margins than a printable A4.
    final horizontal = format.width < PdfPageFormat.a4.width ? 32.0 : 56.0;
    final vertical = format.width < PdfPageFormat.a4.width ? 34.0 : 52.0;
    return pw.EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
  }

  static String _anchor(int position) => 'ch$position';

  /// The novel already names the folder, but the title is repeated in the file
  /// so the PDF still identifies itself once shared or exported elsewhere.
  static String _fileName(NovelRow novel, VolumeRow volume) {
    final stem = LibraryRepo.sanitiseFolderName(novel.title);
    final number = volume.number.toString().padLeft(2, '0');
    return '$stem - Vol $number '
        '(Ch ${volume.startPosition}-${volume.endPosition}).pdf';
  }

  static String _hostOf(String url) {
    try {
      return Uri.parse(url).host;
    } on FormatException {
      return url;
    }
  }

  static String _today() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// The `pdf` package does not report a page count, so read it back out of
  /// the serialised document.
  ///
  /// The page tree node states the total directly — `/Type/Pages … /Count N` —
  /// which beats tallying page objects: it needs no scan of the whole file and
  /// cannot be thrown off by the compressed content streams in between. Note
  /// the writer emits these dictionaries without spaces (`/Type/Page`, not
  /// `/Type /Page`), which is easy to get wrong and silently returns zero.
  @visibleForTesting
  static int countPages(List<int> bytes) {
    // The tree node sits near the start, so only the head needs decoding.
    final head = bytes.length > 64 << 10 ? bytes.sublist(0, 64 << 10) : bytes;
    final text = String.fromCharCodes(head);

    final match =
        RegExp(r'/Type\s*/Pages\b[^>]*?/Count\s+(\d+)').firstMatch(text);
    if (match != null) {
      final count = int.tryParse(match.group(1)!);
      if (count != null && count > 0) return count;
    }

    // Fallback: tally the individual page objects.
    //
    // Scanned in windows rather than decoding the whole file at once: a
    // 900-chapter volume runs to tens of megabytes, and turning all of it into
    // one Dart string doubles that in memory for a number we only need
    // approximately. The overlap is longer than the pattern, so no match can
    // fall down the gap between windows.
    final pageObject = RegExp(r'/Type\s*/Page(?![s\w])');
    const window = 1 << 20;
    const overlap = 64;

    var count = 0;
    var start = 0;
    while (start < bytes.length) {
      final end = (start + window).clamp(0, bytes.length);
      final chunk = String.fromCharCodes(bytes.sublist(start, end));
      count += pageObject.allMatches(chunk).length;
      if (end == bytes.length) break;
      start = end - overlap;
    }
    return count;
  }
}
