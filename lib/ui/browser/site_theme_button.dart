import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart' show siteOf;
import 'package:flutter/material.dart';

import '../../app_services.dart';

/// Dark or light for the site in the address bar, remembered per site.
///
/// Dark (the default) asks the site for its dark theme and darkens it when it
/// has none. Light leaves the site exactly as it is. The browser view rebuilds
/// on the same page when this changes, because its scripts are fixed when the
/// view is created.
class SiteThemeButton extends StatelessWidget {
  const SiteThemeButton({super.key, required this.host});

  final String host;

  @override
  Widget build(BuildContext context) {
    final settings = AppServices.instance.settings;
    return ValueListenableBuilder<int>(
      valueListenable: settings.siteThemesChanged,
      builder: (context, _, _) {
        final site = host.isEmpty ? '' : siteOf(host);
        final light = settings.siteThemes[site] == 'light';
        return IconButton(
          tooltip: site.isEmpty
              ? 'Dark or light pages'
              : light
              ? '$site shown as is. Tap for dark'
              : '$site shown dark. Tap for light',
          onPressed: site.isEmpty
              ? null
              : () => settings.setSiteTheme(site, light ? 'dark' : 'light'),
          icon: Icon(
            light ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        );
      },
    );
  }
}
