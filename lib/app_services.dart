import 'core/app_paths.dart';
import 'core/log.dart';
import 'core/platform_caps.dart';
import 'data/db/app_database.dart';
import 'data/repos/account_repo.dart';
import 'data/repos/job_repo.dart';
import 'data/repos/library_repo.dart';
import 'data/repos/settings_repo.dart';
import 'net/http_service.dart';
import 'queue/download_manager.dart';
import 'queue/foreground_keepalive.dart';
import 'queue/volume_service.dart';
import 'sources/generic/page_renderer.dart';
import 'sources/generic/process_page_renderer.dart';
import 'sources/source_registry.dart';
import 'ui/browser/cef_host.dart';
import 'ui/browser/webview_host.dart';
import 'ui/browser/webview_renderer.dart';

/// Everything long-lived, constructed once in dependency order.
class AppServices {
  AppServices._({
    required this.db,
    required this.library,
    required this.jobs,
    required this.accounts,
    required this.settings,
    required this.http,
    required this.sources,
    required this.volumes,
    required this.queue,
    required this.keepAlive,
  });

  final AppDatabase db;
  final LibraryRepo library;
  final JobRepo jobs;
  final AccountRepo accounts;
  final SettingsRepo settings;
  final HttpService http;
  final SourceRegistry sources;
  final VolumeService volumes;
  final DownloadManager queue;
  final ForegroundKeepAlive keepAlive;

  static AppServices? _instance;
  static AppServices get instance {
    final i = _instance;
    if (i == null) throw StateError('AppServices.boot() must run first');
    return i;
  }

  static Future<AppServices> boot() async {
    await AppPaths.init();

    final db = AppDatabase();
    final settings = SettingsRepo(db);
    await settings.load();

    final http = await HttpService.init(
      defaultInterval: Duration(milliseconds: settings.delayMs),
    );
    final sources = SourceRegistry.init(http);

    final library = LibraryRepo(db);
    final jobs = JobRepo(db);
    final accounts = AccountRepo(db);
    final volumes = VolumeService(library, settings);

    final queue = DownloadManager(
      jobs: jobs,
      library: library,
      settings: settings,
      volumes: volumes,
      sources: sources,
      http: http,
    );

    // A job still marked "running" means the process died mid-download. Move
    // those to paused so the UI does not show a download that is not happening.
    await jobs.recoverInterrupted();

    final keepAlive = ForegroundKeepAlive(queue)..init();

    // Must run before anything can open a WebView: on Windows this is what
    // moves WebView2's profile off the read-only install directory it would
    // otherwise crash trying to write to, and it can decide there is no usable
    // embedded browser at all, which the UI below then has to respect.
    await WebViewHost.init();

    // Linux's embedded browser. Must be up before the shell builds, because
    // whether the browse tab exists at all depends on whether this succeeded.
    await CefHost.init();

    // Lets the generic source read JavaScript-rendered sites.
    //
    // Mobile uses the embedded WebView. Desktop drives an installed Chrome
    // headlessly instead — the WebView plugin has no Linux build, but that is
    // a gap in that package, not in the platform, and rendering only needs
    // something that runs scripts and returns a DOM.
    if (PlatformCaps.hasInAppWebView) {
      PageRendering.install(WebViewPageRenderer());
    } else {
      final process = await ProcessPageRenderer.detect();
      if (process != null) PageRendering.install(process);
    }

    Log.info('app', 'Booted — ${sources.all.length} sources registered');

    return _instance = AppServices._(
      db: db,
      library: library,
      jobs: jobs,
      accounts: accounts,
      settings: settings,
      http: http,
      sources: sources,
      volumes: volumes,
      queue: queue,
      keepAlive: keepAlive,
    );
  }

  Future<void> shutdown() async {
    await queue.waitForIdle();
    await keepAlive.stop();
    await queue.dispose();
    await WebViewHost.dispose();
    await CefHost.shutdown();
    await db.close();
  }
}
