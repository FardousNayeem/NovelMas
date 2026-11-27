import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/db/app_database.dart';
import '../controllers/library_controller.dart';
import '../common/empty_state.dart';
import '../theme/tokens.dart';
import 'library_query.dart';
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
          Obx(
            () => PopupMenuButton<LibrarySort>(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort: ${controller.sort.value.label}',
              initialValue: controller.sort.value,
              onSelected: (value) => controller.sort.value = value,
              itemBuilder: (_) => [
                for (final sort in LibrarySort.values)
                  CheckedPopupMenuItem(
                    value: sort,
                    checked: sort == controller.sort.value,
                    child: Text(sort.label),
                  ),
              ],
            ),
          ),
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
        final visible = controller.visibleNovels;
        return Column(
          children: [
            _SearchField(controller: controller),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off,
                      title: 'No matches',
                      message:
                          'Nothing in the library matches '
                          '"${controller.query.value.trim()}".',
                    )
                  : ListView.separated(
                      // Bottom room so the last card clears the Add novel
                      // button.
                      padding: const EdgeInsets.fromLTRB(
                        Gap.lg,
                        Gap.sm,
                        Gap.lg,
                        96,
                      ),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: Gap.sm),
                      itemBuilder: (context, i) {
                        final novel = visible[i];
                        return NovelTile(
                          novel: novel,
                          downloaded: controller.downloadedFor(novel),
                        );
                      },
                    ),
            ),
          ],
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

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(controller.statusMessage.value)));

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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.to<void>(() => NovelDetailPage(novelId: novel.id)),
        child: Padding(
          padding: const EdgeInsets.all(Gap.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NovelCover(url: novel.coverUrl, width: 60, height: 86),
              const SizedBox(width: Gap.lg),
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
                    const SizedBox(height: Gap.xs),
                    Text(
                      [
                        if (novel.author.isNotEmpty) novel.author,
                        _hostOf(novel.url),
                      ].where((s) => s.isNotEmpty).join('  ·  '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Gap.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 3,
                        backgroundColor: theme.colorScheme.surfaceContainer,
                        color: complete
                            ? StatusColors.of(context).success
                            : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    Text(
                      total == 0
                          ? 'No chapter list yet'
                          : complete
                          ? 'All $total chapters downloaded'
                          : '$downloaded of $total downloaded',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: complete
                            ? StatusColors.of(context).success
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
        child: url == null
            ? fallback()
            : Image.network(
                url!,
                fit: BoxFit.cover,
                width: width,
                height: height,
                // A grey block while loading, sized exactly like the final
                // image, so rows never jump as covers arrive.
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : Container(color: theme.colorScheme.surfaceContainer),
                errorBuilder: (_, _, _) => fallback(),
              ),
      ),
    );
  }
}

/// Filters the library as you type. Esc clears it.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller});

  final LibraryController controller;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _text = TextEditingController(text: widget.controller.query.value);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.controller.query.value = '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.xs, Gap.lg, Gap.xs),
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _clear},
        child: TextField(
          controller: _text,
          onChanged: (value) => widget.controller.query.value = value,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Search title, author or site',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: ValueListenableBuilder(
              valueListenable: _text,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: 'Clear search (Esc)',
                      onPressed: _clear,
                    ),
            ),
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
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: Gap.md),
            Text(
              'Paste the novel\'s main page, not a chapter.\n'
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
    return EmptyState(
      icon: Icons.local_library_outlined,
      title: 'Nothing here yet',
      message:
          'Find a novel in Browse and tap Get chapters, or paste its '
          'page URL here.',
      action: FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add novel'),
      ),
    );
  }
}
