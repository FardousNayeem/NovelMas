import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/platform_caps.dart';
import '../../data/db/app_database.dart';
import '../../queue/download_manager.dart';
import '../accounts/chrome_login_dialog.dart';
import '../accounts/cookie_import_dialog.dart';
import '../accounts/webview_login_page.dart';
import '../common/empty_state.dart';
import '../controllers/downloads_controller.dart';
import '../theme/tokens.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DownloadsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.pause_circle_outline),
                  tooltip: 'Pause all',
                  onPressed: controller.hasPausable
                      ? () => _bulk(context, controller.pauseAll(), 'Paused')
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.play_circle_outline),
                  tooltip: 'Resume all and retry failed',
                  onPressed: controller.hasResumable
                      ? () => _bulk(context, controller.resumeAll(), 'Requeued')
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.cleaning_services_outlined),
                  tooltip: 'Clear finished',
                  onPressed: controller.hasFinished
                      ? controller.clearFinished
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: Obx(() {
        final jobs = controller.jobs;
        final blocked = controller.blocked.value;

        return Column(
          children: [
            if (blocked != null) _BlockedBanner(blocked: blocked),
            _ActiveCard(progress: controller.progress.value),
            if (jobs.isEmpty)
              const Expanded(
                child: EmptyState(
                  icon: Icons.download_outlined,
                  title: 'No downloads yet',
                  message:
                      'Open a novel and choose Download chapters. '
                      'Progress shows up here.',
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
                  itemCount: jobs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
                  itemBuilder: (context, i) => _JobTile(
                    job: jobs[i],
                    title: controller.titleFor(jobs[i]),
                    controller: controller,
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

Future<void> _bulk(
  BuildContext context,
  Future<int> action,
  String verb,
) async {
  final count = await action;
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$verb $count job${count == 1 ? '' : 's'}')),
  );
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({required this.progress});

  final QueueProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!progress.running) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(Gap.lg + 4, Gap.xs, Gap.lg, Gap.md),
        child: Row(
          children: [
            Icon(
              Icons.pause_circle_outline,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: Gap.sm),
            Text(
              'Queue idle',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(Gap.lg, Gap.xs, Gap.lg, Gap.lg),
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg + 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NOW DOWNLOADING',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              progress.novelTitle,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: Gap.xs),
            Text(progress.message, style: theme.textTheme.bodySmall),
            const SizedBox(height: Gap.md),
            LinearProgressIndicator(
              value: progress.fraction == 0 ? null : progress.fraction,
            ),
            const SizedBox(height: Gap.sm),
            Text(
              '${progress.done} downloaded · ${progress.skipped} skipped · '
              '${progress.failed} failed',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({
    required this.job,
    required this.title,
    required this.controller,
  });

  final JobRow job;
  final String title;
  final DownloadsController controller;

  @override
  Widget build(BuildContext context) {
    final total = job.endPosition - job.startPosition + 1;
    final finished = job.doneCount + job.failedCount + job.skippedCount;
    final status = StatusColors.of(context);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(
          Gap.lg,
          Gap.sm,
          Gap.xs,
          Gap.sm,
        ),
        leading: Icon(
          switch (job.status) {
            JobStatus.running => Icons.downloading,
            JobStatus.queued => Icons.schedule,
            JobStatus.paused => Icons.pause_circle_outline,
            JobStatus.completed => Icons.check_circle_outline,
            JobStatus.failed => Icons.error_outline,
            JobStatus.cancelled => Icons.cancel_outlined,
          },
          color: switch (job.status) {
            JobStatus.running => Theme.of(context).colorScheme.primary,
            JobStatus.completed => status.success,
            JobStatus.failed => status.danger,
            _ => status.idle,
          },
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chapters ${job.startPosition}–${job.endPosition} · '
              '$finished/$total done · ${(job.delayMs / 1000).toStringAsFixed(0)}s gap',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            if (job.lastError != null)
              Text(
                job.lastError!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            const SizedBox(height: Gap.sm),
            LinearProgressIndicator(
              value: total == 0 ? 0 : finished / total,
              minHeight: 3,
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) => switch (value) {
            'resume' => controller.resume(job),
            'pause' => controller.pause(job),
            'cancel' => controller.cancel(job),
            _ => controller.remove(job),
          },
          itemBuilder: (_) => [
            if (job.status == JobStatus.paused ||
                job.status == JobStatus.failed ||
                job.status == JobStatus.cancelled)
              const PopupMenuItem(value: 'resume', child: Text('Resume')),
            if (job.status == JobStatus.running ||
                job.status == JobStatus.queued)
              const PopupMenuItem(value: 'pause', child: Text('Pause')),
            if (job.status == JobStatus.running ||
                job.status == JobStatus.queued)
              const PopupMenuItem(value: 'cancel', child: Text('Cancel')),
            const PopupMenuItem(
              value: 'remove',
              child: Text('Remove from list'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when a job stopped because the site wants something a background
/// fetch cannot provide.
class _BlockedBanner extends StatelessWidget {
  const _BlockedBanner({required this.blocked});

  final BlockedJob blocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<DownloadsController>();

    return Card(
      color: theme.colorScheme.errorContainer,
      margin: const EdgeInsets.fromLTRB(Gap.lg, Gap.xs, Gap.lg, Gap.md),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.sm, Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  blocked.isLogin ? Icons.lock_outline : Icons.shield_outlined,
                  size: 20,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    blocked.isLogin
                        ? 'Sign-in needed'
                        : 'The site asked for a browser check',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Dismiss',
                  onPressed: controller.dismissBlocker,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 32, right: Gap.sm),
              child: Text(
                blocked.failure.message,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              children: [
                const SizedBox(width: 32),
                FilledButton.icon(
                  onPressed: () => _resolve(context),
                  icon: const Icon(Icons.open_in_browser, size: 18),
                  label: Text(
                    PlatformCaps.hasEmbeddedWebView || chromeLoginAvailable
                        ? 'Open browser'
                        : 'Import session',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resolve(BuildContext context) async {
    final services = AppServices.instance;
    final source = services.sources.byId(blocked.sourceId);
    if (source == null) return;

    final ok = PlatformCaps.hasEmbeddedWebView
        ? await showWebViewLogin(
            context,
            source: source,
            startUrl: blocked.url,
            title: blocked.isLogin
                ? 'Sign in to ${source.displayName}'
                : 'Clear the check',
          )
        : await (showChromeLogin(
                context,
                source: source,
                startUrl: blocked.url,
              ) ??
              showCookieImport(context, source: source));

    if (!ok || !context.mounted) return;

    // Resume the job that stopped, now that there is a session to use.
    final controller = Get.find<DownloadsController>();
    final job = await services.jobs.jobById(blocked.jobId);
    if (job != null) await controller.resume(job);

    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Resumed')));
  }
}
