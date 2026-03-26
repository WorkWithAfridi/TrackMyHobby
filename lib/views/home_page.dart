import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

import '../controllers/hobby_controller.dart';
import '../models/hobby_insight.dart';
import '../utils/app_date.dart';
import 'hobby_editor_page.dart';
import 'hobby_detail_page.dart';
import 'log_entry_editor_page.dart';
import 'settings_page.dart';

class HomePage extends GetView<HobbyController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track My Hobby'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.scaffoldBackgroundColor,
                Color.lerp(
                  theme.scaffoldBackgroundColor,
                  theme.colorScheme.primary,
                  0.05,
                )!,
                theme.scaffoldBackgroundColor,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _TopStatusChip(
                            icon: Icons.wb_sunny_outlined,
                            label: _dayPhaseLabel(),
                          ),
                          _TopStatusChip(
                            icon: Icons.auto_graph_rounded,
                            label:
                                '${controller.completedTodayCount}/${controller.hobbyCount} done today',
                          ),
                          _TopStatusChip(
                            icon: Icons.notifications_active_outlined,
                            label:
                                '${controller.summaries.where((s) => s.hobby.reminderEnabled).length} reminders active',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _headlineForToday(),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _subheadlineForToday(),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _DashboardCard(controller: controller)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Hobbies',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${controller.hobbyCount} active spaces for your routines',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${controller.completedTodayCount} done today',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.summaries.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                  sliver: SliverReorderableList(
                    itemCount: controller.summaries.length,
                    onReorderStart: (_) => unawaited(_vibrateDragStart()),
                    onReorderEnd: (_) => unawaited(_vibrateDrop()),
                    onReorder: controller.reorderSummaries,
                    proxyDecorator: (child, index, animation) => child,
                    itemBuilder: (context, index) {
                      final summary = controller.summaries[index];
                      final insight = summary.insight;
                      final last30 = controller.completionsInLastDays(
                        summary.completionKeys,
                        30,
                      );
                      final doneToday = summary.completionKeys.contains(
                        AppDate.storageKey(DateTime.now()),
                      );
                      final todayNote = summary.noteForDate(DateTime.now());

                      return Padding(
                        key: ValueKey(summary.hobby.id),
                        padding: EdgeInsets.only(
                          bottom: index == controller.summaries.length - 1
                              ? 0
                              : 14,
                        ),
                        child: ReorderableDelayedDragStartListener(
                          index: index,
                          child: _HobbyCard(
                            summary: summary,
                            insight: insight,
                            last30: last30,
                            doneToday: doneToday,
                            todayNote: todayNote,
                            onToggleToday: () => _handleDashboardLogTap(
                              context,
                              summary: summary,
                              date: DateTime.now(),
                            ),
                            onTap: () async {
                              await controller.selectHobby(summary.hobby.id);
                              if (!context.mounted) return;
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => HobbyDetailPage(
                                    hobbyId: summary.hobby.id,
                                    hobbyName: summary.hobby.name,
                                    hobbyDescription: summary.hobby.description,
                                    reminderEnabled:
                                        summary.hobby.reminderEnabled,
                                    reminderHour: summary.hobby.reminderHour,
                                    reminderMinute:
                                        summary.hobby.reminderMinute,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Hobby'),
      ),
    );
  }

  String _headlineForToday() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Start your day with a small win.';
    if (hour < 18) return 'Keep today moving forward.';
    return 'Close the day with progress.';
  }

  String _dayPhaseLabel() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning focus';
    if (hour < 18) return 'Afternoon rhythm';
    return 'Evening reset';
  }

  String _subheadlineForToday() {
    final hobbyCount = controller.hobbyCount;
    final completed = controller.completedTodayCount;

    if (hobbyCount == 0) {
      return 'Create a few spaces for the parts of life you want to keep returning to, then let the dashboard make consistency visible.';
    }
    if (completed == 0) {
      return 'Nothing is done yet today, which means the next check-in creates the first spark of momentum.';
    }
    if (completed == hobbyCount) {
      return 'Everything is marked for today. Your system is quiet, clear, and fully on track.';
    }
    return 'Tiny daily check-ins compound into momentum. You are already in motion, and the rest is just follow-through.';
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
      );
    }
  }

  Future<void> _handleDashboardLogTap(
    BuildContext context, {
    required HobbySummary summary,
    required DateTime date,
  }) async {
    final result = await showLogEntryEditorPage(
      context: context,
      hobbyName: summary.hobby.name,
      date: date,
      currentlyCompleted: summary.completionKeys.contains(
        AppDate.storageKey(date),
      ),
      initialNote: summary.noteForDate(date),
    );
    if (result == null) return;

    await controller.saveDayLog(
      hobbyId: summary.hobby.id,
      date: date,
      completed: result.action == LogEntryEditorAction.saveCompleted,
      note: result.note,
    );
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
      await Vibration.vibrate(pattern: [0, 24, 32, 46], intensities: [140, 220]);
      return;
    }
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 55);
    }
  }
}

