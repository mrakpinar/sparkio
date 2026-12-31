import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../theme/home_card_style.dart';
import '../theme/task_category_style.dart';
import 'spark_ui.dart';

class SurvivalPromptCard extends StatelessWidget {
  const SurvivalPromptCard({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SparkCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SparkIconTile(
                  icon: Icons.self_improvement_rounded,
                  tone: TaskCategoryStyle.tone(scheme, 'calm'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.tr('Rough day yesterday?'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tr(
                'Rest easy today. Enter Survival Mode to preserve your streak with just baseline habits.',
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: HomeCardStyle.secondaryForeground(scheme),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    child: Text(
                      l10n.tr('Push Through'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    child: Text(
                      l10n.tr('Survival Mode'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
