import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_services.dart';
import 'core/log.dart';
import 'core/platform_caps.dart';
import 'ui/controllers/accounts_controller.dart';
import 'ui/controllers/downloads_controller.dart';
import 'ui/controllers/library_controller.dart';
import 'ui/home/home_shell.dart';
import 'ui/theme/app_theme.dart';

class NovelMasApp extends StatefulWidget {
  const NovelMasApp({super.key});

  @override
  State<NovelMasApp> createState() => _NovelMasAppState();
}

class _NovelMasAppState extends State<NovelMasApp> {
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();

    // Nothing used to call `AppServices.shutdown()`, so closing the window
    // killed the process mid-flight: the chapter being written was lost, the
    // database was never closed, and on desktop a whole Chromium was left to
    // be reaped by the OS. `onExitRequested` is the desktop hook for "the user
    // asked to close" and is the only place that work can happen in time.
    _lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await _shutdown();
        return AppExitResponse.exit;
      },
      // Android does not route through onExitRequested; detach is the last
      // callback the process reliably gets.
      onDetach: _shutdown,
    );
  }

  bool _shuttingDown = false;

  Future<void> _shutdown() async {
    if (_shuttingDown) return;
    _shuttingDown = true;
    try {
      await AppServices.instance.shutdown();
    } catch (e) {
      Log.warn('app', 'Shutdown did not complete cleanly', e);
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'NovelMas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode(),
      initialBinding: _Bindings(),
      home: PlatformCaps.isSupported
          ? const HomeShell()
          : const UnsupportedPlatformPage(reason: ''),
    );
  }

  ThemeMode _themeMode() => switch (
      AppServices.instance.settings.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}

class _Bindings extends Bindings {
  @override
  void dependencies() {
    Get.put(LibraryController(), permanent: true);
    Get.put(DownloadsController(), permanent: true);
    Get.put(AccountsController(), permanent: true);
  }
}
