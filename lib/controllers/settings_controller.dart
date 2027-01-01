import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/motion.dart';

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
  static const _defaultThemeId = 'paper';
  static const _defaultThemeMode = ThemeMode.system;

  static const palettes = <ThemePalette>[
    ThemePalette(id: 'paper', label: 'Paper Orange', seed: Color(0xFFF45B20)),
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
    final dark = brightness == Brightness.dark;
    final ink = Color(dark ? 0xFFF0EDE5 : 0xFF171715);
    final paper = Color(dark ? 0xFF191916 : 0xFFE9E6DD);
    final surface = Color(dark ? 0xFF242420 : 0xFFF3F0E8);
    final muted = Color(dark ? 0xFFB8B5AB : 0xFF66645D);
    final rule = Color(dark ? 0xFF41413A : 0xFFCCC9C0);
    final accent = selectedPalette.id == 'paper'
        ? Color(dark ? 0xFFFF7A47 : 0xFFF45B20)
        : dark
        ? ColorScheme.fromSeed(
            seedColor: selectedPalette.seed,
            brightness: brightness,
          ).secondary
        : selectedPalette.seed;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: ink,
          onPrimary: paper,
          secondary: accent,
          onSecondary: Colors.black,
          surface: paper,
          onSurface: ink,
          onSurfaceVariant: muted,
          surfaceContainerLow: surface,
          surfaceContainer: surface,
          surfaceContainerHigh: surface,
          surfaceContainerHighest: rule,
          outline: muted,
          outlineVariant: rule,
        );
    final base = ThemeData(brightness: brightness).textTheme;
    final text = base
        .apply(fontFamily: 'Journal', bodyColor: ink, displayColor: ink)
        .copyWith(
          headlineLarge: TextStyle(
            fontFamily: 'Journal',
            fontSize: 40,
            height: 1.05,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.5,
            color: ink,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Journal',
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: ink,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Journal',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Journal',
            fontSize: 16,
            height: 1.5,
            color: ink,
          ),
        );
    return ThemeData(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: JournalPageTransitionsBuilder(),
          TargetPlatform.iOS: JournalPageTransitionsBuilder(),
          TargetPlatform.windows: JournalPageTransitionsBuilder(),
          TargetPlatform.macOS: JournalPageTransitionsBuilder(),
          TargetPlatform.linux: JournalPageTransitionsBuilder(),
        },
      ),
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: paper,
      appBarTheme: AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 72,
        titleTextStyle: text.headlineMedium?.copyWith(
          fontSize: 27,
          height: 1.1,
          letterSpacing: -0.8,
        ),
      ),
      dividerTheme: DividerThemeData(color: rule, space: 32),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surface),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: paper,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: rule),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(vertical: 8),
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
