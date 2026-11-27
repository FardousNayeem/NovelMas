import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_services.dart';
import '../../core/log.dart';
import '../../data/repos/settings_repo.dart';
import '../browser/adblock_shield.dart';
import '../common/empty_state.dart';
import '../common/section_header.dart';
import '../theme/tokens.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsRepo get _settings => AppServices.instance.settings;

  /// Live slider positions, held locally while a drag is in progress.
  ///
  /// `onChanged` fires on every pixel of movement. Persisting there meant a
  /// database write per frame of a drag. The value is only worth storing once
  /// the user lets go, so the label follows these and `onChangeEnd` writes.
  double? _delayDrag;
  double? _fontSizeDrag;

  /// Keeps a stored value inside the slider's own bounds. A `Slider` asserts
  /// rather than clamping, so a setting written by an older build, or a wider
  /// range than this screen offers, would take the page down on open.
  static double _within(double value, double min, double max) =>
      value.clamp(min, max);

  @override
  Widget build(BuildContext context) {
    final delay =
        _delayDrag ??
        _within(
          _settings.delayMs.toDouble(),
          SettingsRepo.minDelayMs.toDouble(),
          20000,
        );
    final fontSize = _fontSizeDrag ?? _within(_settings.fontSize, 8, 18);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Gap.xl),
        children: [
          const SectionHeader(
            'Downloading',
            description: 'How fast NovelMas asks each site for chapters.',
            divider: false,
          ),
          ListTile(
            title: const Text('Gap between chapters'),
            subtitle: Text(
              '${(delay / 1000).toStringAsFixed(1)} seconds of idle '
              'time after each chapter finishes, before the next request. '
              'Lower is faster and far more likely to get you rate-limited.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
            child: Slider(
              value: delay,
              min: SettingsRepo.minDelayMs.toDouble(),
              max: 20000,
              divisions: 38,
              label: '${(delay / 1000).toStringAsFixed(1)}s',
              onChanged: (v) => setState(() => _delayDrag = v),
              onChangeEnd: (v) async {
                await _settings.setDelayMs(v.round());
                if (mounted) setState(() => _delayDrag = null);
              },
            ),
          ),
          ListTile(
            title: const Text('Retries per chapter'),
            subtitle: Text(
              'Give up on a chapter after ${_settings.maxAttempts} attempts '
              'and carry on with the rest.',
            ),
            trailing: DropdownButton<int>(
              value: _settings.maxAttempts,
              items: [
                for (final n in const [1, 2, 3, 5, 8])
                  DropdownMenuItem(value: n, child: Text('$n')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await _settings.setMaxAttempts(v);
                setState(() {});
              },
            ),
          ),
          const SectionHeader(
            'PDFs',
            description:
                'How downloaded chapters are bound into readable files.',
          ),
          ListTile(
            title: const Text('Chapters per volume'),
            subtitle: Text(
              'New novels are split into PDFs of ${_settings.chaptersPerVolume} '
              'chapters. Existing novels keep their own setting.',
            ),
            trailing: DropdownButton<int>(
              value: _settings.chaptersPerVolume,
              items: [
                for (final n in const [10, 20, 25, 50, 100, 200])
                  DropdownMenuItem(value: n, child: Text('$n')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await _settings.setChaptersPerVolume(v);
                setState(() {});
              },
            ),
          ),
          ListTile(
            title: const Text('Page size'),
            subtitle: const Text('Paper size of each PDF page.'),
            trailing: DropdownButton<String>(
              value: _settings.pageFormat,
              items: const [
                DropdownMenuItem(value: 'a5', child: Text('A5 (phone)')),
                DropdownMenuItem(value: 'a4', child: Text('A4 (print)')),
                DropdownMenuItem(value: 'letter', child: Text('Letter')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await _settings.setPageFormat(v);
                setState(() {});
              },
            ),
          ),
          ListTile(
            title: const Text('Body text size'),
            subtitle: Text(
              '${fontSize.toStringAsFixed(1)} pt text in new PDFs',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: fontSize,
              min: 8,
              max: 18,
              divisions: 20,
              label: fontSize.toStringAsFixed(1),
              onChanged: (v) => setState(() => _fontSizeDrag = v),
              onChangeEnd: (v) async {
                await _settings.setFontSize(v);
                if (mounted) setState(() => _fontSizeDrag = null);
              },
            ),
          ),
          SwitchListTile(
            value: _settings.autoBuildPdf,
            title: const Text('Build PDFs as chapters arrive'),
            subtitle: const Text(
              'A volume becomes readable the moment its last chapter lands, '
              'instead of waiting for the whole novel.',
            ),
            onChanged: (v) async {
              await _settings.setAutoBuildPdf(v);
              setState(() {});
            },
          ),
          const SectionHeader(
            'Appearance',
            description: 'The app theme and how sites look in the browser.',
          ),
          ListTile(
            title: const Text('Theme'),
            subtitle: const Text('Follow the system, or always light or dark.'),
            trailing: DropdownButton<String>(
              value: _settings.themeMode,
              items: const [
                DropdownMenuItem(value: 'system', child: Text('System')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await _settings.setThemeMode(v);
                Get.changeThemeMode(switch (v) {
                  'light' => ThemeMode.light,
                  'dark' => ThemeMode.dark,
                  _ => ThemeMode.system,
                });
                setState(() {});
              },
            ),
          ),
          SwitchListTile(
            value: _settings.darkenSites,
            title: const Text('Darken sites without a dark theme'),
            subtitle: const Text(
              'Sites with their own dark theme use it. Light-only pages in '
              'the browser are inverted, with images and video left as they are.',
            ),
            onChanged: (v) async {
              await _settings.setDarkenSites(v);
              setState(() {});
            },
          ),
          const SectionHeader(
            'Ad blocker',
            description: 'Blocks ads and trackers on pages opened in Browse.',
          ),
          const AdblockSettings(),
          const SectionHeader(
            'Diagnostics',
            description: 'What the app did and why, for when something stalls.',
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Activity log'),
            subtitle: const Text('Why a download stalled, in plain text'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to<void>(() => const _LogPage()),
          ),
        ],
      ),
    );
  }
}

class _LogPage extends StatelessWidget {
  const _LogPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear',
            onPressed: Log.clear,
          ),
        ],
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: Log.revision,
        builder: (context, _, _) {
          final entries = Log.entries.reversed.toList(growable: false);
          if (entries.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Nothing logged yet',
              message:
                  'Downloads, sign-ins and errors show up here as they happen.',
            );
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final entry = entries[i];
              return ListTile(
                dense: true,
                leading: Icon(
                  switch (entry.level) {
                    LogLevel.error => Icons.error_outline,
                    LogLevel.warn => Icons.warning_amber,
                    LogLevel.info => Icons.info_outline,
                    LogLevel.debug => Icons.bug_report_outlined,
                  },
                  size: 18,
                  color: switch (entry.level) {
                    LogLevel.error => Theme.of(context).colorScheme.error,
                    LogLevel.warn => StatusColors.of(context).warning,
                    _ => null,
                  },
                ),
                title: Text(
                  entry.message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                subtitle: Text(
                  '${entry.tag} · ${entry.time.toIso8601String().substring(11, 19)}'
                  '${entry.error == null ? '' : '\n${entry.error}'}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                isThreeLine: entry.error != null,
              );
            },
          );
        },
      ),
    );
  }
}
