import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../controllers/settings_controller.dart';
import 'theme_settings_page.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hobbyController = Get.find<HobbyController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Obx(() {
        final theme = Theme.of(context);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _HeroCard(
              title: 'Preferences',
              subtitle: 'Personalize look and behavior for your device.',
            ),
            const SizedBox(height: 14),
            Text('General', style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Theme & appearance'),
                subtitle: Text(
                  '${controller.selectedPalette.label} • ${controller.themeModeLabel}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ThemeSettingsPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text('Data', style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: const Text('Reset all data'),
                subtitle: const Text(
                  'Delete all hobbies and activity logs stored on this device.',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => _confirmResetData(context, hobbyController),
                  child: const Text('Reset'),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _confirmResetData(
    BuildContext context,
    HobbyController hobbyController,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset all data?'),
          content: const Text(
            'This will permanently remove every hobby and all completion history from local storage.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset all'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await hobbyController.resetAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local hobby data has been reset.')),
      );
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradientEnd =
        Color.lerp(
          theme.colorScheme.primary,
          theme.colorScheme.tertiary,
          0.45,
        ) ??
        theme.colorScheme.primary;
    final gradientMid = Color.lerp(
      theme.colorScheme.primary,
      gradientEnd,
      0.5,
    )!;
    final foreground =
        ThemeData.estimateBrightnessForColor(gradientMid) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, gradientEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
