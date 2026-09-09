import 'dart:io';

import 'package:novelmas/core/app_paths.dart';
import 'package:novelmas/net/http_service.dart';
import 'package:novelmas/sources/generic_source.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Diagnostic run of the generic source against real unofficial novel sites.
///
/// Reports what the extractor found rather than asserting success, because the
/// point is to learn which layouts it copes with. Only counts and lengths are
/// printed; chapter text is never echoed.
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
  const targets = {
    'mtlbooks':
        'https://www.mtlbooks.com/novel/gao-wu-after-breaking-off-the-relationship-awaken-the-s-level-talent',
    'lnmtl': 'https://lnmtl.com/novel/rise-of-qinglian',
  };

  late Directory tmp;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    tmp = await Directory.systemTemp.createTemp('novelmas_generic');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => tmp.path);
    await AppPaths.init();
  });

  tearDownAll(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  for (final entry in targets.entries) {
    test('generic source against ${entry.key}', () async {
      final http = await HttpService.init(
        defaultInterval: const Duration(seconds: 3),
      );
      final source = GenericSource(http);

      stdout.writeln('\n===== ${entry.key} =====');

      // ------------------------------------------------------------ novel
      try {
        final novel = await source.fetchNovel(Uri.parse(entry.value));
        stdout.writeln('title       : ${novel.title}');
        stdout.writeln('author      : '
            '${novel.author.isEmpty ? "(none found)" : novel.author}');
        stdout.writeln('cover       : ${novel.coverUrl ?? "(none found)"}');
        stdout.writeln('links found : ${novel.advertisedChapters}');

        // -------------------------------------------------------- chapters
        final refs = await source.fetchChapterList(novel);
        stdout.writeln('chapter refs: ${refs.length}');
        for (final ref in refs.take(3)) {
          stdout.writeln('  #${ref.position} ${ref.title}');
        }
        if (refs.length > 3) {
          stdout.writeln('  … last: #${refs.last.position} ${refs.last.title}');
        }

        // --------------------------------------------------------- content
        final first = refs.first;
        stdout.writeln('\nfetching chapter 1 …');
        try {
          final content = await source.fetchChapter(novel, first);
          stdout.writeln('chapter title: ${content.title}');
          stdout.writeln('body chars   : ${content.charCount}');
          stdout.writeln('RESULT       : WORKS');
        } catch (e) {
          stdout.writeln('chapter fetch FAILED: ${e.runtimeType}');
          stdout.writeln('  $e');
          stdout.writeln('RESULT       : INDEX ONLY');
        }
      } catch (e) {
        stdout.writeln('FAILED: ${e.runtimeType}');
        stdout.writeln('  $e');
        stdout.writeln('RESULT       : NOT SUPPORTED');
      }
    }, timeout: const Timeout(Duration(minutes: 3)), skip: _liveSkip);
  }
}
