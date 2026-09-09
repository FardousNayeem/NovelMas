import 'dart:async';

import 'package:drift/drift.dart' show Value;

import '../core/failures.dart';
import '../core/log.dart';
import '../data/db/app_database.dart';
import '../data/repos/job_repo.dart';
import '../data/repos/library_repo.dart';
import '../data/repos/settings_repo.dart';
import '../net/http_service.dart';
import '../sources/novel_source.dart';
import '../sources/source_registry.dart';
import 'volume_service.dart';

/// What the worker is doing right now, for the UI.
class QueueProgress {
  const QueueProgress({
    this.jobId,
    this.novelTitle = '',
    this.position = 0,
    this.total = 0,
    this.done = 0,
    this.failed = 0,
    this.skipped = 0,
    this.message = 'Idle',
    this.running = false,
    this.waitingSeconds = 0,
  });

  final int? jobId;
  final String novelTitle;
  final int position;
  final int total;
  final int done;
  final int failed;
  final int skipped;
  final String message;
  final bool running;

  /// Seconds left on the politeness delay before the next fetch.
  final int waitingSeconds;

  double get fraction => total == 0 ? 0 : (done + failed + skipped) / total;
}

/// Runs download jobs one chapter at a time.
///
/// The single most important property of this class is that it is *serial*.
/// One job at a time, one chapter at a time, with a deliberate gap between
/// requests. Both target sites are behind Cloudflare and will start issuing
/// CAPTCHAs — or bans — against anything that fetches in parallel. Speed here
/// is not a feature; finishing a 900-chapter novel over a few hours without
/// getting blocked is.
class DownloadManager {
  DownloadManager({
    required this._jobs,
    required this._library,
    required this._settings,
    required this._volumes,
    required this._sources,
    required this._http,
  });

  final JobRepo _jobs;
  final LibraryRepo _library;
  final SettingsRepo _settings;
  final VolumeService _volumes;
  final SourceRegistry _sources;
  final HttpService _http;

  final _progress = StreamController<QueueProgress>.broadcast();
  Stream<QueueProgress> get progress => _progress.stream;

  QueueProgress _latest = const QueueProgress();
  QueueProgress get latest => _latest;

  /// Fires when a job stops because the user has to do something — sign in, or
  /// clear a bot check. The UI listens and offers the WebView.
  final _blocked = StreamController<BlockedJob>.broadcast();
  Stream<BlockedJob> get blocked => _blocked.stream;

  bool _running = false;
  bool _pauseRequested = false;

  /// The job the worker is inside right now, so a cancel can tell "stop after
  /// this chapter" apart from "never start this one".
  int? _activeJobId;

  /// Jobs cancelled mid-flight that the worker has not noticed yet.
  ///
  /// A set rather than a single id: the worker only checks between chapters,
  /// so two cancels in quick succession used to overwrite each other and leave
  /// the first job to run later as though nothing had happened.
  final _cancelRequested = <int>{};

  Completer<void>? _idle;

  bool get isRunning => _running;

  /// Starts the worker if it is not already going. Returns immediately.
  void ensureRunning() {
    if (_running) return;
    unawaited(_drain());
  }

  void pause() {
    if (!_running) return;
    _pauseRequested = true;
    _emit(_latest, message: 'Pausing after this chapter…');
  }

  /// Cancels a job whether or not the worker has reached it yet.
  ///
  /// Only the job being fetched right now has to wait for the chapter in
  /// flight. Anything merely queued is marked cancelled immediately, so the
  /// worker never later picks up something the user already dismissed —
  /// which is what happened when a cancel arrived while a *different* job was
  /// running.
  Future<void> cancel(int jobId) async {
    if (_running && _activeJobId == jobId) {
      _cancelRequested.add(jobId);
      return;
    }
    await _jobs.setStatus(jobId, JobStatus.cancelled);
  }

  /// Waits for the current chapter to finish. Used on app shutdown so a
  /// half-written chapter is not left behind.
  Future<void> waitForIdle() async {
    if (!_running) return;
    _idle ??= Completer<void>();
    await _idle!.future;
  }

