import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_services.dart';
import 'core/platform_caps.dart';
import 'ui/controllers/accounts_controller.dart';
import 'ui/controllers/downloads_controller.dart';
import 'ui/controllers/library_controller.dart';
import 'ui/home/home_shell.dart';
import 'ui/theme/app_theme.dart';

class NovelMasApp extends StatelessWidget {
  const NovelMasApp({super.key});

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

  static ThemeMode _themeMode() => switch (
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
