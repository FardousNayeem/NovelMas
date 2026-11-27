import '../core/failures.dart';

/// Reads wtr-lab's reader responses into a chapter title and paragraphs.
///
/// The reader API has had two shapes, and both are handled:
///
/// * Inline: `POST /api/reader/get` answers with the text in
///   `data.data.body`.
/// * Two-step (current): the same call answers with chapter metadata and a
///   signed `content_url`. A `GET` on that URL returns the inline shape.
///
/// Either way the text may carry glossary placeholders such as `※6⛬`, which
/// stand for `data.data.glossary_data.terms[6][0]`, the English name of a
/// character, place or item. Left alone they end up in the PDF as noise.
abstract final class WtrLabReader {
  /// The signed URL that holds the chapter text, or null when the response
  /// carries the text inline.
  static Uri? contentUrl(Map<String, dynamic> payload) {
    final raw = payload['content_url'];
    if (raw is! String || raw.trim().isEmpty) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    return uri.hasScheme ? uri : Uri.parse('https://wtr-lab.com').resolveUri(uri);
  }

  /// The inner object holding `body`, `title` and `glossary_data`, from
  /// either the reader response or the content URL response.
  static Map<String, dynamic>? chapterData(Map<String, dynamic> payload) =>
      _asMap(_asMap(payload['data'])?['data']);

  /// Paragraphs with glossary placeholders replaced, blank lines dropped.
  ///
  /// Returns an empty list when there is no body. Throws [ParseFailure] when
  /// the body is there but not readable text, so the failure says why instead
  /// of reporting an empty chapter.
  static List<String> paragraphs(Map<String, dynamic> data) {
    final body = data['body'];
    if (body == null) return const [];
    if (body is String) {
      if (body.startsWith('arr:') || body.startsWith('enc:')) {
        throw const ParseFailure(
          'wtr-lab sent this chapter encrypted, which NovelMas cannot read yet',
        );
      }
      return _clean(body.split('\n'), data);
    }
    if (body is List) {
      return _clean(body.map((line) => line?.toString() ?? ''), data);
    }
    throw ParseFailure('Unexpected chapter body type: ${body.runtimeType}');
  }

  /// The chapter title with glossary placeholders replaced, or null.
  static String? title(Map<String, dynamic>? data) {
    final raw = (data?['title'] as String?)?.trim();
    if (raw == null || raw.isEmpty) return null;
    return applyGlossary(raw, glossaryTerms(data!));
  }

  /// `index -> English term` from `glossary_data.terms`, where each entry is
  /// `[english, original]` (some older entries are a bare string).
  static Map<int, String> glossaryTerms(Map<String, dynamic> data) {
    final terms = _asMap(data['glossary_data'])?['terms'];
    if (terms is! List) return const {};
    final out = <int, String>{};
    for (var i = 0; i < terms.length; i++) {
      final entry = terms[i];
      final english = switch (entry) {
        List() when entry.isNotEmpty => entry.first?.toString(),
        String() => entry,
        _ => null,
      };
      if (english != null && english.trim().isNotEmpty) out[i] = english.trim();
    }
    return out;
  }

  /// `※` + index + one marker symbol (the site has used `⛬` and others).
  static final _placeholder = RegExp(r'※(\d+)[^\s\w]');

  /// Replaces placeholders with their term. One with no matching term is
  /// dropped rather than printed as `※12⛬`.
  static String applyGlossary(String text, Map<int, String> terms) {
    if (!text.contains('※')) return text;
    return text.replaceAllMapped(
      _placeholder,
      (m) => terms[int.parse(m.group(1)!)] ?? '',
    );
  }

  static List<String> _clean(Iterable<String> lines, Map<String, dynamic> data) {
    final terms = glossaryTerms(data);
    return [
      for (final line in lines)
        if (line.trim().isNotEmpty) applyGlossary(line, terms).trim(),
    ];
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    return null;
  }
}
