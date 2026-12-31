import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../app_strings.dart';
import '../theme/reward_colors.dart';
import '../theme/home_card_style.dart';

class HomeHeaderCard extends StatefulWidget {
  const HomeHeaderCard({
    super.key,
    required this.doneCount,
    required this.totalCount,
    required this.streakCount,
    required this.weeklyDoneCount,
    required this.weeklyTotalCount,
    this.syncedProgress,
    this.dayKey = '',
    this.dailyCompletions = const {},
    this.celebration = 0,
    this.level = 1,
    this.xpInLevel = 0,
    this.xpToNextLevel = 0,
    required this.onShare,
    required this.onOpenWeekly,
    required this.onStartFirstSpark,
    required this.hasPendingSpark,
    required this.showAction,
  });

  final int doneCount;
  final int totalCount;
  final int streakCount;
  final int weeklyDoneCount;
  final int weeklyTotalCount;
  final double? syncedProgress;
  final String dayKey;
  final Map<String, int> dailyCompletions;
  final int celebration;
  final int level;
  final int xpInLevel;
  final int xpToNextLevel;
  final VoidCallback onShare;
  final VoidCallback onOpenWeekly;
  final VoidCallback? onStartFirstSpark;
  final bool hasPendingSpark;
  final bool showAction;

  @override
  State<HomeHeaderCard> createState() => _HomeHeaderCardState();
}

