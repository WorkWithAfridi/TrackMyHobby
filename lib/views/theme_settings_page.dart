import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';
import '../widgets/journal.dart';

class ThemeSettingsPage extends GetView<SettingsController> {
  const ThemeSettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Appearance')),
    body: Obx(
      () => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          DateMasthead(date: DateTime.now()),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {},
            child: const Text('A little time for what you love.'),
          ),
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: Wrap(
              spacing: 8,
              children: List.generate(
                7,
                (i) => Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == 3
                        ? Theme.of(context).colorScheme.secondary
                        : i < 3
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ),
          ),
          const Divider(),
          const Text('LIGHTING'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: ThemeMode.values
                .map(
                  (m) => ChoiceChip(
                    label: Text(m.name[0].toUpperCase() + m.name.substring(1)),
                    selected: controller.themeMode.value == m,
                    onSelected: (_) => controller.setThemeMode(m),
                  ),
                )
                .toList(),
          ),
          const Divider(),
          const Text('ACCENT'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SettingsController.palettes
                .map(
                  (p) => ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: p.seed, radius: 8),
                    label: Text(p.label),
                    selected: controller.selectedThemeId.value == p.id,
                    onSelected: (_) => controller.setThemeId(p.id),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    ),
  );
}
