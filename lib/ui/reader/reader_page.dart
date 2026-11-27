import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_services.dart';
import '../../core/log.dart';
import '../../core/platform_caps.dart';
import '../../core/system_open.dart';
import '../../data/db/app_database.dart';
import 'reader_keys.dart';
import 'reader_theme.dart';

/// Reads one volume PDF.
///
/// Reading position is saved back to the volume row on every page change, so
/// closing and reopening lands where you left off, the thing that makes a
/// PDF-based reader tolerable for a 900-chapter serial.
class ReaderPage extends StatefulWidget {
  const ReaderPage({
    super.key,
    required this.novel,
    required this.volume,
    this.initialChapter,
  });

  final NovelRow novel;
  final VolumeRow volume;

  /// Chapter position to jump to once the document is open, used when the
  /// reader is entered by tapping a specific chapter rather than the volume.
  final int? initialChapter;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _controller = PdfViewerController();
  final _services = AppServices.instance;

  int _currentPage = 1;
  int _pageCount = 0;
  bool _chromeVisible = true;
  late ReaderTheme _theme;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.volume.lastReadPage;
    _theme = ReaderTheme.fromName(_services.settings.readerTheme);
  }

  Future<void> _setTheme(ReaderTheme theme) async {
    setState(() => _theme = theme);
    await _services.settings.setReaderTheme(theme.name);
  }

  /// Jumps to a chapter using the named destinations the PDF builder wrote.
  ///
  /// The outline entries are titled `<position>. <title>`, so the position is
  /// enough to find one without storing page numbers per chapter, which would
  /// go stale the moment a volume is rebuilt at a different font size.
  Future<void> _jumpToChapter(int position) async {
    try {
      final outline = await _controller.document.loadOutline();
      final prefix = '$position. ';
      for (final node in outline) {
        if (!node.title.startsWith(prefix)) continue;
        final dest = node.dest;
        if (dest != null) _controller.goToDest(dest);
        return;
      }
    } catch (e) {
      Log.warn('reader', 'Could not jump to chapter $position', e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.volume.pdfPath;

    if (path == null || !File(path).existsSync()) {
      return Scaffold(
        appBar: AppBar(title: Text('Volume ${widget.volume.number}')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.broken_image_outlined, size: 40),
                const SizedBox(height: 12),
                const Text(
                  'The PDF for this volume is missing. The chapters are still '
                  'saved, so it can be rebuilt.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _rebuild,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Rebuild'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: _chromeVisible
          ? AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.novel.title,
                    style: const TextStyle(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Volume ${widget.volume.number} · chapters '
                    '${widget.volume.startPosition}–${widget.volume.endPosition}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.list),
                  tooltip: 'Chapters',
                  onPressed: _showOutline,
                ),
                PopupMenuButton<ReaderTheme>(
                  icon: Icon(_theme.icon),
                  tooltip: 'Page theme',
                  onSelected: _setTheme,
                  itemBuilder: (_) => [
                    for (final theme in ReaderTheme.values)
                      PopupMenuItem(
                        value: theme,
                        child: Row(
                          children: [
                            Icon(theme.icon, size: 18),
                            const SizedBox(width: 10),
                            Text(theme.label),
                            if (theme == _theme) ...[
                              const Spacer(),
                              const Icon(Icons.check, size: 16),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
                if (SystemOpen.available)
                  IconButton(
                    icon: const Icon(Icons.open_in_new),
                    tooltip: 'Open in system PDF viewer',
                    onPressed: () => _openExternally(path),
                  ),
                IconButton(
                  icon: const Icon(Icons.ios_share),
                  tooltip: 'Export',
                  onPressed: () => _export(path),
                ),
              ],
            )
          : null,
      body: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: GestureDetector(
          onTap: () => setState(() => _chromeVisible = !_chromeVisible),
          child: PdfViewer.file(
            path,
            controller: _controller,
            initialPageNumber: widget.volume.lastReadPage,
            params: PdfViewerParams(
              // The viewer keeps reporting for a frame or two after the reader
              // is popped, closing mid-load used to land on a `setState` after
              // dispose.
              backgroundColor: _theme.backgroundColor,
              pagePaintCallbacks: _theme.pagePainters,
              onViewerReady: (document, controller) async {
                if (!mounted) return;
                setState(() => _pageCount = document.pages.length);
                final chapter = widget.initialChapter;
                if (chapter != null) await _jumpToChapter(chapter);
              },
              onPageChanged: (pageNumber) {
                if (pageNumber == null || !mounted) return;
                setState(() => _currentPage = pageNumber);
                _savePosition(pageNumber);
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: _chromeVisible && _pageCount > 0
          ? BottomAppBar(
              height: 62,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Arrow keys turn pages. Home and End jump.',
                    child: Text('$_currentPage / $_pageCount'),
                  ),
                  Expanded(
                    child: Slider(
                      value: _currentPage.toDouble().clamp(
                        1,
                        _pageCount.toDouble(),
                      ),
                      min: 1,
                      max: _pageCount.toDouble(),
                      onChanged: (v) =>
                          _controller.goToPage(pageNumber: v.round()),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  /// Page turns from the keyboard on desktop.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_controller.isReady) {
      return KeyEventResult.ignored;
    }
    final target = pageForKey(
      event.logicalKey,
      current: _currentPage,
      count: _pageCount,
    );
    if (target == null) return KeyEventResult.ignored;
    _controller.goToPage(pageNumber: target);
    return KeyEventResult.handled;
  }

  Future<void> _openExternally(String path) async {
    if (await SystemOpen.path(path) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No app on this system opened the PDF')),
    );
  }

  /// Remembers the page without letting a write failure escape.
  ///
  /// Cheap, and losing your place is worse than the cost, but it is a
  /// fire-and-forget database write on every scroll, so a failure has to be
  /// swallowed here rather than surfacing as an unhandled async error.
  void _savePosition(int pageNumber) {
    unawaited(
      _services.library
          .saveReadingPosition(widget.volume.id, pageNumber)
          .catchError((Object e) {
            Log.warn('reader', 'Could not save the reading position', e);
          }),
    );
  }

  /// The chapter bookmarks written into the PDF, used as a jump list.
  Future<void> _showOutline() async {
    // `controller.document` asserts when nothing is attached yet, so tapping
    // the chapter list while the PDF is still opening would throw.
    if (!_controller.isReady) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Still opening the PDF…')));
      return;
    }

    final List<PdfOutlineNode> outline;
    try {
      outline = await _controller.document.loadOutline();
    } catch (e) {
      Log.warn('reader', 'Could not read the PDF outline', e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read the chapter list')),
      );
      return;
    }
    if (!mounted) return;

    if (outline.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This PDF has no chapter bookmarks')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, scrollController) => ListView.builder(
          controller: scrollController,
          itemCount: outline.length,
          itemBuilder: (context, i) {
            final node = outline[i];
            return ListTile(
              dense: true,
              title: Text(
                node.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                Navigator.of(context).pop();
                final dest = node.dest;
                if (dest != null) _controller.goToDest(dest);
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _export(String path) async {
    // Android's scoped storage makes writing to a user-visible folder awkward.
    // The share sheet ("Save to Files") is the path that needs no permission.
    // Desktop already has the file somewhere reachable, so just say where.
    if (PlatformCaps.hasScopedStorage) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          text: '${widget.novel.title}, Volume ${widget.volume.number}',
        ),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved at $path'),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  Future<void> _rebuild() async {
    try {
      await _services.volumes.buildVolume(widget.novel, widget.volume.number);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Rebuild failed: $e')));
    }
  }
}
