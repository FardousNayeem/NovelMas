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

  /// Set when a job stops needing the user — surfaced as a banner with an
  /// action rather than a dialog that could be dismissed and forgotten.
  final blocked = Rxn<BlockedJob>();

  StreamSubscription<QueueProgress>? _progressSub;
  StreamSubscription<BlockedJob>? _blockedSub;

  @override
  void onInit() {
    super.onInit();
    jobs.bindStream(_services.jobs.watchJobs());

    // Job rows carry a novel id; the list needs titles.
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

  String titleFor(JobRow job) => novelTitles[job.novelId] ?? 'Novel ${job.novelId}';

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

  Future<void> cancel(JobRow job) async {
    if (job.status == JobStatus.running) {
      _services.queue.cancel(job.id);
      return;
    }
    await _services.jobs.setStatus(job.id, JobStatus.cancelled);
  }

  Future<void> remove(JobRow job) => _services.jobs.deleteJob(job.id);

  Future<void> clearFinished() => _services.jobs.clearFinished();

  void dismissBlocker() => blocked.value = null;
}
