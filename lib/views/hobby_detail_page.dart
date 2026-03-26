import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

import '../controllers/hobby_controller.dart';
import '../models/hobby_log_entry.dart';
import '../utils/app_date.dart';
import '../widgets/year_month_heatmap.dart';
import 'hobby_editor_page.dart';
import 'log_entry_editor_page.dart';

class HobbyDetailPage extends StatefulWidget {
  const HobbyDetailPage({
    super.key,
    required this.hobbyId,
    required this.hobbyName,
    required this.hobbyDescription,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final int hobbyId;
  final String hobbyName;
  final String hobbyDescription;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;

  @override
  State<HobbyDetailPage> createState() => _HobbyDetailPageState();
}

class _HobbyDetailPageState extends State<HobbyDetailPage> {
  late String _hobbyName;
  late String _hobbyDescription;
  late bool _reminderEnabled;
  late int? _reminderHour;
  late int? _reminderMinute;
  late HobbyController _controller;

  @override
  void initState() {
    super.initState();
    _hobbyName = widget.hobbyName;
    _hobbyDescription = widget.hobbyDescription;
    _reminderEnabled = widget.reminderEnabled;
    _reminderHour = widget.reminderHour;
    _reminderMinute = widget.reminderMinute;
    _controller = Get.find<HobbyController>();
  }

  @override
  Widget build(BuildContext context) {
    final today = AppDate.dateOnly(DateTime.now());
    final currentYear = today.year;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_hobbyName),
        actions: [
          IconButton(
            tooltip: 'Edit hobby',
            onPressed: _showEditDialog,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: Obx(() {
        final insight = _controller.selectedInsight.value;
        final selectedEntries = Map<String, HobbyLogEntry>.from(
          _controller.selectedLogEntries,
        );
        final selectedKeys = selectedEntries.keys.toSet();
        final todayCompleted = _controller.isCompleted(today);
        final todayNote = _controller.noteForSelectedDate(today);
        final thisYear = _completionsForYear(selectedKeys, currentYear);
        final last30 = _controller.completionsInLastDays(selectedKeys, 30);
        final recentReflections = _recentReflections(selectedEntries);
        final nextReminder = AppDate.nextReminderDate(
          reminderEnabled: _reminderEnabled,
          reminderHour: _reminderHour,
          reminderMinute: _reminderMinute,
          completionKeys: selectedKeys,
        );
        final nextReminderCountdown = nextReminder == null
            ? null
            : AppDate.countdownLabel(nextReminder);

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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _TopPanel(
                hobbyName: _hobbyName,
                hobbyDescription: _hobbyDescription,
                todayCompleted: todayCompleted,
                todayNote: todayNote,
                onToggleToday: () => _openLogEntryEditor(
                  date: today,
                  currentlyCompleted: todayCompleted,
                  initialNote: todayNote,
                ),
                todayLabel: AppDate.prettyLabel(today),
                currentStreak: insight.currentStreak,
                longestStreak: insight.longestStreak,
                totalCompletions: insight.totalCompletions,
                thisYearCount: thisYear,
                last30DaysCount: last30,
                reminderEnabled: _reminderEnabled,
                reminderHour: _reminderHour,
                reminderMinute: _reminderMinute,
                nextReminder: nextReminder,
                nextReminderCountdown: nextReminderCountdown,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: theme.colorScheme.surface.withValues(alpha: 0.72),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$currentYear Calendar Heatmap',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap any past day to mark progress. A full year view makes consistency feel tangible.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    YearMonthHeatmap(
                      year: currentYear,
                      completionKeys: selectedKeys,
                      notesByDateKey: {
                        for (final entry in selectedEntries.values)
                          if (entry.hasNote) entry.dateKey: entry.note,
                      },
                      onDateTap: (date) => _openLogEntryEditor(
                        date: date,
                        currentlyCompleted:
                            selectedEntries.containsKey(AppDate.storageKey(date)),
                        initialNote:
                            selectedEntries[AppDate.storageKey(date)]?.note ?? '',
                      ),
                    ),
                  ],
                ),
              ),
              if (recentReflections.isNotEmpty) ...[
                const SizedBox(height: 18),
                _ReflectionsPanel(entries: recentReflections),
              ],
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showEditDialog() async {
    final result = await Navigator.of(context).push<HobbyEditorResult>(
      MaterialPageRoute(
        builder: (_) => HobbyEditorPage(
          title: 'Edit hobby',
          submitLabel: 'Save changes',
          initialName: _hobbyName,
          initialDescription: _hobbyDescription,
          initialReminderEnabled: _reminderEnabled,
          initialReminderHour: _reminderHour,
          initialReminderMinute: _reminderMinute,
        ),
      ),
    );

    if (result == null) return;
    if (result.action == HobbyEditorAction.delete) {
      await _controller.removeHobby(widget.hobbyId);
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }
    await _controller.updateHobby(
      hobbyId: widget.hobbyId,
      name: result.name,
      description: result.description,
      reminderEnabled: result.reminderEnabled,
      reminderHour: result.reminderHour,
      reminderMinute: result.reminderMinute,
    );
    if (!mounted) return;
    setState(() {
      _hobbyName = result.name;
      _hobbyDescription = result.description;
      _reminderEnabled = result.reminderEnabled;
      _reminderHour = result.reminderHour;
      _reminderMinute = result.reminderMinute;
    });
  }

  int _completionsForYear(Set<String> keys, int year) {
    var count = 0;
    for (final key in keys) {
      final date = AppDate.parseStorageKey(key);
      if (date.year == year) {
        count++;
      }
    }
    return count;
  }

  Future<void> _vibrateToggle() async {
    if (await Vibration.hasCustomVibrationsSupport()) {
      await Vibration.vibrate(duration: 32, amplitude: 180);
      return;
    }
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 32);
    }
  }

  Future<void> _openLogEntryEditor({
    required DateTime date,
    required bool currentlyCompleted,
    required String initialNote,
  }) async {
    unawaited(_vibrateToggle());
    final result = await showLogEntryEditorPage(
      context: context,
      hobbyName: _hobbyName,
      date: date,
      currentlyCompleted: currentlyCompleted,
      initialNote: initialNote,
    );
    if (result == null) return;

    await _controller.saveDayLog(
      hobbyId: widget.hobbyId,
      date: date,
      completed: result.action == LogEntryEditorAction.saveCompleted,
      note: result.note,
    );
  }

  List<HobbyLogEntry> _recentReflections(Map<String, HobbyLogEntry> entries) {
    final reflections = entries.values.where((entry) => entry.hasNote).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return reflections.take(8).toList();
  }
}

class _TopPanel extends StatelessWidget {
  const _TopPanel({
    required this.hobbyName,
    required this.hobbyDescription,
    required this.todayCompleted,
    required this.todayNote,
    required this.onToggleToday,
    required this.todayLabel,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.thisYearCount,
    required this.last30DaysCount,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.nextReminder,
    required this.nextReminderCountdown,
  });

