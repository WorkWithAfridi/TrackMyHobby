import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

import '../controllers/hobby_controller.dart';
import '../models/hobby.dart';
import '../models/hobby_log_entry.dart';
import '../utils/app_date.dart';
import '../utils/hobby_stats.dart';
import '../utils/milestones.dart';
import '../widgets/motion.dart';
import '../widgets/year_month_heatmap.dart';
import '../widgets/journal.dart';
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
  late HobbyController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<HobbyController>();
  }

  /// The live hobby, so edits, goal changes and pausing show immediately.
  Hobby get _hobby =>
      _controller.summaryFor(widget.hobbyId)?.hobby ??
      Hobby(
        id: widget.hobbyId,
        name: widget.hobbyName,
        createdAt: DateTime.now(),
        sortOrder: 0,
        description: widget.hobbyDescription,
        reminderEnabled: widget.reminderEnabled,
        reminderHour: widget.reminderHour,
        reminderMinute: widget.reminderMinute,
      );

  @override
  Widget build(BuildContext context) => Obx(() {
    final hobby = _hobby;
    final theme = Theme.of(context);
    final today = AppDate.dateOnly(DateTime.now());
    final entries = Map<String, HobbyLogEntry>.from(
      _controller.selectedLogEntries,
    );
    final keys = entries.keys.toSet();
    final done = _controller.isCompleted(today);
    final insight = _controller.selectedInsight.value;
    final reminder = hobby.archived
        ? null
        : AppDate.nextReminderDate(
            reminderEnabled: hobby.reminderEnabled,
            reminderHour: hobby.reminderHour,
            reminderMinute: hobby.reminderMinute,
            completionKeys: keys,
          );
    final weekDone = HobbyStats.completionsInWeek(keys, today);
    return Scaffold(
      appBar: AppBar(
        title: Text(hobby.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Edit hobby',
            onPressed: () => _showEditDialog(hobby),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (value) {
              if (value == 'pause') _setPaused(true);
              if (value == 'resume') _setPaused(false);
            },
            itemBuilder: (_) => [
              if (hobby.archived)
                const PopupMenuItem(
                  value: 'resume',
                  child: Text('Resume hobby'),
                )
              else
                const PopupMenuItem(value: 'pause', child: Text('Pause hobby')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (hobby.archived) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Paused. Your history is safe. Resume to bring it back to Today.',
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => _setPaused(false),
                    child: const Text('Resume'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          DateMasthead(date: today, large: true),
          const SizedBox(height: 24),
          if (hobby.description.isNotEmpty) ...[
            Text(hobby.description),
            const SizedBox(height: 16),
          ],
          Builder(
            builder: (buttonContext) => AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                  foregroundColor: done
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSecondary,
                ),
                onPressed: () => _quickToggleToday(buttonContext, hobby, today),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: Icon(
                    done ? Icons.check : Icons.add,
                    key: ValueKey(done),
                  ),
                ),
                label: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: Text(
                    done ? 'Completed' : 'Mark done',
                    key: ValueKey(done),
                  ),
                ),
              ),
            ),
          ),
          if (done)
            TextButton(
              onPressed: () => _openLogEntryEditor(
                hobby: hobby,
                date: today,
                currentlyCompleted: true,
                initialNote: _controller.noteForSelectedDate(today),
              ),
              child: Text(
                _controller.noteForSelectedDate(today).isEmpty
                    ? 'Add a reflection'
                    : 'Edit today’s reflection',
              ),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'THIS WEEK',
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                hobby.isDaily
                    ? '$weekDone of 7 days'
                    : weekDone >= hobby.weeklyGoal
                    ? 'Goal met · $weekDone of ${hobby.weeklyGoal}'
                    : '$weekDone of ${hobby.weeklyGoal}',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeekStrip(completionKeys: keys, today: today, showLabels: true),
          const SizedBox(height: 24),
          Row(
            children: [
              if (hobby.isDaily)
                Expanded(
                  child: StatFigure(
                    value: '${insight.currentStreak}',
                    label: 'day streak',
                  ),
                )
              else
                Expanded(
                  child: StatFigure(
                    value:
                        '${HobbyStats.weeksOnTarget(keys, hobby.weeklyGoal, since: hobby.createdAt)}',
                    label: 'weeks on target',
                  ),
                ),
              Expanded(
                child: hobby.isDaily
                    ? StatFigure(
                        value: '${insight.longestStreak}',
                        label: 'best streak',
                      )
                    : StatFigure(
                        value:
                            '${HobbyStats.longestWeeksOnTarget(keys, hobby.weeklyGoal, since: hobby.createdAt)}',
                        label: 'best run of weeks',
                      ),
              ),
              Expanded(
                child: StatFigure(
                  value: '${insight.totalCompletions}',
                  label: 'sessions',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          MonthHeatmapCard(
            title: AppDate.monthYearLabel(today.year, today.month),
            year: today.year,
            month: today.month,
            completionKeys: keys,
            notesByDateKey: {
              for (final e in entries.values)
                if (e.hasNote) e.dateKey: e.note,
            },
            onDateTap: _handleCalendarDateTap,
            showMonthlyReflections: true,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('View all records'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => _openAllRecordsScreen(hobby),
          ),
          if (reminder != null) ...[
            const Divider(),
            const Text('NEXT REMINDER'),
            const SizedBox(height: 8),
            Text(
              '${AppDate.prettyLabel(reminder)} · ${TimeOfDay.fromDateTime(reminder).format(context)} · in ${AppDate.countdownLabel(reminder)}',
            ),
          ],
        ],
      ),
    );
  });

  Future<void> _setPaused(bool paused) async {
    await _controller.setPaused(widget.hobbyId, paused);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          paused
              ? 'Paused. It will wait for you under Paused on Today.'
              : 'Welcome back. It’s on Today again.',
        ),
      ),
    );
  }

  Future<void> _showEditDialog(Hobby hobby) async {
    final result = await Navigator.of(context).push<HobbyEditorResult>(
      MaterialPageRoute(
        builder: (_) => HobbyEditorPage(
          title: 'Edit hobby',
          submitLabel: 'Save changes',
          initialName: hobby.name,
          initialDescription: hobby.description,
          initialReminderEnabled: hobby.reminderEnabled,
          initialReminderHour: hobby.reminderHour,
          initialReminderMinute: hobby.reminderMinute,
          initialWeeklyGoal: hobby.weeklyGoal,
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
      weeklyGoal: result.weeklyGoal,
    );
  }

  Future<void> _quickToggleToday(
    BuildContext buttonContext,
    Hobby hobby,
    DateTime date,
  ) async {
    final before = _controller.selectedLogEntries.keys.toSet();
    unawaited(_vibrateToggle());
    await _controller.toggleDayForHobby(widget.hobbyId, date);
    if (!buttonContext.mounted) return;
    final after = _controller.selectedLogEntries.keys.toSet();
    if (after.length > before.length) {
      CelebrationBurst.fromWidget(buttonContext, spread: 90);
    }
    final milestone = Milestones.afterLogging(
      hobby: hobby,
      before: before,
      after: after,
    );
    if (milestone == null) return;
    CelebrationBurst.fromWidget(buttonContext, spread: 170);
    ScaffoldMessenger.of(buttonContext)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(milestone.message),
        ),
      );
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
    required Hobby hobby,
    required DateTime date,
    required bool currentlyCompleted,
    required String initialNote,
  }) async {
    unawaited(_vibrateToggle());
    final result = await showLogEntryEditorPage(
      context: context,
      hobbyName: hobby.name,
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

  Future<void> _openAllRecordsScreen(Hobby hobby) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _CalendarPage(
          controller: _controller,
          hobbyName: hobby.name,
          onDateTap: _handleCalendarDateTap,
        ),
      ),
    );
  }

  Future<void> _handleCalendarDateTap(DateTime date) async {
    final key = AppDate.storageKey(date);
    final entry = _controller.selectedLogEntries[key];
    await _openLogEntryEditor(
      hobby: _hobby,
      date: date,
      currentlyCompleted: entry != null,
      initialNote: entry?.note ?? '',
    );
  }
}

