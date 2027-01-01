import 'package:flutter/material.dart';

import '../app_strings.dart';
import 'home_hero_art.dart';

class HomeAllDoneSliver extends StatelessWidget {
  const HomeAllDoneSliver({
    super.key,
    this.streakCount,
    this.hardDay = false,
  });

  final int? streakCount;

  /// Today's mood was low.
  final bool hardDay;

  @override
  Widget build(BuildContext context) {
    final palette = HomeHeroPalette.of('done');
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SliverToBoxAdapter(
      child: TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: reduceMotion ? 0 : 200),
        curve: Curves.easeOutCubic,
        tween: Tween<double>(begin: 0, end: 1),
        builder: (context, t, child) {
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 12),
              child: child,
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [palette.deep, palette.bright],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 4,
                right: 2,
                width: 136,
                height: 136,
                child: IgnorePointer(
                  // The star pops in once, just after the card has arrived.
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: reduceMotion ? 0 : 900),
                    curve: const Interval(0.15, 1, curve: Curves.easeOutBack),
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: HomeHeroArt(category: 'done', color: palette.glow),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 118),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr(
                              hardDay
                                  ? 'You showed up on a hard day.'
                                  : 'All done for today',
                            ),
                            style: text.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              fontSize: 25,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.tr("You're set for today."),
                            style: text.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _AllDonePill(
                      label: streakCount != null && streakCount! > 0
                          ? l10n.currentStreak(streakCount!)
                          : l10n.tr('Daily goal completed'),
                      color: palette.deep,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllDonePill extends StatelessWidget {
  const _AllDonePill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
