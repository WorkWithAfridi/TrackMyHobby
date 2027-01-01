import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackmyhobby/controllers/settings_controller.dart';
import 'package:trackmyhobby/services/widget_service.dart';

void main() {
  test('payload carries theme tokens, sorted keys and trims old history', () {
    final settings = SettingsController();
    final light = settings.buildTheme(Brightness.light).colorScheme;
    final dark = settings.buildTheme(Brightness.dark).colorScheme;
    final payload =
        jsonDecode(
              WidgetService.buildPayload(
                light: light,
                dark: dark,
                themeMode: ThemeMode.dark,
                now: DateTime(2026, 12, 30),
                hobbies: const [
                  WidgetHobby(
                    id: 7,
                    name: 'Guitar',
                    doneKeys: {'2026-12-29', '2020-01-01', '2026-12-01'},
                  ),
                ],
              ),
            )
            as Map<String, dynamic>;

    expect(payload['themeMode'], 'dark');
    final hobby = (payload['hobbies'] as List).single as Map<String, dynamic>;
    expect(hobby['id'], 7);
    expect(hobby['name'], 'Guitar');
    // Old completion dropped, the rest sorted.
    expect(hobby['done'], ['2026-12-01', '2026-12-29']);

    final lightColors = payload['colors']['light'] as Map<String, dynamic>;
    expect(lightColors['paper'], light.surface.toARGB32());
    expect(lightColors['ink'], light.primary.toARGB32());
    expect(lightColors['accent'], light.secondary.toARGB32());
    final darkColors = payload['colors']['dark'] as Map<String, dynamic>;
    expect(darkColors['paper'], dark.surface.toARGB32());
  });
}
