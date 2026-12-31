import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../services/locale_service.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../theme/task_category_style.dart';
import '../widgets/spark_ui.dart';

class PremiumPerksSheet extends StatelessWidget {
  final bool rewardBusy;
  final bool premiumActive;
  final bool noAdsActive;
  final String premiumStatus;
  final String noAdsStatus;
  final VoidCallback onWatchPremium;
  final VoidCallback onWatchNoAds;
  final VoidCallback onOpenSubscribe;
  final VoidCallback onExtraTask;
  final VoidCallback onRecoverStreak;

  const PremiumPerksSheet({
    super.key,
    required this.rewardBusy,
    required this.premiumActive,
    required this.noAdsActive,
    required this.premiumStatus,
    required this.noAdsStatus,
    required this.onWatchPremium,
    required this.onWatchNoAds,
    required this.onOpenSubscribe,
    required this.onExtraTask,
    required this.onRecoverStreak,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);
    final maxSheetHeight = (media.size.height * 0.8).clamp(
      0.0,
      media.size.height - media.padding.top - 40,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        // Floats above the screen edge, so every corner is rounded.
        decoration: HomeCardStyle.sheet(
          scheme,
        ).copyWith(borderRadius: HomeCardStyle.heroBorderRadius),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SparkSheetHandle(),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionHeader(
                        title: l10n.tr('Boost center'),
                        subtitle: l10n.tr(
                          'If you want a little extra support today.',
                        ),
                        large: true,
                      ),
                      const SizedBox(height: 14),
                      _PremiumPlanCard(
                        premiumActive: premiumActive,
                        premiumStatus: premiumStatus,
                        onOpenSubscribe: onOpenSubscribe,
                      ),
                      const SizedBox(height: 22),
                      _SectionHeader(
                        title: l10n.tr('Today boosts'),
                        subtitle: l10n.tr('Short unlocks for now'),
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StaggerIn(
                                delayMs: 0,
                                child: _TodayBoostCard(
                                  icon: Icons.workspace_premium_rounded,
                                  title: l10n.tr('30 min Premium'),
                                  subtitle: l10n.tr(
                                    'Temporary premium access.',
                                  ),
                                  ctaLabel: premiumActive
                                      ? l10n.tr('Active now')
                                      : (rewardBusy
                                            ? l10n.tr('Preparing ad...')
                                            : l10n.tr(
                                                'Unlock by watching a short ad',
                                              )),
                                  onPressed: premiumActive || rewardBusy
                                      ? null
                                      : onWatchPremium,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StaggerIn(
                                delayMs: 30,
                                child: _TodayBoostCard(
                                  icon: Icons.block_rounded,
                                  title: l10n.tr('No ads for 1 day'),
                                  subtitle: l10n.tr('Ad-free until tomorrow.'),
                                  ctaLabel: noAdsActive
                                      ? l10n.tr('Active now')
                                      : (rewardBusy
                                            ? l10n.tr('Preparing ad...')
                                            : l10n.tr(
                                                'Unlock by watching a short ad',
                                              )),
                                  onPressed: noAdsActive || rewardBusy
                                      ? null
                                      : onWatchNoAds,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SectionHeader(
                        title: l10n.tr('Need a little help today?'),
                        subtitle: l10n.tr('Optional support tools'),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: HomeCardStyle.decoration(scheme),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: HomeCardStyle.borderRadius,
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              _OptionalActionRow(
                                icon: Icons.add_rounded,
                                label: l10n.tr('Get one extra task'),
                                tone: TaskCategoryStyle.tone(scheme, 'health'),
                                onPressed: rewardBusy ? null : onExtraTask,
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 66,
                                color: scheme.outline.withOpacity(0.5),
                              ),
                              _OptionalActionRow(
                                icon: Icons.local_fire_department_rounded,
                                label: l10n.tr('Recover streak'),
                                tone: RewardColors.foreground(scheme),
                                onPressed: rewardBusy ? null : onRecoverStreak,
                              ),
                            ],
                          ),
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
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.large = false,
  });

  final String title;
  final String subtitle;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:
                (large
                        ? theme.textTheme.titleLarge
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: scheme.onSurface,
                    ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: HomeCardStyle.secondaryForeground(scheme),
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumPlanCard extends StatelessWidget {
  const _PremiumPlanCard({
    required this.premiumActive,
    required this.premiumStatus,
    required this.onOpenSubscribe,
  });

  final bool premiumActive;
  final String premiumStatus;
  final VoidCallback onOpenSubscribe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SparkHeroCard(
      artSize: 100,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('Long-term support'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.tr('Premium plan'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                premiumActive
                    ? _friendlyStatus(
                        active: true,
                        status: premiumStatus,
                        idleLabel: l10n.tr('Active now'),
                      )
                    : l10n.tr('Auto-renewing monthly/yearly subscription.'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!premiumActive) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.tr(
                    'Cancel anytime in Google Play > Payments & subscriptions.',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SparkHeroButton(
                label: premiumActive ? l10n.tr('Manage') : l10n.tr('See plans'),
                onPressed: onOpenSubscribe,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TodayBoostCard extends StatelessWidget {
  const _TodayBoostCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onPressed != null;
    final brand = HomeCardStyle.brandForeground(scheme);
    return SparkCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SparkIconTile(icon: icon),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: HomeCardStyle.secondaryForeground(scheme),
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: scheme.primary.withOpacity(0.14),
                foregroundColor: brand,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    enabled
                        ? Icons.play_circle_rounded
                        : Icons.check_circle_rounded,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      ctaLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: enabled ? brand : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaggerIn extends StatefulWidget {
  const _StaggerIn({required this.delayMs, required this.child});

  final int delayMs;
  final Widget child;

  @override
  State<_StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<_StaggerIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (!mounted) return;
      setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      opacity: _visible ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        offset: _visible ? Offset.zero : const Offset(0, 0.03),
        child: widget.child,
      ),
    );
  }
}

class _OptionalActionRow extends StatelessWidget {
  const _OptionalActionRow({
    required this.icon,
    required this.label,
    required this.tone,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color tone;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: InkWell(
        onTap: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SparkIconTile(icon: icon, tone: tone),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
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
          ),
        ),
      ),
    );
  }
}

String _friendlyStatus({
  required bool active,
  required String status,
  required String idleLabel,
}) {
  final lang = LocaleService.instance.effectiveLanguageCode;
  final raw = status.trim();
  final lower = raw.toLowerCase();

  if (active) {
    if (raw.isEmpty || lower == 'inactive' || lower == 'expired') {
      return AppLocalizations.lookup(lang, 'Active now');
    }
    return 'Active - $raw left';
  }

  if (raw.isNotEmpty && lower != 'inactive' && lower != 'expired') {
    return raw;
  }
  return idleLabel;
}
