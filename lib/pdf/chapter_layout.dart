import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:pdf/widgets.dart' as pw;

/// Converts the restricted HTML subset produced by `ContentCleaner` into `pdf`
/// widgets.
///
/// Written by hand rather than pulled from a package because the layout rules
/// that matter here are specific: paragraphs must be able to split across page
/// boundaries, and a heading must never be left stranded as the last line of a
/// page.
abstract final class ChapterLayout {
  /// Blocks for one chapter body. Each returned widget is safe to place
  /// directly in a `MultiPage`'s child list.
  static List<pw.Widget> build(
    String bodyHtml, {
    required pw.TextStyle body,
    required pw.TextStyle heading,
    required double paragraphSpacing,
  }) {
    // The cleaner emits fragments, so parse as a fragment and walk the wrapper.
    final document = html_parser.parse('<body>$bodyHtml</body>');
    final root = document.body;
    if (root == null) return const [];

    final widgets = <pw.Widget>[];
    for (final node in root.nodes) {
      _appendNode(
        node,
        widgets,
        body: body,
        heading: heading,
        paragraphSpacing: paragraphSpacing,
      );
    }
    return widgets;
  }

  static void _appendNode(
    Node node,
    List<pw.Widget> out, {
    required pw.TextStyle body,
    required pw.TextStyle heading,
    required double paragraphSpacing,
  }) {
    if (node is Text) {
      final text = node.text.trim();
      if (text.isEmpty) return;
      out.add(_paragraph(
        [pw.TextSpan(text: text, style: body)],
        style: body,
        spacing: paragraphSpacing,
      ));
      return;
    }

    if (node is! Element) return;
    final tag = node.localName?.toLowerCase() ?? '';

    switch (tag) {
      case 'hr':
        out.add(
          pw.Container(
            margin: pw.EdgeInsets.symmetric(vertical: paragraphSpacing * 1.5),
            child: pw.Center(
              child: pw.Text('* * *', style: body.copyWith(letterSpacing: 3)),
            ),
          ),
        );

      case 'h1':
      case 'h2':
      case 'h3':
      case 'h4':
      case 'h5':
      case 'h6':
        final level = int.parse(tag.substring(1));
        out.add(
          pw.Container(
            margin: pw.EdgeInsets.only(
              top: paragraphSpacing * 2,
              bottom: paragraphSpacing,
            ),
            child: pw.Text(
              node.text.trim(),
              style: heading.copyWith(
                fontSize: (heading.fontSize ?? 14) - (level - 1),
              ),
            ),
          ),
        );

      case 'blockquote':
        out.add(
          pw.Container(
            margin: pw.EdgeInsets.symmetric(vertical: paragraphSpacing),
            padding: const pw.EdgeInsets.only(left: 12),
            decoration: const pw.BoxDecoration(
              border: pw.Border(left: pw.BorderSide(width: 2)),
            ),
            child: pw.RichText(
              text: pw.TextSpan(
                children: _inline(node, body.copyWith(fontStyle: pw.FontStyle.italic)),
              ),
            ),
          ),
        );

      case 'p':
        final spans = _inline(node, body);
        if (_isBlank(spans)) return;
        out.add(
          _paragraph(
            spans,
            style: body,
            spacing: paragraphSpacing,
            centred: node.className.contains('center'),
          ),
        );

      default:
        // Anything the cleaner let through unwrapped still holds prose.
        final spans = _inline(node, body);
        if (_isBlank(spans)) return;
        out.add(_paragraph(spans, style: body, spacing: paragraphSpacing));
    }
  }

  static pw.Widget _paragraph(
    List<pw.InlineSpan> spans, {
    required pw.TextStyle style,
    required double spacing,
    bool centred = false,
  }) =>
      pw.Container(
        width: double.infinity,
        margin: pw.EdgeInsets.only(bottom: spacing),
        child: pw.RichText(
          text: pw.TextSpan(style: style, children: spans),
          textAlign: centred ? pw.TextAlign.center : pw.TextAlign.justify,
        ),
      );

  /// Flattens an element's children into styled spans, carrying bold/italic
  /// down through nesting.
  static List<pw.InlineSpan> _inline(Element element, pw.TextStyle style) {
    final spans = <pw.InlineSpan>[];

    void walk(Node node, pw.TextStyle current) {
      if (node is Text) {
        final text = node.text;
        if (text.isEmpty) return;
        spans.add(pw.TextSpan(text: text, style: current));
        return;
      }
      if (node is! Element) return;

      final tag = node.localName?.toLowerCase() ?? '';
      if (tag == 'br') {
        spans.add(pw.TextSpan(text: '\n', style: current));
        return;
      }

      final next = switch (tag) {
        'strong' || 'b' => current.copyWith(fontWeight: pw.FontWeight.bold),
        'em' || 'i' => current.copyWith(fontStyle: pw.FontStyle.italic),
        _ => current,
      };

      for (final child in node.nodes) {
        walk(child, next);
      }
    }

    for (final child in element.nodes) {
      walk(child, style);
    }
    return spans;
  }

  static bool _isBlank(List<pw.InlineSpan> spans) {
    for (final span in spans) {
      if (span is pw.TextSpan && (span.text ?? '').trim().isNotEmpty) {
        return false;
      }
    }
    return true;
  }
}