  final String hobbyName;
  final String hobbyDescription;
  final bool todayCompleted;
  final String todayNote;
  final VoidCallback onToggleToday;
  final String todayLabel;
  final int currentStreak;
  final int longestStreak;
  final int totalCompletions;
  final int thisYearCount;
  final int last30DaysCount;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;
  final DateTime? nextReminder;
  final String? nextReminderCountdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradientEnd =
        Color.lerp(
          theme.colorScheme.primary,
          theme.colorScheme.tertiary,
          0.4,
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: foreground.withValues(alpha: 0.12),
            ),
            child: Text(
              'Focus Area',
              style: theme.textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hobbyName,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          if (hobbyDescription.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hobbyDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: foreground.withValues(alpha: 0.88),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ReminderBadge(
                icon: reminderEnabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                label: reminderEnabled ? 'Reminder enabled' : 'No reminder',
                foreground: foreground,
              ),
              if (reminderEnabled &&
                  reminderHour != null &&
                  reminderMinute != null)
                _ReminderBadge(
                  icon: Icons.schedule_outlined,
                  label:
                      '${reminderHour.toString().padLeft(2, '0')}:${reminderMinute.toString().padLeft(2, '0')}',
                  foreground: foreground,
                ),
            ],
          ),
          if (nextReminder != null && nextReminderCountdown != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: foreground.withValues(alpha: 0.12),
              ),
              child: Row(
                children: [
                  Icon(Icons.alarm_on_outlined, color: foreground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next reminder in $nextReminderCountdown',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppDate.prettyLabel(nextReminder!)} at ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: nextReminder!.hour, minute: nextReminder!.minute))}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todayCompleted
                          ? 'Marked complete for today'
                          : 'Today is still open',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      todayLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.tonalIcon(
                onPressed: onToggleToday,
                icon: Icon(
                  todayCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
                label: Text(todayCompleted ? 'Completed' : 'Mark done'),
              ),
            ],
          ),
          if (todayCompleted && todayNote.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: foreground.withValues(alpha: 0.12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_stories_outlined, color: foreground, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      todayNote,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.9),
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TopMetric(
                label: 'Current streak',
                value: '${currentStreak}d',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Longest streak',
                value: '${longestStreak}d',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Total logs',
                value: '$totalCompletions',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'This year',
                value: '$thisYearCount',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Last 30 days',
                value: '$last30DaysCount',
                foreground: foreground,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReflectionsPanel extends StatelessWidget {
  const _ReflectionsPanel({required this.entries});

  final List<HobbyLogEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: theme.colorScheme.surface.withValues(alpha: 0.72),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent reflections',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A running view of what your hobby sessions felt like, not just whether they happened.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: theme.colorScheme.surfaceContainerLow,
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.55,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppDate.prettyLabel(entry.date),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.note,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderBadge extends StatelessWidget {
  const _ReminderBadge({
    required this.icon,
    required this.label,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: foreground.withValues(alpha: 0.12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopMetric extends StatelessWidget {
  const _TopMetric({
    required this.label,
    required this.value,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: foreground.withValues(alpha: 0.12),
      ),
      child: Text(
        '$value $label',
        style: theme.textTheme.labelLarge?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
