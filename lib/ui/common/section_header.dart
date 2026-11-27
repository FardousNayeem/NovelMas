import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A settings-style group heading: a small accent label and an optional line
/// that says what the group is for. Pass [divider] to rule it off from the
/// group above.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.description,
    this.divider = true,
  });

  final String title;
  final String? description;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (divider) const Divider(height: Gap.xl),
        Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.lg,
            divider ? Gap.sm : Gap.lg,
            Gap.lg,
            Gap.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: Gap.xs),
                Text(
                  description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
