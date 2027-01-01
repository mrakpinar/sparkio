import 'package:flutter/material.dart';
import '../app_strings.dart';
import 'sparkio_logo.dart';
import 'home_hero_art.dart';
import 'spark_ui.dart';

class StreakShareCard extends StatelessWidget {
  const StreakShareCard({
    super.key,
    required this.streak,
    required this.doneCount,
    required this.totalCount,
  });

  final int streak;
  final int doneCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = HomeHeroPalette.of('done');
    final day = streak > 0 ? streak : 1;
    final dayLabel = context.l10n.trf('DAY {day}', {'day': day});
    final proofLabel = context.l10n.trf('{done} of {total} sparks completed', {
      'done': doneCount,
      'total': totalCount,
    });

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: SparkHeroCard.gradient(palette),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              top: 24,
              right: -40,
              width: 280,
              height: 280,
              child: HomeHeroArt(category: 'done', color: palette.glow),
            ),
            Positioned(
              right: 14,
              top: 12,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SparkioLogo(size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'Sparkio',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 6),
                  Text(
                    dayLabel,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 62,
                      height: 0.94,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.tr('Showing up.'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(flex: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white.withOpacity(0.07),
                      border: Border.all(color: Colors.white.withOpacity(0.14)),
                    ),
                    child: Text(
                      proofLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
