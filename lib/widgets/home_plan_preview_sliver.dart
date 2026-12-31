import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/task.dart';
import '../services/task_localizer.dart';
import '../theme/task_category_style.dart';
import '../theme/home_card_style.dart';
import 'home_card_entrance.dart';
import 'home_hero_art.dart';

class HomePlanPreviewSliver extends StatelessWidget {
  const HomePlanPreviewSliver({
    super.key,
    required this.laterTasks,
    required this.onTap,
    this.optional = false,
  });

  /// Tasks still open today, without the one shown in the hero card.
  final List<Task> laterTasks;
  final VoidCallback onTap;

  /// The day's goal does not need these tasks.
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final safeLater = laterTasks.length.clamp(0, 99);

    return SliverToBoxAdapter(
      child: HomeCardEntrance(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DecoratedBox(
            decoration: HomeCardStyle.decoration(scheme),
            child: Material(
              color: Colors.transparent,
              borderRadius: HomeCardStyle.borderRadius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                borderRadius: HomeCardStyle.borderRadius,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.todaysRhythm,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  optional && safeLater > 0
                                      ? l10n.tr('Optional - no pressure.')
                                      : l10n.otherTasksTodayLabel(safeLater),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: HomeCardStyle.secondaryForeground(
                                      scheme,
                                    ),
                                    fontWeight: FontWeight.w400,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                      for (final (index, task) in laterTasks.take(3).indexed)
                        HomeCardEntrance(
                          key: ValueKey(
                            task.assignmentId ?? '${task.id}:$index',
                          ),
                          delay: Duration(milliseconds: 120 + 90 * index),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: _LaterTaskRow(task: task),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LaterTaskRow extends StatelessWidget {
  const _LaterTaskRow({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final category = task.category.toLowerCase();
    final palette = HomeHeroPalette.of(category);
    final dark = scheme.brightness == Brightness.dark;
    final tone = dark ? palette.glow : palette.bright;
    final seconds = task.totalDurationSeconds;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.withOpacity(dark ? 0.16 : 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(TaskCategoryStyle.icon(category), size: 20, color: tone),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            TaskLocalizer.localizeTitle(
              task.title,
              localeCode: Localizations.localeOf(context).languageCode,
              category: task.category,
              taskId: task.id,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          seconds < 60
              ? context.l10n.secondsLabel(seconds)
              : context.l10n.minuteShortLabel((seconds / 60).ceil()),
          style: theme.textTheme.labelMedium?.copyWith(
            color: HomeCardStyle.secondaryForeground(scheme),
          ),
        ),
      ],
    );
  }
}
