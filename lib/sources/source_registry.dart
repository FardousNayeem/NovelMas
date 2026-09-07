import '../net/http_service.dart';
import 'generic_source.dart';
import 'novel_source.dart';
import 'royalroad_source.dart';
import 'wtrlab_source.dart';

/// The set of sites the app knows how to read.
///
/// Everything else looks sources up through here, so supporting another site
/// is one class plus one line in [_build].
class SourceRegistry {
  SourceRegistry._(this._sources);

  final List<NovelSource> _sources;

  static SourceRegistry? _instance;
  static SourceRegistry get instance {
    final i = _instance;
    if (i == null) throw StateError('SourceRegistry.init() must run first');
    return i;
  }

  static SourceRegistry init(HttpService http) =>
      _instance = SourceRegistry._(_build(http));

  /// Order matters: [GenericSource] claims any URL, so it must come last or it
  /// would shadow every dedicated source.
  static List<NovelSource> _build(HttpService http) => [
        RoyalRoadSource(http),
        WtrLabSource(http),
        GenericSource(http),
      ];

  /// Sources with real, site-specific support — everything except the generic
  /// fallback. Used where showing "Other site" would be meaningless, such as
  /// the browser's shortcut bar.
  List<NovelSource> get dedicated =>
      _sources.where((s) => s.id != GenericSource.sourceId).toList();

  List<NovelSource> get all => List.unmodifiable(_sources);

  NovelSource? byId(String id) {
    for (final source in _sources) {
      if (source.id == id) return source;
    }
    return null;
  }

  NovelSource requireById(String id) {
    final source = byId(id);
    if (source == null) throw StateError('Unknown source "$id"');
    return source;
  }

  /// Finds the source that recognises [url], if any.
  NovelSource? forUrl(Uri url) {
    for (final source in _sources) {
      if (source.canHandle(url)) return source;
    }
    return null;
  }

  /// Accepts what a user is likely to paste — bare hosts, missing scheme,
  /// surrounding whitespace — and returns the source plus a canonical URL.
  ({NovelSource source, Uri url})? resolve(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;
    if (!text.startsWith('http://') && !text.startsWith('https://')) {
      text = 'https://$text';
    }

    final Uri parsed;
    try {
      parsed = Uri.parse(text);
    } on FormatException {
      return null;
    }
    if (parsed.host.isEmpty) return null;

    final source = forUrl(parsed);
    if (source == null) return null;

    final canonical = source.normaliseNovelUrl(parsed);
    if (canonical == null) return null;

    return (source: source, url: canonical);
  }
}
