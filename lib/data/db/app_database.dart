import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Novels, Chapters, Volumes, Jobs, Accounts, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Chapter lookups are always "this novel, this position" or "this
          // novel, everything pending"; without these two the queue does a
          // full scan on every step of a 2000-chapter job.
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_chapters_novel_position '
            'ON chapters (novel_id, position)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_chapters_novel_status '
            'ON chapters (novel_id, status)',
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v1 stored PDFs under a numeric id. Add the folder column and
            // backfill it from the id, so existing files stay where the
            // volume rows already point.
            await m.addColumn(novels, novels.folderName);
            await customStatement(
              "UPDATE novels SET folder_name = CAST(id AS TEXT) "
              "WHERE folder_name = ''",
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _open() {
    // drift_flutter picks the right native library and path per platform, and
    // `background: true` keeps chapter inserts off the UI isolate so writing a
    // long chapter never drops a frame in the reader.
    return driftDatabase(
      name: 'novelmas',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    );
  }
}
