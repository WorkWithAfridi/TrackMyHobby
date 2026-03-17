import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';

class ThemeSettingsPage extends GetView<SettingsController> {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theme & Appearance')),
      body: Obx(() {
        final selectedMode = controller.themeMode.value;
        final selectedId = controller.selectedThemeId.value;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _SectionTitle(
              title: 'Lighting',
              subtitle:
                  'Follow the device or choose the mood that fits your space.',
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<ThemeMode>(
                  selected: {selectedMode},
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  onSelectionChanged: (selection) {
                    controller.setThemeMode(selection.first);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SectionTitle(
              title: 'Color direction',
              subtitle:
                  'Pick from 11 curated palettes with a cleaner, richer tone system.',
            ),
            const SizedBox(height: 10),
            ...SettingsController.palettes.map((palette) {
              final selected = palette.id == selectedId;
              final darkPrimary = ColorScheme.fromSeed(
                seedColor: palette.seed,
                brightness: Brightness.dark,
              ).primary;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => controller.setThemeId(palette.id),
                  title: Text(palette.label),
                  subtitle: Row(
                    children: [
                      _ColorDot(color: palette.seed),
                      const SizedBox(width: 6),
                      _ColorDot(color: darkPrimary),
                      const SizedBox(width: 8),
                      Text(selected ? 'Active palette' : 'Tap to preview'),
                    ],
                  ),
                  trailing: Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
