import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_strings.dart';
import '../theme/task_category_style.dart';
import '../theme/home_card_style.dart';
import 'spark_ui.dart';

class WeeklyPlanSheet extends StatefulWidget {
  const WeeklyPlanSheet({
    super.key,
    required this.initialTargets,
    required this.onSave,
    required this.onSkip,
    this.showSkip = false,
  });

  final Map<String, int> initialTargets;
  final ValueChanged<Map<String, int>> onSave;
  final VoidCallback onSkip;
  final bool showSkip;

  @override
  State<WeeklyPlanSheet> createState() => _WeeklyPlanSheetState();
}

class _WeeklyPlanSheetState extends State<WeeklyPlanSheet> {
  static const _categories = <String>[
    'mind',
    'body',
    'growth',
    'calm',
    'health',
  ];
  late final Map<String, int> _targets = {
    for (final category in _categories)
      category: _normalizeTarget(widget.initialTargets[category] ?? 0),
  };

  int get _total => _targets.values.fold<int>(0, (sum, value) => sum + value);
  _PlanFeedback _feedback(AppLocalizations l10n) {
    final total = _total;
    final activeCategories = _targets.values.where((v) => v > 0).length;

    if (total == 0) {
      return _PlanFeedback(
        title: l10n.tr('Start with one spark.'),
        subtitle: l10n.tr('Pick a pace that feels sustainable.'),
      );
    }
    if (total <= 5) {
      return _PlanFeedback(
        title: l10n.tr('A light week. Keep it easy.'),
        subtitle: l10n.trf('{count} sparks planned', {'count': total}),
      );
    }
    if (total <= 11 && activeCategories >= 3) {
      return _PlanFeedback(
        title: l10n.tr('Perfect balance'),
        subtitle: l10n.trf('{count} sparks planned', {'count': total}),
      );
    }
    if (total <= 17) {
      return _PlanFeedback(
        title: l10n.tr('Steady momentum'),
        subtitle: l10n.trf('{count} sparks planned', {'count': total}),
      );
    }
    if (total <= 21) {
      return _PlanFeedback(
        title: l10n.tr('Strong week ahead'),
        subtitle: l10n.trf('{count} sparks planned', {'count': total}),
      );
    }
    return _PlanFeedback(
      title: l10n.tr('Ambitious week. Pace yourself.'),
      subtitle: l10n.trf('{count} sparks planned', {'count': total}),
    );
  }

  int _normalizeTarget(int raw) {
    if (raw <= 5) return raw.clamp(0, 5);
    return (raw / 4).round().clamp(0, 5);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    const actionSize = Size.fromHeight(56);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: HomeCardStyle.sheet(scheme),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            children: [
              const SparkSheetHandle(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      _buildSummary(l10n),
                      for (final category in _categories) ...[
                        const SizedBox(height: 12),
                        _PlanRow(
                          category: category,
                          target: _targets[category] ?? 0,
                          onChanged: (next) {
                            setState(() {
                              _targets[category] = next.clamp(0, 5);
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (widget.showSkip) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: widget.onSkip,
                        style: OutlinedButton.styleFrom(
                          minimumSize: actionSize,
                          backgroundColor: scheme.surface,
                        ),
                        child: Text(
                          l10n.tr('Not now'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () => widget.onSave(_targets),
                      style: FilledButton.styleFrom(minimumSize: actionSize),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_rounded, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.tr('Start this week'),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The week at a glance; follows the sliders below it.
  Widget _buildSummary(AppLocalizations l10n) {
    final feedback = _feedback(l10n);
    return SparkHeroCard(
      showArt: !widget.showSkip,
      padding: const EdgeInsets.fromLTRB(22, 14, 10, 22),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr('Plan Your Week'),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr('Set your goals for this week'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.showSkip)
                    IconButton(
                      onPressed: widget.onSkip,
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.white,
                      tooltip: l10n.tr('Close'),
                    )
                  else
                    const SizedBox(width: 88),
                ],
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) =>
                          Stack(children: [...previous, ?current]),
                      child: Text(
                        feedback.title,
                        key: ValueKey(feedback.title),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      feedback.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SparkProgressBar(value: _total / (_categories.length * 5)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlanFeedback {
  const _PlanFeedback({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

class _PlanRow extends StatefulWidget {
  const _PlanRow({
    required this.category,
    required this.target,
    required this.onChanged,
  });

  final String category;
  final int target;
  final ValueChanged<int> onChanged;

  @override
  State<_PlanRow> createState() => _PlanRowState();
}

class _PlanRowState extends State<_PlanRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.0,
        end: 1.012,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 42,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.012,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 58,
    ),
  ]).animate(_pulseController);

  @override
  void didUpdateWidget(covariant _PlanRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _pulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleSliderChanged(double rawValue, int currentLevel) {
    final next = rawValue.round().clamp(0, 5);
    if (next == currentLevel) return;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = TaskCategoryStyle.tone(scheme, widget.category);
    final level = widget.target.clamp(0, 5);
    final active = level > 0;
    final muted = HomeCardStyle.secondaryForeground(scheme);

    return ScaleTransition(
      scale: _scale,
      child: SparkCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TaskCategoryStyle.iconWidget(
                    widget.category,
                    size: 20,
                    color: tone,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _categoryLabel(context, widget.category),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _categoryHint(context, widget.category),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _levelLabel(context, level),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: active ? tone : muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 8,
                activeTrackColor: tone,
                inactiveTrackColor: tone.withOpacity(0.16),
                thumbColor: tone,
                overlayColor: tone.withOpacity(0.12),
                thumbShape: _WeeklyPlanThumbShape(color: tone),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                trackShape: const RoundedRectSliderTrackShape(),
                tickMarkShape: SliderTickMarkShape.noTickMark,
              ),
              child: Slider(
                value: level.toDouble(),
                min: 0,
                max: 5,
                divisions: 5,
                onChanged: (value) => _handleSliderChanged(value, level),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  context.l10n.tr('Light'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  context.l10n.tr('Stronger'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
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

class _WeeklyPlanThumbShape extends SliderComponentShape {
  const _WeeklyPlanThumbShape({required this.color});

  final Color color;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(22, 22);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, 10, Paint()..color = color);
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }
}

String _categoryLabel(BuildContext context, String key) {
  final l10n = context.l10n;
  switch (key) {
    case 'body':
      return l10n.tr('Body');
    case 'mind':
      return l10n.tr('Mind');
    case 'growth':
      return l10n.tr('Growth');
    case 'calm':
      return l10n.tr('Calm');
    case 'health':
      return l10n.tr('Health');
    default:
      return l10n.tr('Other');
  }
}

String _categoryHint(BuildContext context, String key) {
  final l10n = context.l10n;
  switch (key) {
    case 'body':
      return l10n.tr('Move a little, feel better.');
    case 'mind':
      return l10n.tr('Clear your head with small resets.');
    case 'growth':
      return l10n.tr('Make room for one small improvement.');
    case 'calm':
      return l10n.tr('Protect your calm moments this week.');
    case 'health':
      return l10n.tr('Support your energy and wellbeing.');
    default:
      return l10n.tr('Pick a pace that feels sustainable.');
  }
}

String _levelLabel(BuildContext context, int level) {
  final l10n = context.l10n;
  if (level <= 1) return l10n.tr('Low');
  if (level <= 3) return l10n.tr('Medium');
  return l10n.tr('High');
}