  Future<void> _drain() async {
    _running = true;
    _pauseRequested = false;

    try {
      while (true) {
        if (_pauseRequested) break;

        final job = await _jobs.nextRunnable();
        if (job == null) break;

        final stop = await _runJob(job);
        if (stop) break;
      }
    } catch (e, st) {
      Log.error('queue', 'Worker crashed', '$e\n$st');
    } finally {
      _running = false;
      _pauseRequested = false;
      _activeJobId = null;
      _emit(const QueueProgress(), message: 'Idle', running: false);
      _idle?.complete();
      _idle = null;
    }
  }

  /// Runs one job. Returns true when the worker should stop entirely rather
  /// than move on to the next job.
  Future<bool> _runJob(JobRow job) async {
    final novel = await _library.novelById(job.novelId);
    if (novel == null) {
      await _jobs.setStatus(job.id, JobStatus.failed, error: 'Novel is gone');
      return false;
    }

    final NovelSource source;
    try {
      source = _sources.requireById(novel.sourceId);
    } on StateError catch (e) {
      await _jobs.setStatus(job.id, JobStatus.failed, error: e.message);
      return false;
    }

    await _jobs.setStatus(job.id, JobStatus.running);
    _activeJobId = job.id;

    // Apply this job's spacing to the limiter guarding the host we are about
    // to hammer. Keyed off the novel's own URL, not the source's home: the
    // generic source spans many hosts and has no meaningful home, so using it
    // would throttle a placeholder while the real site ran unthrottled.
    final limiter = _http.rateLimiters.forUri(Uri.parse(novel.url));
    limiter.minInterval = Duration(milliseconds: job.delayMs);

    final sourceNovel = _toSourceNovel(novel);
    final total = job.endPosition - job.startPosition + 1;

    var done = job.doneCount;
    var failed = job.failedCount;
    var skipped = job.skippedCount;
    var cursor = job.cursor;

    Log.info(
      'queue',
      'Job ${job.id}: "${novel.title}" chapters $cursor..${job.endPosition} '
          'at ${job.delayMs}ms spacing',
    );

    while (cursor <= job.endPosition) {
      if (_cancelRequested.remove(job.id)) {
        await _jobs.checkpoint(job.id, cursor: cursor, doneCount: done,
            failedCount: failed, skippedCount: skipped);
        await _jobs.setStatus(job.id, JobStatus.cancelled);
        Log.info('queue', 'Job ${job.id} cancelled');
        return false;
      }

      if (_pauseRequested) {
        await _jobs.checkpoint(job.id, cursor: cursor, doneCount: done,
            failedCount: failed, skippedCount: skipped);
        await _jobs.setStatus(job.id, JobStatus.paused);
        Log.info('queue', 'Job ${job.id} paused at chapter $cursor');
        return true;
      }

      final chapter = await _library.chapterAt(novel.id, cursor);
      if (chapter == null) {
        // Listing is behind the range the user asked for. Nothing to do.
        cursor++;
        continue;
      }

      if (chapter.status == ChapterStatus.downloaded) {
        done++;
        cursor++;
        await _jobs.checkpoint(job.id, cursor: cursor, doneCount: done);
        continue;
      }

      if (chapter.status == ChapterStatus.skipped) {
        skipped++;
        cursor++;
        await _jobs.checkpoint(job.id, cursor: cursor, skippedCount: skipped);
        continue;
      }

      _emit(
        _latest,
        jobId: job.id,
        novelTitle: novel.title,
        position: cursor,
        total: total,
        done: done,
        failed: failed,
        skipped: skipped,
        message: 'Chapter $cursor of ${job.endPosition}',
        running: true,
      );

      final outcome = await _fetchChapter(source, sourceNovel, chapter, novel);

      switch (outcome) {
        case _Fetched():
          done++;
          await _library.markVolumeStale(novel.id, cursor);

        case _Skipped(:final status, :final reason):
          skipped++;
          await _library.markChapter(chapter.id, status, error: reason);

        case _Failed(:final reason):
          failed++;
          await _library.markChapter(
            chapter.id,
            ChapterStatus.failed,
            error: reason,
            incrementAttempts: true,
          );

        case _Blocked(:final failure):
          // Stop the whole job; retrying without the user is pointless and
          // would just deepen the rate limit.
          await _jobs.checkpoint(job.id, cursor: cursor, doneCount: done,
              failedCount: failed, skippedCount: skipped);
          await _jobs.setStatus(
            job.id,
            JobStatus.paused,
            error: failure.message,
            blocker: failure is AuthRequiredFailure
                ? JobBlocker.login
                : JobBlocker.challenge,
            blockerUrl: failure is ChallengeRequiredFailure
                ? failure.challengeUrl
                : source.loginPageUrl.toString(),
          );
          if (!_blocked.isClosed) {
            _blocked.add(
              BlockedJob(
              jobId: job.id,
              sourceId: source.id,
              failure: failure,
                url: failure is ChallengeRequiredFailure
                    ? failure.challengeUrl
                    : source.loginPageUrl.toString(),
              ),
            );
          }
          Log.warn('queue', 'Job ${job.id} blocked: ${failure.message}');
          return true;
      }

      cursor++;
      await _jobs.checkpoint(
        job.id,
        cursor: cursor,
        doneCount: done,
        failedCount: failed,
        skippedCount: skipped,
      );

      // Build a volume the moment its last chapter lands, so the user can
      // start reading while the rest of the novel is still downloading.
      if (job.autoBuildPdf) {
        await _maybeBuildVolume(novel, cursor - 1);
      }

      // The wait itself happens inside the rate limiter on the next request.
      // Saying so here keeps the UI honest about why nothing is moving.
      if (cursor <= job.endPosition) {
        _emit(
          _latest,
          message: 'Waiting ${(job.delayMs / 1000).toStringAsFixed(0)}s '
              'before chapter $cursor',
          waitingSeconds: (job.delayMs / 1000).round(),
        );
      }
    }

    await _jobs.update(
      job.id,
      JobsCompanion(
        status: const Value(JobStatus.completed),
        cursor: Value(cursor),
        doneCount: Value(done),
        failedCount: Value(failed),
        skippedCount: Value(skipped),
        blocker: const Value(JobBlocker.none),
        lastError: const Value(null),
      ),
    );

    // Catch the final, partial volume.
    if (job.autoBuildPdf) {
      await _maybeBuildVolume(novel, job.endPosition, force: true);
    }

    Log.info(
      'queue',
      'Job ${job.id} finished — $done downloaded, $skipped skipped, '
          '$failed failed',
    );
    return false;
  }

