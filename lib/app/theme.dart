import 'package:flutter/material.dart';

abstract final class MomentumColors {
  static const seed = Color(0xFF3F46B5);
  static const successLight = Color(0xFF19764A);
  static const successDark = Color(0xFF79D9A6);
  static const warningLight = Color(0xFF8A5A00);
  static const warningDark = Color(0xFFF4BF67);
}

ThemeData momentumTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: MomentumColors.seed,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFBEC2FF) : MomentumColors.seed,
        onPrimary: dark ? const Color(0xFF171E78) : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF30388F)
            : const Color(0xFFE1E2FF),
        onPrimaryContainer: dark
            ? const Color(0xFFE1E2FF)
            : const Color(0xFF151B6B),
        secondary: dark ? const Color(0xFF56DBC1) : const Color(0xFF006B5E),
        surface: dark ? const Color(0xFF121318) : const Color(0xFFFCF9FF),
        surfaceContainer: dark
            ? const Color(0xFF24242B)
            : const Color(0xFFF1EFF5),
      );

  final textTheme = Typography.material2021(
    platform: TargetPlatform.android,
  ).black.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme.copyWith(
      displaySmall: textTheme.displaySmall?.copyWith(
        fontSize: 32,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: textTheme.headlineMedium?.copyWith(
        fontSize: 24,
        height: 1.33,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(
        fontSize: 18,
        height: 1.33,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      labelLarge: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
