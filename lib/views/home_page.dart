import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import '../utils/hobby_stats.dart';
import '../utils/milestones.dart';
import '../widgets/motion.dart';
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
      final theme = Theme.of(context);
      final active = controller.activeSummaries;
      final paused = controller.pausedSummaries;
      final today = DateTime.now();
      final todayKey = AppDate.storageKey(today);
      final doneToday = controller.completedTodayCount;
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideIn(child: DateMasthead(date: today)),
                  const SizedBox(height: 24),
                  Text(
                    active.isEmpty
                        ? 'A fresh page.'
                        : doneToday == active.length
                        ? 'All $doneToday done today. Lovely.'
                        : '$doneToday of ${active.length} hobbies today',
                    style: theme.textTheme.titleMedium,
                  ),
                  if (active.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: doneToday / active.length),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(Milestones.lineFor(today)),
                  const JournalHeading('Your hobbies'),
                  if (active.isEmpty) ...[
                    Text(
                      paused.isEmpty
                          ? 'Make room for something you enjoy.'
                          : 'Everything is paused. Resume one below, or start something new.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _showAddDialog(context),
                      child: const Text('Create a hobby'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverReorderableList(
              itemCount: active.length,
              onReorder: controller.reorderSummaries,
              onReorderStart: (_) => unawaited(_vibrateDragStart()),
              onReorderEnd: (_) => unawaited(_vibrateDrop()),
              itemBuilder: (context, index) {
                final summary = active[index];
                final hobby = summary.hobby;
                final keys = summary.completionKeys;
                final done = keys.contains(todayKey);
                final weekDone = HobbyStats.completionsInWeek(keys, today);
                final progress = hobby.isDaily
                    ? '$weekDone of 7 this week'
                    : weekDone >= hobby.weeklyGoal
                    ? 'Weekly goal met · $weekDone of ${hobby.weeklyGoal}'
                    : '$weekDone of ${hobby.weeklyGoal} this week';
                return Material(
                  key: ValueKey(hobby.id),
                  color: theme.scaffoldBackgroundColor,
                  child: FadeSlideIn(
                    index: index,
                    child: Column(
                      children: [
                        const Divider(height: 1),
                        InkWell(
                          onTap: () => _openDetail(context, summary),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                Builder(
                                  builder: (buttonContext) => CheckCircleButton(
                                    done: done,
                                    label: hobby.name,
                                    onPressed: () =>
                                        _toggleToday(buttonContext, summary),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hobby.name,
                                        style: theme.textTheme.titleLarge,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      WeekStrip(
                                        completionKeys: keys,
                                        today: today,
                                        dotSize: 12,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        [
                                          progress,
                                          if (hobby.reminderEnabled &&
                                              hobby.reminderHour != null)
                                            TimeOfDay(
                                              hour: hobby.reminderHour!,
                                              minute: hobby.reminderMinute ?? 0,
                                            ).format(context),
                                        ].join(' · '),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Options for ${hobby.name}',
                                  onSelected: (value) {
                                    if (value == 'pause') {
                                      controller.setPaused(hobby.id, true);
                                    } else {
                                      controller.reorderSummaries(
                                        index,
                                        value == 'up' ? index - 1 : index + 2,
                                      );
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    if (index > 0)
                                      const PopupMenuItem(
                                        value: 'up',
                                        child: Text('Move up'),
                                      ),
                                    if (index < active.length - 1)
                                      const PopupMenuItem(
                                        value: 'down',
                                        child: Text('Move down'),
                                      ),
                                    const PopupMenuItem(
                                      value: 'pause',
                                      child: Text('Pause hobby'),
                                    ),
                                  ],
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const SizedBox(
                                    width: 40,
                                    height: 48,
                                    child: Icon(Icons.drag_handle),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (paused.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Theme(
                  data: theme.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      'Paused · ${paused.length}',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: const Text('Resting, with history kept.'),
                    children: [
                      for (final summary in paused)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(summary.hobby.name),
                          subtitle: Text(
                            '${summary.insight.totalCompletions} sessions logged',
                          ),
                          onTap: () => _openDetail(context, summary),
                          trailing: TextButton(
                            onPressed: () =>
                                controller.setPaused(summary.hobby.id, false),
                            child: const Text('Resume'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      );
    }),
  );

  /// Logs or un-logs today, then celebrates milestones and a fully done day.
  Future<void> _toggleToday(
    BuildContext buttonContext,
    HobbySummary summary,
  ) async {
    final hobby = summary.hobby;
    final before = summary.completionKeys;
    final wasAllDone = controller.completedTodayCount == controller.hobbyCount;
    unawaited(_vibrateDragStart());
    await controller.toggleDayForHobby(hobby.id, DateTime.now());
    if (!buttonContext.mounted) return;
    final after = controller.summaryFor(hobby.id)?.completionKeys ?? before;
    final milestone = Milestones.afterLogging(
      hobby: hobby,
      before: before,
      after: after,
    );
    final allDone =
        !wasAllDone &&
        controller.hobbyCount > 1 &&
        controller.completedTodayCount == controller.hobbyCount;
    if (milestone == null && !allDone) return;
    CelebrationBurst.fromWidget(buttonContext, spread: allDone ? 180 : 120);
    unawaited(_vibrateDrop());
    ScaffoldMessenger.of(buttonContext)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            milestone?.message ??
                'Everything done today. Time to enjoy the rest of it.',
          ),
        ),
      );
  }

  Future<void> _openDetail(BuildContext context, HobbySummary summary) async {
    final hobby = summary.hobby;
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
  }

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
        weeklyGoal: result.weeklyGoal,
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
