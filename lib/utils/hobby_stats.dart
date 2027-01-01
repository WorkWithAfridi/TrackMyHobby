import 'app_date.dart';

/// Pure calculations over completion date keys (`YYYY-MM-DD`).
///
/// Weeks start on Monday, matching the calendars.
class HobbyStats {
  const HobbyStats._();

  static DateTime weekStart(DateTime date) {
    final day = AppDate.dateOnly(date);
    return DateTime(day.year, day.month, day.day - (day.weekday - 1));
  }

  /// The seven dates of the week containing [date], Monday first.
  static List<DateTime> weekDays(DateTime date) {
    final start = weekStart(date);
    return List.generate(
      7,
      (i) => DateTime(start.year, start.month, start.day + i),
    );
  }

  static int completionsInWeek(Set<String> keys, DateTime date) =>
      weekDays(date).where((d) => keys.contains(AppDate.storageKey(d))).length;

  static int completionsBetween(Set<String> keys, DateTime from, DateTime to) {
    final start = AppDate.storageKey(from);
    final end = AppDate.storageKey(to);
    return keys
        .where((k) => k.compareTo(start) >= 0 && k.compareTo(end) <= 0)
        .length;
  }

  /// Consecutive weeks that met [goal], counted back from this week.
  ///
  /// The current week only counts once it is met; an unfinished week never
  /// breaks the run, so the number stays encouraging mid-week.
  static int weeksOnTarget(
    Set<String> keys,
    int goal, {
    DateTime? now,
    DateTime? since,
  }) {
    final today = AppDate.dateOnly(now ?? DateTime.now());
    var cursor = weekStart(today);
    var run = 0;
    if (completionsInWeek(keys, cursor) >= goal) run++;
    final floor = since == null ? null : weekStart(since);
    for (var i = 0; i < 520; i++) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 7);
      if (floor != null && cursor.isBefore(floor)) break;
      if (completionsInWeek(keys, cursor) >= goal) {
        run++;
      } else {
        break;
      }
    }
    return run;
  }

  /// Days the goal implies over [days] days (e.g. 3/week over 28 days = 12).
  static double expectedDays(int goal, int days) => goal.clamp(1, 7) * days / 7;

  /// Share of the goal met over the last [days] days, capped at 1.
  static double consistency(
    Set<String> keys,
    int goal, {
    int days = 30,
    DateTime? now,
  }) {
    final today = AppDate.dateOnly(now ?? DateTime.now());
    final from = DateTime(today.year, today.month, today.day - (days - 1));
    final done = completionsBetween(keys, from, today);
    final expected = expectedDays(goal, days);
    if (expected <= 0) return 0;
    return (done / expected).clamp(0, 1).toDouble();
  }

  /// Completions per weekday (index 0 = Monday) across every key set.
  static List<int> weekdayCounts(Iterable<Set<String>> keySets) {
    final counts = List.filled(7, 0);
    for (final keys in keySets) {
      for (final key in keys) {
        counts[AppDate.parseStorageKey(key).weekday - 1]++;
      }
    }
    return counts;
  }

  /// Total completions per week for the last [weeks] weeks, oldest first.
  static List<int> weeklyTotals(
    Iterable<Set<String>> keySets, {
    int weeks = 12,
    DateTime? now,
  }) {
    final current = weekStart(now ?? DateTime.now());
    return List.generate(weeks, (i) {
      final start = DateTime(
        current.year,
        current.month,
        current.day - 7 * (weeks - 1 - i),
      );
      final end = DateTime(start.year, start.month, start.day + 6);
      return keySets.fold(
        0,
        (sum, keys) => sum + completionsBetween(keys, start, end),
      );
    });
  }

  /// Longest run of consecutive weeks that met [goal], from [since] (or the
  /// first logged week) up to this week. An unfinished current week is skipped
  /// rather than counted as a miss.
  static int longestWeeksOnTarget(
    Set<String> keys,
    int goal, {
    DateTime? now,
    DateTime? since,
  }) {
    if (keys.isEmpty) return 0;
    final current = weekStart(now ?? DateTime.now());
    final earliest = keys.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    var cursor = weekStart(since ?? AppDate.parseStorageKey(earliest));
    var best = 0;
    var run = 0;
    while (!cursor.isAfter(current)) {
      final met = completionsInWeek(keys, cursor) >= goal;
      if (met) {
        run++;
        if (run > best) best = run;
      } else if (cursor != current) {
        run = 0;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 7);
    }
    return best;
  }

  /// Consecutive days up to today (or yesterday, if today isn't logged yet).
  static int currentStreak(Set<String> keys, {DateTime? now}) {
    final today = AppDate.dateOnly(now ?? DateTime.now());
    var cursor = keys.contains(AppDate.storageKey(today))
        ? today
        : DateTime(today.year, today.month, today.day - 1);
    var streak = 0;
    while (keys.contains(AppDate.storageKey(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