class _HobbyCard extends StatelessWidget {
  const _HobbyCard({
    required this.summary,
    required this.insight,
    required this.last30,
    required this.doneToday,
    required this.todayNote,
    required this.onToggleToday,
    required this.onTap,
  });

  final HobbySummary summary;
  final HobbyInsight insight;
  final int last30;
  final bool doneToday;
  final String todayNote;
  final VoidCallback onToggleToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = doneToday
        ? theme.colorScheme.primary
        : theme.colorScheme.secondary;
    final innerSurface = Color.lerp(theme.colorScheme.surface, accent, 0.08)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: [innerSurface, theme.colorScheme.surfaceContainerLow],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 26,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: accent.withValues(alpha: 0.12),
                            ),
                            child: Text(
                              doneToday ? 'On track today' : 'Ready for today',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            summary.hobby.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (summary.hobby.reminderEnabled) ...[
                            const SizedBox(height: 8),
                            _ReminderStatusChip(
                              label:
                                  summary.hobby.reminderHour != null &&
                                      summary.hobby.reminderMinute != null
                                  ? 'Reminder ${summary.hobby.reminderHour!.toString().padLeft(2, '0')}:${summary.hobby.reminderMinute!.toString().padLeft(2, '0')}'
                                  : 'Reminder enabled',
                            ),
                          ],
                          if (summary.hobby.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              summary.hobby.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ],
                          if (doneToday && todayNote.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _ReflectionPreviewChip(note: todayNote),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _TodayBadge(
                      doneToday: doneToday,
                      onTap: onToggleToday,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _MetricChip(
                      icon: Icons.local_fire_department_outlined,
                      label: 'Current',
                      value: '${insight.currentStreak}d',
                    ),
                    const SizedBox(width: 8),
                    _MetricChip(
                      icon: Icons.workspace_premium_outlined,
                      label: 'Best',
                      value: '${insight.longestStreak}d',
                    ),
                    const SizedBox(width: 8),
                    _MetricChip(
                      icon: Icons.check_circle_outline,
                      label: 'Total',
                      value: '${insight.totalCompletions}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'Last 30 days',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$last30 / 30',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: math.min(last30 / 30, 1),
                    minHeight: 10,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
                const SizedBox(height: 14),
                _MiniMonthHeatmap(completionKeys: summary.completionKeys),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderStatusChip extends StatelessWidget {
  const _ReminderStatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_active_outlined,
            size: 16,
            color: theme.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onTertiaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReflectionPreviewChip extends StatelessWidget {
  const _ReflectionPreviewChip({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.72),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: 18,
            color: theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.controller});

  final HobbyController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = controller.todayCompletionRate;
    final percent = (rate * 100).round();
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.22),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: foreground.withValues(alpha: 0.12),
                ),
                child: Text(
                  'Daily Focus',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Today\'s Momentum',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _dashboardLeadLine(),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: foreground.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: foreground.withValues(alpha: 0.1),
                  border: Border.all(color: foreground.withValues(alpha: 0.12)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(_dashboardFocusIcon(), size: 20, color: foreground),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _dashboardFocusTitle(),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _dashboardFocusBody(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: foreground.withValues(alpha: 0.88),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: rate,
                  minHeight: 10,
                  backgroundColor: foreground.withValues(alpha: 0.22),
                  valueColor: AlwaysStoppedAnimation<Color>(foreground),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _DashboardPill(
                    label: 'Completion',
                    value: '$percent%',
                    icon: Icons.pie_chart_outline,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'Active streaks',
                    value: '${controller.activeStreakCount}',
                    icon: Icons.local_fire_department_outlined,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'Best streak',
                    value: '${controller.strongestCurrentStreak}d',
                    icon: Icons.bolt_outlined,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'All-time logs',
                    value: '${controller.totalCompletionsAcrossHobbies}',
                    icon: Icons.bar_chart_outlined,
                    foreground: foreground,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dashboardLeadLine() {
    return '${controller.completedTodayCount}/${controller.hobbyCount} hobbies done today';
  }

  String _dashboardFocusTitle() {
    if (controller.hobbyCount == 0) {
      return 'Your dashboard starts with one hobby.';
    }
    if (controller.completedTodayCount == 0) {
      return 'Pick the easiest win first.';
    }
    if (controller.completedTodayCount == controller.hobbyCount) {
      return 'You are fully complete for today.';
    }
    return 'Momentum is already building.';
  }

  String _dashboardFocusBody() {
    if (controller.hobbyCount == 0) {
      return 'Create a hobby space, add a reminder if you want one, and let the app turn consistency into something you can see.';
    }
    if (controller.completedTodayCount == 0) {
      return 'One quick check-in is enough to change the tone of the whole dashboard.';
    }
    if (controller.completedTodayCount == controller.hobbyCount) {
      return 'Everything is marked, reminders can stay quiet, and tomorrow has a clean runway.';
    }
    return 'A few things are already done. Keep the chain moving while the day is still open.';
  }

  IconData _dashboardFocusIcon() {
    if (controller.hobbyCount == 0) return Icons.add_task_outlined;
    if (controller.completedTodayCount == 0) return Icons.flag_outlined;
    if (controller.completedTodayCount == controller.hobbyCount) {
      return Icons.verified_outlined;
    }
    return Icons.trending_up_rounded;
  }
}

class _TopStatusChip extends StatelessWidget {
  const _TopStatusChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: theme.colorScheme.surface.withValues(alpha: 0.9),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardPill extends StatelessWidget {
  const _DashboardPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.foreground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: foreground.withValues(alpha: 0.13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: theme.colorScheme.surface.withValues(alpha: 0.9),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$label $value',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMonthHeatmap extends StatelessWidget {
  const _MiniMonthHeatmap({required this.completionKeys});

  final Set<String> completionKeys;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    const rowCount = 2;
    final columnCount = (daysInMonth / rowCount).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This month',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          primary: false,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            childAspectRatio: 1,
          ),
          itemCount: daysInMonth,
          itemBuilder: (context, index) {
            final day = index + 1;
            final date = DateTime(now.year, now.month, day);
            final done = completionKeys.contains(AppDate.storageKey(date));
            final isToday = AppDate.storageKey(date) == AppDate.storageKey(now);
            final isFuture = day > now.day;

            return Tooltip(
              message:
                  '${now.month}/$day ${done ? 'completed' : 'not completed'}',
              child: Container(
                decoration: BoxDecoration(
                  color: isFuture
                      ? theme.colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        )
                      : done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                  border: isToday
                      ? Border.all(
                          color: theme.colorScheme.tertiary,
                          width: 0.8,
                        )
                      : null,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TodayBadge extends StatelessWidget {
  const _TodayBadge({required this.doneToday, required this.onTap});

  final bool doneToday;
  final VoidCallback onTap;

  Future<void> _vibrateToggle() async {
    if (await Vibration.hasCustomVibrationsSupport()) {
      await Vibration.vibrate(duration: 32, amplitude: 180);
      return;
    }
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 32);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          unawaited(_vibrateToggle());
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: doneToday
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
          ),
          child: Text(
            doneToday ? 'Done today' : 'Not done',
            style: theme.textTheme.labelMedium?.copyWith(
              color: doneToday
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.98),
                theme.colorScheme.surfaceContainerLow,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.tertiary,
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.auto_graph_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Create your first hobby space',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Pick something meaningful, log one small action today, and let the app make consistency visible.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
