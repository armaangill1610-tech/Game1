import 'package:flutter/material.dart';

class PitchlineColors {
  static const bg = Color(0xFF0A121C);
  static const surface = Color(0xFF121E2D);
  static const surfaceAlt = Color(0xFF1A2A3D);
  static const border = Color(0xFF26384F);
  static const emerald = Color(0xFF1FE39A);
  static const emeraldDark = Color(0xFF0F9F6B);
  static const gold = Color(0xFFF6C244);
  static const cyan = Color(0xFF3CC8FF);
  static const danger = Color(0xFFFF5C72);
  static const textPrimary = Color(0xFFF2F6FA);
  static const textSecondary = Color(0xFF9EB0C4);
}

class PitchlineTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: PitchlineColors.emerald,
      secondary: PitchlineColors.gold,
      surface: PitchlineColors.surface,
      error: PitchlineColors.danger,
      onPrimary: Color(0xFF062116),
      onSecondary: Color(0xFF261C02),
      onSurface: PitchlineColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: PitchlineColors.bg,
      cardTheme: CardThemeData(
        color: PitchlineColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: PitchlineColors.border),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PitchlineColors.bg,
        foregroundColor: PitchlineColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PitchlineColors.surface,
        indicatorColor: PitchlineColors.emerald.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: PitchlineColors.emerald);
          }
          return const IconThemeData(color: PitchlineColors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? PitchlineColors.emerald
              : PitchlineColors.textSecondary;
          return TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: color,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PitchlineColors.emerald,
          foregroundColor: const Color(0xFF042217),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
