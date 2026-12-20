import 'package:flutter/material.dart';

/// TSIG brand palette — ink, rice paper, gold.
class TsigColors {
  static const ink = Color(0xFF15120E);
  static const inkSoft = Color(0xFF2A241C);
  static const paper = Color(0xFFF6F1E7);
  static const paperDeep = Color(0xFFEDE4D2);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFF3D98B);
  static const goldDeep = Color(0xFF8E6B14);
  static const cinnabar = Color(0xFFC2402A);
  static const jade = Color(0xFF3F6B5A);
}

ThemeData buildTsigTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: TsigColors.gold,
    brightness: brightness,
  ).copyWith(
    primary: isDark ? TsigColors.goldLight : TsigColors.ink,
    onPrimary: isDark ? TsigColors.ink : TsigColors.paper,
    secondary: TsigColors.gold,
    onSecondary: TsigColors.ink,
    secondaryContainer: isDark ? const Color(0xFF3B3220) : const Color(0xFFF0E4C2),
    onSecondaryContainer: isDark ? TsigColors.goldLight : TsigColors.ink,
    surface: isDark ? const Color(0xFF1A1713) : TsigColors.paper,
    onSurface: isDark ? TsigColors.paper : TsigColors.ink,
    surfaceContainerHighest: isDark ? const Color(0xFF2B251E) : TsigColors.paperDeep,
    error: TsigColors.cinnabar,
    outline: isDark ? const Color(0xFF6B5C3C) : const Color(0xFFB9A879),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? const Color(0xFF14110D) : TsigColors.paper,
    cardTheme: CardThemeData(
      color: isDark ? const Color(0xFF201C16) : const Color(0xFFFFFBF3),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: TsigColors.gold.withValues(alpha: isDark ? 0.22 : 0.28)),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF14110D) : TsigColors.paper,
      foregroundColor: isDark ? TsigColors.paper : TsigColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? const Color(0xFF1A1713) : const Color(0xFFFFFBF3),
      indicatorColor: TsigColors.gold.withValues(alpha: 0.24),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: isDark ? const Color(0xFF1A1713) : const Color(0xFFFFFBF3),
      indicatorColor: TsigColors.gold.withValues(alpha: 0.24),
      selectedLabelTextStyle: TextStyle(
        color: isDark ? TsigColors.goldLight : TsigColors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: isDark ? TsigColors.paper.withValues(alpha: 0.65) : TsigColors.ink.withValues(alpha: 0.65),
        fontSize: 12,
      ),
      selectedIconTheme: const IconThemeData(color: TsigColors.gold),
    ),
    dividerTheme: DividerThemeData(
      color: TsigColors.gold.withValues(alpha: 0.25),
      thickness: 1,
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: TsigColors.gold.withValues(alpha: 0.35)),
      backgroundColor: isDark ? const Color(0xFF2A241C) : TsigColors.paperDeep,
      labelStyle: TextStyle(
        color: isDark ? TsigColors.paper : TsigColors.ink,
        fontSize: 12,
      ),
    ),
    textTheme: Typography.material2021(platform: TargetPlatform.android).black.apply(
          bodyColor: isDark ? TsigColors.paper : TsigColors.ink,
          displayColor: isDark ? TsigColors.paper : TsigColors.ink,
        ),
  );
}

const TextStyle kSerifTitle = TextStyle(
  fontFamilyFallback: ['Noto Serif SC', 'Songti SC', 'SimSun', 'serif'],
  fontWeight: FontWeight.w800,
  letterSpacing: 0.5,
);
