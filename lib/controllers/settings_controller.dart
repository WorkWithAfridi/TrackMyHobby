import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePalette {
  const ThemePalette({
    required this.id,
    required this.label,
    required this.seed,
  });

  final String id;
  final String label;
  final Color seed;
}

class SettingsController extends GetxController {
  static const _themeIdKey = 'theme_id';
  static const _themeModeKey = 'theme_mode';
  static const _defaultThemeId = 'slate';
  static const _defaultThemeMode = ThemeMode.system;

  static const palettes = <ThemePalette>[
    ThemePalette(id: 'emerald', label: 'Emerald', seed: Color(0xFF0B6E4F)),
    ThemePalette(id: 'ocean', label: 'Ocean', seed: Color(0xFF006D77)),
    ThemePalette(id: 'royal', label: 'Royal Blue', seed: Color(0xFF1D4ED8)),
    ThemePalette(id: 'indigo', label: 'Indigo', seed: Color(0xFF4F46E5)),
    ThemePalette(id: 'sunset', label: 'Sunset', seed: Color(0xFFD97706)),
    ThemePalette(id: 'rose', label: 'Rose', seed: Color(0xFFE11D48)),
    ThemePalette(id: 'berry', label: 'Berry', seed: Color(0xFF9D174D)),
    ThemePalette(id: 'teal', label: 'Teal', seed: Color(0xFF0F766E)),
    ThemePalette(id: 'forest', label: 'Forest', seed: Color(0xFF2E7D32)),
    ThemePalette(id: 'slate', label: 'Slate', seed: Color(0xFF334155)),
    ThemePalette(id: 'amber', label: 'Amber', seed: Color(0xFFB45309)),
  ];

  final selectedThemeId = _defaultThemeId.obs;
  final themeMode = _defaultThemeMode.obs;

  ThemePalette get selectedPalette {
    return palettes.firstWhere(
      (palette) => palette.id == selectedThemeId.value,
      orElse: () => palettes.first,
    );
  }

  String get themeModeLabel {
    switch (themeMode.value) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final savedThemeId = prefs.getString(_themeIdKey);
    if (savedThemeId != null && palettes.any((p) => p.id == savedThemeId)) {
      selectedThemeId.value = savedThemeId;
    } else {
      selectedThemeId.value = _defaultThemeId;
    }

    final savedMode = prefs.getString(_themeModeKey);
    themeMode.value = _parseThemeMode(savedMode);
  }

  ThemeData buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: selectedPalette.seed,
      brightness: brightness,
    );
    final isDark = brightness == Brightness.dark;
    final baseTextTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    ).textTheme;
    final bodyTextTheme = GoogleFonts.manropeTextTheme(
      baseTextTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    final headingTextTheme = GoogleFonts.outfitTextTheme(
      baseTextTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    final textTheme = bodyTextTheme.copyWith(
      displayLarge: headingTextTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      displayMedium: headingTextTheme.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
      ),
      displaySmall: headingTextTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
      ),
      headlineLarge: headingTextTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
      ),
      headlineMedium: headingTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineSmall: headingTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      titleLarge: headingTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      titleMedium: headingTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleSmall: headingTextTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge?.copyWith(
        height: 1.45,
        letterSpacing: 0,
      ),
      bodyMedium: bodyTextTheme.bodyMedium?.copyWith(height: 1.45),
      bodySmall: bodyTextTheme.bodySmall?.copyWith(height: 1.4),
      labelLarge: bodyTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelMedium: bodyTextTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF081318)
          : const Color(0xFFF6F7F3),
      appBarTheme: AppBarTheme(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark
            ? scheme.surfaceContainerLow
            : Colors.white.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? scheme.surfaceContainer
            : Colors.white.withValues(alpha: 0.98),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        foregroundColor: scheme.onPrimary,
        backgroundColor: scheme.primary,
        extendedTextStyle: textTheme.titleSmall?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.6)
            : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 14),
      ),
    );
  }

  Future<void> setThemeId(String themeId) async {
    if (themeId == selectedThemeId.value) return;

    selectedThemeId.value = themeId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeIdKey, themeId);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == themeMode.value) return;

    themeMode.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _themeModeToStorage(mode));
  }

  ThemeMode _parseThemeMode(String? mode) {
    switch (mode) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return _defaultThemeMode;
    }
  }

  String _themeModeToStorage(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
