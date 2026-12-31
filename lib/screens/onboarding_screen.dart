import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_strings.dart';
import '../models/onboarding_goal.dart';
import '../services/task_repository.dart';
import '../widgets/sparkio_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final Future<void> Function() onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  bool _finishing = false;
  bool _advancing = false;
  int _currentPage = 0;
  OnboardingGoal? _selectedGoal;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _nextPage() async {
    if (_advancing || _finishing || _selectedGoal == null) return;
    setState(() => _advancing = true);
    try {
      HapticFeedback.lightImpact();
      FocusScope.of(context).unfocus();
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(1);
      } else {
        await _pageController.nextPage(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
      if (mounted) _nameFocusNode.requestFocus();
    } finally {
      if (mounted) setState(() => _advancing = false);
    }
  }

  Future<void> _previousPage() async {
    if (_advancing || _finishing || _currentPage == 0) return;
    setState(() => _advancing = true);
    try {
      FocusScope.of(context).unfocus();
      HapticFeedback.selectionClick();
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(0);
      } else {
        await _pageController.previousPage(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    } finally {
      if (mounted) setState(() => _advancing = false);
    }
  }

  void _onGoalSelected(OnboardingGoal goal) {
    if (_advancing || _finishing) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedGoal = goal);
  }

  String _nameForSaving(String text) =>
      text.trim().characters.take(24).toString().trim();

  bool get _hasValidName => TaskRepository.sanitizeProfileName(
    _nameForSaving(_nameController.text),
  ).isNotEmpty;

  Future<void> _finish({bool skipName = false}) async {
    if (_finishing || _advancing || _selectedGoal == null ||
        _currentPage != 1 || (!skipName && !_hasValidName)) {
      return;
    }
    final nameToSave = skipName
        ? 'Spark' : _nameForSaving(_nameController.text);
    setState(() => _finishing = true);
    try {
      // Skipping uses the existing default; keep repository validation and
      // the profile/goal/completion write order unchanged.
      HapticFeedback.mediumImpact();
      FocusScope.of(context).unfocus();
      final repo = TaskRepository();
      final saved = await repo.setProfileName(nameToSave);
      if (!saved) throw StateError('Could not save onboarding profile');
      final goalSaved = await repo.setOnboardingGoal(_selectedGoal!);
      if (!goalSaved) throw StateError('Could not save onboarding goal');
      if (!mounted) return;
      await widget.onFinished();
    } catch (_) {
      if (mounted) {
        setState(() => _finishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.tr('Could not save your setup. Please try again.'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final topColor = isDark
        ? const Color(0xFF0C1220)
        : const Color(0xFFF3F5FA);

    final bottomColor = isDark
        ? scheme.background
        : scheme.surface;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Gradient Base
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [topColor, bottomColor],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top App Style Pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 48,
                        child: _currentPage == 1
                            ? IconButton(
                                onPressed: _advancing || _finishing
                                    ? null : _previousPage,
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color: scheme.onSurface,
                                ),
                              )
                            : null,
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: scheme.surface.withOpacity(isDark ? 0.2 : 0.6),
                                border: Border.all(color: scheme.outline.withOpacity(0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SparkioLogo(size: 24),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Sparkio',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                      color: scheme.onSurfaceVariant.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox.square(dimension: 48),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 12),
                  child: Semantics(
                    label: context.l10n.trf('Step {current} of {total}', {
                      'current': _currentPage + 1,
                      'total': 2,
                    }),
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(2, (index) => AnimatedContainer(
                          duration: Duration(
                            milliseconds: MediaQuery.disableAnimationsOf(context)
                                ? 0 : 200,
                          ),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: index == _currentPage ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: index == _currentPage
                                ? scheme.primary
                                : scheme.onSurfaceVariant.withOpacity(0.3),
                          ),
                        )),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (page) => setState(() => _currentPage = page),
                    physics: const NeverScrollableScrollPhysics(), // Only manual transitions
                    children: [
                      _buildGoalSelectionPage(theme, scheme),
                      _buildNameInputPage(theme, scheme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _primaryButtonStyle(ThemeData theme, ColorScheme scheme) =>
      FilledButton.styleFrom(
        backgroundColor: Color.alphaBlend(
          Colors.black.withOpacity(0.12), scheme.primary,
        ),
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: Color.alphaBlend(
          scheme.primary.withOpacity(
            scheme.brightness == Brightness.dark ? 0.18 : 0.12,
          ),
          scheme.surface,
        ),
        disabledForegroundColor: Color.lerp(
          scheme.onSurfaceVariant, scheme.onSurface, 0.25,
        ),
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        textStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  /// STEP 1: Goal Selection
  Widget _buildGoalSelectionPage(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final goals = [
      (
        goal: OnboardingGoal.consistency,
        title: l10n.goalConsistency,
        description: l10n.tr('Small daily habits'),
        icon: Icons.repeat_rounded,
      ),
      (
        goal: OnboardingGoal.burnout,
        title: l10n.goalBurnout,
        description: l10n.tr('Make room to recharge'),
        icon: Icons.spa_rounded,
      ),
      (
        goal: OnboardingGoal.focus,
        title: l10n.goalFocus,
        description: l10n.tr('One thing at a time'),
        icon: Icons.center_focus_strong_rounded,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 32)
                      .clamp(0.0, double.infinity).toDouble(),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.onboardingGoalTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.onboardingGoalSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                        color: Color.lerp(
                          scheme.onSurfaceVariant, scheme.onSurface, 0.15,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    for (var i = 0; i < goals.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      _buildGoalOption(
                        theme: theme,
                        scheme: scheme,
                        goal: goals[i].goal,
                        title: goals[i].title,
                        description: goals[i].description,
                        icon: goals[i].icon,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: FilledButton(
            onPressed: _selectedGoal != null && !_advancing && !_finishing
                ? _nextPage
                : null,
            style: _primaryButtonStyle(theme, scheme),
            child: Text(l10n.onboardingContinue),
          ),
        ),
      ],
    );
  }

  Widget _buildGoalOption({
    required ThemeData theme,
    required ColorScheme scheme,
    required OnboardingGoal goal,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final selected = _selectedGoal == goal;
    final enabled = !_advancing && !_finishing;
    final brandInk = Color.lerp(
      scheme.primary,
      scheme.onSurface,
      scheme.brightness == Brightness.dark ? 0.3 : 0.2,
    )!;
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
    );
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: duration,
        constraints: const BoxConstraints(minHeight: 88),
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(
                  scheme.primary.withOpacity(
                    scheme.brightness == Brightness.dark ? 0.18 : 0.10,
                  ),
                  scheme.surface,
                )
              : scheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: selected ? brandInk : scheme.outline,
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? () => _onGoalSelected(goal) : null,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: scheme.primary.withOpacity(selected ? 0.14 : 0.07),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, size: 22, color: brandInk),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedSwitcher(
                    duration: duration,
                    child: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      key: ValueKey(selected),
                      size: 20,
                      color: selected ? brandInk : scheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// STEP 2: Name Input
  Widget _buildNameInputPage(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final brandInk = Color.lerp(
      scheme.primary,
      scheme.onSurface,
      scheme.brightness == Brightness.dark ? 0.3 : 0.2,
    )!;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: scheme.outline, width: 1.25),
    );
    final counterInset = MediaQuery.textScalerOf(context).scale(11) * 3.5 + 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 32)
                      .clamp(0.0, double.infinity).toDouble(),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primary.withOpacity(0.08),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 28,
                            color: brandInk,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.onboardingNameTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.onboardingNameSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Stack(
                      children: [
                        TextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          enabled: !_finishing,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: 24,
                          buildCounter: (context, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => null,
                          maxLengthEnforcement:
                              MaxLengthEnforcement.truncateAfterCompositionEnds,
                          onSubmitted: (_) => _finish(),
                          textAlign: TextAlign.start,
                          scrollPadding: const EdgeInsets.all(24),
                          cursorColor: brandInk,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.onboardingNameHint,
                            hintStyle: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              color: scheme.onSurfaceVariant,
                            ),
                            filled: true,
                            fillColor: Color.alphaBlend(
                              scheme.primary.withOpacity(0.025), scheme.surface,
                            ),
                            contentPadding: EdgeInsetsDirectional.fromSTEB(
                              16, 16, counterInset, 16,
                            ),
                            border: border,
                            enabledBorder: border,
                            disabledBorder: border,
                            focusedBorder: border.copyWith(
                              borderSide: BorderSide(color: brandInk, width: 1.75),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          end: 12,
                          bottom: 8,
                          child: IgnorePointer(
                            child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _nameController,
                              builder: (context, value, _) {
                                final count = value.text.characters.length;
                                if (count < 20) return const SizedBox.shrink();
                                return Text(
                                  '$count/24',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w400,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 4, 28, 12),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _nameController,
            builder: (context, value, _) {
              final busy = _finishing || _advancing;
              final hasName = TaskRepository.sanitizeProfileName(
                _nameForSaving(value.text),
              ).isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tooltip(
                    message: l10n.trf('Skip and use {name}', {'name': 'Spark'}),
                    child: TextButton(
                      onPressed: busy ? null : () => _finish(skipName: true),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onSurfaceVariant,
                        textStyle: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      child: Text(l10n.tr('Skip')),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: !busy && hasName ? () => _finish() : null,
                    style: _primaryButtonStyle(theme, scheme),
                    child: _finishing
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: brandInk,
                              semanticsLabel: l10n.tr('Saving...'),
                            ),
                          )
                        : Text(l10n.onboardingContinue),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
