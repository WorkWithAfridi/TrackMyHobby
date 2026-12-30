import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

import '../controllers/hobby_controller.dart';
import '../models/hobby_log_entry.dart';
import '../utils/app_date.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_hobbyName, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        IconButton(
          tooltip: 'Edit hobby',
          onPressed: _showEditDialog,
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
    body: Obx(() {
      final today = AppDate.dateOnly(DateTime.now());
      final entries = Map<String, HobbyLogEntry>.from(
        _controller.selectedLogEntries,
      );
      final done = _controller.isCompleted(today);
      final insight = _controller.selectedInsight.value;
      final reminder = AppDate.nextReminderDate(
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        completionKeys: entries.keys.toSet(),
      );
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          DateMasthead(date: today, large: true),
          const SizedBox(height: 24),
          if (_hobbyDescription.isNotEmpty) ...[
            Text(_hobbyDescription),
            const SizedBox(height: 16),
          ],
          FilledButton.icon(
            onPressed: () => _quickToggleToday(today),
            icon: Icon(done ? Icons.check : Icons.add),
            label: Text(done ? 'Completed' : 'Mark done'),
          ),
          if (done)
            TextButton(
              onPressed: () => _openLogEntryEditor(
                date: today,
                currentlyCompleted: true,
                initialNote: _controller.noteForSelectedDate(today),
              ),
              child: Text(
                _controller.noteForSelectedDate(today).isEmpty
                    ? 'Add a reflection'
                    : 'Edit todayâ€™s reflection',
              ),
            ),
          MonthHeatmapCard(
            title: AppDate.monthYearLabel(today.year, today.month),
            year: today.year,
            month: today.month,
            completionKeys: entries.keys.toSet(),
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
            onTap: _openAllRecordsScreen,
          ),
          const Divider(),
          Text(
            '${insight.currentStreak} current streak Â· ${insight.longestStreak} best streak',
          ),
          const SizedBox(height: 8),
          Text('${insight.totalCompletions} total sessions'),
          if (reminder != null) ...[
            const Divider(),
            const Text('NEXT REMINDER'),
            const SizedBox(height: 8),
            Text(
              '${AppDate.prettyLabel(reminder)} Â· ${TimeOfDay.fromDateTime(reminder).format(context)} Â· in ${AppDate.countdownLabel(reminder)}',
            ),
          ],
        ],
      );
    }),
  );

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

  Future<void> _quickToggleToday(DateTime date) async {
    unawaited(_vibrateToggle());
    await _controller.toggleDayForHobby(widget.hobbyId, date);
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

  Future<void> _openAllRecordsScreen() {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _CalendarPage(
          controller: _controller,
          hobbyName: _hobbyName,
          onDateTap: _handleCalendarDateTap,
        ),
      ),
    );
  }

  Future<void> _handleCalendarDateTap(DateTime date) async {
    final key = AppDate.storageKey(date);
    final entry = _controller.selectedLogEntries[key];
    await _openLogEntryEditor(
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
