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

  final selectedThemeId = palettes.first.id.obs;
  final themeMode = ThemeMode.system.obs;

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
    }

    final savedMode = prefs.getString(_themeModeKey);
    themeMode.value = _parseThemeMode(savedMode);
  }

  ThemeData buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: selectedPalette.seed,
      brightness: brightness,
    );
    final textTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: const AppBarTheme(surfaceTintColor: Colors.transparent),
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
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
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
