import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/app_paths.dart';
import '../../core/system_open.dart';
import '../../data/db/app_database.dart';
import '../common/section_header.dart';
import '../controllers/library_controller.dart';
import '../reader/reader_page.dart';
import '../theme/tokens.dart';
import 'download_range_sheet.dart';
import 'library_page.dart';

/// Everything about one novel: what has been downloaded, what is readable, and
/// the controls to queue more.
class NovelDetailPage extends StatefulWidget {
  const NovelDetailPage({super.key, required this.novelId});

  final int novelId;

  @override
  State<NovelDetailPage> createState() => _NovelDetailPageState();
}

class _NovelDetailPageState extends State<NovelDetailPage> {
  final _services = AppServices.instance;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<NovelRow?>(
      stream: _services.library.watchNovel(widget.novelId),
      builder: (context, snapshot) {
        final novel = snapshot.data;
        if (novel == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _build(context, novel);
      },
    );
  }

  Widget _build(BuildContext context, NovelRow novel) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(novel.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Check for new chapters',
            onPressed: _busy ? null : () => _sync(novel),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _menu(value, novel),
            itemBuilder: (_) => [
              if (SystemOpen.available)
                const PopupMenuItem(
                  value: 'open-folder',
                  child: Text('Open PDF folder'),
                ),
              const PopupMenuItem(
                value: 'copy-link',
                child: Text('Copy novel link'),
              ),
              const PopupMenuItem(
                value: 'volume-size',
                child: Text('Chapters per volume…'),
              ),
              const PopupMenuItem(
                value: 'rebuild',
                child: Text('Rebuild all PDFs'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Remove from library'),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<ChapterRow>>(
        stream: _services.library.watchChapters(novel.id),
        builder: (context, chapterSnapshot) {
          final chapters = chapterSnapshot.data ?? const <ChapterRow>[];
          final downloaded = chapters
              .where((c) => c.status == ChapterStatus.downloaded)
              .length;

          return ListView(
            children: [
              _Header(novel: novel, chapters: chapters),
              if (_busy) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: chapters.isEmpty
                            ? null
                            : () => _queue(context, novel, chapters),
                        icon: const Icon(Icons.download),
                        label: Text(
                          downloaded == 0
                              ? 'Download chapters'
                              : 'Download more',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.sm),
              _VolumesSection(novel: novel),
              SectionHeader(
                'Chapters',
                description: chapters.isEmpty
                    ? null
                    : '$downloaded of ${chapters.length} downloaded',
              ),
              if (chapters.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Gap.lg + 4),
                  child: Text(
                    'No chapter list yet. Use Sync to fetch it.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final chapter in chapters)
                _ChapterTile(novel: novel, chapter: chapter),
              const SizedBox(height: Gap.xxl),
            ],
          );
        },
      ),
    );
  }

  Future<void> _queue(
    BuildContext context,
    NovelRow novel,
    List<ChapterRow> chapters,
  ) async {
    final request = await showDownloadRangeSheet(
      context,
      novel: novel,
      chapters: chapters,
      defaultDelayMs: _services.settings.delayMs,
    );
    if (request == null || !context.mounted) return;

    await Get.find<LibraryController>().queueDownload(
      novel,
      start: request.start,
      end: request.end,
      delayMs: request.delayMs,
    );
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Queued chapters ${request.start}–${request.end}. '
          'One at a time, ${(request.delayMs / 1000).toStringAsFixed(0)}s apart.',
        ),
      ),
    );
  }

  Future<void> _sync(NovelRow novel) async {
    setState(() => _busy = true);
    final controller = Get.find<LibraryController>();
    await controller.syncChapters(novel);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(controller.statusMessage.value)));
  }

  Future<void> _menu(String value, NovelRow novel) async {
    switch (value) {
      case 'open-folder':
        final opened =
            novel.folderName.isNotEmpty &&
            await SystemOpen.path(
              AppPaths.instance.novelDir(novel.folderName).path,
            );
        if (!mounted || opened) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No PDFs on disk yet')));

      case 'copy-link':
        await Clipboard.setData(ClipboardData(text: novel.url));
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Link copied')));

      case 'volume-size':
        final size = await showDialog<int>(
          context: context,
          builder: (_) => _VolumeSizeDialog(current: novel.chaptersPerVolume),
        );
        if (size == null) return;
        await Get.find<LibraryController>().setVolumeSize(novel, size);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved. Rebuild the PDFs to apply the new grouping.'),
          ),
        );

      case 'rebuild':
        setState(() => _busy = true);
        try {
          final count = await _services.volumes.rebuildAll(novel);
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Rebuilt $count volume PDFs')));
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Rebuild failed: $e')));
        } finally {
          if (mounted) setState(() => _busy = false);
        }

      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Remove novel?'),
            content: const Text(
              'This deletes the downloaded chapters and generated PDFs from '
              'this device. It cannot be undone, and re-downloading means '
              'fetching every chapter again.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        await Get.find<LibraryController>().deleteNovel(novel);
        if (mounted) Navigator.of(context).pop();
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.novel, required this.chapters});

  final NovelRow novel;
  final List<ChapterRow> chapters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final counts = <ChapterStatus, int>{};
    for (final chapter in chapters) {
      counts[chapter.status] = (counts[chapter.status] ?? 0) + 1;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg + 4, Gap.sm, Gap.lg, Gap.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NovelCover(url: novel.coverUrl, width: 92, height: 132),
              const SizedBox(width: Gap.lg + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(novel.title, style: theme.textTheme.headlineSmall),
                    if (novel.author.isNotEmpty) ...[
                      const SizedBox(height: Gap.xs),
                      Text(
                        novel.author,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: Gap.md),
                    Wrap(
                      spacing: Gap.sm - 2,
                      runSpacing: Gap.sm - 2,
                      children: [
                        _Chip(
                          label:
                              '${counts[ChapterStatus.downloaded] ?? 0}'
                              ' / ${chapters.length} downloaded',
                          tone: _Tone.good,
                        ),
                        if ((counts[ChapterStatus.locked] ?? 0) > 0)
                          _Chip(
                            label: '${counts[ChapterStatus.locked]} locked',
                            tone: _Tone.warn,
                          ),
                        if ((counts[ChapterStatus.failed] ?? 0) > 0)
                          _Chip(
                            label: '${counts[ChapterStatus.failed]} failed',
                            tone: _Tone.bad,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (novel.description.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            Text(
              novel.description,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _Tone { good, warn, bad }

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.tone});

  final String label;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final status = StatusColors.of(context);
    final color = switch (tone) {
      _Tone.good => status.success,
      _Tone.warn => status.warning,
      _Tone.bad => status.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm + 2, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Corner.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _VolumesSection extends StatelessWidget {
  const _VolumesSection({required this.novel});

  final NovelRow novel;

  @override
  Widget build(BuildContext context) {
    final services = AppServices.instance;

    return StreamBuilder<List<VolumeRow>>(
      stream: services.library.watchVolumes(novel.id),
      builder: (context, snapshot) {
        final volumes = (snapshot.data ?? const <VolumeRow>[])
            .where((v) => v.pdfPath != null)
            .toList();
        if (volumes.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              'Volumes',
              description:
                  '${volumes.length} PDF${volumes.length == 1 ? '' : 's'} ready to read',
            ),
            for (final volume in volumes)
              ListTile(
                leading: Icon(
                  Icons.picture_as_pdf_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text('Volume ${volume.number}'),
                subtitle: Text(
                  'Chapters ${volume.startPosition}–${volume.endPosition} · '
                  '${volume.pageCount} pages · '
                  '${(volume.byteSize / 1024 / 1024).toStringAsFixed(1)} MB'
                  '${volume.stale ? ' · new chapters, rebuild to include' : ''}',
                ),
                trailing: volume.stale
                    ? IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Rebuild',
                        // `buildVolume` rethrows so the queue can log it.
                        // Left unawaited this became an unhandled async error
                        // and the user got no sign either way.
                        onPressed: () => _rebuild(context, novel, volume),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: () => Get.to<void>(
                  () => ReaderPage(novel: novel, volume: volume),
                ),
              ),
          ],
        );
      },
    );
  }

  static Future<void> _rebuild(
    BuildContext context,
    NovelRow novel,
    VolumeRow volume,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text('Rebuilding volume ${volume.number}…')),
    );
    try {
      await AppServices.instance.volumes.buildVolume(novel, volume.number);
      messenger.showSnackBar(
        SnackBar(content: Text('Volume ${volume.number} rebuilt')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Rebuild failed: $e')));
    }
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.novel, required this.chapter});

  final NovelRow novel;
  final ChapterRow chapter;

  @override
  Widget build(BuildContext context) {
    final status = StatusColors.of(context);
    final (icon, color) = switch (chapter.status) {
      ChapterStatus.downloaded => (Icons.check_circle, status.success),
      ChapterStatus.locked => (Icons.lock_outline, status.warning),
      ChapterStatus.notReleased => (Icons.schedule, status.idle),
      ChapterStatus.failed => (Icons.error_outline, status.danger),
      ChapterStatus.skipped => (Icons.remove_circle_outline, status.idle),
      ChapterStatus.pending => (Icons.circle_outlined, status.idle),
    };

    final alreadyHave = chapter.status == ChapterStatus.downloaded;

    return ListTile(
      dense: true,
      leading: Icon(icon, size: 18, color: color),
      title: Text(
        '${chapter.position}. ${chapter.title}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: chapter.lastError == null
          ? null
          : Text(
              chapter.lastError!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
      trailing: alreadyHave
          ? const Icon(Icons.chevron_right, size: 18)
          : IconButton(
              icon: const Icon(Icons.download, size: 18),
              tooltip: 'Download this chapter',
              onPressed: () => _queueOne(context),
            ),
      // A downloaded chapter used to be the one thing you could not tap: the
      // handler was null, so the chapter you already had was unreachable and
      // the only way in was to open its whole volume and hunt for it.
      onTap: alreadyHave ? () => _open(context) : () => _queueOne(context),
    );
  }

  /// Opens the volume that contains this chapter, positioned on it.
  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final volumes = await AppServices.instance.library.volumes(novel.id);

    VolumeRow? holder;
    for (final volume in volumes) {
      if (volume.pdfPath == null) continue;
      if (chapter.position < volume.startPosition) continue;
      if (chapter.position > volume.endPosition) continue;
      holder = volume;
      break;
    }

    if (holder == null) {
      // The text is downloaded but no PDF covers it yet. Say so, rather than
      // opening a reader with nothing in it.
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'No volume PDF covers this chapter yet. Build one from the menu.',
          ),
        ),
      );
      return;
    }

    Get.to<void>(
      () => ReaderPage(
        novel: novel,
        volume: holder!,
        initialChapter: chapter.position,
      ),
    );
  }

  Future<void> _queueOne(BuildContext context) async {
    await Get.find<LibraryController>().queueSingleChapter(
      novel,
      chapter.position,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Queued chapter ${chapter.position}')),
    );
  }
}

class _VolumeSizeDialog extends StatefulWidget {
  const _VolumeSizeDialog({required this.current});

  final int current;

  @override
  State<_VolumeSizeDialog> createState() => _VolumeSizeDialogState();
}

class _VolumeSizeDialogState extends State<_VolumeSizeDialog> {
  late int _value = widget.current;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chapters per volume'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Each PDF holds this many chapters. Smaller volumes open faster, '
            'larger ones mean fewer files.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: Gap.md),
          DropdownButton<int>(
            value: _value,
            isExpanded: true,
            items: [
              for (final n in const [10, 20, 25, 50, 100, 200])
                DropdownMenuItem(value: n, child: Text('$n chapters')),
            ],
            onChanged: (v) => setState(() => _value = v ?? _value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_value),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
