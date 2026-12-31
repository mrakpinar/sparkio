import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_strings.dart';
import '../services/ad_service.dart';
import '../services/task_repository.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../theme/task_category_style.dart';
import 'spark_ui.dart';

class ModernDrawer extends StatefulWidget {
  const ModernDrawer({
    super.key,
    required this.isDark,
    required this.showDebugTools,
    required this.profileName,
    this.profileAvatar,
    required this.currentStreak,
    required this.totalSparksLit,
    required this.currentLevel,
    required this.totalXp,
    required this.xpInLevel,
    required this.xpToNextLevel,
    required this.earnedBadgeCount,
    required this.badgeGoalCount,
    required this.weeklyDoneCount,
    required this.weeklyGoalCount,
    required this.themeUnlocked,
    required this.themeUnlockLevel,
    required this.onToggleTheme,
    required this.onOpenAddSpark,
    required this.onRefreshTasks,
    required this.onEditProfile,
    required this.onOpenBadges,
    required this.onOpenProfile,
    required this.onOpenReferral,
    required this.onOpenContact,
    required this.onOpenRateUs,
    required this.onSendTestNotification,
    required this.onOpenDailyMoodSheet,
    required this.onOpenWeeklyPlan,
    required this.onOpenChallenges,
    required this.onOpenPremium,
    required this.selectedLocale,
    required this.onOpenLanguagePicker,
    required this.reminderEnabled,
    required this.onToggleReminder,
  });

  final bool isDark;
  final bool showDebugTools;
  final String profileName;
  final String? profileAvatar;
  final int currentStreak;
  final int totalSparksLit;
  final int currentLevel;
  final int totalXp;
  final int xpInLevel;
  final int xpToNextLevel;
  final int earnedBadgeCount;
  final int badgeGoalCount;
  final int weeklyDoneCount;
  final int weeklyGoalCount;
  final bool themeUnlocked;
  final int themeUnlockLevel;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onOpenAddSpark;
  final Future<void> Function() onRefreshTasks;
  final Future<void> Function() onEditProfile;
  final VoidCallback onOpenBadges;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenReferral;
  final VoidCallback onOpenContact;
  final Future<void> Function() onOpenRateUs;
  final Future<void> Function() onSendTestNotification;
  final Future<void> Function() onOpenDailyMoodSheet;
  final VoidCallback onOpenWeeklyPlan;
  final Future<void> Function() onOpenChallenges;
  final Future<void> Function() onOpenPremium;
  final Locale? selectedLocale;
  final Future<void> Function() onOpenLanguagePicker;
  final bool reminderEnabled;
  final Future<void> Function() onToggleReminder;

  @override
  State<ModernDrawer> createState() => _ModernDrawerState();
}

