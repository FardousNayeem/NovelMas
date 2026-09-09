import 'dart:io';

import 'package:novelmas/core/app_paths.dart';
import 'package:novelmas/data/db/app_database.dart';
import 'package:novelmas/data/repos/library_repo.dart';
import 'package:novelmas/net/http_service.dart';
import 'package:novelmas/pdf/volume_pdf_builder.dart';
import 'package:novelmas/sources/wtrlab_source.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// End-to-end run against the live site.
///
/// Excluded from the normal suite (tagged `live`) because it touches the
/// network and takes about a minute at the real politeness spacing. Run with:
///   flutter test --tags live test/live_download_test.dart
/// Live suites are opt-in: they fetch real pages from novel sites.
///
/// Run them with:
///   NOVELMAS_LIVE=1 flutter test `test/<file>.dart`
///
/// Gated on an environment variable rather than a test tag, because a `skip:`
/// in dart_test.yaml fires unconditionally and `exclude_tags` there conflicts
/// with `--tags` on the command line, leaving no way to opt back in.
String? get _liveSkip => Platform.environment['NOVELMAS_LIVE'] == '1'
    ? null
    : 'live suite; set NOVELMAS_LIVE=1 to run';

void main() {
  const target =
      'https://wtr-lab.com/en/novel/53101/noble-knight-i-have-a-portable-space';
  const wanted = 10;

  late Directory tmp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    // The binding installs an HttpOverrides that fails every request with 400
    // so unit tests cannot reach the network. This suite exists precisely to
    // reach it, so drop the override and use the real client.
    HttpOverrides.global = null;

    tmp = await Directory.systemTemp.createTemp('novelmas_live');
    _mockPathProvider(tmp.path);
    await AppPaths.init();
  });

  tearDownAll(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('downloads $wanted chapters and builds a PDF', () async {
    final http = await HttpService.init(
      defaultInterval: const Duration(seconds: 3),
    );
    final source = WtrLabSource(http);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final library = LibraryRepo(db);
    addTearDown(db.close);

    // ---------------------------------------------------------------- novel
    stdout.writeln('\n--- fetching novel page ---');
    final novel = await source.fetchNovel(Uri.parse(target));
    stdout.writeln('title            : ${novel.title}');
    stdout.writeln('author           : ${novel.author}');
    stdout.writeln('raw_id           : ${novel.sourceKey}');
    stdout.writeln('serie_id         : ${novel.extra['serieId']}');
    stdout.writeln('chapters listed  : ${novel.advertisedChapters}');

    expect(novel.title, isNotEmpty);
    expect(novel.extra['serieId'], isNotNull);

    final novelId = await library.upsertNovel(novel);

    // -------------------------------------------------------- chapter list
    stdout.writeln('\n--- fetching chapter list ---');
    final refs = await source.fetchChapterList(novel);
    stdout.writeln('chapter refs     : ${refs.length}');
    expect(refs, isNotEmpty);

    await library.syncChapterList(novelId, refs);

    // ------------------------------------------------------------ download
    stdout.writeln('\n--- downloading first $wanted, 3s apart ---');
    final clock = Stopwatch()..start();
    var ok = 0;
    var skipped = 0;
    var failed = 0;

    for (final ref in refs.take(wanted)) {
      final started = clock.elapsed;
      try {
        final content = await source.fetchChapter(novel, ref);
        final row = await library.chapterAt(novelId, ref.position);
        await library.storeChapterBody(
          row!.id,
          title: content.title,
          bodyHtml: content.bodyHtml,
          charCount: content.charCount,
        );
        ok++;
        stdout.writeln(
          'ch ${ref.position.toString().padLeft(3)}  '
          'ok    ${content.charCount.toString().padLeft(6)} chars  '
          '(+${(clock.elapsed - started).inMilliseconds}ms)',
        );
      } catch (e) {
        final label = e.runtimeType.toString();
        if (label.contains('Unavailable')) {
          skipped++;
        } else {
          failed++;
        }
        stdout.writeln('ch ${ref.position.toString().padLeft(3)}  $label');
      }
    }
    clock.stop();

    stdout.writeln(
      '\ndownloaded $ok, skipped $skipped, failed $failed '
      'in ${clock.elapsed.inSeconds}s',
    );

    // The politeness gap must actually have been applied: 10 chapters at 3s
    // spacing cannot legitimately finish in under ~27 seconds.
    if (ok + skipped + failed >= wanted) {
      expect(
        clock.elapsed.inSeconds,
        greaterThanOrEqualTo((wanted - 1) * 3),
        reason: 'the 3s gap between chapters was not honoured',
      );
    }

    expect(ok, greaterThan(0), reason: 'no chapters downloaded at all');

    // ----------------------------------------------------------------- pdf
    stdout.writeln('\n--- building volume PDF ---');
    final novelRow = (await library.novelById(novelId))!;
    final chapters = await library.chaptersInRange(novelId, 1, wanted);

    final volumeId = await library.upsertVolume(
      novelId: novelId,
      number: 1,
      startPosition: 1,
      endPosition: wanted,
    );
    final volume = (await library.volume(novelId, 1))!;

    final built = await const VolumePdfBuilder().build(
      novel: novelRow,
      volume: volume,
      chapters: chapters,
    );
    await library.recordVolumeBuild(
      volumeId,
      pdfPath: built.path,
      pageCount: built.pageCount,
      byteSize: built.byteSize,
    );

    final file = File(built.path);
    stdout.writeln('path             : ${built.path}');
    stdout.writeln('chapters in pdf  : ${built.chapterCount}');
    stdout.writeln('pages            : ${built.pageCount}');
    stdout.writeln('size             : ${(built.byteSize / 1024).round()} KB');

    expect(await file.exists(), isTrue);
    expect(built.pageCount, greaterThan(1));

    final header = await file.openRead(0, 5).first;
    expect(String.fromCharCodes(header), '%PDF-');

    // The folder must be named after the novel, not its id.
    stdout.writeln('folder           : ${novelRow.folderName}');
    expect(file.parent.path, endsWith(novelRow.folderName));
  }, timeout: const Timeout(Duration(minutes: 5)), skip: _liveSkip);
}

/// path_provider has no implementation in the test harness, so point its
/// directories at a temp folder.
void _mockPathProvider(String root) {
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async => root);
}
