import 'package:flutter/material.dart';

/// Design tokens from `design.md`, exposed as Flutter constants + a [ThemeData].
///
/// Horizon is a calm, cosmic, dark product. Depth comes from light, blur and
/// opacity — not heavy borders or shadows.
abstract final class HorizonColors {
  // Background
  static const bgPrimary = Color(0xFF060814);
  static const bgSecondary = Color(0xFF0B1022);
  static const surface = Color(0xFF11172B);
  static const elevated = Color(0xFF171F38);
  static const overlay = Color(0x0DFFFFFF); // white 5%

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xB8FFFFFF); // 72%
  static const textTertiary = Color(0x73FFFFFF); // 45%
  static const textDisabled = Color(0x3DFFFFFF); // 24%

  // Accents
  static const warmCore = Color(0xFFFFD56B);
  static const gold = Color(0xFFFFBE3D);
  static const orange = Color(0xFFFF9642);
  static const pink = Color(0xFFFF76A6);
  static const nebulaBlue = Color(0xFF6C8DFF);
  static const nebulaPurple = Color(0xFF8D6BFF);
  static const nebulaCyan = Color(0xFF6FDFFF);
  static const memoryGreen = Color(0xFF7BE4AE);

  // Semantic
  static const success = Color(0xFF72D38A);
  static const warning = Color(0xFFFFC857);
  static const danger = Color(0xFFFF7A7A);
  static const info = Color(0xFF6AAEFF);

  // Borders
  static const border = Color(0x14FFFFFF); // 8%
  static const borderStrong = Color(0x29FFFFFF); // 16%
}

/// Border radius tokens.
abstract final class HorizonRadii {
  static const button = 20.0;
  static const card = 24.0;
  static const modal = 32.0;
  static const input = 18.0;
  static const chip = 999.0;
}

/// Motion duration tokens.
abstract final class HorizonMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 600);
}

/// Spacing scale (8pt base).
abstract final class Gap {
  static const xs = SizedBox(height: 4, width: 4);
  static const sm = SizedBox(height: 8, width: 8);
  static const md = SizedBox(height: 16, width: 16);
  static const lg = SizedBox(height: 24, width: 24);
  static const xl = SizedBox(height: 40, width: 40);
}

ThemeData buildHorizonTheme() {
  final base = ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: HorizonColors.bgPrimary,
    colorScheme: base.colorScheme.copyWith(
      brightness: Brightness.dark,
      primary: HorizonColors.warmCore,
      secondary: HorizonColors.nebulaBlue,
      surface: HorizonColors.surface,
      onSurface: HorizonColors.textPrimary,
    ),
    textTheme: base.textTheme
        .apply(
          bodyColor: HorizonColors.textPrimary,
          displayColor: HorizonColors.textPrimary,
          fontFamily: 'Inter',
        )
        .copyWith(
          displayLarge: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, height: 1.1),
          headlineLarge: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, height: 1.2),
          headlineMedium: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, height: 1.3),
          headlineSmall: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3),
          titleLarge: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4),
          bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.6),
          bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6),
          labelSmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.5),
        ),
  );
}
