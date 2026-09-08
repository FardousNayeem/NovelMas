import 'package:novelmas/data/db/app_database.dart';
import 'package:novelmas/data/repos/job_repo.dart';
import 'package:novelmas/data/repos/library_repo.dart';
import 'package:novelmas/sources/novel_source.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LibraryRepo library;
  late JobRepo jobs;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    library = LibraryRepo(db);
    jobs = JobRepo(db);
  });

  tearDown(() => db.close());

  SourceNovel novel({String key = '123', int chapters = 3}) => SourceNovel(
        sourceId: 'royalroad',
        sourceKey: key,
        title: 'A Test Novel',
        url: 'https://www.royalroad.com/fiction/$key/a-test-novel',
        author: 'An Author',
        advertisedChapters: chapters,
      );

  List<SourceChapterRef> refs(int count) => [
        for (var i = 1; i <= count; i++)
          SourceChapterRef(
            position: i,
            sourceChapterKey: '$i',
            title: 'Chapter $i',
            url: 'https://example.invalid/$i',
          ),
      ];

  group('schema', () {
    test('creates every table and opens cleanly', () async {
      // Exercises onCreate, including the two hand-written indexes.
      expect(await library.watchNovels().first, isEmpty);
      expect(await jobs.watchJobs().first, isEmpty);
    });
  });

  group('novels', () {
    test('upsert inserts once and then updates in place', () async {
      final first = await library.upsertNovel(novel());
      final second = await library.upsertNovel(novel(chapters: 99));

      expect(first, second);
      expect((await library.watchNovels().first).length, 1);
      expect((await library.novelById(first))!.advertisedChapters, 99);
    });

    test('the same key on a different source is a different novel', () async {
      await library.upsertNovel(novel());
      final other = SourceNovel(
        sourceId: 'wtrlab',
        sourceKey: '123',
        title: 'Different',
        url: 'https://wtr-lab.com/en/novel/123/x',
      );
      await library.upsertNovel(other);

      expect((await library.watchNovels().first).length, 2);
    });
  });

  group('folder names', () {
    test('a novel gets a folder named after it, not its id', () async {
      final id = await library.upsertNovel(novel());
      expect((await library.novelById(id))!.folderName, 'A Test Novel');
    });

    test('strips characters the filesystem rejects', () {
      expect(
        LibraryRepo.sanitiseFolderName('Re: Zero / Vol <2> | "Best"?'),
        'Re Zero Vol 2 Best',
      );
    });

    test('trims trailing dots and spaces that Windows silently drops', () {
      expect(LibraryRepo.sanitiseFolderName('Novel Name...'), 'Novel Name');
      expect(LibraryRepo.sanitiseFolderName('Spaced   '), 'Spaced');
    });

    test('escapes Windows reserved device names', () {
      expect(LibraryRepo.sanitiseFolderName('CON'), '_CON');
      expect(LibraryRepo.sanitiseFolderName('lpt1'), '_lpt1');
    });

    test('falls back rather than producing an empty folder name', () {
      expect(LibraryRepo.sanitiseFolderName('///'), 'Untitled novel');
      expect(LibraryRepo.sanitiseFolderName('   '), 'Untitled novel');
    });

    test('caps the length so long titles cannot break the path', () {
      final name = LibraryRepo.sanitiseFolderName('A' * 300);
      expect(name.length, lessThanOrEqualTo(80));
    });

    test('two novels with the same title get distinct folders', () async {
      // Otherwise their PDFs would land on top of each other.
      final a = await library.upsertNovel(novel(key: '1'));
      final b = await library.upsertNovel(novel(key: '2'));

      final first = (await library.novelById(a))!.folderName;
      final second = (await library.novelById(b))!.folderName;

      expect(first, 'A Test Novel');
      expect(second, 'A Test Novel (2)');
    });

    test('the folder does not move when the novel is retitled', () async {
      // A retitle must not orphan PDFs that existing volume rows point at.
      final id = await library.upsertNovel(novel());
      await library.upsertNovel(
        SourceNovel(
          sourceId: 'royalroad',
          sourceKey: '123',
          title: 'A Completely Different Title',
          url: 'https://www.royalroad.com/fiction/123/a-test-novel',
        ),
      );

      final row = (await library.novelById(id))!;
      expect(row.title, 'A Completely Different Title');
      expect(row.folderName, 'A Test Novel');
    });
  });

  group('chapter sync', () {
    test('adds chapters and reports the count', () async {
      final id = await library.upsertNovel(novel());
      final result = await library.syncChapterList(id, refs(3));

      expect(result.added, 3);
      expect((await library.chapters(id)).length, 3);
    });

    test('a re-sync never discards a downloaded body', () async {
      // The whole point: chapters cost rate-limited fetches. Picking up new
      // chapters must not throw away the ones already paid for.
      final id = await library.upsertNovel(novel());
      await library.syncChapterList(id, refs(3));

      final chapter = (await library.chapters(id)).first;
      await library.storeChapterBody(
        chapter.id,
        title: 'Chapter 1',
        bodyHtml: '<p>Downloaded prose.</p>',
        charCount: 18,
      );

      // Site retitles chapter 1 and publishes two more.
      await library.syncChapterList(id, [
        const SourceChapterRef(
          position: 1,
          sourceChapterKey: '1',
          title: 'Chapter 1 (revised)',
          url: 'https://example.invalid/1',
        ),
        ...refs(5).skip(1),
      ]);

      final after = await library.chapterAt(id, 1);
      expect(after!.body, '<p>Downloaded prose.</p>');
      expect(after.status, ChapterStatus.downloaded);
      expect(after.title, 'Chapter 1 (revised)');
      expect((await library.chapters(id)).length, 5);
    });

    test('status breakdown reads back real enum values', () async {
      // Guards the converter: a raw `read` here returns ints and the map keys
      // come out wrong.
      final id = await library.upsertNovel(novel());
      await library.syncChapterList(id, refs(3));
      final all = await library.chapters(id);

      await library.storeChapterBody(
        all[0].id,
        title: 'x',
        bodyHtml: '<p>x</p>',
        charCount: 1,
      );
      await library.markChapter(all[1].id, ChapterStatus.locked);

      final breakdown = await library.statusBreakdown(id);
      expect(breakdown[ChapterStatus.downloaded], 1);
      expect(breakdown[ChapterStatus.locked], 1);
      expect(breakdown[ChapterStatus.pending], 1);
    });

    test('marking a failure increments the attempt counter', () async {
      final id = await library.upsertNovel(novel());
      await library.syncChapterList(id, refs(1));
      final chapter = (await library.chapters(id)).single;

      await library.markChapter(
        chapter.id,
        ChapterStatus.failed,
        error: 'timeout',
        incrementAttempts: true,
      );
      await library.markChapter(
        chapter.id,
        ChapterStatus.failed,
        error: 'timeout',
        incrementAttempts: true,
      );

      expect((await library.chapterAt(id, 1))!.attempts, 2);
    });
  });

  group('volumes', () {
    test('a built volume goes stale when a chapter inside it changes',
        () async {
      final id = await library.upsertNovel(novel());
      await library.syncChapterList(id, refs(10));

      final volumeId = await library.upsertVolume(
        novelId: id,
        number: 1,
        startPosition: 1,
        endPosition: 5,
      );
      await library.recordVolumeBuild(
        volumeId,
        pdfPath: '/tmp/v1.pdf',
        pageCount: 12,
        byteSize: 2048,
      );
      expect((await library.volume(id, 1))!.stale, isFalse);

      await library.markVolumeStale(id, 3);
      expect((await library.volume(id, 1))!.stale, isTrue);
    });

    test('a chapter outside the range leaves the volume alone', () async {
      final id = await library.upsertNovel(novel());
      final volumeId = await library.upsertVolume(
        novelId: id,
        number: 1,
        startPosition: 1,
        endPosition: 5,
      );
      await library.recordVolumeBuild(
        volumeId,
        pdfPath: '/tmp/v1.pdf',
        pageCount: 1,
        byteSize: 1,
      );

      await library.markVolumeStale(id, 9);
      expect((await library.volume(id, 1))!.stale, isFalse);
    });

    test('an unbuilt volume is not marked stale', () async {
      final id = await library.upsertNovel(novel());
      await library.upsertVolume(
        novelId: id,
        number: 1,
        startPosition: 1,
        endPosition: 5,
      );
      await library.markVolumeStale(id, 2);
      expect((await library.volume(id, 1))!.stale, isFalse);
    });
  });

  group('jobs', () {
    test('checkpointing survives a restart', () async {
      final id = await library.upsertNovel(novel());
      final jobId = await jobs.createJob(
        novelId: id,
        startPosition: 1,
        endPosition: 50,
        delayMs: 3000,
      );

      await jobs.setStatus(jobId, JobStatus.running);
      await jobs.checkpoint(jobId, cursor: 17, doneCount: 16);

      // Simulate the process dying mid-download.
      await jobs.recoverInterrupted();

      final recovered = await jobs.jobById(jobId);
      expect(recovered!.status, JobStatus.paused);
      expect(recovered.cursor, 17);
      expect(recovered.doneCount, 16);
    });

    test('nextRunnable picks the oldest queued job and ignores paused ones',
        () async {
      final id = await library.upsertNovel(novel());
      final first = await jobs.createJob(
        novelId: id,
        startPosition: 1,
        endPosition: 5,
        delayMs: 3000,
      );
      final second = await jobs.createJob(
        novelId: id,
        startPosition: 6,
        endPosition: 10,
        delayMs: 3000,
      );

      expect((await jobs.nextRunnable())!.id, first);

      await jobs.setStatus(first, JobStatus.paused);
      expect((await jobs.nextRunnable())!.id, second);
    });

    test('deleting a novel takes its chapters and jobs with it', () async {
      final id = await library.upsertNovel(novel());
      await library.syncChapterList(id, refs(4));
      await jobs.createJob(
        novelId: id,
        startPosition: 1,
        endPosition: 4,
        delayMs: 3000,
      );

      await library.deleteNovel(id);

      expect(await library.chapters(id), isEmpty);
      expect(await jobs.jobsForNovel(id), isEmpty);
    });
  });
}
