import 'dart:async';

import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart';

import 'core/app_paths.dart';
import 'core/log.dart';
import 'data/db/app_database.dart';
import 'data/repos/account_repo.dart';
import 'data/repos/job_repo.dart';
import 'data/repos/library_repo.dart';
import 'data/repos/settings_repo.dart';
import 'net/settings_adblock_store.dart';
import 'net/http_service.dart';
import 'queue/download_manager.dart';
import 'queue/foreground_keepalive.dart';
import 'queue/volume_service.dart';
import 'sources/generic/page_renderer.dart';
import 'sources/generic/process_page_renderer.dart';
import 'sources/source_registry.dart';
import 'ui/browser/cef_host.dart';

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
    required this.adblock,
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
  final AdblockService adblock;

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

    // Ad blocking in the browse tab. The built-in host list works at once,
    // the full filter lists arrive in the background.
    final adblock = AdblockService(
      AppPaths.instance.support.path,
      store: SettingsAdblockStore(settings),
      channelName: 'NovelMasAdblock',
    );
    await adblock.load();
    unawaited(adblock.updateLists());

    // The desktop embedded browser, up before the shell builds: whether the
    // browse tab exists at all depends on whether this succeeded.
    await CefHost.init();

    // Lets the generic source read JavaScript-rendered sites without the user
    // having to visit each one in the browse tab.
    //
    // An installed Chrome driven headlessly, on whichever platform has one.
    // Rendering does not need a WebView *widget* — only something that runs
    // the scripts and hands back a DOM — so this stays independent of whatever
    // engine the browse tab happens to embed.
    final process = await ProcessPageRenderer.detect();
    if (process != null) PageRendering.install(process);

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
      adblock: adblock,
    );
  }

  Future<void> shutdown() async {
    await queue.waitForIdle();
    await keepAlive.stop();
    await queue.dispose();
    await CefHost.shutdown();
    await db.close();
  }
}
