import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app_strings.dart';
import '../models/level_unlocks.dart';
import '../services/daily_energy.dart';
import '../services/locale_service.dart';
import '../services/streak_service.dart';
import '../services/task_localizer.dart';
import '../services/task_repository.dart';
import '../theme/task_category_style.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../widgets/spark_ui.dart';
import '../widgets/home_card_entrance.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.currentLevel});
  static const bool _useScreenshotPreset = bool.fromEnvironment(
    'SCREENSHOT_STATS_PRESET',
    defaultValue: false,
  );
  static const bool _forceScreenshotPreset = bool.fromEnvironment(
    'SCREENSHOT_STATS_PRESET_FORCE',
    defaultValue: false,
  );
  final int currentLevel;

  Future<_StatsData> _load() async {
    final repo = TaskRepository();
    if (_useScreenshotPreset) {
      await repo.applyStatsScreenshotPreset(force: _forceScreenshotPreset);
    }
    final total = await repo.getTotalCompleted();
    final best = await repo.getBestStreak();
    final counts = await repo.getCategoryCounts();
    final dailyHistory = await repo.getDailyHistory(days: HardDays.window);
    final lastCompleted = await repo.getLastCompletedTask();
    final completionHourCounts = await repo.getCompletionHourCounts();
    final topTaskInsights = await repo.getTopTaskCompletionInsights(limit: 5);
    final weekKey = repo.currentWeekKey();
    final weeklyPlan = await repo.getWeeklyPlan(weekKey: weekKey);
    final weeklyProgress = await repo.getWeeklyProgress(weekKey: weekKey);
    final moodHistory = await repo.getMoodHistory();
    final weeklyTargets = weeklyPlan?.targets ?? const <String, int>{};
    final weeklyDoneByCategory = <String, int>{
      for (final entry in weeklyTargets.entries)
        if (entry.value > 0 && (weeklyProgress.done[entry.key] ?? 0) > 0)
          entry.key: weeklyProgress.done[entry.key]!,
    };
    final weeklyTarget = weeklyTargets.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    final weeklyDone = weeklyDoneByCategory.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    final favorite = _favoriteCategory(counts);
    return _StatsData(
      total: total,
      bestStreak: best,
      favorite: favorite,
      categoryCounts: counts,
      dailyHistory: dailyHistory,
      lastCompleted: lastCompleted,
      completionHourCounts: completionHourCounts,
      topTaskInsights: topTaskInsights,
      weeklyDone: weeklyDone,
      weeklyTarget: weeklyTarget,
      weeklyTargets: weeklyTargets,
      weeklyDoneByCategory: weeklyDoneByCategory,
      moodHistory: moodHistory,
    );
  }

  String _favoriteCategory(Map<String, int> counts) {
    if (counts.isEmpty) return '--';
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  String _label(String key) {
    return AppLocalizations.lookup(
      LocaleService.instance.effectiveLanguageCode,
      TaskCategoryStyle.label(key),
    );
  }

  Color _categoryColor(BuildContext context, String key) {
    return TaskCategoryStyle.tone(Theme.of(context).colorScheme, key);
  }

  IconData _categoryIcon(String key) {
    return TaskCategoryStyle.icon(key);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return SparkPage(
      title: context.l10n.tr('Your Stats'),
      child: FutureBuilder<_StatsData>(
        future: _load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          final favoriteLabel = _label(data.favorite);
          final favoriteColor = _categoryColor(context, data.favorite);

          return _StatsBody(
            scheme: scheme,
            theme: theme,
            data: data,
            favoriteLabel: favoriteLabel,
            favoriteColor: favoriteColor,
            labelResolver: _label,
            iconResolver: _categoryIcon,
            colorResolver: (key) => _categoryColor(context, key),
            currentLevel: currentLevel,
          );
        },
      ),
    );
  }
}

class _StatsBody extends StatefulWidget {
  const _StatsBody({
    required this.scheme,
    required this.theme,
    required this.data,
    required this.favoriteLabel,
    required this.favoriteColor,
    required this.labelResolver,
    required this.iconResolver,
    required this.colorResolver,
    required this.currentLevel,
  });