  Future<_Outcome> _fetchChapter(
    NovelSource source,
    SourceNovel sourceNovel,
    ChapterRow chapter,
    NovelRow novel,
  ) async {
    final ref = SourceChapterRef(
      position: chapter.position,
      sourceChapterKey: chapter.sourceChapterKey,
      title: chapter.title,
      url: chapter.url,
    );

    final maxAttempts = _settings.maxAttempts;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final content = await source.fetchChapter(sourceNovel, ref);
        await _library.storeChapterBody(
          chapter.id,
          title: content.title,
          bodyHtml: content.bodyHtml,
          charCount: content.charCount,
        );
        return const _Fetched();
      } on ChapterUnavailableFailure catch (e) {
        return _Skipped(
          status: switch (e.reason) {
            ChapterUnavailableReason.locked => ChapterStatus.locked,
            ChapterUnavailableReason.notReleased => ChapterStatus.notReleased,
            ChapterUnavailableReason.removed => ChapterStatus.skipped,
          },
          reason: e.message,
        );
      } on ChallengeRequiredFailure catch (e) {
        return _Blocked(e);
      } on AuthRequiredFailure catch (e) {
        return _Blocked(e);
      } on SourceFailure catch (e) {
        if (!e.retryable || attempt == maxAttempts) {
          return _Failed(e.message);
        }
        Log.warn(
          'queue',
          'Chapter ${chapter.position} attempt $attempt/$maxAttempts: '
              '${e.message}',
        );
        // HttpService already backed off inside its own retry loop; this extra
        // pause is for the chapter as a whole.
        await Future<void>.delayed(Duration(seconds: 3 * attempt));
      } catch (e) {
        return _Failed(e.toString());
      }
    }
    return const _Failed('Exhausted retries');
  }

  Future<void> _maybeBuildVolume(
    NovelRow novel,
    int justFinished, {
    bool force = false,
  }) async {
    final size = _volumes.volumeSizeFor(novel);
    final isBoundary = justFinished % size == 0;
    if (!isBoundary && !force) return;

    final number = _volumes.volumeNumberOf(justFinished, size);
    try {
      _emit(_latest, message: 'Building volume $number PDF…');
      await _volumes.buildVolume(novel, number);
    } catch (e) {
      // A PDF failure must never lose downloaded chapters — they are already
      // in the database and the volume can be rebuilt from the library screen.
      Log.error('queue', 'Volume $number PDF failed (chapters are safe)', e);
    }
  }

  static SourceNovel _toSourceNovel(NovelRow row) => SourceNovel(
        sourceId: row.sourceId,
        sourceKey: row.sourceKey,
        title: row.title,
        url: row.url,
        author: row.author,
        description: row.description,
        coverUrl: row.coverUrl,
        advertisedChapters: row.advertisedChapters,
        extra: _extraFor(row),
      );

  /// Rebuilds the per-source scalars a novel needs at fetch time.
  ///
  /// wtr-lab's internal serie id and slug are recoverable from the stored URL,
  /// which avoids another column and another migration.
  static Map<String, String> _extraFor(NovelRow row) {
    final uri = Uri.tryParse(row.url);
    if (uri == null) return const {};
    final segments = uri.pathSegments;

    final extra = <String, String>{};
    final serieIndex = segments.indexWhere((s) => s.startsWith('serie-'));
    if (serieIndex >= 0) {
      extra['serieId'] = segments[serieIndex].substring('serie-'.length);
      if (segments.length > serieIndex + 1) {
        extra['slug'] = segments[serieIndex + 1];
      }
      return extra;
    }

    final novelIndex = segments.indexOf('novel');
    if (novelIndex >= 0 && segments.length > novelIndex + 2) {
      extra['slug'] = segments[novelIndex + 2];
      return extra;
    }

    // Royal Road: /fiction/<id>/<slug>
    if (segments.length > 2 && segments.first == 'fiction') {
      extra['slug'] = segments[2];
    }
    return extra;
  }

  void _emit(
    QueueProgress base, {
    int? jobId,
    String? novelTitle,
    int? position,
    int? total,
    int? done,
    int? failed,
    int? skipped,
    String? message,
    bool? running,
    int? waitingSeconds,
  }) {
    _latest = QueueProgress(
      jobId: jobId ?? base.jobId,
      novelTitle: novelTitle ?? base.novelTitle,
      position: position ?? base.position,
      total: total ?? base.total,
      done: done ?? base.done,
      failed: failed ?? base.failed,
      skipped: skipped ?? base.skipped,
      message: message ?? base.message,
      running: running ?? base.running,
      waitingSeconds: waitingSeconds ?? 0,
    );
    if (!_progress.isClosed) _progress.add(_latest);
  }

  Future<void> dispose() async {
    await _progress.close();
    await _blocked.close();
  }
}

class BlockedJob {
  const BlockedJob({
    required this.jobId,
    required this.sourceId,
    required this.failure,
    required this.url,
  });

  final int jobId;
  final String sourceId;
  final SourceFailure failure;
  final String url;

  bool get isLogin => failure is AuthRequiredFailure;
}

sealed class _Outcome {
  const _Outcome();
}

class _Fetched extends _Outcome {
  const _Fetched();
}

class _Skipped extends _Outcome {
  const _Skipped({required this.status, required this.reason});
  final ChapterStatus status;
  final String reason;
}

class _Failed extends _Outcome {
  const _Failed(this.reason);
  final String reason;
}

class _Blocked extends _Outcome {
  const _Blocked(this.failure);
  final SourceFailure failure;
}
