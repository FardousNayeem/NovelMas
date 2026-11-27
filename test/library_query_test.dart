import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/data/db/app_database.dart';
import 'package:novelmas/ui/library/library_query.dart';

void main() {
  NovelRow novel(
    int id,
    String title, {
    String author = '',
    String url = 'https://www.royalroad.com/fiction/1/x',
    int chapters = 10,
  }) => NovelRow(
    id: id,
    sourceId: 'royalroad',
    sourceKey: '$id',
    title: title,
    author: author,
    description: '',
    url: url,
    folderName: 'n$id',
    advertisedChapters: chapters,
    chaptersPerVolume: 50,
    addedAt: DateTime(2026, 1, id),
  );

  final rows = [
    novel(1, 'beta', author: 'Ann'),
    novel(2, 'Alpha', url: 'https://wtr-lab.com/en/novel/2/alpha'),
    novel(3, 'Gamma', author: 'Bob', chapters: 0),
  ];
  final counts = {1: 10, 2: 3, 3: 0};
  int downloaded(NovelRow n) => counts[n.id]!;

  List<int> ids(List<NovelRow> list) => [for (final n in list) n.id];

  test('empty query keeps every novel, newest first', () {
    expect(ids(queryLibrary(rows)), [3, 2, 1]);
  });

  test('query matches title, author and host, ignoring case', () {
    expect(ids(queryLibrary(rows, query: 'ALPHA')), [2]);
    expect(ids(queryLibrary(rows, query: 'bob')), [3]);
    expect(ids(queryLibrary(rows, query: 'wtr-lab')), [2]);
    expect(ids(queryLibrary(rows, query: '  nothing  ')), isEmpty);
  });

  test('title sort ignores case', () {
    expect(ids(queryLibrary(rows, sort: LibrarySort.title)), [2, 1, 3]);
  });

  test('progress sort puts the least downloaded first', () {
    expect(
      ids(
        queryLibrary(rows, sort: LibrarySort.progress, downloaded: downloaded),
      ),
      [3, 2, 1],
    );
  });

  test('does not reorder the input list', () {
    queryLibrary(rows, sort: LibrarySort.title);
    expect(ids(rows), [1, 2, 3]);
  });
}
