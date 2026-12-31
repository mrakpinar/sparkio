import 'dart:async';

import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../app_strings.dart';
import '../services/analytics_service.dart';
import '../services/iap_service.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../widgets/spark_ui.dart';

class PremiumPurchaseSheet extends StatelessWidget {
  const PremiumPurchaseSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: media.size.height - media.padding.top - 18,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
        decoration: HomeCardStyle.sheet(scheme),
        child: SafeArea(
          top: false,
          child: ValueListenableBuilder<IapState>(
            valueListenable: IapService.instance.state,
            builder: (context, state, _) {
              if (state.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!state.available) {
                return _MessageBlock(
                  title: l10n.tr('Store not available'),
                  message: l10n.tr('Please try again later.'),
                );
              }

              if (state.products.isEmpty) {
                return _MessageBlock(
                  title: l10n.tr('No subscriptions found'),
                  message:
                      state.message ??
                      l10n.tr('Create subscriptions in Play Console.'),
                );
              }

              return Column(
                children: [
                  const SparkSheetHandle(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SparkHeroCard(
                            child: Builder(
                              builder: (context) {
                                final theme = Theme.of(context);
                                final scheme = theme.colorScheme;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 88),
                                      child: Text(
                                        l10n.tr('Go Premium'),
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.4,
                                              color: Colors.white,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 72),
                                      child: Text(
                                        l10n.tr(
                                          'Monthly or yearly auto-renewing subscription.',
                                        ),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final (icon, label) in [
                                          (
                                            Icons.all_inclusive_rounded,
                                            'Unlimited tasks',
                                          ),
                                          (Icons.block_rounded, 'No ads'),
                                          (
                                            Icons.auto_awesome_rounded,
                                            'AI tasks',
                                          ),
                                        ])
                                          SparkPill(
                                            icon: icon,
                                            label: l10n.tr(label),
                                            tone: Colors.white,
                                          ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          ...state.products.map(
                            (product) => _ProductTile(
                              product: product,
                              highlight: product.id.contains('year'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => IapService.instance.restore(),
                              child: Text(l10n.tr('Restore purchases')),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.tr(
                              'Cancel anytime in Google Play > Payments & subscriptions.',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: HomeCardStyle.secondaryForeground(scheme),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.tr(
                              'By subscribing, you authorize recurring charges based on the plan you choose. Any trial or intro offer is shown before purchase confirmation.',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: HomeCardStyle.secondaryForeground(scheme),
                            ),
                          ),
                          if (state.message != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              state.message!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: HomeCardStyle.secondaryForeground(
                                  scheme,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.highlight});

  final ProductDetails product;
  final bool highlight;

  String _billingLabel(BuildContext context, String id) {
    final l10n = context.l10n;
    final value = id.toLowerCase();
    if (value.contains('year')) {
      return l10n.tr('Billed yearly, auto-renews every year.');
    }
    if (value.contains('month')) {
      return l10n.tr('Billed monthly, auto-renews every month.');
    }
    return l10n.tr('Recurring subscription, auto-renews until canceled.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: highlight
          ? HomeCardStyle.decoration(
              scheme,
            ).copyWith(border: Border.all(color: scheme.primary, width: 1.5))
          : HomeCardStyle.decoration(scheme),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  style: TextStyle(
                    color: HomeCardStyle.secondaryForeground(scheme),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _billingLabel(context, product.id),
                  style: TextStyle(
                    color: HomeCardStyle.secondaryForeground(scheme),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (highlight) ...[
                  const SizedBox(height: 6),
                  SparkPill(
                    icon: Icons.star_rounded,
                    label: context.l10n.tr('Best value'),
                    tone: RewardColors.foreground(scheme),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: () {
              unawaited(
                AnalyticsService.instance.logEvent(
                  'premium_clicked',
                  params: {
                    'product_id': product.id,
                    'price': product.rawPrice,
                    'currency': product.currencyCode,
                  },
                ),
              );
              IapService.instance.buy(product);
            },
            child: Text(product.price),
          ),
        ],
      ),
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: HomeCardStyle.decoration(scheme),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
