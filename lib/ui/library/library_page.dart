import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/db/app_database.dart';
import '../controllers/library_controller.dart';
import '../theme/tokens.dart';
import 'novel_detail_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LibraryController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_link),
            tooltip: 'Add by URL',
            onPressed: () => _showAddDialog(context, controller),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.novels.isEmpty) {
          return _Empty(onAdd: () => _showAddDialog(context, controller));
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          itemCount: controller.novels.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.xs),
          itemBuilder: (context, i) {
            final novel = controller.novels[i];
            return NovelTile(
              novel: novel,
              downloaded: controller.downloadedFor(novel),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, controller),
        icon: const Icon(Icons.add),
        label: const Text('Add novel'),
      ),
    );
  }

  static Future<void> _showAddDialog(
    BuildContext context,
    LibraryController controller,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _AddNovelDialog(),
    );
    if (result == null || !context.mounted) return;

    final id = await controller.addFromUrl(result);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(controller.statusMessage.value)),
    );

    if (id != null) {
      final novel = controller.novels.firstWhereOrNull((n) => n.id == id);
      if (novel != null && context.mounted) {
        Get.to<void>(() => NovelDetailPage(novelId: novel.id));
      }
    }
  }
}

/// A library row: cover, title, author, and how much of it you actually have.
///
/// The progress line is the point. A list that only shows titles cannot answer
/// the question you open this screen to ask, which is "what can I read right
/// now?"
class NovelTile extends StatelessWidget {
  const NovelTile({super.key, required this.novel, required this.downloaded});

  final NovelRow novel;
  final int downloaded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = novel.advertisedChapters;
    final fraction = total == 0 ? 0.0 : (downloaded / total).clamp(0.0, 1.0);
    final complete = total > 0 && downloaded >= total;

    return InkWell(
      onTap: () => Get.to<void>(() => NovelDetailPage(novelId: novel.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NovelCover(url: novel.coverUrl, width: 52, height: 74),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    novel.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (novel.author.isNotEmpty) novel.author,
                      _hostOf(novel.url),
                    ].where((s) => s.isNotEmpty).join('  ·  '),
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Gap.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 3,
                      backgroundColor: theme.colorScheme.surfaceContainer,
                      color: complete
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: Gap.xs + 2),
                  Text(
                    total == 0
                        ? 'No chapter list yet'
                        : complete
                            ? 'All $total chapters downloaded'
                            : '$downloaded of $total downloaded',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _hostOf(String url) {
    try {
      return Uri.parse(url).host.replaceFirst('www.', '');
    } on FormatException {
      return '';
    }
  }
}

/// Cover art with a typographic fallback, so a missing image still reads as a
/// book rather than a broken-image icon.
class NovelCover extends StatelessWidget {
  const NovelCover({
    super.key,
    required this.url,
    required this.width,
    required this.height,
  });

  final String? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget fallback() => Container(
          color: theme.colorScheme.surfaceContainer,
          alignment: Alignment.center,
          child: Icon(
            Icons.menu_book_outlined,
            size: width * 0.38,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: Corner.smallRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outline),
            borderRadius: Corner.smallRadius,
          ),
          child: url == null
              ? fallback()
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                  // A grey block while loading, sized exactly like the final
                  // image, so rows never jump as covers arrive.
                  loadingBuilder: (context, child, progress) =>
                      progress == null
                          ? child
                          : Container(
                              color: theme.colorScheme.surfaceContainer,
                            ),
                  errorBuilder: (_, _, _) => fallback(),
                ),
        ),
      ),
    );
  }
}

class _AddNovelDialog extends StatefulWidget {
  const _AddNovelDialog();

  @override
  State<_AddNovelDialog> createState() => _AddNovelDialogState();
}

class _AddNovelDialogState extends State<_AddNovelDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a novel'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.url,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Novel page URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Paste the novel\'s main page — not a chapter.\n'
              '· royalroad.com/fiction/12345/some-title\n'
              '· wtr-lab.com/en/novel/6789/some-title',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_library_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                'Nothing here yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Add a novel by pasting its page URL. NovelMas reads the chapter '
                'list, then downloads chapters one at a time and builds them '
                'into PDFs you can read offline.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add novel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
