import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../services/task_repository.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../widgets/spark_ui.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen>
    with SingleTickerProviderStateMixin {
  static const _timelineMs = 500;
  static const _itemRevealMs = 180;
  static const _rowStaggerMs = 20;

  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _timelineMs),
  )..forward();

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return SparkPage(
      title: l10n.tr('Milestones'),
      child: FutureBuilder<_BadgeProgressData>(
        future: _loadBadges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text(
                l10n.tr('Unable to load badges right now.'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final earned = data.earned;
          final totalBadges = _allBadges.length;
          final earnedCount = _allBadges
              .where((badge) => earned.contains(badge.id))
              .length;
          final progress = totalBadges == 0 ? 0.0 : earnedCount / totalBadges;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _SummaryCard(
                    earnedCount: earnedCount,
                    totalBadges: totalBadges,
                    progress: progress,
                    revealAnimation: _entryController,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (earnedCount > 0) ...[
                      _SectionHeader(
                        title: l10n.tr('Completed milestones'),
                        count: earnedCount,
                        icon: Icons.check_circle_outline_rounded,
                      ),
                      const SizedBox(height: 16),
                      _BadgeGrid(
                        badges: _allBadges
                            .where((badge) => earned.contains(badge.id))
                            .toList(),
                        progress: data,
                        revealAnimation: _entryController,
                        revealStart: 0.18,
                        emptyMessage: l10n.tr(
                          'Complete tasks to unlock your first milestone.',
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    _SectionHeader(
                      title: l10n.tr('Next milestones'),
                      icon: Icons.schedule_rounded,
                    ),
                    const SizedBox(height: 16),
                    _BadgeGrid(
                      badges: _allBadges
                          .where((badge) => !earned.contains(badge.id))
                          .toList(),
                      progress: data,
                      revealAnimation: _entryController,
                      revealStart: earnedCount > 0 ? 0.42 : 0.2,
                      emptyMessage: l10n.tr('All milestones unlocked!'),
                      locked: true,
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_BadgeProgressData> _loadBadges() async {
    final repo = TaskRepository();
    final total = await repo.getTotalCompleted();
    final best = await repo.getBestStreak();
    final counts = await repo.getCategoryCounts();
    await repo.awardBadges(
      totalCompleted: total,
      bestStreak: best,
      categoryCounts: counts,
    );
    final earned = await repo.getEarnedBadges();
    return _BadgeProgressData(
      earned: earned,
      totalCompleted: total,
      bestStreak: best,
      categoryCounts: counts,
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.earnedCount,
    required this.totalBadges,
    required this.progress,
    required this.revealAnimation,
  });

  final int earnedCount;
  final int totalBadges;
  final double progress;
  final Animation<double> revealAnimation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return _StaggeredFadeInUp(
      animation: revealAnimation,
      start: 0.0,
      end: _BadgesScreenState._itemRevealMs / _BadgesScreenState._timelineMs,
      offsetY: 6,
      child: SparkHeroCard(
        category: 'done',
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.trf('{earned} of {total} milestones unlocked', {
                          'earned': earnedCount,
                          'total': totalBadges,
                        }),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SparkProgressBar(value: progress),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StaggeredFadeInUp extends StatelessWidget {
  const _StaggeredFadeInUp({
    required this.animation,
    required this.start,
    required this.end,
    required this.child,
    this.offsetY = 6,
  });

  final Animation<double> animation;
  final double start;
  final double end;
  final Widget child;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    final boundedStart = start.clamp(0.0, 0.95).toDouble();
    final boundedEnd = end.clamp(boundedStart + 0.05, 1.0).toDouble();
    final reveal = CurvedAnimation(
      parent: animation,
      curve: Interval(boundedStart, boundedEnd, curve: Curves.easeOut),
    );
    return AnimatedBuilder(
      animation: reveal,
      child: child,
      builder: (context, child) {
        final t = reveal.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * offsetY),
            child: child,
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.count, required this.icon});

  final String title;
  final int? count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 17, color: HomeCardStyle.brandForeground(scheme)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: HomeCardStyle.secondaryForeground(scheme),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({
    required this.badges,
    required this.emptyMessage,
    required this.progress,
    required this.revealAnimation,
    required this.revealStart,
    this.locked = false,
  });

  final List<_BadgeDef> badges;
  final String emptyMessage;
  final _BadgeProgressData? progress;
  final Animation<double> revealAnimation;
  final double revealStart;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) {
      return _StaggeredFadeInUp(
        animation: revealAnimation,
        start: revealStart,
        end:
            (revealStart +
                    (_BadgesScreenState._itemRevealMs /
                        _BadgesScreenState._timelineMs))
                .clamp(0.0, 1.0),
        offsetY: 6,
        child: _EmptyCard(message: emptyMessage),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= 520 &&
                MediaQuery.textScalerOf(context).scale(14) <= 18
            ? 2
            : 1;
        final cardWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(badges.length, (index) {
            final rowIndex = index ~/ columns;
            final rowStep =
                _BadgesScreenState._rowStaggerMs /
                _BadgesScreenState._timelineMs;
            final duration =
                _BadgesScreenState._itemRevealMs /
                _BadgesScreenState._timelineMs;
            final start = (revealStart + (rowIndex * rowStep)).clamp(0.0, 0.9);
            final end = (start + duration).clamp(start + 0.05, 1.0);
            return SizedBox(
              width: cardWidth,
              child: _StaggeredFadeInUp(
                animation: revealAnimation,
                start: start,
                end: end,
                offsetY: 6,
                child: _BadgeCard(
                  badge: badges[index],
                  locked: locked,
                  progress: progress,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.badge,
    required this.locked,
    required this.progress,
  });

  final _BadgeDef badge;
  final bool locked;
  final _BadgeProgressData? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = progress == null ? 0 : _progressForBadge(badge, progress!);
    final target = badge.target;
    final ratio = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final tone = locked ? null : RewardColors.foreground(scheme);

    return SparkCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SparkIconTile(icon: badge.icon, tone: tone, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.tr(badge.label),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  context.l10n.tr(badge.description),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: HomeCardStyle.secondaryForeground(scheme),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SparkProgressBar(
                        value: ratio.toDouble(),
                        height: 6,
                        color: locked ? null : RewardColors.accent(scheme),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      locked ? '$current / $target' : '$target / $target',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color:
                            tone ?? HomeCardStyle.secondaryForeground(scheme),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HomeCardStyle.decoration(scheme),
      child: Row(
        children: [
          const SparkIconTile(icon: Icons.auto_awesome_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeDef {
  const _BadgeDef({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.target,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final int target;
}

const _allBadges = <_BadgeDef>[
  _BadgeDef(
    id: 'total_10',
    label: 'Complete 10 sparks',
    description: 'Build momentum with 10 completed sparks.',
    icon: Icons.bolt_rounded,
    target: 10,
  ),
  _BadgeDef(
    id: 'total_50',
    label: 'Build 50 sparks',
    description: 'Keep showing up and reach 50 sparks.',
    icon: Icons.timeline_rounded,
    target: 50,
  ),
  _BadgeDef(
    id: 'total_100',
    label: 'Complete 100 sparks',
    description: 'Turn consistency into a 100 spark streak of effort.',
    icon: Icons.auto_graph_rounded,
    target: 100,
  ),
  _BadgeDef(
    id: 'streak_3',
    label: 'Keep rhythm for 3 days',
    description: 'Show up three days in a row.',
    icon: Icons.local_fire_department_rounded,
    target: 3,
  ),
  _BadgeDef(
    id: 'streak_7',
    label: 'Hold a 7-day flow',
    description: 'Keep your rhythm for seven days.',
    icon: Icons.whatshot_rounded,
    target: 7,
  ),
  _BadgeDef(
    id: 'cat_mind_10',
    label: 'Complete 10 Mind sparks',
    description: 'Give your mind ten focused resets.',
    icon: Icons.psychology_rounded,
    target: 10,
  ),
  _BadgeDef(
    id: 'cat_body_10',
    label: 'Complete 10 Body sparks',
    description: 'Move and recharge with ten body sparks.',
    icon: Icons.fitness_center_rounded,
    target: 10,
  ),
  _BadgeDef(
    id: 'cat_growth_10',
    label: 'Complete 10 Growth sparks',
    description: 'Create progress with ten growth sparks.',
    icon: Icons.trending_up_rounded,
    target: 10,
  ),
  _BadgeDef(
    id: 'cat_calm_10',
    label: 'Complete 10 Calm sparks',
    description: 'Protect calm moments with ten calm sparks.',
    icon: Icons.spa_rounded,
    target: 10,
  ),
  _BadgeDef(
    id: 'cat_health_10',
    label: 'Complete 10 Health sparks',
    description: 'Support your energy with ten health sparks.',
    icon: Icons.favorite_rounded,
    target: 10,
  ),
];

class _BadgeProgressData {
  const _BadgeProgressData({
    required this.earned,
    required this.totalCompleted,
    required this.bestStreak,
    required this.categoryCounts,
  });

  final Set<String> earned;
  final int totalCompleted;
  final int bestStreak;
  final Map<String, int> categoryCounts;
}

int _progressForBadge(_BadgeDef badge, _BadgeProgressData data) {
  switch (badge.id) {
    case 'total_10':
    case 'total_50':
    case 'total_100':
      return data.totalCompleted;
    case 'streak_3':
    case 'streak_7':
      return data.bestStreak;
    case 'cat_mind_10':
      return data.categoryCounts['mind'] ?? 0;
    case 'cat_body_10':
      return data.categoryCounts['body'] ?? 0;
    case 'cat_growth_10':
      return data.categoryCounts['growth'] ?? 0;
    case 'cat_calm_10':
      return data.categoryCounts['calm'] ?? 0;
    case 'cat_health_10':
      return data.categoryCounts['health'] ?? 0;
    default:
      return 0;
  }
}