class _CalendarPage extends StatefulWidget {
  const _CalendarPage({
    required this.controller,
    required this.hobbyName,
    required this.onDateTap,
  });
  final HobbyController controller;
  final String hobbyName;
  final ValueChanged<DateTime> onDateTap;
  @override
  State<_CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<_CalendarPage> {
  int _year = DateTime.now().year;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Records')),
    body: Obx(() {
      final entries = widget.controller.selectedLogEntries;
      final years = {
        DateTime.now().year,
        ...entries.values.map((e) => e.date.year),
      }.toList()..sort((a, b) => b.compareTo(a));
      return ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: 13,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Row(
              children: [
                Expanded(child: JournalHeading(widget.hobbyName)),
                DropdownButton<int>(
                  value: _year,
                  items: years
                      .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                      .toList(),
                  onChanged: (y) {
                    if (y != null) setState(() => _year = y);
                  },
                ),
              ],
            );
          }
          return MonthHeatmapCard(
            title: AppDate.monthLabel(index),
            year: _year,
            month: index,
            completionKeys: entries.keys.toSet(),
            notesByDateKey: {
              for (final e in entries.values)
                if (e.hasNote) e.dateKey: e.note,
            },
            onDateTap: widget.onDateTap,
            showMonthlyReflections: true,
          );
        },
      );
    }),
  );
}