class _ModernDrawerState extends State<ModernDrawer>
    with SingleTickerProviderStateMixin {
  static const _entryDurationMs = 320;
  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _entryDurationMs),
  )..forward();
  bool _referralExpanded = false;

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Animation<double> _interval(double start, {double span = 0.34}) {
    final safeStart = start.clamp(0.0, 0.94).toDouble();
    final safeEnd = (safeStart + span).clamp(safeStart + 0.05, 1.0).toDouble();
    return CurvedAnimation(
      parent: _entryController,
      curve: Interval(safeStart, safeEnd, curve: Curves.easeOutCubic),
    );
  }

  Widget _buildStaggeredItem({required int index, required Widget child}) {
    const listStart = 20 / _entryDurationMs;
    const listStep = 0.045;
    return _DrawerEntryReveal(
      animation: _interval(listStart + (index * listStep)),
      beginOffsetY: 12,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    final activeLocale = Localizations.localeOf(context);
    final safeBadgeGoal = widget.badgeGoalCount <= 0
        ? 1
        : widget.badgeGoalCount;
    final badgeProgress = (widget.earnedBadgeCount / safeBadgeGoal).clamp(
      0.0,
      1.0,
    );
    final languageSubtitle = widget.selectedLocale == null
        ? '${l10n.followSystem} · ${l10n.languageDisplayName(activeLocale.languageCode)}'
        : l10n.languageDisplayName(widget.selectedLocale!.languageCode);

    final resolvedLanguageSubtitle = languageSubtitle
        .replaceAll('\u00C2\u00B7', '-')
        .replaceAll('\u00B7', '-');

    Future<void> closeDrawer() async {
      final scaffold = Scaffold.maybeOf(context);
      if (scaffold != null && scaffold.isEndDrawerOpen) {
        scaffold.closeEndDrawer();
        await Future<void>.delayed(const Duration(milliseconds: 220));
        return;
      }
      await Navigator.of(context).maybePop();
    }

    Future<void> runMenuAction(VoidCallback action) async {
      await closeDrawer();
      action();
    }

    Future<void> runAsyncMenuAction(Future<void> Function() action) async {
      await closeDrawer();
      await action();
    }

    final brand = HomeCardStyle.brandForeground(scheme);
    final reward = RewardColors.foreground(scheme);
    Color tone(String category) => TaskCategoryStyle.tone(scheme, category);

    final drawerItems = <Widget>[
      const SizedBox(height: 20),
      _SectionHeader(title: l10n.yourSpace),
      _SectionCard(
        children: [
          _ThemeQuickAccessCard(
            isDark: widget.isDark,
            themeUnlocked: widget.themeUnlocked,
            themeUnlockLevel: widget.themeUnlockLevel,
            onToggleTheme: widget.onToggleTheme,
          ),
        ],
      ),
      const SizedBox(height: 20),
      _SectionHeader(title: l10n.thingsYouCanDo),
      _SectionCard(
        children: [
          _DrawerRow(
            icon: Icons.auto_awesome_rounded,
            iconAsset: 'assets/in_app_icons/sparkle.png',
            iconColor: brand,
            title: l10n.createMySpark,
            subtitle: l10n.addACustomHabit,
            onTap: () => runAsyncMenuAction(widget.onOpenAddSpark),
          ),
          _DrawerRow(
            icon: Icons.shuffle_rounded,
            iconColor: tone('growth'),
            title: l10n.refreshTasks,
            subtitle: l10n.loadANewTaskSet,
            onTap: () => runAsyncMenuAction(widget.onRefreshTasks),
          ),
          _DrawerRow(
            icon: Icons.language_rounded,
            iconColor: tone('calm'),
            title: l10n.appLanguage,
            subtitle: resolvedLanguageSubtitle,
            onTap: () => runAsyncMenuAction(widget.onOpenLanguagePicker),
          ),
          _DrawerRow(
            icon: widget.reminderEnabled
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            iconColor: tone('calm'),
            title: l10n.tr('Daily reminder'),
            subtitle: l10n.tr(widget.reminderEnabled ? 'On' : 'Off'),
            onTap: () => runAsyncMenuAction(widget.onToggleReminder),
          ),
        ],
      ),
      const SizedBox(height: 20),
      _SectionHeader(title: l10n.yourJourney),
      _SectionCard(
        children: [
          _DrawerRow(
            icon: Icons.emoji_events_rounded,
            iconAsset: 'assets/in_app_icons/badges.png',
            iconColor: reward,
            title: l10n.achievements,
            subtitle: l10n.unlockedCount(
              widget.earnedBadgeCount,
              safeBadgeGoal,
            ),
            progress: badgeProgress.toDouble(),
            onTap: () => runMenuAction(widget.onOpenBadges),
          ),
          _DrawerRow(
            icon: Icons.emoji_events_rounded,
            iconColor: tone('body'),
            title: l10n.challenges,
            subtitle: l10n.challengeSubtitle,
            onTap: () => runAsyncMenuAction(widget.onOpenChallenges),
          ),
          _DrawerRow(
            icon: Icons.diamond_rounded,
            iconColor: brand,
            title: l10n.premium,
            subtitle: l10n.tr('Boosts & no-ads'),
            onTap: () => runAsyncMenuAction(widget.onOpenPremium),
          ),
          _DrawerRow(
            icon: Icons.calendar_view_week_rounded,
            iconAsset: 'assets/in_app_icons/calendar.png',
            iconColor: tone('health'),
            title: l10n.weeklyPlan,
            subtitle: widget.weeklyGoalCount > 0
                ? l10n.goalsCount(
                    widget.weeklyDoneCount,
                    widget.weeklyGoalCount,
                  )
                : l10n.setGoalsForThisWeek,
            onTap: () => runMenuAction(widget.onOpenWeeklyPlan),
          ),
          _DrawerReferralAccordion(
            expanded: _referralExpanded,
            onToggle: () {
              setState(() => _referralExpanded = !_referralExpanded);
            },
            onOpenReferral: () => runMenuAction(widget.onOpenReferral),
          ),
        ],
      ),
      if (widget.showDebugTools && kDebugMode) ...[
        const SizedBox(height: 20),
        _SectionHeader(title: 'Debug'),
        _SectionCard(
          children: [
            _DrawerRow(
              icon: Icons.notifications_rounded,
              iconColor: tone('calm'),
              title: 'Send test reminder (1 min)',
              subtitle: 'Debug only',
              onTap: () => runAsyncMenuAction(widget.onSendTestNotification),
            ),
            _DrawerRow(
              icon: Icons.psychology_rounded,
              iconColor: brand,
              title: 'Open daily mood sheet',
              subtitle: 'Debug only',
              onTap: () => runAsyncMenuAction(widget.onOpenDailyMoodSheet),
            ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      _SectionHeader(title: l10n.needHelp),
      _SectionCard(
        children: [
          _DrawerRow(
            icon: Icons.star_rounded,
            iconColor: reward,
            title: l10n.tr('Rate us'),
            subtitle: l10n.tr('Help Sparkio grow with a quick review.'),
            onTap: () => runAsyncMenuAction(widget.onOpenRateUs),
          ),
          _DrawerRow(
            icon: Icons.mail_outline_rounded,
            iconColor: tone('calm'),
            title: l10n.talkToUs,
            subtitle: l10n.supportReplyTime,
            onTap: () => runMenuAction(widget.onOpenContact),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AdService.instance.privacyOptionsRequired,
            builder: (context, required, _) => !required
                ? const SizedBox.shrink()
                : _DrawerRow(
                    icon: Icons.privacy_tip_outlined,
                    iconColor: tone('calm'),
                    title: l10n.tr('Ad privacy choices'),
                    subtitle: l10n.tr('Change your ad consent.'),
                    onTap: () => runAsyncMenuAction(
                      AdService.instance.showPrivacyOptions,
                    ),
                  ),
          ),
        ],
      ),
    ];

    return Drawer(
      width: 330,
      backgroundColor: SparkBackground.base(scheme),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(HomeCardStyle.heroRadius),
        ),
      ),
      child: SparkBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  children: [
                    _DrawerEntryReveal(
                      animation: _interval(0.0, span: 0.36),
                      beginOffsetY: 10,
                      child: _DrawerHero(
                        profileName: widget.profileName,
                        profileAvatar: widget.profileAvatar,
                        currentStreak: widget.currentStreak,
                        totalSparksLit: widget.totalSparksLit,
                        currentLevel: widget.currentLevel,
                        totalXp: widget.totalXp,
                        xpInLevel: widget.xpInLevel,
                        xpToNextLevel: widget.xpToNextLevel,
                        onOpenProfile: () =>
                            runMenuAction(widget.onOpenProfile),
                        onQuickEdit: () =>
                            runAsyncMenuAction(widget.onEditProfile),
                        onClose: closeDrawer,
                      ),
                    ),

                    for (var i = 0; i < drawerItems.length; i++)
                      _buildStaggeredItem(index: i, child: drawerItems[i]),
                  ],
                ),
              ),
              _DrawerEntryReveal(
                animation: _interval(0.72, span: 0.2),
                beginOffsetY: 8,
                child: const _QuickSettingsCaption(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerEntryReveal extends StatelessWidget {
  const _DrawerEntryReveal({
    required this.animation,
    required this.child,
    this.beginOffsetY = 10,
  });

  final Animation<double> animation;
  final Widget child;
  final double beginOffsetY;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * beginOffsetY),
            child: child,
          ),
        );
      },
    );
  }
}

