import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/task.dart';
import '../app_strings.dart';
import '../services/task_localizer.dart';
import '../theme/reward_colors.dart';
import '../theme/home_card_style.dart';
import 'home_card_entrance.dart';
import 'home_hero_art.dart';

class HomeFlowModeSliver extends StatelessWidget {
  const HomeFlowModeSliver({
    super.key,
    required this.task,
    required this.completedTodayCount,
    required this.dailyGoalCount,
    required this.latestWinTitle,
    required this.weeklyDoneCount,
    required this.weeklyTargetCount,
    required this.timerRunning,
    required this.timerPaused,
    required this.timerFinished,
    required this.timerRemaining,
    required this.showMomentumPrompt,
    required this.onPrimaryAction,
    this.onDoneForToday,
    this.onPauseAction,
    this.onEndAction,
    this.focusSessionAvailable = false,
    this.onSuggestAnother,
  });

  final Task? task;
  final int completedTodayCount;
  final int dailyGoalCount;
  final String? latestWinTitle;
  final int weeklyDoneCount;
  final int weeklyTargetCount;
  final bool timerRunning;
  final bool timerPaused;
  final bool timerFinished;
  final Duration? timerRemaining;
  final bool showMomentumPrompt;
  final VoidCallback? onPrimaryAction;
  final VoidCallback? onDoneForToday;
  final VoidCallback? onPauseAction;
  final VoidCallback? onEndAction;
  final bool focusSessionAvailable;
  final VoidCallback? onSuggestAnother;

  _CategoryVisual _categoryVisual(Task? task, AppLocalizations l10n) {
    final category = task?.category.toLowerCase() ?? 'mind';
    switch (category) {
      case 'health':
        return _CategoryVisual(
          label: l10n.categoryBadgeLabel('health'),
          icon: Icons.favorite_rounded,
          tone: Color(0xFF4DAE88),
        );
      case 'growth':
        return _CategoryVisual(
          label: l10n.categoryBadgeLabel('growth'),
          icon: Icons.trending_up_rounded,
          tone: Color(0xFF6E8EFF),
        );
      case 'body':
        return _CategoryVisual(
          label: l10n.categoryBadgeLabel('body'),
          icon: Icons.fitness_center_rounded,
          tone: Color(0xFFE99B58),
        );
      case 'calm':
        return _CategoryVisual(
          label: l10n.categoryBadgeLabel('calm'),
          icon: Icons.spa_rounded,
          tone: Color(0xFF55B8C1),
        );
      case 'mind':
      default:
        return _CategoryVisual(
          label: l10n.categoryBadgeLabel('mind'),
          icon: Icons.psychology_rounded,
          tone: Color(0xFFB08CFF),
        );
    }
  }

  String _localizedDurationLabel(AppLocalizations l10n, Task? task) {
    if (task == null) return l10n.secondsLabel(60);
    final totalSeconds = task.totalDurationSeconds.clamp(1, 360000);
    if (totalSeconds < 60) return l10n.secondsLabel(totalSeconds);
    if (totalSeconds % 60 == 0) return l10n.minutesLabel(totalSeconds ~/ 60);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${l10n.minuteShortLabel(minutes)} ${l10n.secondsLabel(seconds)}';
  }

  String _formatCountdown(Duration remaining) {
    final total = remaining.inSeconds.clamp(0, 360000);
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // The hero is a dark, colored surface in both themes, so everything inside
    // it is styled with a light-on-color scheme.
    final palette = HomeHeroPalette.of(task?.category);
    final base = Theme.of(context);
    final scheme = base.colorScheme.copyWith(
      brightness: Brightness.dark,
      primary: palette.glow,
      surface: palette.deep,
      onSurface: Colors.white,
      onSurfaceVariant: Colors.white.withOpacity(0.86),
      outline: Colors.white.withOpacity(0.3),
    );
    final theme = base.copyWith(
      brightness: Brightness.dark,
      colorScheme: scheme,
    );
    return SliverToBoxAdapter(
      child: Theme(
        data: theme,
        child: Builder(builder: (context) => _buildCard(context, palette)),
      ),
    );
  }

