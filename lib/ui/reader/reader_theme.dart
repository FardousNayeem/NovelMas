import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

/// How the reader tints the page.
///
/// A generated PDF has a white page baked into it — the `pdf` package draws on
/// white and there is no theme to ask. Rebuilding every volume in dark colours
/// would work but costs a full re-render of the whole library and leaves the
/// files unreadable in any other viewer, so the tint is applied at *display*
/// time instead: the page is rendered as written, then painted over.
///
/// Night mode is a colour inversion rather than a black background with white
/// text, because that is the only thing that can be done to a page whose
/// content is already flattened. Inversion turns black text on white into
/// near-white text on black, which is what a reader wants; it also inverts any
/// images, which for prose volumes is nothing.
enum ReaderTheme {
  paper('Paper', Icons.wb_sunny_outlined),
  sepia('Sepia', Icons.local_cafe_outlined),
  night('Night', Icons.nightlight_outlined);

  const ReaderTheme(this.label, this.icon);

  final String label;
  final IconData icon;

  static ReaderTheme fromName(String name) => values.firstWhere(
        (t) => t.name == name,
        orElse: () => ReaderTheme.night,
      );

  /// The surround behind the pages.
  Color get backgroundColor => switch (this) {
        ReaderTheme.paper => const Color(0xFF9E9E9E),
        ReaderTheme.sepia => const Color(0xFF6B5F4B),
        ReaderTheme.night => const Color(0xFF101012),
      };

  /// Chrome that sits over the page, so the bars match the page rather than
  /// the app.
  Brightness get chromeBrightness =>
      this == ReaderTheme.night ? Brightness.dark : Brightness.light;

  /// Painters applied over each rendered page, in order.
  ///
  /// Empty for [paper]: the cheapest correct answer is to leave the page
  /// alone.
  List<PdfViewerPagePaintCallback> get pagePainters => switch (this) {
        ReaderTheme.paper => const [],
        ReaderTheme.sepia => [_tint(const Color(0xFFF3E9D2), BlendMode.multiply)],
        ReaderTheme.night => [
            // Invert first: white page becomes black, black text becomes white.
            _tint(const Color(0xFFFFFFFF), BlendMode.difference),
            // Then take the glare off the now-pure-white text. Multiplying
            // after the inversion dims the text without lifting the black.
            _tint(const Color(0xFFD7D7DB), BlendMode.multiply),
          ],
      };

  static PdfViewerPagePaintCallback _tint(Color color, BlendMode mode) {
    return (ui.Canvas canvas, Rect pageRect, PdfPage page) {
      canvas.drawRect(
        pageRect,
        Paint()
          ..color = color
          ..blendMode = mode,
      );
    };
  }
}
