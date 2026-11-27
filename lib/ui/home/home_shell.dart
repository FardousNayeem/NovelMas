import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/platform_caps.dart';
import '../accounts/accounts_page.dart';
import '../browser/browser_page.dart';
import '../downloads/downloads_page.dart';
import '../library/library_page.dart';
import '../settings/settings_page.dart';
import '../theme/tokens.dart';

/// Top-level navigation. Rail on wide windows, bottom bar on phones.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Browsing is the primary way in (you sign in and find novels on the site
  /// itself), but it needs an embedded WebView. Linux has none, and Windows
  /// only has one when the WebView2 Runtime is installed, which boot decides.
  /// Where there is none the tab is omitted and adding by URL is the way in.
  ///
  /// Read per build rather than cached in a `static final`: that would freeze
  /// whatever the answer happened to be the first time any shell was built.
  List<({IconData icon, IconData selected, String label})> get _destinations =>
      [
        if (PlatformCaps.hasEmbeddedWebView)
          (
            icon: Icons.travel_explore_outlined,
            selected: Icons.travel_explore,
            label: 'Browse',
          ),
        (
          icon: Icons.local_library_outlined,
          selected: Icons.local_library,
          label: 'Library',
        ),
        (
          icon: Icons.download_outlined,
          selected: Icons.download,
          label: 'Downloads',
        ),
        (icon: Icons.person_outline, selected: Icons.person, label: 'Accounts'),
        (
          icon: Icons.settings_outlined,
          selected: Icons.settings,
          label: 'Settings',
        ),
      ];

  /// Indices the user has actually opened.
  ///
  /// The stack below keeps every visited tab alive, but building all of them
  /// up front would start a browser nobody asked for, so a tab stays an empty
  /// box until it is first selected.
  final _visited = <int>{0};

  static Widget _pageFor(String label) => switch (label) {
    'Browse' => const BrowserPage(),
    'Library' => const LibraryPage(),
    'Downloads' => const DownloadsPage(),
    'Accounts' => const AccountsPage(),
    _ => const SettingsPage(),
  };

  /// Keeps visited tabs alive across switches.
  ///
  /// Rebuilding the browse tab on every visit used to mean tearing down a whole
  /// Chromium and starting another one, which costs seconds and drops you back
  /// on the home page having lost whatever you were reading. An `IndexedStack`
  /// keeps the state, and the session, where it was.
  Widget get _page {
    final destinations = _destinations;
    final index = _index.clamp(0, destinations.length - 1);
    _visited.add(index);

    return IndexedStack(
      index: index,
      sizing: StackFit.expand,
      children: [
        for (var i = 0; i < destinations.length; i++)
          if (_visited.contains(i))
            _pageFor(destinations[i].label)
          else
            const SizedBox.shrink(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final destinations = _destinations;

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              minWidth: 84,
              leading: const Padding(
                padding: EdgeInsets.only(top: Gap.lg, bottom: Gap.xl),
                child: _BrandMark(),
              ),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selected),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _page),
          ],
        ),
      );
    }

    return Scaffold(
      body: _page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selected),
              label: d.label,
            ),
        ],
      ),
    );
  }
}

/// The app's mark at the top of the navigation rail: the accent as a rounded
/// tile with an open book on it.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: Corner.controlRadius,
      ),
      child: Icon(Icons.auto_stories, size: 22, color: scheme.onPrimary),
    );
  }
}

/// Shown instead of the app on Flutter Web, where the browser's same-origin
/// policy makes the whole premise impossible.
class UnsupportedPlatformPage extends StatelessWidget {
  const UnsupportedPlatformPage({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.public_off,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: Gap.lg),
                Text(
                  'Not available here',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: Gap.md),
                Text(reason, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Convenience for pushing a page from anywhere without a BuildContext.
void pushPage(Widget page) => Get.to<void>(() => page);
