import 'package:drift/drift.dart';

import '../../sources/novel_source.dart';
import '../db/app_database.dart';

/// Reads and writes novels, chapters and volumes.
class LibraryRepo {
  LibraryRepo(this._db);

  final AppDatabase _db;

  Stream<List<NovelRow>> watchNovels() => (_db.select(_db.novels)
        ..orderBy([(n) => OrderingTerm.desc(n.addedAt)]))
      .watch();

  Future<NovelRow?> findNovel(String sourceId, String sourceKey) =>
      (_db.select(_db.novels)
            ..where((n) => n.sourceId.equals(sourceId))
            ..where((n) => n.sourceKey.equals(sourceKey)))
          .getSingleOrNull();

  /// Downloaded-chapter count per novel, as a live map.
  ///
  /// One grouped query rather than a count per row: the library list would
  /// otherwise fire N queries every time any chapter changed.
  Stream<Map<int, int>> watchDownloadedCounts() {
    final count = _db.chapters.id.count();
    final query = _db.selectOnly(_db.chapters)
      ..addColumns([_db.chapters.novelId, count])
      ..where(_db.chapters.status.equalsValue(ChapterStatus.downloaded))
      ..groupBy([_db.chapters.novelId]);

    return query.watch().map((rows) => {
          for (final row in rows)
            row.read(_db.chapters.novelId)!: row.read(count) ?? 0,
        });
  }

  Future<NovelRow?> novelById(int id) =>
      (_db.select(_db.novels)..where((n) => n.id.equals(id)))
          .getSingleOrNull();

  Stream<NovelRow?> watchNovel(int id) =>
      (_db.select(_db.novels)..where((n) => n.id.equals(id)))
          .watchSingleOrNull();

  /// Inserts the novel, or refreshes the metadata of one already saved.
  /// Returns its local id either way.
  Future<int> upsertNovel(SourceNovel novel) async {
    final existing = await findNovel(novel.sourceId, novel.sourceKey);

    if (existing != null) {
      await (_db.update(_db.novels)..where((n) => n.id.equals(existing.id)))
          .write(
        NovelsCompanion(
          title: Value(novel.title),
          author: Value(novel.author),
          description: Value(novel.description),
          coverUrl: Value(novel.coverUrl),
          url: Value(novel.url),
          advertisedChapters: Value(novel.advertisedChapters),
        ),
      );
      return existing.id;
    }

    return _db.into(_db.novels).insert(
          NovelsCompanion.insert(
            sourceId: novel.sourceId,
            sourceKey: novel.sourceKey,
            title: novel.title,
            url: novel.url,
            author: Value(novel.author),
            description: Value(novel.description),
            coverUrl: Value(novel.coverUrl),
            advertisedChapters: Value(novel.advertisedChapters),
            folderName: Value(await _allocateFolderName(novel.title)),
          ),
        );
  }

