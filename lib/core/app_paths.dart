import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Resolves the directories the app writes to, once, at startup.
///
/// `getExternalStorageDirectory` and friends throw on desktop, so nothing here
/// touches them — everything lives under the app's own support/documents dirs
/// and leaves the platform to decide where that is.
class AppPaths {
  AppPaths._(this.support, this.documents);

  final Directory support;
  final Directory documents;

  static AppPaths? _instance;
  static AppPaths get instance {
    final i = _instance;
    if (i == null) {
      throw StateError('AppPaths.init() must run before use');
    }
    return i;
  }

  static Future<AppPaths> init() async {
    final support = await getApplicationSupportDirectory();
    final documents = await getApplicationDocumentsDirectory();
    final paths = AppPaths._(support, documents);
    await paths.cookies.create(recursive: true);
    await paths.library.create(recursive: true);
    await paths.webViewData.create(recursive: true);
    return _instance = paths;
  }

  /// Persisted cookie jar, one subdirectory per host handled by cookie_jar.
  Directory get cookies => Directory(p.join(support.path, 'cookies'));

  /// Where the embedded browser keeps its profile.
  ///
  /// WebView2 on Windows defaults this to a `WebView2` folder beside the
  /// executable, and *crashes the process* if that folder cannot be written —
  /// which is the normal case for anything installed under Program Files. It
  /// has to be pointed somewhere the user owns before the first WebView is
  /// created.
  Directory get webViewData => Directory(p.join(support.path, 'webview'));

  /// Root for generated PDFs: `library/<novelId>/<file>.pdf`.
  Directory get library => Directory(p.join(documents.path, 'library'));

  /// A novel's own folder, named after the novel so the library is browsable
  /// from a file manager.
  Directory novelDir(String folderName) =>
      Directory(p.join(library.path, folderName));

  /// Where a novel's cover image is cached.
  File coverFile(String folderName) =>
      File(p.join(novelDir(folderName).path, 'cover.img'));

  String get databaseName => 'novelmas';
}
