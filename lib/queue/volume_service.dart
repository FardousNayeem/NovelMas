import 'dart:io';

import '../core/log.dart';
import '../data/db/app_database.dart';
import '../data/repos/library_repo.dart';
import '../data/repos/settings_repo.dart';
import '../pdf/volume_pdf_builder.dart';

/// Works out which volume a chapter belongs to, and builds volume PDFs.
///
/// Volumes are pure arithmetic over chapter position — volume 1 is chapters
/// 1..N, volume 2 is N+1..2N — so they can be recomputed at any time and never
/// need to be stored to be understood.
class VolumeService {
  VolumeService(this._library, this._settings, {VolumePdfBuilder? builder})
      : _builder = builder ?? const VolumePdfBuilder();

  final LibraryRepo _library;
  final SettingsRepo _settings;
  final VolumePdfBuilder _builder;

  int volumeSizeFor(NovelRow novel) =>
      novel.chaptersPerVolume > 0 ? novel.chaptersPerVolume : _settings.chaptersPerVolume;

  int volumeNumberOf(int position, int size) => ((position - 1) ~/ size) + 1;

  ({int start, int end}) rangeOf(int volumeNumber, int size) => (
        start: (volumeNumber - 1) * size + 1,
        end: volumeNumber * size,
      );

  /// Builds the PDF for one volume. Returns null when the volume holds nothing
  /// downloadable yet.
  Future<BuiltVolume?> buildVolume(NovelRow novel, int volumeNumber) async {
    final size = volumeSizeFor(novel);
    final range = rangeOf(volumeNumber, size);

    final chapters =
        await _library.chaptersInRange(novel.id, range.start, range.end);
    if (chapters.isEmpty) return null;

    final downloaded =
        chapters.where((c) => c.status == ChapterStatus.downloaded).length;
    if (downloaded == 0) return null;

    // Clamp the recorded range to the chapters that actually exist, so the
    // last volume of a novel does not claim to cover chapters past the end.
    final actualEnd = chapters.last.position;

    final volumeId = await _library.upsertVolume(
      novelId: novel.id,
      number: volumeNumber,
      startPosition: range.start,
      endPosition: actualEnd,
    );
    final volume = await _library.volume(novel.id, volumeNumber);
    if (volume == null) return null;

    // Captured before the rebuild: the filename carries the chapter range, so
    // a volume rebuilt after more chapters landed writes to a *different* file
    // — "Vol 01 (Ch 1-37).pdf" becomes "Vol 01 (Ch 1-50).pdf". Without this
    // the superseded PDF stays on disk forever, and the library folder fills
    // with near-duplicate volumes that nothing points at.
    final previousPdf = volume.pdfPath;

    try {
      final built = await _builder.build(
        novel: novel,
        volume: volume,
        chapters: chapters,
        options: VolumePdfOptions(
          fontSize: _settings.fontSize,
          pageFormatName: _settings.pageFormat,
        ),
      );
      await _library.recordVolumeBuild(
        volumeId,
        pdfPath: built.path,
        pageCount: built.pageCount,
        byteSize: built.byteSize,
      );

      // Only after the row points at the new file, so a failure here leaves a
      // stray file rather than a volume with no readable PDF.
      if (previousPdf != null && previousPdf != built.path) {
        await _deleteQuietly(previousPdf);
      }
      return built;
    } catch (e, st) {
      Log.error('pdf', 'Failed to build volume $volumeNumber', '$e\n$st');
      rethrow;
    }
  }

  /// Rebuilds every volume that has content, used after a settings change or
  /// when the user asks for a refresh.
  Future<int> rebuildAll(NovelRow novel) async {
    final chapters = await _library.chapters(novel.id);
    if (chapters.isEmpty) return 0;

    final size = volumeSizeFor(novel);
    final last = volumeNumberOf(chapters.last.position, size);

    var built = 0;
    for (var number = 1; number <= last; number++) {
      final result = await buildVolume(novel, number);
      if (result != null) built++;
    }
    return built;
  }

  /// Deletes a volume's PDF from disk but keeps the chapter text, so it can be
  /// rebuilt without another round of downloading.
  Future<void> deletePdf(VolumeRow volume) async {
    final path = volume.pdfPath;
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  static Future<void> _deleteQuietly(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (e) {
      // A leftover file is untidy, not broken.
      Log.warn('pdf', 'Could not remove the superseded PDF $path', e);
    }
  }
}
