import 'package:flutter/material.dart';

import '../../data/db/app_database.dart';
import '../../data/repos/settings_repo.dart';
import '../theme/tokens.dart';

class DownloadRequest {
  const DownloadRequest({
    required this.start,
    required this.end,
    required this.delayMs,
  });

  final int start;
  final int end;
  final int delayMs;

  int get count => end - start + 1;
}

/// Chooses what to download and how fast.
///
/// The estimate at the bottom is the point of this sheet: a 900-chapter novel
/// at three seconds a chapter is most of an hour, and it is much better for
/// the user to see that before starting than to wonder why the app has been
/// busy all afternoon.
class DownloadRangeSheet extends StatefulWidget {
  const DownloadRangeSheet({
    super.key,
    required this.novel,
    required this.chapters,
    required this.defaultDelayMs,
  });

  final NovelRow novel;
  final List<ChapterRow> chapters;
  final int defaultDelayMs;

  @override
  State<DownloadRangeSheet> createState() => _DownloadRangeSheetState();
}

class _DownloadRangeSheetState extends State<DownloadRangeSheet> {
  late int _start;
  late int _end;
  late double _delayMs;
  bool _onlyMissing = true;

  int get _first =>
      widget.chapters.isEmpty ? 1 : widget.chapters.first.position;
  int get _last => widget.chapters.isEmpty ? 1 : widget.chapters.last.position;

  /// First chapter that has not been downloaded, the sensible default start.
  int get _firstMissing {
    for (final chapter in widget.chapters) {
      if (chapter.status != ChapterStatus.downloaded) return chapter.position;
    }
    return _last;
  }

  @override
  void initState() {
    super.initState();
    _start = _firstMissing;
    _end = _last;
    _delayMs = widget.defaultDelayMs.toDouble();
  }

  /// Chapters actually queued once already-downloaded ones are excluded.
  int get _effectiveCount {
    var count = 0;
    for (final chapter in widget.chapters) {
      if (chapter.position < _start || chapter.position > _end) continue;
      if (_onlyMissing && chapter.status == ChapterStatus.downloaded) continue;
      count++;
    }
    return count;
  }

  Duration get _estimate {
    // Roughly one second of transfer plus the configured idle gap.
    final perChapter = _delayMs + 1000;
    return Duration(milliseconds: (perChapter * _effectiveCount).round());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: Gap.xl,
        right: Gap.xl,
        top: 0,
        bottom: MediaQuery.viewInsetsOf(context).bottom + Gap.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Download chapters', style: theme.textTheme.titleLarge),
          const SizedBox(height: Gap.xs),
          Text(
            widget.novel.title,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: Gap.xl),

          Text('Range', style: theme.textTheme.labelLarge),
          RangeSlider(
            values: RangeValues(_start.toDouble(), _end.toDouble()),
            min: _first.toDouble(),
            max: _last.toDouble(),
            divisions: (_last - _first) > 0 ? (_last - _first) : null,
            labels: RangeLabels('$_start', '$_end'),
            onChanged: (values) => setState(() {
              _start = values.start.round();
              _end = values.end.round();
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Chapter $_start', style: theme.textTheme.bodySmall),
              Text('Chapter $_end', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              ActionChip(
                label: const Text('All'),
                onPressed: () => setState(() {
                  _start = _first;
                  _end = _last;
                }),
              ),
              ActionChip(
                label: const Text('Remaining'),
                onPressed: () => setState(() {
                  _start = _firstMissing;
                  _end = _last;
                }),
              ),
              ActionChip(
                label: const Text('Next 50'),
                onPressed: () => setState(() {
                  _start = _firstMissing;
                  _end = (_start + 49).clamp(_first, _last);
                }),
              ),
            ],
          ),

          const SizedBox(height: Gap.lg),
          SwitchListTile(
            value: _onlyMissing,
            onChanged: (v) => setState(() => _onlyMissing = v),
            title: const Text('Skip chapters already downloaded'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),

          const SizedBox(height: Gap.sm),
          Text('Gap between chapters', style: theme.textTheme.labelLarge),
          Slider(
            value: _delayMs,
            min: SettingsRepo.minDelayMs.toDouble(),
            max: 20000,
            divisions: 38,
            label: '${(_delayMs / 1000).toStringAsFixed(1)}s',
            onChanged: (v) => setState(() => _delayMs = v),
          ),
          Text(
            'Each chapter is fetched, saved, then the app waits '
            '${(_delayMs / 1000).toStringAsFixed(1)}s before requesting the '
            'next one. Never more than one request at a time.',
            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: Gap.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.lg,
              vertical: Gap.md,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: Corner.controlRadius,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    _effectiveCount == 0
                        ? 'Nothing to download in that range.'
                        : '$_effectiveCount chapters · about '
                              '${_formatDuration(_estimate)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: Gap.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: Gap.sm),
              FilledButton.icon(
                onPressed: _effectiveCount == 0
                    ? null
                    : () => Navigator.of(context).pop(
                        DownloadRequest(
                          start: _start,
                          end: _end,
                          delayMs: _delayMs.round(),
                        ),
                      ),
                icon: const Icon(Icons.download),
                label: const Text('Start'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration d) {
    if (d.inMinutes < 1) return '${d.inSeconds} seconds';
    if (d.inHours < 1) return '${d.inMinutes} minutes';
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    return minutes == 0
        ? '$hours hour${hours == 1 ? '' : 's'}'
        : '${hours}h ${minutes}m';
  }
}

Future<DownloadRequest?> showDownloadRangeSheet(
  BuildContext context, {
  required NovelRow novel,
  required List<ChapterRow> chapters,
  required int defaultDelayMs,
}) => showModalBottomSheet<DownloadRequest>(
  context: context,
  isScrollControlled: true,
  builder: (_) => SingleChildScrollView(
    child: DownloadRangeSheet(
      novel: novel,
      chapters: chapters,
      defaultDelayMs: defaultDelayMs,
    ),
  ),
);
