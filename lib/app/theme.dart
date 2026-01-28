import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'settings_controller.dart';

class AppTheme {
  static Color _seedFor(String key) {
    switch (key) {
      case 'navy_teal':
        return const Color(0xFF0A2140); // corporate navy
      case 'green_gold':
        return const Color(0xFF0B3D2E); // Pakistan-ish green
      case 'slate_blue':
        return const Color(0xFF2C3E50); // neutral slate
      default:
        return const Color(0xFF0A2140);
    }
  }

  static ThemeData light(SettingsController settings) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedFor(settings.paletteKey),
      brightness: Brightness.light,
    ).copyWith(
      tertiary: const Color(0xFF12AA98), // teal accent
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: settings.compactDensity ? VisualDensity.compact : VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w800),
        titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w700),
        titleSmall: GoogleFonts.inter(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withOpacity(0.55),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        hintStyle: GoogleFonts.inter(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  static ThemeData dark(SettingsController settings) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedFor(settings.paletteKey),
      brightness: Brightness.dark,
    ).copyWith(
      tertiary: const Color(0xFF12AA98),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: settings.compactDensity ? VisualDensity.compact : VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w800),
        titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w700),
        titleSmall: GoogleFonts.inter(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withOpacity(0.35),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        hintStyle: GoogleFonts.inter(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}
