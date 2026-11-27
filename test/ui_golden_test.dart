@Tags(['golden'])
library;

import 'dart:io';

import 'package:novelmas/data/db/app_database.dart';
import 'package:novelmas/ui/library/library_page.dart';
import 'package:novelmas/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders the real widgets with the real theme to PNGs.
///
/// This exists so the interface can be looked at without a display: run
/// `flutter test --update-goldens test/ui_golden_test.dart` and inspect the
/// files under `test/goldens/`.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadNotoSans();
  });

  testWidgets('library list, light', (tester) async {
    await _pump(tester, AppTheme.light(), _libraryList());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/library_light.png'),
    );
  });

  testWidgets('library list, dark', (tester) async {
    await _pump(tester, AppTheme.dark(), _libraryList());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/library_dark.png'),
    );
  });

  testWidgets('type scale and controls, light', (tester) async {
    await _pump(tester, AppTheme.light(), const _StyleSheet());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/styles_light.png'),
    );
  });

  testWidgets('type scale and controls, dark', (tester) async {
    await _pump(tester, AppTheme.dark(), const _StyleSheet());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/styles_dark.png'),
    );
  });
}

Future<void> _pump(WidgetTester tester, ThemeData theme, Widget body) async {
  tester.view
    ..physicalSize = const Size(880, 1240)
    ..devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: body,
    ),
  );
  await tester.pumpAndSettle();
}

/// Fonts declared in pubspec are not registered automatically in the test
/// harness, so text would render as blank boxes without this.
Future<void> _loadNotoSans() async {
  const faces = {
    'assets/fonts/NotoSans-Regular.ttf': FontWeight.w400,
    'assets/fonts/NotoSans-Medium.ttf': FontWeight.w500,
    'assets/fonts/NotoSans-SemiBold.ttf': FontWeight.w600,
    'assets/fonts/NotoSans-Bold.ttf': FontWeight.w700,
  };

  final loader = FontLoader('NotoSans');
  for (final path in faces.keys) {
    final file = File(path);
    if (!await file.exists()) continue;
    loader.addFont(
      file.readAsBytes().then((b) => ByteData.view(Uint8List.fromList(b).buffer)),
    );
  }
  await loader.load();

  // Without this every Icon renders as an empty square, which hides whether
  // the real glyphs sit correctly against the text.
  final icons = File(
    '${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (await icons.exists()) {
    await (FontLoader('MaterialIcons')
          ..addFont(
            icons.readAsBytes().then(
                  (b) => ByteData.view(Uint8List.fromList(b).buffer),
                ),
          ))
        .load();
  }
}

/// Locates the Flutter SDK so the bundled icon font can be loaded.
String _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
  // `which flutter` resolves to <root>/bin/flutter.
  final exe = Platform.resolvedExecutable;
  final marker = '/bin/cache/dart-sdk';
  final index = exe.indexOf(marker);
  return index > 0 ? exe.substring(0, index) : '';
}

Widget _libraryList() => Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Icon(Icons.add_link),
          ),
        ],
      ),
      body: ListView(
        // Matches the padding LibraryPage gives its list.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // A spread of states: partly done, finished, barely started, and one
          // with no listing yet.
          NovelTile(novel: _novel(1, 'The Ninth Lantern', 'Wen Ruoyu', 312), downloaded: 47),
          const SizedBox(height: 8),
          NovelTile(novel: _novel(2, 'Salt and Iron Chronicles', 'Bak Seon-u', 88), downloaded: 88),
          const SizedBox(height: 8),
          NovelTile(
            novel: _novel(
              3,
              'A Very Long Title That Runs Past One Line And Has To Wrap Somewhere Sensible',
              'Ilya Vorontsova',
              1204,
            ),
            downloaded: 6,
          ),
          const SizedBox(height: 8),
          NovelTile(novel: _novel(4, 'Quiet Harbour', '', 0), downloaded: 0),
        ],
      ),
    );

NovelRow _novel(int id, String title, String author, int chapters) => NovelRow(
      id: id,
      sourceId: id.isEven ? 'wtrlab' : 'royalroad',
      sourceKey: '$id',
      title: title,
      author: author,
      description: '',
      coverUrl: null,
      url: id.isEven
          ? 'https://wtr-lab.com/en/novel/$id/x'
          : 'https://www.royalroad.com/fiction/$id/x',
      advertisedChapters: chapters,
      chaptersPerVolume: 50,
      addedAt: DateTime(2026, 9, 7),
      lastSyncedAt: null,
      folderName: title,
    );

/// A sheet showing the type scale and the main controls together, which is
/// where inconsistencies in weight, colour and spacing become obvious.
class _StyleSheet extends StatelessWidget {
  const _StyleSheet();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Display small', style: t.displaySmall),
          Text('Headline medium', style: t.headlineMedium),
          Text('Headline small', style: t.headlineSmall),
          Text('Title large', style: t.titleLarge),
          Text('Title medium', style: t.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Body medium. Chapters are fetched one at a time, then the app '
            'waits three seconds before requesting the next one.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text('Body small, used for secondary metadata.', style: t.bodySmall),
          Text('LABEL SMALL', style: t.labelSmall),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('The Ninth Lantern', style: t.titleMedium),
                  const SizedBox(height: 6),
                  Text('Waiting 3s before chapter 48', style: t.bodySmall),
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(value: 0.42),
                  const SizedBox(height: 8),
                  Text('47 downloaded · 2 skipped · 0 failed', style: t.labelSmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Wrap, not Row: the real screens wrap their action clusters, and a
          // rigid Row here just manufactures an overflow that the app cannot
          // actually hit.
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Download')),
              OutlinedButton(onPressed: () {}, child: const Text('Sign in')),
              TextButton(onPressed: () {}, child: const Text('Resume')),
            ],
          ),
          const SizedBox(height: 20),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Novel page URL',
              hintText: 'royalroad.com/fiction/12345/title',
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: const Text('47 of 312 downloaded')),
              Chip(label: const Text('3 locked')),
            ],
          ),
        ],
      ),
    );
  }
}