class _HomeHeaderCardState extends State<HomeHeaderCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant HomeHeaderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dayKey != widget.dayKey) {
      _burst.stop();
      _burst.value = 1;
    } else if (widget.celebration > oldWidget.celebration &&
        !MediaQuery.disableAnimationsOf(context)) {
      // Only a committed task completion changes this token. Loading saved
      // progress or switching language must never replay a celebration.
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final dailyGoal = (widget.totalCount <= 0 ? 3 : widget.totalCount).clamp(
      1,
      999,
    );
    final boundedDone = widget.doneCount.clamp(0, dailyGoal);
    final safeStreak = widget.streakCount.clamp(0, 999);
    final xpForeground = Color.lerp(
      scheme.primary,
      scheme.onSurface,
      scheme.brightness == Brightness.dark ? 0.3 : 0.25,
    )!;
    final safeWeeklyTotal = widget.weeklyTotalCount <= 0
        ? 1
        : widget.weeklyTotalCount;
    final safeWeeklyDone = widget.weeklyDoneCount.clamp(0, safeWeeklyTotal);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final streakLabel = safeStreak > 0
        ? l10n.dayStreak(safeStreak)
        : l10n.tr(
            boundedDone == 0
                ? 'Light your first spark today.'
                : 'Keep your spark going.',
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: widget.onShare,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: HomeCardStyle.decoration(scheme),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: reduceMotion ? 0 : 280),
                      switchInCurve: const Interval(0.35, 1),
                      switchOutCurve: const Interval(0.65, 1),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        l10n.todaySparks(boundedDone, dailyGoal),
                        key: ValueKey('${widget.dayKey}:$boundedDone'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _StreakPill(
                      label: streakLabel,
                      lit: safeStreak > 0,
                      animation: _burst,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ExcludeSemantics(
                child: _SparkPath(
                  done: boundedDone,
                  total: dailyGoal,
                  burst: _burst,
                ),
              ),
              const SizedBox(height: 18),
              Divider(height: 1, color: scheme.outline.withOpacity(0.5)),
              const SizedBox(height: 10),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onOpenWeekly,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${l10n.weekly} · $safeWeeklyDone/$safeWeeklyTotal',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _WeekActivityRow(
                          dayKey: widget.dayKey,
                          completions: widget.dailyCompletions,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.xpToNextLevel > 0) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.trf('Lv {level} · {current}/{target} XP', {
                    'level': widget.level,
                    'current': widget.xpInLevel,
                    'target': widget.xpToNextLevel,
                  }),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: xpForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  key: ValueKey(widget.level),
                  tween: Tween<double>(
                    begin: 0,
                    end: (widget.xpInLevel / widget.xpToNextLevel)
                        .clamp(0.0, 1.0)
                        .toDouble(),
                  ),
                  duration: Duration(milliseconds: reduceMotion ? 0 : 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: reduceMotion
                          ? (widget.xpInLevel / widget.xpToNextLevel)
                                .clamp(0.0, 1.0)
                                .toDouble()
                          : value,
                      minHeight: 8,
                      color: scheme.primary,
                      backgroundColor: Color.alphaBlend(
                        scheme.primary.withOpacity(0.16),
                        scheme.surface,
                      ),
                      semanticsLabel: l10n.trf('XP to Level {level}', {
                        'level': widget.level + 1,
                      }),
                    ),
                  ),
                ),
              ],
              if (widget.showAction &&
                  widget.hasPendingSpark &&
                  widget.onStartFirstSpark != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: widget.onStartFirstSpark,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(l10n.beginNow),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's sparks as stops on one path. Finished stops are lit and joined, the
/// next one is outlined in the brand color.
class _SparkPath extends StatelessWidget {
  const _SparkPath({
    required this.done,
    required this.total,
    required this.burst,
  });

  final int done;
  final int total;
  final Animation<double> burst;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final joined = constraints.maxWidth >= total * _size + (total - 1) * 8;
        if (!joined) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (var i = 0; i < total; i++) _stop(context, i)],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0)
                Expanded(
                  // The path fills towards a spark when it is completed.
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: i < done ? 1 : 0),
                    duration: Duration(
                      milliseconds: MediaQuery.disableAnimationsOf(context)
                          ? 0
                          : 420,
                    ),
                    curve: Curves.easeInOutCubic,
                    builder: (context, value, _) => Container(
                      height: 4,
                      alignment: AlignmentDirectional.centerStart,
                      color: scheme.primary.withOpacity(0.16),
                      child: FractionallySizedBox(
                        widthFactor: value,
                        heightFactor: 1,
                        child: ColoredBox(color: RewardColors.accent(scheme)),
                      ),
                    ),
                  ),
                ),
              _stop(context, i),
            ],
          ],
        );
      },
    );
  }

  Widget _stop(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final accent = RewardColors.accent(scheme);
    final brand = HomeCardStyle.brandForeground(scheme);
    final lit = index < done;
    final next = index == done;
    final latest = index == done - 1;
    return AnimatedBuilder(
      animation: burst,
      builder: (context, child) => CustomPaint(
        foregroundPainter: latest
            ? _SparkBurstPainter(
                progress: burst.value,
                color: accent,
                secondary: scheme.primary,
              )
            : null,
        child: Transform.scale(
          scale: latest ? 1 + 0.12 * math.sin(burst.value * math.pi) : 1,
          child: child,
        ),
      ),
      child: AnimatedContainer(
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220,
        ),
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: lit ? accent : scheme.primary.withOpacity(next ? 0.10 : 0.05),
          border: Border.all(
            color: lit
                ? accent
                : next
                ? brand
                : scheme.primary.withOpacity(0.16),
            width: next ? 2 : 1,
          ),
        ),
        child: Icon(
          lit ? Icons.auto_awesome_rounded : Icons.auto_awesome_outlined,
          size: 22,
          color: lit
              ? (scheme.brightness == Brightness.dark
                    ? const Color(0xFF3A1608)
                    : Colors.white)
              : brand.withOpacity(next ? 1 : 0.45),
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({
    required this.label,
    required this.lit,
    required this.animation,
  });

  final String label;
  final bool lit;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = lit
        ? RewardColors.foreground(scheme)
        : HomeCardStyle.secondaryForeground(scheme);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: lit
            ? RewardColors.background(scheme)
            : scheme.onSurface.withOpacity(0.05),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Transform.scale(
              scale: 1 + 0.1 * math.sin(animation.value * math.pi),
              child: child,
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: lit ? RewardColors.accent(scheme) : foreground,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bars for the current week; the taller the bar, the more sparks that day.
class _WeekActivityRow extends StatelessWidget {
  const _WeekActivityRow({required this.dayKey, required this.completions});

  final String dayKey;
  final Map<String, int> completions;

  static const _barHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final materialL10n = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(
      DateTime.tryParse(dayKey) ?? DateTime.now(),
    );
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    int countOf(DateTime day) => day.isAfter(today)
        ? 0
        : (completions[day.toIso8601String().split('T').first] ?? 0).clamp(
            0,
            999,
          );
    final best = days.map(countOf).fold(3, math.max);

    return Row(
      children: [
        for (final (index, day) in days.indexed)
          Expanded(
            child: _dayBar(
              theme: theme,
              // Bars rise from Monday to Sunday.
              riseTime: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : Duration(milliseconds: 380 + 70 * index),
              letter: materialL10n.narrowWeekdays[day.weekday % 7],
              label:
                  '${materialL10n.formatMediumDate(day)}: '
                  '${l10n.trf('Completed sparks: {count}', {'count': countOf(day)})}',
              fill: countOf(day) / best,
              current: DateUtils.isSameDay(day, today),
              accent: RewardColors.accent(scheme),
            ),
          ),
      ],
    );
  }

  Widget _dayBar({
    required ThemeData theme,
    required Duration riseTime,
    required String letter,
    required String label,
    required double fill,
    required bool current,
    required Color accent,
  }) {
    final scheme = theme.colorScheme;
    return Semantics(
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ExcludeSemantics(
          child: Column(
            children: [
              Container(
                width: 22,
                height: _barHeight,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: scheme.onSurfaceVariant.withOpacity(0.10),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: fill <= 0 ? 0 : math.max(12.0, _barHeight * fill),
                  ),
                  duration: riseTime,
                  curve: Curves.easeOutCubic,
                  builder: (context, height, _) => Container(
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: accent.withOpacity(current ? 1 : 0.62),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                letter,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: current
                      ? HomeCardStyle.brandForeground(scheme)
                      : HomeCardStyle.secondaryForeground(scheme),
                  fontWeight: current ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SparkBurstPainter extends CustomPainter {
  const _SparkBurstPainter({
    required this.progress,
    required this.color,
    required this.secondary,
  });

  final double progress;
  final Color color;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final distance = 10 + 18 * Curves.easeOut.transform(progress);
    final fade = (1 - progress) * 0.8;
    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi * 2 / 10 - math.pi / 2;
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      final paint = Paint()
        ..color = (i.isEven ? color : secondary).withOpacity(fade)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final radius = (1 - progress) * 2;
      if (i.isEven) {
        canvas.drawLine(
          point - Offset(radius, 0),
          point + Offset(radius, 0),
          paint,
        );
        canvas.drawLine(
          point - Offset(0, radius),
          point + Offset(0, radius),
          paint,
        );
      } else {
        canvas.drawCircle(point, radius * 0.65, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparkBurstPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      secondary != oldDelegate.secondary;
}
