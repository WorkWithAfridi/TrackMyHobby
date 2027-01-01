import '../models/hobby.dart';
import 'app_date.dart';
import 'hobby_stats.dart';

class Milestone {
  const Milestone(this.message);

  final String message;
}

/// Picks one warm message worth celebrating after today was logged.
/// Returns null when nothing special happened (or the day was un-logged).
class Milestones {
  const Milestones._();

  static const streakMarks = {3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 365};
  static const sessionMarks = {10, 25, 50, 100, 250, 500, 1000};

  static Milestone? afterLogging({
    required Hobby hobby,
    required Set<String> before,
    required Set<String> after,
    DateTime? now,
  }) {
    final today = AppDate.dateOnly(now ?? DateTime.now());
    final key = AppDate.storageKey(today);
    if (before.contains(key) || !after.contains(key)) return null;

    if (hobby.isDaily) {
      final streak = HobbyStats.currentStreak(after, now: today);
      if (streakMarks.contains(streak)) {
        return Milestone(
          '$streak days in a row of ${hobby.name}. Beautiful rhythm.',
        );
      }
    }
    if (sessionMarks.contains(after.length)) {
      return Milestone(
        '${after.length} sessions of ${hobby.name}. Look how far you’ve come.',
      );
    }
    if (!hobby.isDaily) {
      final was = HobbyStats.completionsInWeek(before, today);
      final now = HobbyStats.completionsInWeek(after, today);
      if (was < hobby.weeklyGoal && now >= hobby.weeklyGoal) {
        return Milestone(
          'Weekly goal met for ${hobby.name}. Enjoy the rest days.',
        );
      }
    }
    return null;
  }

  /// A gentle line for the Today header that changes once a day.
  static const dailyLines = [
    'A little time for what you love.',
    'Small sessions add up to something big.',
    'Show up gently. That’s the whole trick.',
    'Today is a good page to write on.',
    'Progress, not perfection.',
    'Rest is part of the rhythm too.',
    'Ten minutes still counts.',
  ];

  static String lineFor(DateTime date) {
    final day = date.difference(DateTime(date.year)).inDays;
    return dailyLines[day % dailyLines.length];
  }
}
