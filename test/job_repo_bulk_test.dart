import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelmas/data/db/app_database.dart';
import 'package:novelmas/data/repos/job_repo.dart';
import 'package:novelmas/data/repos/library_repo.dart';
import 'package:novelmas/sources/novel_source.dart';

void main() {
  late AppDatabase db;
  late JobRepo jobs;
  late int novelId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    jobs = JobRepo(db);
    novelId = await LibraryRepo(db).upsertNovel(
      const SourceNovel(
        sourceId: 'royalroad',
        sourceKey: '1',
        title: 'T',
        url: 'https://www.royalroad.com/fiction/1/t',
        author: '',
        advertisedChapters: 5,
      ),
    );
  });

  tearDown(() => db.close());

  Future<int> job(JobStatus status) async {
    final id = await jobs.createJob(
      novelId: novelId,
      startPosition: 1,
      endPosition: 5,
      delayMs: 0,
    );
    await jobs.setStatus(
      id,
      status,
      error: 'x',
      blocker: JobBlocker.login,
      blockerUrl: 'https://example.invalid',
    );
    return id;
  }

  Future<JobStatus> statusOf(int id) async => (await jobs.jobById(id))!.status;

  test('moveAll only touches the listed statuses', () async {
    final queued = await job(JobStatus.queued);
    final failed = await job(JobStatus.failed);
    final done = await job(JobStatus.completed);

    final moved = await jobs.moveAll({JobStatus.queued}, JobStatus.paused);

    expect(moved, 1);
    expect(await statusOf(queued), JobStatus.paused);
    expect(await statusOf(failed), JobStatus.failed);
    expect(await statusOf(done), JobStatus.completed);
  });

  test(
    'resuming clears the blocker so the banner does not come back',
    () async {
      final paused = await job(JobStatus.paused);
      final failed = await job(JobStatus.failed);

      final moved = await jobs.moveAll({
        JobStatus.paused,
        JobStatus.failed,
      }, JobStatus.queued);

      expect(moved, 2);
      for (final id in [paused, failed]) {
        final row = (await jobs.jobById(id))!;
        expect(row.status, JobStatus.queued);
        expect(row.blocker, JobBlocker.none);
        expect(row.blockerUrl, isNull);
      }
    },
  );

  test('an empty status set moves nothing', () async {
    await job(JobStatus.queued);
    expect(await jobs.moveAll({}, JobStatus.paused), 0);
  });
}
