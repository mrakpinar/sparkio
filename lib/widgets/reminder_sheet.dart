import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../services/reminder_plan.dart';
import '../theme/home_card_style.dart';
import 'spark_ui.dart';

enum ReminderChoice { automatic, chooseTime, off }

String formatReminderTime(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Pops with the [ReminderChoice] the user tapped.
class ReminderSheet extends StatelessWidget {
  const ReminderSheet({super.key, required this.settings});

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void choose(ReminderChoice choice) => Navigator.of(context).pop(choice);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          decoration: HomeCardStyle.sheet(
            scheme,
          ).copyWith(borderRadius: HomeCardStyle.heroBorderRadius),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SparkSheetHandle(),
                Text(
                  l10n.tr('Daily reminder'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.tr('No reminder on days you have already finished.'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: HomeCardStyle.secondaryForeground(scheme),
                  ),
                ),
                const SizedBox(height: 18),
                SparkOptionTile(
                  title: l10n.tr('Automatic'),
                  subtitle: l10n.trf(
                    settings.learnedHour == null
                        ? 'Learns when you usually finish tasks. For now {time}.'
                        : 'When you usually finish tasks: {time}',
                    {
                      'time': formatReminderTime(
                        context,
                        settings.automaticMinutes,
                      ),
                    },
                  ),
                  selected: settings.enabled && settings.automatic,
                  onTap: () => choose(ReminderChoice.automatic),
                ),
                SparkOptionTile(
                  title: l10n.tr('Choose a time'),
                  subtitle: settings.automatic
                      ? l10n.tr('Same time every day')
                      : formatReminderTime(context, settings.minutes),
                  selected: settings.enabled && !settings.automatic,
                  onTap: () => choose(ReminderChoice.chooseTime),
                ),
                SparkOptionTile(
                  title: l10n.tr('Off'),
                  subtitle: l10n.tr('No daily reminder'),
                  selected: !settings.enabled,
                  onTap: () => choose(ReminderChoice.off),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
