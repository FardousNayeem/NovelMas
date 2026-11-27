import '../../data/db/app_database.dart';

/// How the library list is ordered.
enum LibrarySort {
  recent('Recently added'),
  title('Title'),
  progress('Least downloaded first');

  const LibrarySort(this.label);

  final String label;
}

/// Filters the library by a typed query and orders it.
///
/// The query matches title, author and site host, case-insensitive, so typing
/// "royal" finds every Royal Road novel. Kept apart from the widget so the
/// rules can be tested without pumping a list.
List<NovelRow> queryLibrary(
  List<NovelRow> novels, {
  String query = '',
  LibrarySort sort = LibrarySort.recent,
  int Function(NovelRow novel)? downloaded,
}) {
  final needle = query.trim().toLowerCase();
  final matches = needle.isEmpty
      ? novels.toList()
      : novels.where((n) => _haystack(n).contains(needle)).toList();

  double fraction(NovelRow n) {
    final total = n.advertisedChapters;
    if (total == 0) return 0;
    return (downloaded?.call(n) ?? 0) / total;
  }

  switch (sort) {
    case LibrarySort.recent:
      matches.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    case LibrarySort.title:
      matches.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case LibrarySort.progress:
      matches.sort((a, b) {
        final byFraction = fraction(a).compareTo(fraction(b));
        return byFraction != 0
            ? byFraction
            : a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
  }
  return matches;
}

String _haystack(NovelRow n) {
  final host = Uri.tryParse(n.url)?.host ?? '';
  return '${n.title} ${n.author} $host'.toLowerCase();
}
