import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_services.dart';
import '../../core/platform_caps.dart';
import '../../data/db/app_database.dart';

/// Reads one volume PDF.
///
/// Reading position is saved back to the volume row on every page change, so
/// closing and reopening lands where you left off — the thing that makes a
/// PDF-based reader tolerable for a 900-chapter serial.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.novel, required this.volume});

  final NovelRow novel;
  final VolumeRow volume;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _controller = PdfViewerController();
  final _services = AppServices.instance;

  int _currentPage = 1;
  int _pageCount = 0;
  bool _chromeVisible = true;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.volume.lastReadPage;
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
                IconButton(
                  icon: const Icon(Icons.ios_share),
                  tooltip: 'Export',
                  onPressed: () => _export(path),
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () => setState(() => _chromeVisible = !_chromeVisible),
        child: PdfViewer.file(
          path,
          controller: _controller,
          initialPageNumber: widget.volume.lastReadPage,
          params: PdfViewerParams(
            onViewerReady: (document, controller) {
              setState(() => _pageCount = document.pages.length);
            },
            onPageChanged: (pageNumber) {
              if (pageNumber == null) return;
              setState(() => _currentPage = pageNumber);
              // Cheap write, and losing your place is worse than the cost.
              _services.library
                  .saveReadingPosition(widget.volume.id, pageNumber);
            },
          ),
        ),
      ),
      bottomNavigationBar: _chromeVisible && _pageCount > 0
          ? BottomAppBar(
              height: 62,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Text('$_currentPage / $_pageCount'),
                  Expanded(
                    child: Slider(
                      value: _currentPage.toDouble().clamp(1, _pageCount.toDouble()),
                      min: 1,
                      max: _pageCount.toDouble(),
                      onChanged: (v) => _controller.goToPage(
                        pageNumber: v.round(),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  /// The chapter bookmarks written into the PDF, used as a jump list.
  Future<void> _showOutline() async {
    final outline = await _controller.document.loadOutline();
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
    // Android's scoped storage makes writing to a user-visible folder awkward;
    // the share sheet ("Save to Files") is the path that needs no permission.
    // Desktop already has the file somewhere reachable, so just say where.
    if (PlatformCaps.hasScopedStorage) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          text: '${widget.novel.title} — Volume ${widget.volume.number}',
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Rebuild failed: $e')));
    }
  }
}
