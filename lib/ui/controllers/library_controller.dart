import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/app_paths.dart';
import '../../core/failures.dart';
import '../../core/log.dart';
import '../../data/db/app_database.dart';
import '../../sources/novel_source.dart';
import '../library/library_query.dart';

class LibraryController extends GetxController {
  final _services = AppServices.instance;

  final novels = <NovelRow>[].obs;
  final busy = false.obs;
  final statusMessage = ''.obs;

  /// Downloaded chapters per novel id, so the list can show progress without
  /// querying once per row.
  final downloaded = <int, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    novels.bindStream(_services.library.watchNovels());
    downloaded.bindStream(_services.library.watchDownloadedCounts());
  }

  int downloadedFor(NovelRow novel) => downloaded[novel.id] ?? 0;

  /// What the search field holds and how the list is ordered.
  final query = ''.obs;
  final sort = LibrarySort.recent.obs;

  /// The novels the list shows after search and sort.
  List<NovelRow> get visibleNovels => queryLibrary(
    novels,
    query: query.value,
    sort: sort.value,
    downloaded: downloadedFor,
  );

  /// Resolves a pasted URL, fetches the novel's metadata and its full chapter
  /// listing, and saves both. Returns the local novel id.
  ///
  /// The listing is fetched here rather than lazily at download time so the
  /// user can see what they are about to queue, and so a novel that has
  /// changed source markup fails loudly at add time instead of silently
  /// producing an empty job.
  Future<int?> addFromUrl(String input) async {
    final resolved = _services.sources.resolve(input);
    if (resolved == null) {
      statusMessage.value =
          'That URL is not from a supported site. Paste a Royal Road fiction '
          'page or a wtr-lab novel page.';
      return null;
    }

    busy.value = true;
    statusMessage.value = 'Reading ${resolved.source.displayName}…';

    try {
      final novel = await resolved.source.fetchNovel(resolved.url);
      final novelId = await _services.library.upsertNovel(novel);

      statusMessage.value = 'Fetching chapter list…';
      final refs = await resolved.source.fetchChapterList(novel);
      final result = await _services.library.syncChapterList(novelId, refs);

      statusMessage.value = result.added == 0
          ? '"${novel.title}" is already up to date (${refs.length} chapters)'
          : 'Added "${novel.title}", ${refs.length} chapters';
      return novelId;
    } on AuthRequiredFailure catch (e) {
      statusMessage.value = 'Sign in to ${resolved.source.displayName} first.';
      Log.warn('library', e.message);
      return null;
    } on ChallengeRequiredFailure catch (e) {
      statusMessage.value =
          '${resolved.source.displayName} asked for a browser check. '
          'Open Accounts and sign in through the site to clear it.';
      Log.warn('library', e.message);
      return null;
    } on SourceFailure catch (e) {
      statusMessage.value = e.message;
      Log.warn('library', 'Add failed', e);
      return null;
    } catch (e, st) {
      statusMessage.value = 'Something went wrong: $e';
      Log.error('library', 'Add failed', '$e\n$st');
      return null;
    } finally {
      busy.value = false;
    }
  }

  /// Re-reads the chapter list, picking up chapters published since last time.
  Future<int> syncChapters(NovelRow novel) async {
    busy.value = true;
    statusMessage.value = 'Checking for new chapters…';
    try {
      final source = _services.sources.requireById(novel.sourceId);
      final fresh = await source.fetchNovel(Uri.parse(novel.url));
      await _services.library.upsertNovel(fresh);
      final refs = await source.fetchChapterList(fresh);
      final result = await _services.library.syncChapterList(novel.id, refs);

      statusMessage.value = result.added == 0
          ? 'No new chapters'
          : '${result.added} new chapter${result.added == 1 ? '' : 's'}';
      return result.added;
    } on SourceFailure catch (e) {
      statusMessage.value = e.message;
      return 0;
    } finally {
      busy.value = false;
    }
  }

  Future<List<SourceNovel>> search(NovelSource source, String query) async {
    busy.value = true;
    try {
      return await source.search(query);
    } on SourceFailure catch (e) {
      statusMessage.value = e.message;
      return const [];
    } finally {
      busy.value = false;
    }
  }

  /// Queues a download for a chapter range and kicks the worker.
  Future<int> queueDownload(
    NovelRow novel, {
    required int start,
    required int end,
    int? delayMs,
  }) async {
    final jobId = await _services.jobs.createJob(
      novelId: novel.id,
      startPosition: start,
      endPosition: end,
      delayMs: delayMs ?? _services.settings.delayMs,
      autoBuildPdf: _services.settings.autoBuildPdf,
    );
    _services.queue.ensureRunning();
    return jobId;
  }

  /// Queues a single chapter. Same machinery as a range, width one.
  Future<int> queueSingleChapter(NovelRow novel, int position) =>
      queueDownload(novel, start: position, end: position);

  /// Removes the novel, its chapters, and the PDFs it wrote to disk.
  ///
  /// The database rows cascade, but the generated files do not. Without this
  /// the library folder accumulates PDFs for novels that no longer exist.
  Future<void> deleteNovel(NovelRow novel) async {
    await _services.library.deleteNovel(novel.id);

    if (novel.folderName.isEmpty) return;
    try {
      final dir = AppPaths.instance.novelDir(novel.folderName);
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      // The rows are already gone. A stranded folder is not worth failing on.
      Log.warn('library', 'Could not delete the PDF folder', e);
    }
  }

  Future<void> setVolumeSize(NovelRow novel, int size) =>
      _services.library.setChaptersPerVolume(novel.id, size);
}
