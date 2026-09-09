import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/app_paths.dart';
import '../../core/log.dart';
import 'page_renderer.dart';

/// Renders pages by driving an installed Chrome in headless mode.
///
/// This exists because the Flutter WebView plugin has no Linux build — a
/// limitation of that package, not of the platform. Linux has had capable
/// browser engines for decades, and rendering a page does not need a WebView
/// *widget* at all: it needs something that runs the scripts and hands back
/// the DOM. Chrome's `--dump-dom` does exactly that.
///
/// The profile directory is persistent, so signing in once through
/// [signInCommand] carries over to every later render.
class ProcessPageRenderer implements PageRenderer {
  ProcessPageRenderer._(this.executable, this.profileDir);

  final String executable;
  final Directory profileDir;

  /// How long to let scripts run before dumping. Chrome fast-forwards timers
  /// to this budget rather than waiting in real time.
  static const _virtualTimeBudget = Duration(seconds: 8);

  static const _candidates = [
    'google-chrome',
    'google-chrome-stable',
    'chromium',
    'chromium-browser',
    'brave-browser',
    'microsoft-edge',
    // Windows spellings, for a machine with no WebView2 Runtime but a browser.
    'chrome',
    'msedge',
  ];

  /// The renderer detection settled on, if any.
  ///
  /// Exposed so the interactive sign-in can drive the *same* browser and the
  /// *same* profile: a session established there is then already present for
  /// every later render.
  static ProcessPageRenderer? _detected;
  static ProcessPageRenderer? get detected => _detected;

  /// Returns a renderer if a usable browser is installed, else null.
  static Future<ProcessPageRenderer?> detect() async {
    for (final name in _candidates) {
      final path = await _which(name);
      if (path == null) continue;

      final profile = Directory(
        p.join(AppPaths.instance.support.path, 'render-profile'),
      );
      await profile.create(recursive: true);

      Log.info('renderer', 'Using $name for page rendering');
      return _detected = ProcessPageRenderer._(path, profile);
    }
    Log.info(
      'renderer',
      'No Chrome-family browser found; JavaScript-rendered sites will not work',
    );
    return null;
  }

  /// Locates an executable on PATH.
  ///
  /// Windows has no `which`; asking for it there fails silently and the
  /// fallback renderer — the only one a Windows box without the WebView2
  /// Runtime has — never starts.
  static Future<String?> _which(String name) async {
    final finder = Platform.isWindows ? 'where' : 'which';
    try {
      final result = await Process.run(finder, [name]);
      if (result.exitCode != 0) return null;
      // `where` can return several matches, one per line.
      final path = (result.stdout as String)
          .split(RegExp(r'[\r\n]+'))
          .map((line) => line.trim())
          .firstWhere((line) => line.isNotEmpty, orElse: () => '');
      return path.isEmpty ? null : path;
    } catch (_) {
      return null;
    }
  }

  /// What to run to sign in to a site once, in the same profile the renderer
  /// uses. Surfaced in the UI rather than buried in a log.
  String signInCommand(Uri url) =>
      '$executable --user-data-dir="${profileDir.path}" "$url"';

  @override
  Future<String?> render(Uri url) async {
    try {
      final result = await Process.run(executable, [
        '--headless=new',
        '--disable-gpu',
        '--no-first-run',
        '--no-default-browser-check',
        // Text is all that gets extracted; fetching artwork for hundreds of
        // chapters wastes the site's bandwidth and the user's.
        '--blink-settings=imagesEnabled=false',
        '--virtual-time-budget=${_virtualTimeBudget.inMilliseconds}',
        '--user-data-dir=${profileDir.path}',
        '--dump-dom',
        url.toString(),
      ]).timeout(const Duration(seconds: 45));

      if (result.exitCode != 0) {
        Log.warn('renderer', 'Chrome exited ${result.exitCode} for ${url.path}');
        return null;
      }

      final html = result.stdout as String;
      return html.trim().isEmpty ? null : html;
    } catch (e) {
      Log.warn('renderer', 'Render failed for ${url.host}${url.path}', e);
      return null;
    }
  }

  @override
  Future<void> dispose() async {}
}
