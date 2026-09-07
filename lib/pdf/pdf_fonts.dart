import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/log.dart';

/// Fonts for generated PDFs.
///
/// The built-in Helvetica the `pdf` package falls back to is Latin-1 only, so
/// anything outside that range — a Chinese chapter title carried through from
/// wtr-lab, a stray typographic dash — renders as a blank box. Noto Sans is
/// bundled to cover normal prose.
///
/// CJK is deliberately *not* bundled: a full Noto Sans SC is around ten
/// megabytes and most downloaded text is already translated. Drop a
/// `NotoSansSC-Regular.ttf` into `assets/fonts/` and it is picked up as a
/// fallback automatically.
class PdfFonts {
  PdfFonts._({
    required this.regular,
    required this.bold,
    required this.italic,
    required this.boldItalic,
    required this.fallbacks,
  });

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font italic;
  final pw.Font boldItalic;
  final List<pw.Font> fallbacks;

  static PdfFonts? _cached;

  /// Loads and caches. Safe to call repeatedly; the TTFs are parsed once.
  static Future<PdfFonts> load() async {
    final cached = _cached;
    if (cached != null) return cached;

    final regular = await _tryLoad('assets/fonts/NotoSans-Regular.ttf');
    if (regular == null) {
      Log.warn(
        'pdf',
        'Bundled fonts missing — falling back to Helvetica, which cannot '
            'render non-Latin characters.',
      );
      return _cached = PdfFonts._(
        regular: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        boldItalic: pw.Font.helveticaBoldOblique(),
        fallbacks: const [],
      );
    }

    final bold = await _tryLoad('assets/fonts/NotoSans-Bold.ttf') ?? regular;
    final italic =
        await _tryLoad('assets/fonts/NotoSans-Italic.ttf') ?? regular;
    final boldItalic =
        await _tryLoad('assets/fonts/NotoSans-BoldItalic.ttf') ?? bold;

    final fallbacks = <pw.Font>[];
    for (final name in const [
      'NotoSansSC-Regular.ttf',
      'NotoSansJP-Regular.ttf',
    ]) {
      final font = await _tryLoad('assets/fonts/$name');
      if (font != null) fallbacks.add(font);
    }

    return _cached = PdfFonts._(
      regular: regular,
      bold: bold,
      italic: italic,
      boldItalic: boldItalic,
      fallbacks: fallbacks,
    );
  }

  static Future<pw.Font?> _tryLoad(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return pw.Font.ttf(data);
    } catch (_) {
      // Absent optional font. Not an error — the fallback list is opt-in.
      return null;
    }
  }

  pw.ThemeData theme(double baseSize) => pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        italic: italic,
        boldItalic: boldItalic,
        fontFallback: fallbacks,
      ).copyWith(
        defaultTextStyle: pw.TextStyle(font: regular, fontSize: baseSize),
      );
}
