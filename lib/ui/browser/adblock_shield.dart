import 'package:adblock_plugin_flutter/adblock_plugin_flutter.dart';
import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../theme/tokens.dart';

AdblockService get _adblock => AppServices.instance.adblock;

/// The app bar shield: on or off at a glance, with the count blocked on the
/// current page. Tapping it opens [AdblockSheet] for [host].
class AdblockShieldButton extends StatelessWidget {
  const AdblockShieldButton({super.key, required this.host});

  final String host;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _adblock,
      builder: (context, _) {
        final a = _adblock;
        final on = a.enabled && !a.isPaused(host);
        final n = a.pageBlocked;
        final icon = Icon(
          on ? Icons.shield : Icons.shield_outlined,
          color: on ? cs.primary : cs.onSurfaceVariant,
        );
        return IconButton(
          tooltip: on
              ? 'Ad blocker: $n blocked on this page'
              : 'Ad blocker is off here',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => AdblockSheet(host: host),
          ),
          icon: !on || n == 0
              ? icon
              : Badge(
                  label: Text(n > 99 ? '99+' : '$n'),
                  backgroundColor: cs.primary,
                  textColor: cs.onPrimary,
                  child: icon,
                ),
        );
      },
    );
  }
}

/// Blocker on or off, and a per-site pause for a page that breaks.
class AdblockSheet extends StatelessWidget {
  const AdblockSheet({super.key, required this.host});

  final String host;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: _adblock,
      builder: (context, _) {
        final a = _adblock;
        final paused = a.isPaused(host);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.sm, Gap.xl, Gap.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      a.enabled && !paused
                          ? Icons.shield
                          : Icons.shield_outlined,
                      color: a.enabled && !paused
                          ? t.colorScheme.primary
                          : t.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: Gap.md),
                    Text('Ad blocker', style: t.textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  '${a.enabled && !paused ? a.pageBlocked : 0} blocked on this page, '
                  '${a.totalBlocked} in total',
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.md),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Block ads and trackers'),
                  subtitle: Text(
                    a.lastUpdated == null
                        ? 'Built-in list for now. The full filter lists are downloading.'
                        : '${a.networkRuleCount} network rules from '
                              '${a.enabledListCount} filter lists',
                  ),
                  value: a.enabled,
                  onChanged: a.setEnabled,
                ),
                if (host.isNotEmpty)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Block on ${siteOf(host)}'),
                    subtitle: const Text(
                      'Turn off if this site breaks or will not load',
                    ),
                    value: a.enabled && !paused,
                    onChanged: a.enabled
                        ? (on) => a.setPaused(host, !on)
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The settings page section: on or off, filter lists, updates and the
/// sites the user paused from the shield.
class AdblockSettings extends StatelessWidget {
  const AdblockSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: _adblock,
      builder: (context, _) {
        final a = _adblock;
        final paused = a.pausedHosts.toList()..sort();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.shield_outlined),
              title: const Text('Block ads and trackers'),
              subtitle: Text(
                '${a.totalBlocked} blocked so far. ${a.networkRuleCount} network '
                'and ${a.siteRuleCount} site rules.',
              ),
              value: a.enabled,
              onChanged: a.setEnabled,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.lg,
                Gap.md,
                Gap.lg,
                Gap.xs,
              ),
              child: Text('Filter lists', style: t.textTheme.labelLarge),
            ),
            for (final l in a.lists)
              CheckboxListTile(
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l.name),
                subtitle: Text(_listStatus(a, l.id)),
                value: a.isListOn(l.id),
                onChanged: a.updating
                    ? null
                    : (on) => a.setListOn(l.id, on ?? false),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, 0),
              child: OutlinedButton.icon(
                onPressed: a.updating ? null : () => a.updateLists(force: true),
                icon: a.updating
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(a.updating ? 'Updating' : 'Update lists now'),
              ),
            ),
            if (a.message != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, 0),
                child: Text(
                  a.message!,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.error,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.md, Gap.lg, 0),
              child: Text(
                'Lists update every ${AdblockService.maxAge.inDays} days. '
                'Pause a site from the shield in the browser.',
                style: t.textTheme.bodySmall,
              ),
            ),
            if (paused.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.lg,
                  Gap.lg,
                  Gap.lg,
                  Gap.xs,
                ),
                child: Text('Paused on', style: t.textTheme.labelLarge),
              ),
              for (final h in paused)
                ListTile(
                  dense: true,
                  title: Text(h),
                  trailing: IconButton(
                    tooltip: 'Block ads here again',
                    icon: const Icon(Icons.close),
                    onPressed: () => a.setPaused(h, false),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  static String _listStatus(AdblockService a, String id) {
    if (!a.isListOn(id)) return 'Off';
    final updated = a.listUpdated(id);
    if (updated == null) return 'Not downloaded yet';
    final days = DateTime.now().difference(updated).inDays;
    return days == 0 ? 'Updated today' : 'Updated $days days ago';
  }
}
