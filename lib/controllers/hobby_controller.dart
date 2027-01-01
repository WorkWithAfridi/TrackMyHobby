import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../data/database_service.dart';
import '../models/hobby.dart';
import '../models/hobby_insight.dart';
import '../models/hobby_log_entry.dart';
import '../services/notification_service.dart';
import '../services/widget_service.dart';
import '../utils/app_date.dart';
import 'settings_controller.dart';

class HobbySummary {
  const HobbySummary({
    required this.hobby,
    required this.insight,
    required this.logEntries,
  });

  final Hobby hobby;
  final HobbyInsight insight;
  final Map<String, HobbyLogEntry> logEntries;

  Set<String> get completionKeys => logEntries.keys.toSet();

  String noteForDate(DateTime date) {
    return logEntries[AppDate.storageKey(date)]?.note ?? '';
  }
}

class HobbyController extends GetxController with WidgetsBindingObserver {
  HobbyController(
    this._databaseService,
    this._notificationService, [
    this._widgetService,
  ]);

  final DatabaseService _databaseService;
  final NotificationService _notificationService;
  final WidgetService? _widgetService;

  final summaries = <HobbySummary>[].obs;
  final loading = false.obs;
  final selectedLogEntries = <String, HobbyLogEntry>{}.obs;
  final selectedInsight = const HobbyInsight(
    totalCompletions: 0,
    currentStreak: 0,
    longestStreak: 0,
  ).obs;

  int? _selectedHobbyId;
  Timer? _midnightTimer;
  String? _lastReminderSyncDateKey;

  /// Hobbies on Today, widgets and reminders (not paused).
  List<HobbySummary> get activeSummaries =>
      summaries.where((s) => !s.hobby.archived).toList();

  List<HobbySummary> get pausedSummaries =>
      summaries.where((s) => s.hobby.archived).toList();

  int get hobbyCount => activeSummaries.length;

  int get totalCompletionsAcrossHobbies {
    return summaries.fold(
      0,
      (sum, summary) => sum + summary.insight.totalCompletions,
    );
  }

  int get completedTodayCount {
    final todayKey = AppDate.storageKey(DateTime.now());
    return activeSummaries
        .where((s) => s.logEntries.containsKey(todayKey))
        .length;
  }

  int get activeStreakCount {
    return summaries.where((s) => s.insight.currentStreak > 0).length;
  }

  int get strongestCurrentStreak {
    var best = 0;
    for (final summary in summaries) {
      if (summary.insight.currentStreak > best) {
        best = summary.insight.currentStreak;
      }
    }
    return best;
  }

  int get strongestLongestStreak {
    var best = 0;
    for (final summary in summaries) {
      if (summary.insight.longestStreak > best) {
        best = summary.insight.longestStreak;
      }
    }
    return best;
  }

  double get todayCompletionRate {
    if (hobbyCount == 0) return 0;
    return completedTodayCount / hobbyCount;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    if (Get.isRegistered<SettingsController>()) {
      final settings = Get.find<SettingsController>();
      ever(settings.selectedThemeId, (_) => syncWidgets());
      ever(settings.themeMode, (_) => syncWidgets());
    }
    loadHobbies();
  }

