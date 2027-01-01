import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import 'home_hero_art.dart';

/// Building blocks of the Home design, shared by every other screen.

/// The lavender wash behind Home and all full screens.
class SparkBackground extends StatelessWidget {
  const SparkBackground({super.key, this.child});

  final Widget? child;

  static Color base(ColorScheme scheme) => scheme.brightness == Brightness.dark
      ? const Color(0xFF030508)
      : scheme.background;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final background = base(scheme);
    Color wash(Color color, double dark, double light) =>
        Color.alphaBlend(color.withOpacity(isDark ? dark : light), background);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            wash(const Color(0xFFC4B5FD), 0.12, 0.36),
            wash(const Color(0xFFDDD6FE), 0.04, 0.10),
            wash(const Color(0xFFE6D8F5), 0.08, 0.24),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: child,
    );
  }
}

/// A pushed screen: Home's background, a back tile and a bold title.
class SparkPage extends StatelessWidget {
  const SparkPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: SparkBackground.base(scheme),
      body: SparkBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                child: Row(
                  children: [
                    SparkTileButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 40 px square button from the Home header, with a 48 px touch area.
class SparkTileButton extends StatelessWidget {
  const SparkTileButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: const EdgeInsets.all(4),
      icon: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Color.alphaBlend(
            scheme.onSurface.withOpacity(
              scheme.brightness == Brightness.dark ? 0.07 : 0.04,
            ),
            scheme.surface,
          ),
          border: Border.all(color: scheme.outline.withOpacity(0.6)),
        ),
        child: Icon(icon, size: 20, color: scheme.onSurface),
      ),
    );
  }
}

/// White standard card.
class SparkCard extends StatelessWidget {
  const SparkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: HomeCardStyle.decoration(Theme.of(context).colorScheme),
    child: child,
  );
}