  final ColorScheme scheme;
  final ThemeData theme;
  final _StatsData data;
  final String favoriteLabel;
  final Color favoriteColor;
  final String Function(String) labelResolver;
  final IconData Function(String) iconResolver;
  final Color Function(String) colorResolver;
  final int currentLevel;

  @override
  State<_StatsBody> createState() => _StatsBodyState();
}

class _StatsBodyState extends State<_StatsBody> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = widget.scheme;
    final theme = widget.theme;
    final data = widget.data;
    final series = _buildDailySeries(data.dailyHistory, days: 7);
    final hardDays = HardDays.recent(
      moods: data.moodHistory,
      completions: data.dailyHistory,
      today: DateTime.now(),
    );
    final maxDaily = series.isEmpty
        ? 0
        : series.map((e) => e.count).reduce((a, b) => a > b ? a : b);
    final topCategories = _topCategories(data.categoryCounts, limit: 4);
    final badges = _buildBadges(
      data.total,
      data.bestStreak,
      data.categoryCounts,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        HomeCardEntrance(
          child: _StatsHero(
            total: data.total,
            category: data.favorite,
            rhythm: l10n.dayStreak(data.bestStreak),
            favorite: widget.favoriteLabel,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: HomeCardStyle.decoration(scheme),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionHeader(
                title: l10n.tr('Weekly Activity'),
                icon: Icons.bar_chart_rounded,
              ),
              if (data.weeklyTarget > 0) ...[
                const SizedBox(height: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _openWeeklyPlanDialog,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.tr('This week'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            '${data.weeklyDone}/${data.weeklyTarget}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: RewardColors.foreground(scheme),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _BarChart(series: series, maxValue: maxDaily, embedded: true),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeader(
          title: l10n.tr('Consistency'),
          icon: Icons.calendar_today_rounded,
        ),
        const SizedBox(height: 12),
        _HeatRow(series: series, maxValue: maxDaily),
        const SizedBox(height: 24),
        _SectionHeader(title: l10n.tr('Mood Flow'), icon: Icons.mood_rounded),
        const SizedBox(height: 12),
        _MoodHeatRow(moodHistory: data.moodHistory),
        if (hardDays.showedUp > 0) ...[
          const SizedBox(height: 12),
          _HardDaysNote(hardDays: hardDays),
        ],
        const SizedBox(height: 24),
        _SectionHeader(
          title: l10n.tr('Recent Win'),
          icon: Icons.emoji_events_rounded,
        ),
        const SizedBox(height: 12),
        _RecentWinCard(
          item: data.lastCompleted,
          color: widget.favoriteColor,
          labelResolver: widget.labelResolver,
          iconResolver: widget.iconResolver,
        ),
        const SizedBox(height: 24),
        _SectionHeader(
          title: l10n.tr('Badges'),
          icon: Icons.workspace_premium_rounded,
        ),
        const SizedBox(height: 12),
        _MilestoneLane(
          badges: badges,
          emptyMessage: l10n.tr(
            'Your first milestone is closer than you think.',
          ),
        ),
        const SizedBox(height: 28),
        _SectionHeader(
          title: l10n.tr('Personal Insights'),
          icon: Icons.insights_rounded,
          secondary: true,
        ),
        const SizedBox(height: 12),
        if (LevelUnlocks.canUseInsightModule(
          level: widget.currentLevel,
          module: InsightUnlockModule.personalInsights,
        ))
          _PersonalInsightsCard(
            hourCounts: data.completionHourCounts,
            topTasks: data.topTaskInsights,
            iconResolver: widget.iconResolver,
            colorResolver: widget.colorResolver,
          )
        else
          _LockedInsightsCard(
            requiredLevel: LevelUnlocks.personalInsightsLevel,
          ),
        const SizedBox(height: 24),
        _SectionHeader(
          title: l10n.tr('Category Focus'),
          icon: Icons.analytics_rounded,
          secondary: true,
        ),
        const SizedBox(height: 12),
        if (topCategories.isEmpty)
          _EmptyCard(
            message: l10n.tr('Your patterns will appear here.'),
            icon: Icons.auto_awesome_rounded,
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: HomeCardStyle.decoration(scheme),
            child: Column(
              children: [
                for (var index = 0; index < topCategories.length; index++) ...[
                  _CategoryBar(
                    label: widget.labelResolver(topCategories[index].key),
                    value: topCategories[index].value,
                    total: data.categoryCounts.values.fold<int>(
                      0,
                      (sum, count) => sum + count,
                    ),
                    color: widget.colorResolver(topCategories[index].key),
                    icon: widget.iconResolver(topCategories[index].key),
                  ),
                  if (index < topCategories.length - 1)
                    Divider(height: 1, color: scheme.outline.withOpacity(0.3)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _openWeeklyPlanDialog() async {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final targets =
        widget.data.weeklyTargets.entries
            .where((entry) => entry.value > 0)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    if (targets.isEmpty) return;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SparkIconTile(
                        asset: 'assets/in_app_icons/calendar.png',
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.tr('Weekly progress'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface.withOpacity(0.9),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: scheme.onSurfaceVariant.withOpacity(0.72),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.tr('This week')}: ${widget.data.weeklyDone}/${widget.data.weeklyTarget}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant.withOpacity(0.76),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final entry in targets)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _WeeklyProgressRow(
                                label: widget.labelResolver(entry.key),
                                color: widget.colorResolver(entry.key),
                                done:
                                    widget.data.weeklyDoneByCategory[entry
                                        .key] ??
                                    0,
                                target: entry.value,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    this.secondary = false,
  });

  final String title;
  final IconData icon;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: secondary
              ? scheme.onSurfaceVariant
              : HomeCardStyle.brandForeground(scheme),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: secondary
                  ? scheme.onSurfaceVariant
                  : scheme.onSurface.withOpacity(0.9),
              fontSize: secondary ? 14 : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatsHero extends StatelessWidget {
  const _StatsHero({
    required this.total,
    required this.category,
    required this.rhythm,
    required this.favorite,
  });

  final int total;
  final String category;
  final String rhythm;
  final String favorite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SparkHeroCard(
      category: category,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 112),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('Sparks lit'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _AnimatedMetricValue(
                        value: total.toString(),
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final facts = [
                    _HeroFact(label: l10n.tr('Your rhythm'), value: rhythm),
                    _HeroFact(
                      label: l10n.tr('Favorite category'),
                      value: favorite,
                    ),
                  ];
                  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                  if (constraints.maxWidth < 260 || scale > 1.4) {
                    return Column(
                      children: [
                        facts[0],
                        const SizedBox(height: 10),
                        facts[1],
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: facts[0]),
                        const SizedBox(width: 10),
                        Expanded(child: facts[1]),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroFact extends StatelessWidget {
  const _HeroFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: HomeCardStyle.innerBorderRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgressRow extends StatelessWidget {
  const _WeeklyProgressRow({
    required this.label,
    required this.color,
    required this.done,
    required this.target,
  });

  final String label;
  final Color color;
  final int done;
  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final safeDone = done.clamp(0, target);
    final progress = target <= 0 ? 0.0 : safeDone / target;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: HomeCardStyle.inset(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                '$safeDone / $target',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SparkProgressBar(value: progress, color: color),
        ],
      ),
    );
  }
}

class _AnimatedMetricValue extends StatelessWidget {
  const _AnimatedMetricValue({required this.value, required this.style});

  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final parsed = int.tryParse(value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final display = parsed == null
            ? value
            : (parsed * t).round().clamp(0, parsed).toString();
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 6),
            child: Text(display, style: style),
          ),
        );
      },
    );
  }
}

class _ReadableChartViewport extends StatefulWidget {
  const _ReadableChartViewport({required this.itemCount, required this.child});
  final int itemCount;
  final Widget child;
  @override
  State<_ReadableChartViewport> createState() => _ReadableChartViewportState();
}

class _ReadableChartViewportState extends State<_ReadableChartViewport> {
  final _controller = ScrollController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final width = math.max(
          constraints.maxWidth,
          widget.itemCount * 44.0 * math.max(1.0, scale),
        );
        final scrolls = width > constraints.maxWidth;
        return Scrollbar(
          controller: _controller,
          thumbVisibility: scrolls,
          interactive: true,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(bottom: scrolls ? 12 : 0),
            child: SizedBox(width: width, child: widget.child),
          ),
        );
      },
    );
  }
}

class _BarChart extends StatefulWidget {
  const _BarChart({
    required this.series,
    required this.maxValue,
    this.embedded = false,
  });
  final bool embedded;

  final List<_DayStat> series;
  final int maxValue;

  @override
  State<_BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<_BarChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final series = widget.series;
    if (series.isEmpty) {
      return _EmptyCard(
        message: context.l10n.tr('No activity this week yet. Start today!'),
        icon: Icons.bar_chart_rounded,
      );
    }

    final chart = _ReadableChartViewport(
      itemCount: series.length,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(series.length, (i) {
          final day = series[i];
          final selected = _selectedIndex == i;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  _selectedIndex = selected ? null : i;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: selected
                          ? Text(
                              '${day.count}',
                              key: ValueKey('val_$i'),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                            )
                          : const SizedBox(height: 0),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 26,
                      height: 84,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: scheme.onSurfaceVariant.withOpacity(0.10),
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: day.count <= 0 || widget.maxValue == 0
                              ? 0
                              : 18 +
                                    66 * math.sqrt(day.count / widget.maxValue),
                        ),
                        duration: Duration(
                          milliseconds: MediaQuery.disableAnimationsOf(context)
                              ? 0
                              : 600,
                        ),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Container(
                          height: value,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: RewardColors.accent(scheme).withOpacity(
                              selected || i == series.length - 1 ? 1 : 0.62,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      day.label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected
                            ? scheme.onSurface.withOpacity(0.9)
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        letterSpacing: 0.12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
    if (widget.embedded) return chart;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: HomeCardStyle.decoration(scheme),
      child: chart,
    );
  }
}

class _HeatRow extends StatelessWidget {
  const _HeatRow({required this.series, required this.maxValue});

  final List<_DayStat> series;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (series.isEmpty) {
      return _EmptyCard(
        message: context.l10n.tr('Build a streak to see your consistency.'),
        icon: Icons.bolt_rounded,
      );
    }

    return SparkCard(
      child: _ReadableChartViewport(
        itemCount: series.length,
        child: Row(
          children: [
            for (final day in series)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Container(
                        height: 28,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: day.count <= 0 || maxValue == 0
                              ? scheme.onSurfaceVariant.withOpacity(0.10)
                              : RewardColors.accent(scheme).withOpacity(
                                  0.3 + 0.7 * (day.count / maxValue),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        day.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: day.count > 0
                              ? scheme.onSurface
                              : HomeCardStyle.secondaryForeground(scheme),
                          fontSize: 12,
                          fontWeight: day.count > 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoodHeatRow extends StatelessWidget {
  const _MoodHeatRow({required this.moodHistory});

  final Map<String, int> moodHistory;

  String _moodEmoji(int? mood) {
    switch (mood) {
      case 1:
        return '😖';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '🤩';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    // Generate the last 7 days keys
    final keys = List.generate(7, (i) {
      final d = DateTime(now.year, now.month, now.day - (6 - i));
      return DateFormat('yyyy-MM-dd').format(d);
    });

    final hasMood = keys.any((key) {
      final value = moodHistory[key];
      return value != null && value >= 1 && value <= 5;
    });
    if (!hasMood) {
      return _EmptyCard(
        message: context.l10n.tr('No mood entries in the last 7 days.'),
        icon: Icons.mood_outlined,
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: HomeCardStyle.decoration(scheme),
      child: _ReadableChartViewport(
        itemCount: keys.length,
        child: Row(
          children: keys.map((dateKey) {
            final val = moodHistory[dateKey];
            final emoji = _moodEmoji(val);
            final label = dateKey.substring(8, 10); // get DD

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: val == null
                            ? scheme.onSurfaceVariant.withOpacity(0.06)
                            : scheme.primary.withOpacity(0.12),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// Shown only when there is something to be proud of, never as a miss count.
class _HardDaysNote extends StatelessWidget {
  const _HardDaysNote({required this.hardDays});

  final HardDays hardDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final HardDays(:total, :showedUp) = hardDays;
    final text = context.l10n.trf(
      total == 1
          ? 'You had 1 hard day in the last {days} days, and you still showed up.'
          : showedUp == total
          ? 'You had {total} hard days in the last {days} days, and you showed up on all of them.'
          : 'You had {total} hard days in the last {days} days, and you still showed up on {count}.',
      {'total': total, 'count': showedUp, 'days': HardDays.window},
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HomeCardStyle.decoration(scheme),
      child: Row(
        children: [
          SparkIconTile(
            icon: Icons.self_improvement_rounded,
            tone: TaskCategoryStyle.tone(scheme, 'calm'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;

  /// Completed tasks across all categories; the bar shows this one's share.
  final int total;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          SparkIconTile(icon: icon, tone: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SparkProgressBar(
                  value: total > 0 ? value / total : 0,
                  color: color,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value.toString(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentWinCard extends StatelessWidget {
  const _RecentWinCard({
    required this.item,
    required this.color,
    required this.labelResolver,
    required this.iconResolver,
  });

  final LastCompletedTask? item;
  final Color color;
  final String Function(String) labelResolver;
  final IconData Function(String) iconResolver;

  String _localizedCompletedDate(DateTime value) {
    final code = LocaleService.instance.effectiveLanguageCode;
    switch (code) {
      case 'tr':
        return DateFormat('d MMM', 'tr').format(value);
      case 'es':
        return DateFormat('d MMM', 'es').format(value);
      case 'de':
        return DateFormat('d. MMM', 'de').format(value);
      default:
        return DateFormat('MMM d', 'en').format(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (item == null) {
      return _EmptyCard(
        message: context.l10n.tr('Your latest achievement will appear here.'),
        icon: Icons.emoji_events_rounded,
      );
    }

    // Older wins only show their date.
    final recency = switch (StreakService.calendarDaysBetween(
      item!.completedAt,
      DateTime.now(),
    )) {
      0 => 'You showed up today.',
      1 => 'You showed up yesterday.',
      _ => null,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: HomeCardStyle.decoration(scheme),
      child: Row(
        children: [
          SparkIconTile(
            icon: iconResolver(item!.category),
            tone: color,
            size: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TaskLocalizer.localizeTitle(
                    item!.title,
                    localeCode: LocaleService.instance.effectiveLanguageCode,
                    category: item!.category,
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  softWrap: true,
                ),
                const SizedBox(height: 4),
                Text(
                  '${labelResolver(item!.category)} - ${_localizedCompletedDate(item!.completedAt)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (recency != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.tr(recency),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant.withOpacity(0.86),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded, color: color, size: 24),
        ],
      ),
    );
  }
}

class _LockedInsightsCard extends StatelessWidget {
  const _LockedInsightsCard({required this.requiredLevel});
  final int requiredLevel;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.tr('Personal Insights locked'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.trf(
                    'Reach Level {level} to unlock this module.',
                    {'level': requiredLevel},
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalInsightsCard extends StatelessWidget {
  const _PersonalInsightsCard({
    required this.hourCounts,
    required this.topTasks,
    required this.iconResolver,
    required this.colorResolver,
  });

  final Map<int, int> hourCounts;
  final List<TaskCompletionInsight> topTasks;
  final IconData Function(String) iconResolver;
  final Color Function(String) colorResolver;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    if (hourCounts.isEmpty && topTasks.isEmpty) {
      return _EmptyCard(
        message: context.l10n.tr(
          'Complete more sparks to unlock personal insights.',
        ),
        icon: Icons.insights_rounded,
      );
    }

    final peakHour = _peakHour(hourCounts);
    final windows = _buildHourWindows(hourCounts);
    final maxWindowCount = windows.isEmpty
        ? 0
        : windows.map((item) => item.count).reduce((a, b) => a > b ? a : b);
    final safeTopTasks = topTasks.take(3).toList(growable: false);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: HomeCardStyle.decoration(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.tr('Best completion time'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          if (peakHour == null)
            Text(
              context.l10n.tr(
                'We need a few more completions to detect your peak hour.',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  '${_hourLabel(peakHour)} • ${_timeWindowLabel(peakHour)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          if (windows.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: windows.map((window) {
                final ratio = maxWindowCount <= 0
                    ? 0.0
                    : (window.count / maxWindowCount).clamp(0.0, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                      decoration: HomeCardStyle.inset(scheme),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            window.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          SparkProgressBar(value: ratio, height: 6),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: scheme.outline.withOpacity(0.2), height: 1),
          const SizedBox(height: 12),
          Text(
            context.l10n.tr('Tasks that work best'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (safeTopTasks.isEmpty)
            Text(
              context.l10n.tr(
                'We will suggest your best tasks once you complete more sparks.',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            ...safeTopTasks.map((item) {
              final color = colorResolver(item.category);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: HomeCardStyle.inset(scheme),
                  child: Row(
                    children: [
                      Icon(iconResolver(item.category), size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          TaskLocalizer.localizeTitle(
                            item.title,
                            localeCode:
                                LocaleService.instance.effectiveLanguageCode,
                            category: item.category,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${item.count}x',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          if (safeTopTasks.isNotEmpty)
            Text(
              context.l10n.tr('Based on completed sparks only.'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant.withOpacity(0.86),
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SparkPill(
      label: label,
      icon: icon,
      tone: RewardColors.foreground(scheme),
    );
  }
}

class _MilestoneLane extends StatelessWidget {
  const _MilestoneLane({required this.badges, required this.emptyMessage});
  final List<_Badge> badges;
  final String emptyMessage;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isEmpty = badges.isEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: HomeCardStyle.decoration(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            emptyMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          if (isEmpty)
            LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
                final columns = constraints.maxWidth >= 260 && scale <= 1.4
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - 12 * (columns - 1)) / columns;
                final milestones = [
                  (Icons.bolt_rounded, context.l10n.tr('First spark')),
                  (
                    Icons.local_fire_department_rounded,
                    context.l10n.tr('3-day rhythm'),
                  ),
                  (Icons.emoji_events_rounded, context.l10n.tr('10 sparks')),
                  (
                    Icons.workspace_premium_rounded,
                    context.l10n.tr('Momentum'),
                  ),
                ];
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final milestone in milestones)
                      SizedBox(
                        width: width,
                        child: _ComingSoonMilestone(
                          icon: milestone.$1,
                          label: milestone.$2,
                        ),
                      ),
                  ],
                );
              },
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: [
                for (final badge in badges)
                  _BadgeChip(
                    label: context.l10n.tr(badge.label),
                    icon: badge.icon,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ComingSoonMilestone extends StatelessWidget {
  const _ComingSoonMilestone({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: HomeCardStyle.inset(scheme),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: HomeCardStyle.decoration(scheme),
      child: Column(
        children: [
          SparkIconTile(icon: icon, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Data classes and helper functions remain the same
class _StatsData {
  final int total;
  final int bestStreak;
  final String favorite;
  final Map<String, int> categoryCounts;
  final Map<String, int> dailyHistory;
  final LastCompletedTask? lastCompleted;
  final Map<int, int> completionHourCounts;
  final List<TaskCompletionInsight> topTaskInsights;
  final int weeklyDone;
  final int weeklyTarget;
  final Map<String, int> weeklyTargets;
  final Map<String, int> weeklyDoneByCategory;
  final Map<String, int> moodHistory;

  const _StatsData({
    required this.total,
    required this.bestStreak,
    required this.favorite,
    required this.categoryCounts,
    required this.dailyHistory,
    required this.lastCompleted,
    required this.completionHourCounts,
    required this.topTaskInsights,
    required this.weeklyDone,
    required this.weeklyTarget,
    required this.weeklyTargets,
    required this.weeklyDoneByCategory,
    required this.moodHistory,
  });
}

class _DayStat {
  final DateTime date;
  final String label;
  final int count;

  const _DayStat({
    required this.date,
    required this.label,
    required this.count,
  });
}

class _HourWindowStat {
  const _HourWindowStat({required this.label, required this.count});

  final String label;
  final int count;
}

class _Badge {
  final String label;
  final IconData icon;

  const _Badge({required this.label, required this.icon});
}

int? _peakHour(Map<int, int> hourCounts) {
  if (hourCounts.isEmpty) return null;
  final sorted = hourCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}

String _hourLabel(int hour) {
  final safeHour = hour.clamp(0, 23);
  return '${safeHour.toString().padLeft(2, '0')}:00';
}

String _timeWindowLabel(int hour) {
  final safeHour = hour.clamp(0, 23);
  final code = LocaleService.instance.effectiveLanguageCode;
  if (safeHour >= 5 && safeHour <= 11) {
    return AppLocalizations.lookup(code, 'Morning');
  }
  if (safeHour >= 12 && safeHour <= 16) {
    return AppLocalizations.lookup(code, 'Afternoon');
  }
  if (safeHour >= 17 && safeHour <= 21) {
    return AppLocalizations.lookup(code, 'Evening');
  }
  return AppLocalizations.lookup(code, 'Night');
}

List<_HourWindowStat> _buildHourWindows(Map<int, int> hourCounts) {
  int countRange(int start, int end) {
    var total = 0;
    for (var h = start; h <= end; h++) {
      total += hourCounts[h] ?? 0;
    }
    return total;
  }

  final night = countRange(0, 4) + countRange(22, 23);
  final code = LocaleService.instance.effectiveLanguageCode;
  return <_HourWindowStat>[
    _HourWindowStat(
      label: AppLocalizations.lookup(code, 'Morning'),
      count: countRange(5, 11),
    ),
    _HourWindowStat(
      label: AppLocalizations.lookup(code, 'Afternoon'),
      count: countRange(12, 16),
    ),
    _HourWindowStat(
      label: AppLocalizations.lookup(code, 'Evening'),
      count: countRange(17, 21),
    ),
    _HourWindowStat(
      label: AppLocalizations.lookup(code, 'Night'),
      count: night,
    ),
  ];
}

List<_DayStat> _buildDailySeries(Map<String, int> history, {int days = 7}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final code = LocaleService.instance.effectiveLanguageCode;
  final labels = [
    AppLocalizations.lookup(code, 'Mon'),
    AppLocalizations.lookup(code, 'Tue'),
    AppLocalizations.lookup(code, 'Wed'),
    AppLocalizations.lookup(code, 'Thu'),
    AppLocalizations.lookup(code, 'Fri'),
    AppLocalizations.lookup(code, 'Sat'),
    AppLocalizations.lookup(code, 'Sun'),
  ];
  final list = <_DayStat>[];
  for (var i = days - 1; i >= 0; i--) {
    final date = DateTime(today.year, today.month, today.day - i);
    final key = DateFormat('yyyy-MM-dd').format(date);
    final weekdayIndex = (date.weekday - 1).clamp(0, 6);
    list.add(
      _DayStat(
        date: date,
        label: labels[weekdayIndex],
        count: history[key] ?? 0,
      ),
    );
  }
  return list;
}

List<MapEntry<String, int>> _topCategories(
  Map<String, int> counts, {
  int limit = 4,
}) {
  if (counts.isEmpty) return [];
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(limit).toList();
}

List<_Badge> _buildBadges(
  int total,
  int bestStreak,
  Map<String, int> categoryCounts,
) {
  final badges = <_Badge>[];
  if (total >= 10) {
    badges.add(const _Badge(label: '10 tasks', icon: Icons.bolt_rounded));
  }
  if (total >= 50) {
    badges.add(
      const _Badge(label: '50 tasks', icon: Icons.emoji_events_rounded),
    );
  }
  if (total >= 100) {
    badges.add(
      const _Badge(label: '100 tasks', icon: Icons.workspace_premium_rounded),
    );
  }
  if (bestStreak >= 3) {
    badges.add(
      const _Badge(
        label: '3-day streak',
        icon: Icons.local_fire_department_rounded,
      ),
    );
  }
  if (bestStreak >= 7) {
    badges.add(
      const _Badge(label: '7-day streak', icon: Icons.whatshot_rounded),
    );
  }
  if ((categoryCounts['mind'] ?? 0) >= 10) {
    badges.add(const _Badge(label: 'Mind x10', icon: Icons.psychology_rounded));
  }
  if ((categoryCounts['body'] ?? 0) >= 10) {
    badges.add(
      const _Badge(label: 'Body x10', icon: Icons.fitness_center_rounded),
    );
  }
  if ((categoryCounts['growth'] ?? 0) >= 10) {
    badges.add(
      const _Badge(label: 'Growth x10', icon: Icons.trending_up_rounded),
    );
  }
  if ((categoryCounts['calm'] ?? 0) >= 10) {
    badges.add(const _Badge(label: 'Calm x10', icon: Icons.spa_rounded));
  }
  if ((categoryCounts['health'] ?? 0) >= 10) {
    badges.add(const _Badge(label: 'Health x10', icon: Icons.favorite_rounded));
  }
  return badges;
}
