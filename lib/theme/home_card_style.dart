import 'package:flutter/material.dart';

class HomeCardStyle {
  const HomeCardStyle._();

  static const radius = 20.0;
  static const borderRadius = BorderRadius.all(Radius.circular(radius));
  static const gap = 16.0;

  /// The colored hero card, dialogs and sheets.
  static const heroRadius = 28.0;
  static const heroBorderRadius = BorderRadius.all(Radius.circular(heroRadius));

  /// Buttons and boxes that sit inside a card.
  static const innerRadius = 14.0;
  static const innerBorderRadius = BorderRadius.all(
    Radius.circular(innerRadius),
  );

  static BoxDecoration decoration(ColorScheme scheme) => BoxDecoration(
    color: scheme.surface,
    borderRadius: borderRadius,
    border: Border.all(color: scheme.outline.withOpacity(0.55)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(
          scheme.brightness == Brightness.dark ? 0.12 : 0.045,
        ),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );

  /// A quiet box inside a card or sheet. [tone] marks it as selected or
  /// belonging to a category.
  static BoxDecoration inset(
    ColorScheme scheme, {
    Color? tone,
    double radius = innerRadius,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: tone == null
          ? scheme.onSurface.withOpacity(isDark ? 0.06 : 0.04)
          : tone.withOpacity(isDark ? 0.16 : 0.10),
      border: tone == null ? null : Border.all(color: tone.withOpacity(0.35)),
    );
  }

  static BoxDecoration sheet(ColorScheme scheme) => BoxDecoration(
    color: scheme.brightness == Brightness.dark
        ? Color.alphaBlend(Colors.white.withOpacity(0.02), scheme.background)
        : scheme.background,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(heroRadius)),
  );

  /// Primary buttons. Slightly deeper than the brand color so that white
  /// labels stay readable.
  static Color action(ColorScheme scheme) =>
      Color.alphaBlend(Colors.black.withOpacity(0.12), scheme.primary);

  static LinearGradient heroGradient(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          scheme.primary.withOpacity(isDark ? 0.1 : 0.06),
          scheme.surface,
        ),
        Color.alphaBlend(
          scheme.primary.withOpacity(isDark ? 0.025 : 0.012),
          scheme.surface,
        ),
      ],
    );
  }

  static Color brandForeground(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
          ? Color.lerp(scheme.primary, scheme.onSurface, 0.3)!
          : scheme.primary;

  static Color secondaryForeground(ColorScheme scheme) =>
      Color.lerp(scheme.onSurfaceVariant, scheme.onSurface, 0.22)!;
}