class _DrawerHero extends StatelessWidget {
  const _DrawerHero({
    required this.profileName,
    this.profileAvatar,
    required this.currentStreak,
    required this.totalSparksLit,
    required this.currentLevel,
    required this.totalXp,
    required this.xpInLevel,
    required this.xpToNextLevel,
    required this.onOpenProfile,
    required this.onQuickEdit,
    required this.onClose,
  });

  final String profileName;
  final String? profileAvatar;
  final int currentStreak;
  final int totalSparksLit;
  final int currentLevel;
  final int totalXp;
  final int xpInLevel;
  final int xpToNextLevel;
  final VoidCallback onOpenProfile;
  final Future<void> Function() onQuickEdit;
  final VoidCallback onClose;

  static const _avatarSize = 56.0;

  Widget _avatarFace(ThemeData theme, String initials) {
    final avatar = profileAvatar?.trim() ?? '';
    Widget label(String text) => Text(
      text,
      style: theme.textTheme.titleLarge?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w800,
      ),
    );
    if (avatar.isEmpty) return label(initials);
    if (avatar.startsWith('assets/')) {
      return Image.asset(
        avatar,
        width: _avatarSize,
        height: _avatarSize,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => label(initials),
      );
    }
    if (avatar.contains('/') || avatar.contains('\\')) {
      return Image.file(
        File(avatar),
        width: _avatarSize,
        height: _avatarSize,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => label(initials),
      );
    }
    return label(avatar);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cleanedName = TaskRepository.sanitizeProfileName(profileName);
    final name = cleanedName.isEmpty ? l10n.friend : cleanedName;
    final initials = name.characters.first.toUpperCase();
    final streakLabel = currentStreak > 0
        ? l10n.dayStreak(currentStreak)
        : l10n.startYourStreakToday;
    final safeLevel = currentLevel <= 0 ? 1 : currentLevel;
    final safeXpToNext = xpToNextLevel <= 0 ? 1 : xpToNextLevel;
    final clampedXpInLevel = xpInLevel.clamp(0, safeXpToNext);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onOpenProfile();
      },
      onLongPress: () {
        HapticFeedback.selectionClick();
        onQuickEdit();
      },
      child: SparkHeroCard(
        showArt: false,
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 20),
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: _avatarSize,
                      height: _avatarSize,
                      alignment: Alignment.center,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.14),
                      ),
                      foregroundDecoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                          width: 2,
                        ),
                      ),
                      child: _avatarFace(theme, initials),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            streakLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onQuickEdit();
                      },
                      tooltip: l10n.tr('Edit profile'),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      color: Colors.white,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 48,
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      tooltip: l10n.tr('Close'),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: Colors.white,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 48,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SparkPill(
                            icon: Icons.local_fire_department_rounded,
                            label: l10n.dayCount(currentStreak),
                            tone: Colors.white,
                          ),
                          SparkPill(
                            icon: Icons.bolt_rounded,
                            label: l10n.sparksLitCount(totalSparksLit),
                            tone: Colors.white,
                          ),
                          SparkPill(
                            icon: Icons.auto_graph_rounded,
                            label: '$totalXp XP',
                            tone: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.levelLabel(
                                safeLevel,
                                l10n.levelTitle(safeLevel),
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '$clampedXpInLevel / $safeXpToNext XP',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SparkProgressBar(value: clampedXpInLevel / safeXpToNext),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// One white card whose rows are separated by hairlines, like Home's list.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: HomeCardStyle.decoration(scheme),
      child: Material(
        color: Colors.transparent,
        borderRadius: HomeCardStyle.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 66,
                  color: scheme.outline.withOpacity(0.5),
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

class _ThemeQuickAccessCard extends StatelessWidget {
  const _ThemeQuickAccessCard({
    required this.isDark,
    required this.themeUnlocked,
    required this.themeUnlockLevel,
    required this.onToggleTheme,
  });

  final bool isDark;
  final bool themeUnlocked;
  final int themeUnlockLevel;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final lockMessage = l10n.darkThemeLocked(themeUnlockLevel);
    return GestureDetector(
      onHorizontalDragEnd: themeUnlocked
          ? (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() < 420) return;
              HapticFeedback.selectionClick();
              onToggleTheme();
            }
          : null,
      child: _DrawerRow(
        iconAsset: isDark
            ? 'assets/in_app_icons/moon.png'
            : 'assets/in_app_icons/sun.png',
        iconColor: HomeCardStyle.brandForeground(scheme),
        title: l10n.darkMode,
        subtitle: themeUnlocked ? l10n.tapOrSwipeToggle : lockMessage,
        onTap: themeUnlocked ? onToggleTheme : null,
        trailing: themeUnlocked
            ? Switch(value: isDark, onChanged: (_) => onToggleTheme())
            : Icon(
                Icons.lock_outline_rounded,
                color: scheme.onSurfaceVariant,
                size: 20,
                semanticLabel: lockMessage,
              ),
      ),
    );
  }
}

class _DrawerReferralAccordion extends StatelessWidget {
  const _DrawerReferralAccordion({
    required this.expanded,
    required this.onToggle,
    required this.onOpenReferral,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenReferral;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Column(
      children: [
        _DrawerRow(
          icon: Icons.group_add_rounded,
          iconColor: RewardColors.foreground(scheme),
          title: l10n.referralRewards,
          subtitle: l10n.referralBenefit,
          onTap: onToggle,
          trailing: Icon(
            expanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(66, 0, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.openProfileToCopyCode,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: HomeCardStyle.secondaryForeground(scheme),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onOpenReferral,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(l10n.open),
                ),
              ],
            ),
          ),
          crossFadeState: expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
          sizeCurve: Curves.easeOutCubic,
        ),
      ],
    );
  }
}

class _QuickSettingsCaption extends StatelessWidget {
  const _QuickSettingsCaption();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
      child: Text(
        context.l10n.quickSettingsCaption,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: HomeCardStyle.secondaryForeground(theme.colorScheme),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    this.icon,
    this.iconAsset,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.progress,
    this.trailing,
    required this.onTap,
  });

  final IconData? icon;
  final String? iconAsset;
  final Color iconColor;
  final String title;
  final String subtitle;

  /// Earned share of a goal, drawn as a thin bar under the subtitle.
  final double? progress;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SparkIconTile(icon: icon, asset: iconAsset, tone: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: HomeCardStyle.secondaryForeground(scheme),
                      height: 1.3,
                    ),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 8),
                    SparkProgressBar(
                      value: progress!,
                      height: 5,
                      color: RewardColors.accent(scheme),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
          ],
        ),
      ),
    );
  }
}