/// The deep, colored card. Children are styled light-on-color in both themes.
class SparkHeroCard extends StatelessWidget {
  const SparkHeroCard({
    super.key,
    required this.child,
    this.category,
    this.showArt = true,
    this.artSize = 124,
    this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 22),
  });

  final Widget child;

  /// A task category, `done`, or null for the purple brand card.
  final String? category;
  final bool showArt;
  final double artSize;
  final EdgeInsetsGeometry padding;

  /// Theme for anything placed on a [HomeHeroPalette] gradient.
  static ThemeData themeOn(BuildContext context, HomeHeroPalette palette) {
    final base = Theme.of(context);
    return base.copyWith(
      canvasColor: Colors.transparent,
      brightness: Brightness.dark,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: palette.glow,
        surface: palette.deep,
        onSurface: Colors.white,
        onSurfaceVariant: Colors.white.withOpacity(0.86),
        outline: Colors.white.withOpacity(0.3),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: Colors.white.withOpacity(0.14),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        border: _inputBorder(0.3),
        enabledBorder: _inputBorder(0.3),
        focusedBorder: _inputBorder(0.9),
      ),
      textButtonTheme: TextButtonThemeData(
        style: base.textButtonTheme.style?.copyWith(
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style?.copyWith(
          backgroundColor: const WidgetStatePropertyAll(Colors.white),
          foregroundColor: WidgetStatePropertyAll(palette.deep),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(double opacity) => OutlineInputBorder(
    borderRadius: HomeCardStyle.innerBorderRadius,
    borderSide: BorderSide(color: Colors.white.withOpacity(opacity)),
  );

  static LinearGradient gradient(HomeHeroPalette palette) => LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [palette.deep, palette.bright],
  );

  @override
  Widget build(BuildContext context) {
    final palette = HomeHeroPalette.of(category);
    return Theme(
      data: themeOn(context, palette),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: HomeCardStyle.heroBorderRadius,
          boxShadow: [
            BoxShadow(
              color: palette.bright.withOpacity(0.34),
              blurRadius: 28,
              spreadRadius: -6,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: HomeCardStyle.heroBorderRadius,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(gradient: gradient(palette)),
            child: Stack(
              children: [
                if (showArt)
                  Positioned(
                    top: -6,
                    right: -6,
                    width: artSize,
                    height: artSize,
                    child: IgnorePointer(
                      child: HomeHeroArt(
                        category: category,
                        color: palette.glow,
                      ),
                    ),
                  ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White button for use on a hero gradient.
class SparkHeroButton extends StatelessWidget {
  const SparkHeroButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.minHeight = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: scheme.surface,
        disabledBackgroundColor: Colors.white.withOpacity(0.5),
        disabledForegroundColor: scheme.surface,
        minimumSize: Size(0, minHeight),
        shape: const RoundedRectangleBorder(
          borderRadius: HomeCardStyle.innerBorderRadius,
        ),
        textStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// Tinted rounded square with an icon, as in Home's task list.
class SparkIconTile extends StatelessWidget {
  const SparkIconTile({
    super.key,
    this.icon,
    this.asset,
    this.tone,
    this.size = 40,
  }) : assert(icon != null || asset != null);

  final IconData? icon;
  final String? asset;

  /// Defaults to the brand color.
  final Color? tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = tone ?? HomeCardStyle.brandForeground(scheme);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withOpacity(
          scheme.brightness == Brightness.dark ? 0.16 : 0.12,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: asset == null
          ? Icon(icon, size: size / 2, color: color)
          : Image.asset(
              asset!,
              width: size / 2,
              height: size / 2,
              fit: BoxFit.contain,
              color: color,
              colorBlendMode: BlendMode.srcIn,
              excludeFromSemantics: true,
            ),
    );
  }
}

/// Small rounded label. Follows the surrounding theme, so it works on cards
/// and on the hero gradient.
class SparkPill extends StatelessWidget {
  const SparkPill({
    super.key,
    required this.label,
    this.icon,
    this.tone,
    this.maxLines,
  });

  final String label;
  final IconData? icon;
  final Color? tone;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = tone ?? HomeCardStyle.secondaryForeground(scheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: (tone ?? scheme.onSurface).withOpacity(
          tone == null && scheme.brightness == Brightness.light ? 0.05 : 0.12,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded progress bar that fills once when it appears.
class SparkProgressBar extends StatelessWidget {
  const SparkProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 8,
    this.semanticsLabel,
  });

  final double value;
  final Color? color;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color ?? scheme.primary;
    final target = value.clamp(0.0, 1.0).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 700,
      ),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => LinearProgressIndicator(
        value: animated,
        minHeight: height,
        borderRadius: BorderRadius.circular(height),
        color: fill,
        backgroundColor: fill.withOpacity(0.18),
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}

/// One day of a week chart; the taller the bar, the more sparks that day.
class SparkDayBar extends StatelessWidget {
  const SparkDayBar({
    super.key,
    required this.letter,
    required this.label,
    required this.fill,
    required this.current,
    this.riseTime = const Duration(milliseconds: 600),
    this.width = 22,
    this.height = 48,
  });

  final String letter;

  /// Spoken description and tooltip.
  final String label;
  final double fill;
  final bool current;
  final Duration riseTime;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: width,
                height: height,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: scheme.onSurfaceVariant.withOpacity(0.10),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: fill <= 0
                        ? 0
                        : math.max(12.0, height * math.min(1.0, fill)),
                  ),
                  duration: riseTime,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Container(
                    height: value,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: RewardColors.accent(
                        scheme,
                      ).withOpacity(current ? 1 : 0.62),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                letter,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: current
                      ? HomeCardStyle.brandForeground(scheme)
                      : HomeCardStyle.secondaryForeground(scheme),
                  fontWeight: current ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grab handle at the top of a bottom sheet.
class SparkSheetHandle extends StatelessWidget {
  const SparkSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.18),
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  );
}

/// One choice in a sheet where a single option is active.
class SparkOptionTile extends StatelessWidget {
  const SparkOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = HomeCardStyle.brandForeground(scheme);
    final decoration = HomeCardStyle.decoration(scheme);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: HomeCardStyle.borderRadius,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: selected
                  ? decoration.copyWith(
                      border: Border.all(color: brand, width: 1.5),
                    )
                  : decoration,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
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
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected ? brand : scheme.outline,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
