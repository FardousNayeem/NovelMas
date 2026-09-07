import 'package:html/dom.dart';

/// Turns a site's chapter markup into the restricted HTML subset the PDF
/// builder understands: `p`, `br`, `em`, `strong`, `h1`-`h6`, `blockquote`,
/// `hr`, and `p` carrying `class="center"`.
///
/// Two jobs matter here.
///
/// First, stripping the furniture — scripts, ads, share buttons — so the PDF
/// contains prose and nothing else.
///
/// Second, and less obvious: RoyalRoad seeds each chapter with a honeypot.
/// Every page ships an inline `<style>` naming one randomly generated class as
/// `display: none`, and the paragraphs carry random per-request class names.
/// The hidden paragraph is a theft marker. A naive `.text` grab bakes it into
/// the PDF, so the cleaner reads the page's own stylesheets and drops anything
/// they hide.
abstract final class ContentCleaner {
  static const _allowedTags = {
    'p',
    'br',
    'em',
    'i',
    'strong',
    'b',
    'blockquote',
    'hr',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
  };

  static const _dropTags = {
    'script',
    'style',
    'noscript',
    'iframe',
    'ins',
    'svg',
    'button',
    'form',
    'input',
    'video',
    'audio',
    'canvas',
    'aside',
    'nav',
  };

  /// Class names the document's own CSS hides. Collected from every `<style>`
  /// block in [document] before the content subtree is walked.
  static Set<String> hiddenClassNames(Document document) {
    final hidden = <String>{};
    for (final style in document.querySelectorAll('style')) {
      hidden.addAll(_hiddenSelectorsIn(style.text));
    }
    return hidden;
  }

  /// Extracts `.foo` class names from rules whose body hides the element.
  ///
  /// Deliberately narrow: it only understands flat class selectors, which is
  /// exactly the shape RoyalRoad emits. Anything more clever risks discarding
  /// real prose, and a false negative here is far cheaper than a false
  /// positive.
  static Set<String> _hiddenSelectorsIn(String css) {
    final found = <String>{};
    final rule = RegExp(r'([^{}]+)\{([^{}]*)\}', multiLine: true);
    for (final match in rule.allMatches(css)) {
      final selectors = match.group(1) ?? '';
      final body = (match.group(2) ?? '').toLowerCase();

      final hides = body.contains(RegExp(r'display\s*:\s*none')) ||
          body.contains(RegExp(r'visibility\s*:\s*hidden')) ||
          body.contains(RegExp(r'font-size\s*:\s*0\b')) ||
          body.contains(RegExp(r'opacity\s*:\s*0(\.0+)?\s*[;}]?'));
      if (!hides) continue;

      for (final selector in selectors.split(',')) {
        final trimmed = selector.trim();
        final classMatch =
            RegExp(r'^\.([A-Za-z0-9_-]+)$').firstMatch(trimmed);
        if (classMatch != null) found.add(classMatch.group(1)!);
      }
    }
    return found;
  }

  /// Cleans [content] into the restricted subset.
  ///
  /// [hiddenClasses] should come from [hiddenClassNames] on the *whole*
  /// document, not just the content node — the `<style>` block lives in the
  /// page head, outside the chapter container.
  static String clean(Element content, {Set<String> hiddenClasses = const {}}) {
    final root = content.clone(true);
    _prune(root, hiddenClasses);

    final buffer = StringBuffer();
    _renderChildren(root, buffer);

    // Collapse the runs of empty paragraphs that pruning leaves behind.
    final html = buffer
        .toString()
        .replaceAll(RegExp(r'(<p>\s*</p>\s*)+'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return html;
  }

  static void _prune(Element element, Set<String> hiddenClasses) {
    // Iterate over a copy: removing children mutates the live list.
    for (final child in element.children.toList()) {
      final tag = child.localName?.toLowerCase() ?? '';

      if (_dropTags.contains(tag)) {
        child.remove();
        continue;
      }

      if (_isHidden(child, hiddenClasses)) {
        child.remove();
        continue;
      }

      _prune(child, hiddenClasses);
    }
  }

  static bool _isHidden(Element element, Set<String> hiddenClasses) {
    if (element.classes.any(hiddenClasses.contains)) return true;

    final style = element.attributes['style']?.toLowerCase();
    if (style != null &&
        (style.contains(RegExp(r'display\s*:\s*none')) ||
            style.contains(RegExp(r'visibility\s*:\s*hidden')))) {
      return true;
    }

    if (element.attributes['aria-hidden'] == 'true') return true;
    if (element.attributes.containsKey('hidden')) return true;
    return false;
  }

  static void _renderChildren(Element parent, StringBuffer out) {
    for (final node in parent.nodes) {
      _renderNode(node, out);
    }
  }

  static void _renderNode(Node node, StringBuffer out) {
    if (node is Text) {
      out.write(escape(node.text));
      return;
    }
    if (node is! Element) return;

    final tag = node.localName?.toLowerCase() ?? '';

    if (tag == 'br' || tag == 'hr') {
      out.write('<$tag>');
      return;
    }

    if (!_allowedTags.contains(tag)) {
      // Unknown block-level wrappers (div, section, table…) still hold prose.
      // Keep the text, drop the tag, and separate blocks with a paragraph so
      // the PDF does not run them together.
      final isBlock = !const {'span', 'a', 'u', 's', 'small', 'sup', 'sub'}
          .contains(tag);
      if (isBlock) out.write('<p>');
      _renderChildren(node, out);
      if (isBlock) out.write('</p>');
      return;
    }

    final normalised = switch (tag) {
      'i' => 'em',
      'b' => 'strong',
      _ => tag,
    };

    // The one attribute worth carrying: RoyalRoad centres author notes and
    // scene breaks, and losing that makes the PDF read oddly.
    final centred = (node.attributes['style'] ?? '')
        .toLowerCase()
        .contains('text-align: center');
    final attr = centred && normalised == 'p' ? ' class="center"' : '';

    out.write('<$normalised$attr>');
    _renderChildren(node, out);
    out.write('</$normalised>');
  }

  /// Wraps already-plain paragraphs (wtr-lab returns a JSON array of lines)
  /// into the same restricted subset.
  static String fromParagraphs(Iterable<String> paragraphs) {
    final buffer = StringBuffer();
    for (final raw in paragraphs) {
      final text = raw.trim();
      if (text.isEmpty) continue;
      buffer.write('<p>${escape(text)}</p>');
    }
    return buffer.toString();
  }

  static String escape(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  /// Rough character count of the prose, for progress display and for spotting
  /// a chapter that came back suspiciously empty.
  static int textLength(String html) =>
      html.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim().length;
}
