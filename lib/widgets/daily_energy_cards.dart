import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../theme/home_card_style.dart';
import '../theme/task_category_style.dart';
import 'spark_ui.dart';

/// Offers a light day after a low mood.
class LightDayOfferCard extends StatelessWidget {
  const LightDayOfferCard({
    super.key,
    required this.afterRoughYesterday,
    required this.hasStreak,
    required this.onAccept,
    required this.onDecline,
  });

  /// The low mood is yesterday's, not today's.
  final bool afterRoughYesterday;
  final bool hasStreak;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _EnergyCard(
      icon: Icons.self_improvement_rounded,
      category: 'calm',
      title: l10n.tr(
        afterRoughYesterday ? 'Rough day yesterday?' : "Let's keep today light",
      ),
      message: l10n.tr(
        hasStreak
            ? 'One task keeps your streak today. The rest is optional.'
            : 'One task is enough today. The rest is optional.',
      ),
      actions: _ChoiceButtons(
        declineLabel: l10n.tr('Keep my plan'),
        acceptLabel: l10n.tr('Make it light'),
        onDecline: onDecline,
        onAccept: onAccept,
      ),
    );
  }
}

/// Shown for the rest of a light day, with the way back to the normal plan.
class LightDayActiveCard extends StatelessWidget {
  const LightDayActiveCard({
    super.key,
    required this.goalMet,
    required this.onRevert,
  });

  final bool goalMet;
  final VoidCallback? onRevert;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _EnergyCard(
      icon: Icons.self_improvement_rounded,
      category: 'calm',
      title: l10n.tr('Light day'),
      message: l10n.tr(
        goalMet
            ? 'You showed up. That is enough for today.'
            : 'One task is enough today. The rest is optional.',
      ),
      actions: Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton(
          onPressed: onRevert,
          child: Text(l10n.tr('Back to normal')),
        ),
      ),
    );
  }
}

/// Offers one extra task after a good mood.
class EnergyBoostCard extends StatelessWidget {
  const EnergyBoostCard({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _EnergyCard(
      icon: Icons.bolt_rounded,
      category: 'growth',
      title: l10n.tr('You have energy today'),
      message: l10n.tr(
        'Want to add one more step? Your streak does not depend on it.',
      ),
      actions: _ChoiceButtons(
        declineLabel: l10n.tr("I'm good"),
        acceptLabel: l10n.tr('Add a step'),
        onDecline: onDecline,
        onAccept: onAccept,
      ),
    );
  }
}

class _ChoiceButtons extends StatelessWidget {
  const _ChoiceButtons({
    required this.declineLabel,
    required this.acceptLabel,
    required this.onDecline,
    required this.onAccept,
  });

  final String declineLabel;
  final String acceptLabel;
  final VoidCallback? onDecline;
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onDecline,
            child: Text(declineLabel, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: onAccept,
            child: Text(acceptLabel, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}

class _EnergyCard extends StatelessWidget {
  const _EnergyCard({
    required this.icon,
    required this.category,
    required this.title,
    required this.message,
    required this.actions,
  });

  final IconData icon;

  /// Sets the icon's colour.
  final String category;
  final String title;
  final String message;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, HomeCardStyle.gap),
      child: SparkCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SparkIconTile(
                  icon: icon,
                  tone: TaskCategoryStyle.tone(scheme, category),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: HomeCardStyle.secondaryForeground(scheme),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            actions,
          ],
        ),
      ),
    );
  }
}