  Widget _buildCard(BuildContext context, HomeHeroPalette palette) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final switchTime = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 380,
    );
    final cardMinHeight = (MediaQuery.sizeOf(context).height * 0.32)
        .clamp(232.0, 280.0)
        .toDouble();
    final activeTask = task;
    final visual = _categoryVisual(activeTask, l10n);
    final timerActive = timerRunning || timerPaused || timerFinished;
    final ctaEnabled = showMomentumPrompt || activeTask != null;
    final localizedTaskTitle = activeTask == null
        ? null
        : TaskLocalizer.localizeTitle(
            activeTask.title,
            localeCode: Localizations.localeOf(context).languageCode,
            category: activeTask.category,
            taskId: activeTask.id,
          );
    final stepLine = localizedTaskTitle ?? l10n.takeOneEasyBreath;
    final safeDailyGoal = dailyGoalCount <= 0 ? 1 : dailyGoalCount;
    final safeDoneToday = completedTodayCount.clamp(0, safeDailyGoal);
    final totalSeconds = activeTask?.totalDurationSeconds ?? 60;
    final remainingSeconds = (timerRemaining ?? Duration.zero).inSeconds.clamp(
      0,
      totalSeconds,
    );
    final timerProgress = totalSeconds <= 0
        ? 0.0
        : (1 - (remainingSeconds / totalSeconds)).clamp(0.0, 1.0).toDouble();
    final timerLabel = l10n.timeLeft(
      _formatCountdown(timerRemaining ?? Duration.zero),
    );

    final xpLabel = activeTask == null ? null : '+${activeTask.xpReward} XP';
    final ctaLabel = focusSessionAvailable
        ? l10n.tr('Continue')
        : showMomentumPrompt
        ? l10n.startSparkNumber((safeDoneToday + 1).clamp(2, 99))
        : timerFinished
        ? l10n.tr('Mark complete')
        : timerPaused
        ? l10n.tr('Resume timer')
        : l10n.beginNow;
    final showPrimaryAction = ctaEnabled;
    final showInlineCta =
        !showMomentumPrompt &&
        showPrimaryAction &&
        (focusSessionAvailable || timerFinished || !timerActive);
    final taskSummary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Keeps the text clear of the drawing in the top right corner.
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 132),
          child: Text(
            l10n.yourNextTinyStep,
            style: theme.textTheme.labelLarge?.copyWith(
              color: palette.glow,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
        SizedBox(height: showMomentumPrompt ? 8 : 78),
        AnimatedSwitcher(
          duration: switchTime,
          // The old title is gone before the new one appears.
          switchInCurve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
          switchOutCurve: const Interval(0.65, 1),
          layoutBuilder: (current, previous) => Stack(
            children: [
              // The old title fades out without affecting the card's height.
              for (final child in previous)
                Positioned(top: 0, left: 0, right: 0, child: child),
              ?current,
            ],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            stepLine,
            key: ValueKey('${activeTask?.id}:$stepLine'),
            softWrap: true,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _FlowMetaPill(icon: visual.icon, label: visual.label),
            _FlowMetaPill(
              icon: Icons.schedule_rounded,
              label: _localizedDurationLabel(l10n, activeTask),
            ),
            if (xpLabel != null) _FlowXpBadge(label: xpLabel),
          ],
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _HomeFlowCardShell(
        glow: palette.bright,
        child: Material(
          color: Colors.transparent,
          borderRadius: _HomeFlowCardShell.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: AnimatedContainer(
            duration: switchTime,
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(minHeight: cardMinHeight),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [palette.deep, palette.bright],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: showMomentumPrompt ? 6 : -8,
                  right: showMomentumPrompt ? 6 : -8,
                  width: showMomentumPrompt ? 92 : 142,
                  height: showMomentumPrompt ? 92 : 142,
                  child: IgnorePointer(
                    child: AnimatedSwitcher(
                      duration: switchTime,
                      switchInCurve: const Interval(
                        0.35,
                        1,
                        curve: Curves.easeOutBack,
                      ),
                      switchOutCurve: const Interval(0.65, 1),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: FadeTransition(
                          // easeOutBack overshoots 1; opacity must not.
                          opacity: animation.drive(_unitRange),
                          child: child,
                        ),
                      ),
                      child: HomeHeroArt(
                        key: ValueKey(activeTask?.category.toLowerCase()),
                        category: activeTask?.category,
                        color: palette.glow,
                      ),
                    ),
                  ),
                ),
                if (showMomentumPrompt)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _MomentumMiniRing(
                              progress: (safeDoneToday / safeDailyGoal)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                              color: RewardColors.accent(scheme),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.niceYouShowedUp,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: scheme.onSurface.withOpacity(
                                            0.94,
                                          ),
                                          fontWeight: FontWeight.w800,
                                          height: 1.1,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.sparksToday(
                                      safeDoneToday,
                                      safeDailyGoal,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: RewardColors.foreground(scheme),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        taskSummary,
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: _GradientActionButton(
                            label: ctaLabel,
                            onTap: onPrimaryAction,
                          ),
                        ),
                        TextButton(
                          onPressed: onDoneForToday,
                          style: TextButton.styleFrom(
                            foregroundColor: HomeCardStyle.secondaryForeground(
                              scheme,
                            ),
                          ),
                          child: Text(l10n.iAmDoneForToday),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          22,
                          20,
                          22,
                          showInlineCta && onSuggestAnother != null ? 10 : 22,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            taskSummary,
                            if (showInlineCta) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: _GradientActionButton(
                                  label: ctaLabel,
                                  onTap: onPrimaryAction,
                                  useLightPrimary: !timerFinished,
                                  icon: timerFinished && !focusSessionAvailable
                                      ? Icons.check_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                              ),
                              if (onSuggestAnother != null && !timerActive) ...[
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.center,
                                  child: TextButton.icon(
                                    onPressed: onSuggestAnother,
                                    icon: const Icon(
                                      Icons.shuffle_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      l10n.tr('Suggest another step'),
                                    ),
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          HomeCardStyle.secondaryForeground(
                                            scheme,
                                          ),
                                      minimumSize: const Size(0, 44),
                                      textStyle: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                            if (!showInlineCta) const SizedBox(height: 10),
                            if (focusSessionAvailable && !timerFinished) ...[
                              const SizedBox(height: 12),
                              Text(
                                timerLabel,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _SparkProgressBar(
                                value: timerProgress,
                                color: scheme.onSurface,
                                backgroundColor: scheme.onSurfaceVariant
                                    .withOpacity(0.2),
                              ),
                            ],
                            if (!focusSessionAvailable &&
                                (timerRunning || timerPaused)) ...[
                              _ActiveTimerControlBar(
                                timerLabel: timerLabel,
                                running: timerRunning,
                                paused: timerPaused,
                                onPauseTap: onPauseAction,
                                onEndTap: onEndAction,
                              ),
                              const SizedBox(height: 10),
                              _SparkProgressBar(
                                value: timerProgress,
                                color: scheme.onSurface,
                                backgroundColor: scheme.onSurfaceVariant
                                    .withOpacity(0.2),
                              ),
                            ],
                            if (timerFinished) ...[
                              const SizedBox(height: 14),
                              if (focusSessionAvailable) ...[
                                const SizedBox(height: 12),
                                Text(
                                  l10n.tr('Timer finished'),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              _SparkProgressBar(
                                value: 1,
                                color: scheme.onSurface,
                                backgroundColor: scheme.onSurfaceVariant
                                    .withOpacity(0.2),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlowXpBadge extends StatelessWidget {
  const _FlowXpBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = Color.lerp(
      scheme.primary,
      scheme.onSurface,
      scheme.brightness == Brightness.dark ? 0.3 : 0.2,
    )!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: scheme.primary.withOpacity(0.08),
        border: Border.all(color: scheme.primary.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 12, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowMetaPill extends StatelessWidget {
  const _FlowMetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = HomeCardStyle.secondaryForeground(scheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: scheme.onSurface.withOpacity(0.10),
        border: Border.all(color: scheme.onSurface.withOpacity(0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryVisual {
  const _CategoryVisual({
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final Color tone;
}

class _MomentumMiniRing extends StatelessWidget {
  const _MomentumMiniRing({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 3.6,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            backgroundColor: color.withOpacity(0.2),
          ),
          Icon(Icons.auto_awesome_rounded, size: 13, color: color),
        ],
      ),
    );
  }
}

class _GradientActionButton extends StatefulWidget {
  const _GradientActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.useLightPrimary = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool useLightPrimary;

  @override
  State<_GradientActionButton> createState() => _GradientActionButtonState();
}

class _GradientActionButtonState extends State<_GradientActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onTap != null;
    final lightPrimary =
        widget.useLightPrimary && scheme.brightness == Brightness.light;
    final primaryColor = Color.alphaBlend(
      Colors.black.withOpacity(0.15),
      scheme.primary,
    );
    final foregroundColor = lightPrimary
        ? (enabled ? scheme.onPrimary : scheme.onSurfaceVariant)
        : scheme.surface;
    return Opacity(
      opacity: enabled || lightPrimary ? 1 : 0.5,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 110,
        ),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: lightPrimary
                  ? (enabled ? primaryColor : scheme.surfaceContainerHighest)
                  : scheme.onSurface,
            ),
            child: InkWell(
              onTap: enabled
                  ? () {
                      HapticFeedback.lightImpact();
                      widget.onTap?.call();
                    }
                  : null,
              onTapDown: enabled
                  ? (_) => setState(() => _pressed = true)
                  : null,
              onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
              onTapCancel: enabled
                  ? () => setState(() => _pressed = false)
                  : null,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 20, color: foregroundColor),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: foregroundColor,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveTimerControlBar extends StatelessWidget {
  const _ActiveTimerControlBar({
    required this.timerLabel,
    required this.running,
    required this.paused,
    required this.onPauseTap,
    required this.onEndTap,
  });

  final String timerLabel;
  final bool running;
  final bool paused;
  final VoidCallback? onPauseTap;
  final VoidCallback? onEndTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            color: scheme.surface.withOpacity(isDark ? 0.36 : 0.66),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            children: [
              _AnimatedPulseDot(active: running),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  timerLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface.withOpacity(0.9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _MiniIconButton(
                icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                label: l10n.tr(paused ? 'Resume timer' : 'Pause timer'),
                onTap: onPauseTap,
              ),
              const SizedBox(width: 6),
              _MiniIconButton(
                icon: Icons.stop_rounded,
                label: l10n.tr('Stop timer'),
                onTap: onEndTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SparkProgressBar extends StatelessWidget {
  const _SparkProgressBar({
    required this.value,
    required this.color,
    required this.backgroundColor,
  });

  final double value;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: Duration(milliseconds: reduceMotion ? 0 : 240),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final progress = reduceMotion ? clamped : animatedValue;
        return SizedBox(
          height: 12,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const knob = 12.0;
              final left = (constraints.maxWidth - knob) * progress;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: progress,
                        color: color,
                        backgroundColor: backgroundColor,
                      ),
                    ),
                  ),
                  Positioned(
                    left: left,
                    top: -3,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: knob,
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 48,
      child: IconButton(
        onPressed: onTap,
        tooltip: label,
        iconSize: 17,
        padding: const EdgeInsets.all(10),
        visualDensity: VisualDensity.standard,
        icon: Ink(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: scheme.onSurface.withOpacity(0.08),
          ),
          child: Icon(
            icon,
            size: 17,
            color: scheme.onSurface.withOpacity(0.88),
          ),
        ),
      ),
    );
  }
}

class _AnimatedPulseDot extends StatefulWidget {
  const _AnimatedPulseDot({required this.active});

  final bool active;

  @override
  State<_AnimatedPulseDot> createState() => _AnimatedPulseDotState();
}

class _AnimatedPulseDotState extends State<_AnimatedPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFF8776FF);
    final idleColor = Theme.of(context).colorScheme.onSurface.withOpacity(0.3);
    if (!widget.active) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: idleColor, shape: BoxShape.circle),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = 0.82 + (_controller.value * 0.18);
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: activeColor.withOpacity(t),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: activeColor.withOpacity(0.45 * _controller.value),
                blurRadius: 7,
                spreadRadius: 1.2,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeFlowCardShell extends StatelessWidget {
  const _HomeFlowCardShell({required this.child, required this.glow});

  static const borderRadius = BorderRadius.all(Radius.circular(28));

  final Widget child;
  final Color glow;

  @override
  Widget build(BuildContext context) {
    return HomeCardEntrance(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: glow.withOpacity(0.34),
              blurRadius: 28,
              spreadRadius: -6,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

final Animatable<double> _unitRange = Animatable<double>.fromCallback(
  (value) => value.clamp(0.0, 1.0),
);
