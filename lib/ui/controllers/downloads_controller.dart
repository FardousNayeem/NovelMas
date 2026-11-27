import 'dart:async';

import 'package:get/get.dart';

import '../../app_services.dart';
import '../../data/db/app_database.dart';
import '../../queue/download_manager.dart';

class DownloadsController extends GetxController {
  final _services = AppServices.instance;

  final jobs = <JobRow>[].obs;
  final novelTitles = <int, String>{}.obs;
  final progress = const QueueProgress().obs;

  /// Set when a job stops needing the user, surfaced as a banner with an
  /// action rather than a dialog that could be dismissed and forgotten.
  final blocked = Rxn<BlockedJob>();

  StreamSubscription<QueueProgress>? _progressSub;
  StreamSubscription<BlockedJob>? _blockedSub;

  @override
  void onInit() {
    super.onInit();
    jobs.bindStream(_services.jobs.watchJobs());

    // Job rows carry a novel id. The list needs titles.
    ever(jobs, (rows) async {
      for (final row in rows) {
        if (novelTitles.containsKey(row.novelId)) continue;
        final novel = await _services.library.novelById(row.novelId);
        if (novel != null) novelTitles[row.novelId] = novel.title;
      }
    });

    _progressSub = _services.queue.progress.listen((p) => progress.value = p);
    _blockedSub = _services.queue.blocked.listen((b) => blocked.value = b);
    progress.value = _services.queue.latest;
  }

  @override
  void onClose() {
    _progressSub?.cancel();
    _blockedSub?.cancel();
    super.onClose();
  }

  String titleFor(JobRow job) =>
      novelTitles[job.novelId] ?? 'Novel ${job.novelId}';

  bool get workerRunning => _services.queue.isRunning;

  void startWorker() => _services.queue.ensureRunning();

  void pauseWorker() => _services.queue.pause();

  Future<void> resume(JobRow job) async {
    await _services.jobs.setStatus(job.id, JobStatus.queued);
    blocked.value = null;
    _services.queue.ensureRunning();
  }

  Future<void> pause(JobRow job) async {
    if (job.status == JobStatus.running) {
      _services.queue.pause();
      return;
    }
    await _services.jobs.setStatus(job.id, JobStatus.paused);
  }

  /// The queue decides for itself whether this job is the one in flight, so
  /// there is no status check to get wrong here.
  Future<void> cancel(JobRow job) => _services.queue.cancel(job.id);

  Future<void> remove(JobRow job) => _services.jobs.deleteJob(job.id);

  /// Holds every waiting job and stops the running one after its current
  /// chapter. Returns how many jobs were paused.
  Future<int> pauseAll() async {
    final waiting = await _services.jobs.moveAll({
      JobStatus.queued,
    }, JobStatus.paused);
    final running = _services.queue.isRunning;
    if (running) _services.queue.pause();
    return waiting + (running ? 1 : 0);
  }

  /// Requeues paused and failed jobs, which doubles as retry for the failed
  /// ones. Returns how many were requeued.
  Future<int> resumeAll() async {
    final moved = await _services.jobs.moveAll({
      JobStatus.paused,
      JobStatus.failed,
    }, JobStatus.queued);
    if (moved > 0) {
      blocked.value = null;
      _services.queue.ensureRunning();
    }
    return moved;
  }

  bool get hasPausable => jobs.any(
    (j) => j.status == JobStatus.queued || j.status == JobStatus.running,
  );

  bool get hasResumable => jobs.any(
    (j) => j.status == JobStatus.paused || j.status == JobStatus.failed,
  );

  bool get hasFinished => jobs.any(
    (j) => j.status == JobStatus.completed || j.status == JobStatus.cancelled,
  );

  Future<void> clearFinished() => _services.jobs.clearFinished();

  void dismissBlocker() => blocked.value = null;
}
