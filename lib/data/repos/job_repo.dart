import 'package:drift/drift.dart';

import '../db/app_database.dart';

class JobRepo {
  JobRepo(this._db);

  final AppDatabase _db;

  Stream<List<JobRow>> watchJobs() => (_db.select(_db.jobs)
        ..orderBy([(j) => OrderingTerm.desc(j.createdAt)]))
      .watch();

  Stream<JobRow?> watchJob(int id) =>
      (_db.select(_db.jobs)..where((j) => j.id.equals(id)))
          .watchSingleOrNull();

  Future<JobRow?> jobById(int id) =>
      (_db.select(_db.jobs)..where((j) => j.id.equals(id))).getSingleOrNull();

  Future<List<JobRow>> jobsForNovel(int novelId) =>
      (_db.select(_db.jobs)..where((j) => j.novelId.equals(novelId))).get();

  /// The next job the worker should pick up: oldest queued one first.
  Future<JobRow?> nextRunnable() => (_db.select(_db.jobs)
        ..where((j) => j.status.equalsValue(JobStatus.queued))
        ..orderBy([(j) => OrderingTerm.asc(j.createdAt)])
        ..limit(1))
      .getSingleOrNull();

  Future<JobRow?> activeJob() => (_db.select(_db.jobs)
        ..where((j) => j.status.equalsValue(JobStatus.running))
        ..limit(1))
      .getSingleOrNull();

  Future<int> createJob({
    required int novelId,
    required int startPosition,
    required int endPosition,
    required int delayMs,
    bool autoBuildPdf = true,
  }) =>
      _db.into(_db.jobs).insert(
            JobsCompanion.insert(
              novelId: novelId,
              startPosition: startPosition,
              endPosition: endPosition,
              cursor: startPosition,
              delayMs: Value(delayMs),
              autoBuildPdf: Value(autoBuildPdf),
            ),
          );

  Future<void> update(int id, JobsCompanion companion) =>
      (_db.update(_db.jobs)..where((j) => j.id.equals(id))).write(
        companion.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> setStatus(
    int id,
    JobStatus status, {
    String? error,
    JobBlocker blocker = JobBlocker.none,
    String? blockerUrl,
  }) =>
      update(
        id,
        JobsCompanion(
          status: Value(status),
          lastError: Value(error),
          blocker: Value(blocker),
          blockerUrl: Value(blockerUrl),
        ),
      );

  /// Checkpoint after every chapter. On Android the foreground service can be
  /// stopped at any moment (and Android 15 caps `dataSync` at six hours a day),
  /// so progress that only lives in memory is progress that gets lost.
  Future<void> checkpoint(
    int id, {
    required int cursor,
    int? doneCount,
    int? failedCount,
    int? skippedCount,
    String? lastError,
  }) =>
      update(
        id,
        JobsCompanion(
          cursor: Value(cursor),
          doneCount: doneCount == null ? const Value.absent() : Value(doneCount),
          failedCount:
              failedCount == null ? const Value.absent() : Value(failedCount),
          skippedCount:
              skippedCount == null ? const Value.absent() : Value(skippedCount),
          lastError: Value(lastError),
        ),
      );

  Future<void> deleteJob(int id) =>
      (_db.delete(_db.jobs)..where((j) => j.id.equals(id))).go();

  Future<int> clearFinished() => (_db.delete(_db.jobs)
        ..where(
          (j) =>
              j.status.equalsValue(JobStatus.completed) |
              j.status.equalsValue(JobStatus.cancelled),
        ))
      .go();

  /// Moves every job in [from] to [to] in one write. Returns how many moved.
  ///
  /// Backs the Pause all and Resume all buttons. The running job is left to
  /// the queue, which pauses it between chapters so no fetch is cut short.
  Future<int> moveAll(Set<JobStatus> from, JobStatus to) {
    if (from.isEmpty) return Future.value(0);
    return (_db.update(_db.jobs)..where((j) => j.status.isInValues(from)))
        .write(
      JobsCompanion(
        status: Value(to),
        blocker: const Value(JobBlocker.none),
        blockerUrl: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Any job left `running` when the process died is not actually running.
  /// Called at startup so the UI does not show a phantom active download.
  Future<void> recoverInterrupted() async {
    await (_db.update(_db.jobs)
          ..where((j) => j.status.equalsValue(JobStatus.running)))
        .write(
      JobsCompanion(
        status: const Value(JobStatus.paused),
        lastError: const Value('Interrupted, resume to continue'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
