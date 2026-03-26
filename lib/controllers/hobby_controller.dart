import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../data/database_service.dart';
import '../models/hobby.dart';
import '../models/hobby_insight.dart';
import '../services/notification_service.dart';
import '../utils/app_date.dart';

class HobbySummary {
  const HobbySummary({
    required this.hobby,
    required this.insight,
    required this.completionKeys,
  });

  final Hobby hobby;
  final HobbyInsight insight;
  final Set<String> completionKeys;
}

class HobbyController extends GetxController with WidgetsBindingObserver {
  HobbyController(this._databaseService, this._notificationService);

  final DatabaseService _databaseService;
  final NotificationService _notificationService;

  final summaries = <HobbySummary>[].obs;
  final loading = false.obs;
  final selectedCompletions = <String>{}.obs;
  final selectedInsight = const HobbyInsight(
    totalCompletions: 0,
    currentStreak: 0,
    longestStreak: 0,
  ).obs;

  int? _selectedHobbyId;
  Timer? _midnightTimer;
  String? _lastReminderSyncDateKey;

  int get hobbyCount => summaries.length;

  int get totalCompletionsAcrossHobbies {
    return summaries.fold(
      0,
      (sum, summary) => sum + summary.insight.totalCompletions,
    );
  }

  int get completedTodayCount {
    final todayKey = AppDate.storageKey(DateTime.now());
    return summaries.where((s) => s.completionKeys.contains(todayKey)).length;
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
        final keys = await _databaseService.getCompletionKeys(hobby.id);
        nextSummaries.add(
          HobbySummary(
            hobby: hobby,
            insight: _buildInsight(keys),
            completionKeys: keys,
          ),
        );
      }

      summaries.assignAll(nextSummaries);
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
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    await _databaseService.insertHobby(
      name: trimmed,
      description: description,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );
    await loadHobbies();
  }

  Future<void> removeHobby(int hobbyId) async {
    await _databaseService.deleteHobby(hobbyId);
    await _notificationService.cancelReminder(hobbyId);
    if (_selectedHobbyId == hobbyId) {
      _selectedHobbyId = null;
      selectedCompletions.clear();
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
    );
    await loadHobbies();
  }

  Future<void> resetAllData() async {
    await _databaseService.clearAllData();
    await _notificationService.cancelAllReminders();
    summaries.clear();
    selectedCompletions.clear();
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
    final keys = await _databaseService.getCompletionKeys(hobbyId);
    selectedCompletions
      ..clear()
      ..addAll(keys);
    selectedInsight.value = _buildInsight(keys);
  }

  bool isCompleted(DateTime date) {
    return selectedCompletions.contains(AppDate.storageKey(date));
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

  Future<void> toggleDayForHobby(int hobbyId, DateTime date) async {
    final key = AppDate.storageKey(date);
    final summaryIndex = summaries.indexWhere(
      (summary) => summary.hobby.id == hobbyId,
    );
    if (summaryIndex == -1) return;

    final isSelectedHobby = _selectedHobbyId == hobbyId;
    final existingSummary = summaries[summaryIndex];
    final currentlyCompleted = isSelectedHobby
        ? selectedCompletions.contains(key)
        : existingSummary.completionKeys.contains(key);

    await _databaseService.setCompletion(
      hobbyId: hobbyId,
      date: date,
      completed: !currentlyCompleted,
    );

    final nextKeys = isSelectedHobby
        ? selectedCompletions.toSet()
        : existingSummary.completionKeys.toSet();

    if (currentlyCompleted) {
      nextKeys.remove(key);
    } else {
      nextKeys.add(key);
    }

    if (isSelectedHobby) {
      selectedCompletions
        ..clear()
        ..addAll(nextKeys);
      selectedInsight.value = _buildInsight(nextKeys);
    }

    summaries[summaryIndex] = HobbySummary(
      hobby: existingSummary.hobby,
      insight: _buildInsight(nextKeys),
      completionKeys: nextKeys,
    );
    try {
      await _notificationService.syncReminder(existingSummary.hobby, nextKeys);
      _markReminderSyncFresh();
    } catch (error, stackTrace) {
      debugPrint('Failed to sync hobby reminder: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> reorderSummaries(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= summaries.length ||
        newIndex < 0 ||
        newIndex > summaries.length) {
      return;
    }

    var targetIndex = newIndex;
    if (targetIndex > oldIndex) {
      targetIndex -= 1;
    }
    if (targetIndex == oldIndex) return;

    final reordered = summaries.toList();
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(targetIndex, moved);

    final normalized = <HobbySummary>[];
    for (var index = 0; index < reordered.length; index++) {
      final summary = reordered[index];
      normalized.add(
        HobbySummary(
          hobby: summary.hobby.copyWith(sortOrder: index),
          insight: summary.insight,
          completionKeys: summary.completionKeys,
        ),
      );
    }

    summaries.assignAll(normalized);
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
}
