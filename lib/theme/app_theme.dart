import 'package:flutter/material.dart';

import 'home_card_style.dart';

/// Light and dark themes, tuned so that stock Material widgets match Home.
class AppTheme {
  const AppTheme._();

  static const _primary = Color(0xFF8B5CF6);
  static const _accent = Color(0xFFF43F8C);
  static const _tertiary = Color(0xFF22D3EE);

  static const darkBackground = Color(0xFF090C16);
  static const lightBackground = Color(0xFFF3F0FA);

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: _primary,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF5B35C8),
    onPrimaryContainer: Color(0xFFEDE4FF),
    secondary: _accent,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF5A203C),
    onSecondaryContainer: Color(0xFFFFDCEB),
    tertiary: _tertiary,
    onTertiary: Color(0xFF032B33),
    tertiaryContainer: Color(0xFF124651),
    onTertiaryContainer: Color(0xFFC4F3FF),
    background: darkBackground,
    onBackground: Color(0xFFF4F6FF),
    surface: Color(0xFF111624),
    onSurface: Color(0xFFF4F6FF),
    surfaceVariant: Color(0xFF1A2233),
    onSurfaceVariant: Color(0xFFA2ACCB),
    outline: Color(0xFF2B3450),
    shadow: Colors.black,
    error: Color(0xFFFF5D73),
    onError: Colors.white,
  );

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _primary,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE8DEFF),
    onPrimaryContainer: Color(0xFF17192A),
    secondary: _accent,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFFFD9EA),
    onSecondaryContainer: Color(0xFF17192A),
    tertiary: _tertiary,
    onTertiary: Color(0xFF07303A),
    tertiaryContainer: Color(0xFFCFF5FF),
    onTertiaryContainer: Color(0xFF07303A),
    background: lightBackground,
    onBackground: Color(0xFF17192A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF17192A),
    surfaceVariant: Color(0xFFEDE9F8),
    onSurfaceVariant: Color(0xFF5F6684),
    outline: Color(0xFFD6D8E8),
    shadow: Colors.black12,
    error: Color(0xFFDC2626),
    onError: Colors.white,
  );

  static final light = _build(_lightScheme);
  static final dark = _build(_darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final card = scheme.surfaceVariant;
    final divider = scheme.outline;
    const buttonShape = RoundedRectangleBorder(
      borderRadius: HomeCardStyle.innerBorderRadius,
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
    const buttonText = TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.background,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.background,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: isDark ? card : scheme.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: HomeCardStyle.borderRadius,
        ),
      ),
      textTheme: ThemeData(brightness: scheme.brightness).textTheme
          .copyWith(
            titleLarge: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            titleMedium: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            bodyMedium: const TextStyle(fontSize: 14, height: 1.35),
          )
          .apply(fontFamily: 'PlusJakartaSans'),
      dividerTheme: DividerThemeData(color: divider),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card.withOpacity(isDark ? 0.88 : 0.6),
        border: inputBorder(divider.withOpacity(isDark ? 0.7 : 1)),
        enabledBorder: inputBorder(divider.withOpacity(isDark ? 0.75 : 0.8)),
        focusedBorder: inputBorder(_primary, 1.2),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HomeCardStyle.action(scheme),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HomeCardStyle.action(scheme),
          foregroundColor: Colors.white,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: divider),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HomeCardStyle.brandForeground(scheme),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: _primary,
        backgroundColor: isDark ? card : card.withOpacity(0.75),
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        shape: StadiumBorder(side: BorderSide(color: divider.withOpacity(0.7))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: HomeCardStyle.heroBorderRadius,
        ),
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          height: 1.25,
          color: scheme.onSurface,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 14,
          height: 1.45,
          color: HomeCardStyle.secondaryForeground(scheme),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(HomeCardStyle.heroRadius),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? card : scheme.surface,
        contentTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: scheme.onSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: HomeCardStyle.innerBorderRadius,
          side: BorderSide(color: divider.withOpacity(isDark ? 0.9 : 0.8)),
        ),
      ),
    );
  }
}