  /// Picks a folder name for a new novel: the title, made safe for a
  /// filesystem, with a numeric suffix if another novel already holds it.
  Future<String> _allocateFolderName(String title) async {
    final base = sanitiseFolderName(title);

    final taken = <String>{
      for (final row in await _db.select(_db.novels).get()) row.folderName,
    };

    if (!taken.contains(base)) return base;
    for (var n = 2; n < 1000; n++) {
      final candidate = '$base ($n)';
      if (!taken.contains(candidate)) return candidate;
    }
    // Absurd number of same-titled novels; fall back to something unique.
    return '$base ${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Strips characters that Windows, Android and Linux variously reject or
  /// treat specially, and trims the trailing dots and spaces Windows silently
  /// drops from directory names.
  static String sanitiseFolderName(String title) {
    var name = title
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Windows reserves these regardless of extension.
    const reserved = {
      'CON', 'PRN', 'AUX', 'NUL',
      'COM1', 'COM2', 'COM3', 'COM4', 'COM5', 'COM6', 'COM7', 'COM8', 'COM9',
      'LPT1', 'LPT2', 'LPT3', 'LPT4', 'LPT5', 'LPT6', 'LPT7', 'LPT8', 'LPT9',
    };
    if (reserved.contains(name.toUpperCase())) name = '_$name';

    // Keep well under the 255-byte limit once a long PDF filename is joined on.
    if (name.length > 80) name = name.substring(0, 80).trim();

    name = name.replaceAll(RegExp(r'[. ]+$'), '');
    return name.isEmpty ? 'Untitled novel' : name;
  }

  Future<void> deleteNovel(int novelId) =>
      (_db.delete(_db.novels)..where((n) => n.id.equals(novelId))).go();

  Future<void> setChaptersPerVolume(int novelId, int size) =>
      (_db.update(_db.novels)..where((n) => n.id.equals(novelId)))
          .write(NovelsCompanion(chaptersPerVolume: Value(size)));

  // ---------------------------------------------------------------- chapters

  Stream<List<ChapterRow>> watchChapters(int novelId) =>
      (_db.select(_db.chapters)
            ..where((c) => c.novelId.equals(novelId))
            ..orderBy([(c) => OrderingTerm.asc(c.position)]))
          .watch();

  Future<List<ChapterRow>> chapters(int novelId) => (_db.select(_db.chapters)
        ..where((c) => c.novelId.equals(novelId))
        ..orderBy([(c) => OrderingTerm.asc(c.position)]))
      .get();

  Future<List<ChapterRow>> chaptersInRange(
    int novelId,
    int start,
    int end,
  ) =>
      (_db.select(_db.chapters)
            ..where((c) => c.novelId.equals(novelId))
            ..where((c) => c.position.isBetweenValues(start, end))
            ..orderBy([(c) => OrderingTerm.asc(c.position)]))
          .get();

  Future<ChapterRow?> chapterAt(int novelId, int position) =>
      (_db.select(_db.chapters)
            ..where((c) => c.novelId.equals(novelId))
            ..where((c) => c.position.equals(position)))
          .getSingleOrNull();

  /// Merges a freshly scraped chapter listing into the table.
  ///
  /// Existing rows keep their downloaded body — a re-sync must never throw
  /// away content that cost a rate-limited fetch to obtain. Only the title and
  /// the fetch key are refreshed, since sites do retitle chapters.
  Future<({int added, int updated})> syncChapterList(
    int novelId,
    List<SourceChapterRef> refs,
  ) async {
    var added = 0;
    var updated = 0;

    await _db.transaction(() async {
      final existing = {
        for (final row in await chapters(novelId)) row.position: row,
      };

      for (final ref in refs) {
        final row = existing[ref.position];
        if (row == null) {
          await _db.into(_db.chapters).insert(
                ChaptersCompanion.insert(
                  novelId: novelId,
                  position: ref.position,
                  sourceChapterKey: ref.sourceChapterKey,
                  title: ref.title,
                  url: Value(ref.url),
                ),
              );
          added++;
          continue;
        }

        if (row.title != ref.title ||
            row.sourceChapterKey != ref.sourceChapterKey ||
            row.url != ref.url) {
          await (_db.update(_db.chapters)..where((c) => c.id.equals(row.id)))
              .write(
            ChaptersCompanion(
              title: Value(ref.title),
              sourceChapterKey: Value(ref.sourceChapterKey),
              url: Value(ref.url),
            ),
          );
          updated++;
        }
      }

      await (_db.update(_db.novels)..where((n) => n.id.equals(novelId))).write(
        NovelsCompanion(
          lastSyncedAt: Value(DateTime.now()),
          advertisedChapters: Value(refs.length),
        ),
      );
    });

    return (added: added, updated: updated);
  }

  Future<void> storeChapterBody(
    int chapterId, {
    required String title,
    required String bodyHtml,
    required int charCount,
  }) =>
      (_db.update(_db.chapters)..where((c) => c.id.equals(chapterId))).write(
        ChaptersCompanion(
          title: Value(title),
          body: Value(bodyHtml),
          charCount: Value(charCount),
          status: Value(ChapterStatus.downloaded),
          downloadedAt: Value(DateTime.now()),
          lastError: const Value(null),
        ),
      );

  Future<void> markChapter(
    int chapterId,
    ChapterStatus status, {
    String? error,
    bool incrementAttempts = false,
  }) async {
    final companion = ChaptersCompanion(
      status: Value(status),
      lastError: Value(error),
    );
    if (!incrementAttempts) {
      await (_db.update(_db.chapters)..where((c) => c.id.equals(chapterId)))
          .write(companion);
      return;
    }
    await _db.customUpdate(
      'UPDATE chapters SET status = ?, last_error = ?, attempts = attempts + 1 '
      'WHERE id = ?',
      variables: [
        Variable.withInt(status.index),
        // `Variable<String>(null)` binds SQL NULL; `withString('')` would
        // store an empty string, which the UI then renders as a blank error
        // line under the chapter instead of no error at all.
        Variable<String>(error),
        Variable.withInt(chapterId),
      ],
      updates: {_db.chapters},
    );
  }

  Future<int> countWithStatus(int novelId, ChapterStatus status) async {
    final count = _db.chapters.id.count();
    final query = _db.selectOnly(_db.chapters)
      ..addColumns([count])
      ..where(_db.chapters.novelId.equals(novelId))
      ..where(_db.chapters.status.equalsValue(status));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Counts, per status, for one novel — one query instead of six.
  Future<Map<ChapterStatus, int>> statusBreakdown(int novelId) async {
    final count = _db.chapters.id.count();
    final query = _db.selectOnly(_db.chapters)
      ..addColumns([_db.chapters.status, count])
      ..where(_db.chapters.novelId.equals(novelId))
      ..groupBy([_db.chapters.status]);

    final result = <ChapterStatus, int>{};
    for (final row in await query.get()) {
      // `read` hands back the stored int; the enum needs the converter.
      final status = row.readWithConverter(_db.chapters.status);
      if (status == null) continue;
      result[status] = row.read(count) ?? 0;
    }
    return result;
  }

  // ----------------------------------------------------------------- volumes

  Stream<List<VolumeRow>> watchVolumes(int novelId) =>
      (_db.select(_db.volumes)
            ..where((v) => v.novelId.equals(novelId))
            ..orderBy([(v) => OrderingTerm.asc(v.number)]))
          .watch();

  Future<List<VolumeRow>> volumes(int novelId) => (_db.select(_db.volumes)
        ..where((v) => v.novelId.equals(novelId))
        ..orderBy([(v) => OrderingTerm.asc(v.number)]))
      .get();

  Future<VolumeRow?> volume(int novelId, int number) =>
      (_db.select(_db.volumes)
            ..where((v) => v.novelId.equals(novelId))
            ..where((v) => v.number.equals(number)))
          .getSingleOrNull();

  Future<int> upsertVolume({
    required int novelId,
    required int number,
    required int startPosition,
    required int endPosition,
  }) async {
    final existing = await volume(novelId, number);
    if (existing != null) {
      await (_db.update(_db.volumes)..where((v) => v.id.equals(existing.id)))
          .write(
        VolumesCompanion(
          startPosition: Value(startPosition),
          endPosition: Value(endPosition),
        ),
      );
      return existing.id;
    }
    return _db.into(_db.volumes).insert(
          VolumesCompanion.insert(
            novelId: novelId,
            number: number,
            startPosition: startPosition,
            endPosition: endPosition,
          ),
        );
  }

  Future<void> recordVolumeBuild(
    int volumeId, {
    required String pdfPath,
    required int pageCount,
    required int byteSize,
  }) =>
      (_db.update(_db.volumes)..where((v) => v.id.equals(volumeId))).write(
        VolumesCompanion(
          pdfPath: Value(pdfPath),
          pageCount: Value(pageCount),
          byteSize: Value(byteSize),
          builtAt: Value(DateTime.now()),
          stale: const Value(false),
        ),
      );

  /// Flags the volume that contains [position] for a rebuild.
  Future<void> markVolumeStale(int novelId, int position) => _db.customUpdate(
        'UPDATE volumes SET stale = 1 WHERE novel_id = ? '
        'AND start_position <= ? AND end_position >= ? AND built_at IS NOT NULL',
        variables: [
          Variable.withInt(novelId),
          Variable.withInt(position),
          Variable.withInt(position),
        ],
        updates: {_db.volumes},
      );

  Future<void> saveReadingPosition(int volumeId, int page) =>
      (_db.update(_db.volumes)..where((v) => v.id.equals(volumeId)))
          .write(VolumesCompanion(lastReadPage: Value(page)));
}