  @override
  void onClose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshReminderScheduleIfNeeded();
    }
  }

  Future<void> loadHobbies() async {
    loading.value = true;
    try {
      final hobbies = await _databaseService.getHobbies();

      final nextSummaries = <HobbySummary>[];
      for (final hobby in hobbies) {
        final entries = await _databaseService.getLogEntries(hobby.id);
        nextSummaries.add(
          HobbySummary(
            hobby: hobby,
            insight: _buildInsight(entries.keys.toSet()),
            logEntries: entries,
          ),
        );
      }

      summaries.assignAll(nextSummaries);
      syncWidgets();
      await _syncReminderSchedules();
    } catch (error, stackTrace) {
      debugPrint('Failed to load hobbies: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  Future<void> addHobby({
    required String name,
    String? description,
    required bool reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int weeklyGoal = 7,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    await _databaseService.insertHobby(
      name: trimmed,
      description: description,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      weeklyGoal: weeklyGoal,
    );
    await loadHobbies();
  }

  Future<void> removeHobby(int hobbyId) async {
    await _databaseService.deleteHobby(hobbyId);
    await _notificationService.cancelReminder(hobbyId);
    if (_selectedHobbyId == hobbyId) {
      _selectedHobbyId = null;
      selectedLogEntries.clear();
      selectedInsight.value = const HobbyInsight(
        totalCompletions: 0,
        currentStreak: 0,
        longestStreak: 0,
      );
    }
    await loadHobbies();
  }

  Future<void> updateHobby({
    required int hobbyId,
    required String name,
    String? description,
    required bool reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int weeklyGoal = 7,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    await _databaseService.updateHobby(
      hobbyId: hobbyId,
      name: trimmed,
      description: description,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      weeklyGoal: weeklyGoal,
    );
    await loadHobbies();
  }

  /// Pausing keeps history but removes the hobby from Today, widgets and
  /// reminders. Resuming puts it back.
  Future<void> setPaused(int hobbyId, bool paused) async {
    await _databaseService.setArchived(hobbyId, paused);
    await loadHobbies();
  }

  HobbySummary? summaryFor(int hobbyId) =>
      summaries.firstWhereOrNull((s) => s.hobby.id == hobbyId);

  Future<void> resetAllData() async {
    await _databaseService.clearAllData();
    await _notificationService.cancelAllReminders();
    summaries.clear();
    selectedLogEntries.clear();
    selectedInsight.value = const HobbyInsight(
      totalCompletions: 0,
      currentStreak: 0,
      longestStreak: 0,
    );
    _selectedHobbyId = null;
    await loadHobbies();
  }

  Future<void> selectHobby(int hobbyId) async {
    _selectedHobbyId = hobbyId;
    final entries = await _databaseService.getLogEntries(hobbyId);
    selectedLogEntries
      ..clear()
      ..addAll(entries);
    selectedInsight.value = _buildInsight(entries.keys.toSet());
  }

  bool isCompleted(DateTime date) {
    return selectedLogEntries.containsKey(AppDate.storageKey(date));
  }

  String noteForSelectedDate(DateTime date) {
    return selectedLogEntries[AppDate.storageKey(date)]?.note ?? '';
  }

  int completionsInLastDays(Set<String> keys, int days) {
    if (days <= 0) return 0;
    final today = AppDate.dateOnly(DateTime.now());
    final start = today.subtract(Duration(days: days - 1));
    var count = 0;

    for (var i = 0; i < days; i++) {
      final day = start.add(Duration(days: i));
      if (keys.contains(AppDate.storageKey(day))) {
        count++;
      }
    }
    return count;
  }

  Future<void> toggleDay(DateTime date) async {
    final hobbyId = _selectedHobbyId;
    if (hobbyId == null) return;

    await toggleDayForHobby(hobbyId, date);
  }

  Future<void> saveDayLog({
    required int hobbyId,
    required DateTime date,
    required bool completed,
    String? note,
  }) async {
    final key = AppDate.storageKey(date);
    final summaryIndex = summaries.indexWhere(
      (summary) => summary.hobby.id == hobbyId,
    );
    if (summaryIndex == -1) return;

    final existingSummary = summaries[summaryIndex];
    await _databaseService.setCompletion(
      hobbyId: hobbyId,
      date: date,
      completed: completed,
      note: note,
    );

    final nextEntries = existingSummary.logEntries.map(
      (entryKey, entry) => MapEntry(entryKey, entry),
    );
    if (completed) {
      nextEntries[key] = HobbyLogEntry(
        hobbyId: hobbyId,
        dateKey: key,
        completed: true,
        note: note?.trim() ?? '',
      );
    } else {
      nextEntries.remove(key);
    }

    _applyUpdatedEntries(
      hobbyId: hobbyId,
      summaryIndex: summaryIndex,
      hobby: existingSummary.hobby,
      nextEntries: nextEntries,
    );
  }

  Future<void> toggleDayForHobby(int hobbyId, DateTime date) async {
    final key = AppDate.storageKey(date);
    final summaryIndex = summaries.indexWhere(
      (summary) => summary.hobby.id == hobbyId,
    );
    if (summaryIndex == -1) return;

    final isSelectedHobby = _selectedHobbyId == hobbyId;
    final existingSummary = summaries[summaryIndex];
    final currentlyCompleted = isSelectedHobby
        ? selectedLogEntries.containsKey(key)
        : existingSummary.logEntries.containsKey(key);

    await saveDayLog(
      hobbyId: hobbyId,
      date: date,
      completed: !currentlyCompleted,
      note: currentlyCompleted ? null : '',
    );
  }

  /// Reorders the active (Today) list; indexes refer to [activeSummaries].
  /// Paused hobbies keep their relative order after the active ones.
  Future<void> reorderSummaries(int oldIndex, int newIndex) async {
    final active = activeSummaries;
    if (oldIndex < 0 ||
        oldIndex >= active.length ||
        newIndex < 0 ||
        newIndex > active.length) {
      return;
    }

    var targetIndex = newIndex;
    if (targetIndex > oldIndex) {
      targetIndex -= 1;
    }
    if (targetIndex == oldIndex) return;

    final reordered = active;
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(targetIndex, moved);
    reordered.addAll(pausedSummaries);

    final normalized = <HobbySummary>[];
    for (var index = 0; index < reordered.length; index++) {
      final summary = reordered[index];
      normalized.add(
        HobbySummary(
          hobby: summary.hobby.copyWith(sortOrder: index),
          insight: summary.insight,
          logEntries: summary.logEntries,
        ),
      );
    }

    summaries.assignAll(normalized);
    syncWidgets();
    await _databaseService.updateHobbyOrder(
      normalized.map((summary) => summary.hobby.id).toList(),
    );
  }

  Future<void> _syncReminderSchedules() async {
    try {
      await _notificationService.syncAllReminders(
        summaries
            .map((summary) => (summary.hobby, summary.completionKeys))
            .toList(),
      );
      _markReminderSyncFresh();
    } catch (error, stackTrace) {
      debugPrint('Failed to sync reminder schedules: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _scheduleMidnightRefresh();
    }
  }

  void _markReminderSyncFresh() {
    _lastReminderSyncDateKey = AppDate.storageKey(DateTime.now());
  }

  Future<void> _refreshReminderScheduleIfNeeded() async {
    final todayKey = AppDate.storageKey(DateTime.now());
    if (_lastReminderSyncDateKey == todayKey) {
      _scheduleMidnightRefresh();
      return;
    }

    await _syncReminderSchedules();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();

    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final delay = nextMidnight.difference(now).inMilliseconds + 500;

    _midnightTimer = Timer(Duration(milliseconds: delay), () async {
      await _syncReminderSchedules();
    });
  }

  HobbyInsight _buildInsight(Set<String> completionKeys) {
    if (completionKeys.isEmpty) {
      return const HobbyInsight(
        totalCompletions: 0,
        currentStreak: 0,
        longestStreak: 0,
      );
    }

    final dates =
        completionKeys
            .map(AppDate.parseStorageKey)
            .map(AppDate.dateOnly)
            .toList()
          ..sort();

    final currentStreak = _calculateCurrentStreak(dates);
    final longestStreak = _calculateLongestStreak(dates);

    return HobbyInsight(
      totalCompletions: dates.length,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );
  }

  int _calculateCurrentStreak(List<DateTime> sortedDates) {
    final set = sortedDates.map(AppDate.storageKey).toSet();
    final today = AppDate.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime cursor;
    if (set.contains(AppDate.storageKey(today))) {
      cursor = today;
    } else if (set.contains(AppDate.storageKey(yesterday))) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (set.contains(AppDate.storageKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int _calculateLongestStreak(List<DateTime> sortedDates) {
    var longest = 1;
    var current = 1;

    for (var i = 1; i < sortedDates.length; i++) {
      final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;
      if (diff == 1) {
        current++;
      } else {
        current = 1;
      }

      if (current > longest) {
        longest = current;
      }
    }

    return longest;
  }

  void _applyUpdatedEntries({
    required int hobbyId,
    required int summaryIndex,
    required Hobby hobby,
    required Map<String, HobbyLogEntry> nextEntries,
  }) {
    if (_selectedHobbyId == hobbyId) {
      selectedLogEntries
        ..clear()
        ..addAll(nextEntries);
      selectedInsight.value = _buildInsight(nextEntries.keys.toSet());
    }

    summaries[summaryIndex] = HobbySummary(
      hobby: hobby,
      insight: _buildInsight(nextEntries.keys.toSet()),
      logEntries: nextEntries,
    );
    syncWidgets();
    _syncReminderForUpdatedEntries(hobby, nextEntries.keys.toSet());
  }

  /// Pushes hobbies, completions and theme colours to the home-screen widgets.
  void syncWidgets() {
    final service = _widgetService;
    if (service == null || !service.isSupported) return;
    if (!Get.isRegistered<SettingsController>()) return;
    final settings = Get.find<SettingsController>();
    service.scheduleSync(
      WidgetService.buildPayload(
        light: settings.buildTheme(Brightness.light).colorScheme,
        dark: settings.buildTheme(Brightness.dark).colorScheme,
        themeMode: settings.themeMode.value,
        hobbies: activeSummaries.map(
          (s) => WidgetHobby(
            id: s.hobby.id,
            name: s.hobby.name,
            doneKeys: s.completionKeys,
          ),
        ),
      ),
    );
  }

  void _syncReminderForUpdatedEntries(Hobby hobby, Set<String> completionKeys) {
    () async {
      try {
        await _notificationService.syncReminder(hobby, completionKeys);
        _markReminderSyncFresh();
      } catch (error, stackTrace) {
        debugPrint('Failed to sync hobby reminder: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }();
  }
}
