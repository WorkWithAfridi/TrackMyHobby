import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import '../widgets/journal.dart';
import 'hobby_editor_page.dart';
import 'hobby_detail_page.dart';
import 'settings_page.dart';

class HomePage extends GetView<HobbyController> {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const JournalWordmark(),
      titleSpacing: 24,
      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
        ),
        IconButton.outlined(
          tooltip: 'Add hobby',
          icon: const Icon(Icons.add),
          onPressed: () => _showAddDialog(context),
        ),
        const SizedBox(width: 16),
      ],
    ),
    body: Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DateMasthead(date: DateTime.now()),
                  const SizedBox(height: 24),
                  Text(
                    '${controller.completedTodayCount} of ${controller.hobbyCount} hobbies today',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text('A little time for what you love.'),
                  const JournalHeading('Your hobbies'),
                  if (controller.summaries.isEmpty) ...[
                    const Text('Make room for something you enjoy.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _showAddDialog(context),
                      child: const Text('Create your first hobby'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            sliver: SliverReorderableList(
              itemCount: controller.summaries.length,
              onReorder: controller.reorderSummaries,
              onReorderStart: (_) => unawaited(_vibrateDragStart()),
              onReorderEnd: (_) => unawaited(_vibrateDrop()),
              itemBuilder: (context, index) {
                final summary = controller.summaries[index];
                final hobby = summary.hobby;
                final done = summary.completionKeys.contains(
                  AppDate.storageKey(DateTime.now()),
                );
                return Material(
                  key: ValueKey(hobby.id),
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    children: [
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        title: Text(
                          hobby.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        subtitle: Text(
                          [
                            if (hobby.description.isNotEmpty) hobby.description,
                            if (hobby.reminderEnabled &&
                                hobby.reminderHour != null)
                              'Reminder ${TimeOfDay(hour: hobby.reminderHour!, minute: hobby.reminderMinute!).format(context)}',
                          ].join(' · '),
                        ),
                        onTap: () async {
                          await controller.selectHobby(hobby.id);
                          if (!context.mounted) return;
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => HobbyDetailPage(
                                hobbyId: hobby.id,
                                hobbyName: hobby.name,
                                hobbyDescription: hobby.description,
                                reminderEnabled: hobby.reminderEnabled,
                                reminderHour: hobby.reminderHour,
                                reminderMinute: hobby.reminderMinute,
                              ),
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              unawaited(_vibrateDragStart());
                              controller.toggleDayForHobby(
                                hobby.id,
                                DateTime.now(),
                              );
                            },
                            icon: Icon(
                              done ? Icons.check_circle : Icons.circle_outlined,
                            ),
                            label: Text(done ? 'Done' : 'Mark done'),
                          ),
                          const Spacer(),
                          PopupMenuButton<String>(
                            tooltip: 'Move hobby',
                            onSelected: (value) => controller.reorderSummaries(
                              index,
                              value == 'up' ? index - 1 : index + 2,
                            ),
                            itemBuilder: (_) => [
                              if (index > 0)
                                const PopupMenuItem(
                                  value: 'up',
                                  child: Text('Move up'),
                                ),
                              if (index < controller.summaries.length - 1)
                                const PopupMenuItem(
                                  value: 'down',
                                  child: Text('Move down'),
                                ),
                            ],
                          ),
                          ReorderableDragStartListener(
                            index: index,
                            child: const SizedBox(
                              width: 48,
                              height: 48,
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      );
    }),
  );
  Future<void> _showAddDialog(BuildContext context) async {
    final result = await Navigator.of(context).push<HobbyEditorResult>(
      MaterialPageRoute(
        builder: (_) => const HobbyEditorPage(
          title: 'Create hobby',
          submitLabel: 'Create',
          initialName: '',
          initialDescription: '',
          initialReminderEnabled: false,
          initialReminderHour: null,
          initialReminderMinute: null,
        ),
      ),
    );

    if (result != null) {
      if (result.action == HobbyEditorAction.delete) {
        return;
      }
      await controller.addHobby(
        name: result.name,
        description: result.description,
        reminderEnabled: result.reminderEnabled,
        reminderHour: result.reminderHour,
        reminderMinute: result.reminderMinute,
      );
    }
  }

  Future<void> _vibrateDragStart() async {
    if (await Vibration.hasCustomVibrationsSupport()) {
      await Vibration.vibrate(duration: 35, amplitude: 180);
      return;
    }
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 35);
    }
  }

  Future<void> _vibrateDrop() async {
    if (await Vibration.hasCustomVibrationsSupport()) {
      await Vibration.vibrate(
        pattern: [0, 24, 32, 46],
        intensities: [140, 220],
      );
      return;
    }
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 55);
    }
  }
}
