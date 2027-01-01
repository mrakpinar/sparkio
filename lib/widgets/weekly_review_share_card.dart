import 'package:flutter/material.dart';
import '../app_strings.dart';
import 'sparkio_logo.dart';
import 'home_hero_art.dart';
import 'spark_ui.dart';

class WeeklyReviewShareCard extends StatelessWidget {
  const WeeklyReviewShareCard({
    super.key,
    required this.doneTotal,
    required this.topCategoryLabel,
    required this.suggestedTarget,
  });

  final int doneTotal;
  final String topCategoryLabel;
  final int suggestedTarget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = HomeHeroPalette.of(null);
    final summary = context.l10n.trf('This week: {count} sparks', {
      'count': doneTotal,
    });
    final categoryLine = context.l10n.trf('Top category: {category}', {
      'category': topCategoryLabel,
    });
    final nextLine = context.l10n.trf('Next week target: {count}', {
      'count': suggestedTarget,
    });

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: SparkHeroCard.gradient(palette),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              top: 24,
              right: -40,
              width: 280,
              height: 280,
              child: HomeHeroArt(category: null, color: palette.glow),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SparkioLogo(size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.tr('SPARKIO WEEKLY REVIEW'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    summary,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withOpacity(0.08),
                      border: Border.all(color: Colors.white.withOpacity(0.16)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryLine,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextLine,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
