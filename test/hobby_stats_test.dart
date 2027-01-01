import 'package:flutter_test/flutter_test.dart';
import 'package:trackmyhobby/models/hobby.dart';
import 'package:trackmyhobby/utils/hobby_stats.dart';

void main() {
  // Friday 1 January 2027; its week runs Mon 28 Dec 2026 - Sun 3 Jan 2027.
  final now = DateTime(2027, 1, 1, 21);

  test('weeks start on Monday, across a year boundary', () {
    expect(HobbyStats.weekStart(now), DateTime(2026, 12, 28));
    final days = HobbyStats.weekDays(now);
    expect(days.first, DateTime(2026, 12, 28));
    expect(days.last, DateTime(2027, 1, 3));
  });

  test('weekly count uses the current Monday-Sunday week', () {
    final keys = {'2026-12-27', '2026-12-28', '2026-12-31', '2027-01-01'};
    expect(HobbyStats.completionsInWeek(keys, now), 3);
  });

  test('an unfinished week never breaks the run', () {
    // Goal 2: two previous weeks met, this week has only one session so far.
    final keys = {
      '2026-12-14', '2026-12-16', // met
      '2026-12-21', '2026-12-24', // met
      '2026-12-29', // in progress
    };
    expect(HobbyStats.weeksOnTarget(keys, 2, now: now), 2);
    // Meeting the goal this week extends it.
    expect(HobbyStats.weeksOnTarget({...keys, '2027-01-01'}, 2, now: now), 3);
    // A missed earlier week ends the count.
    expect(
      HobbyStats.weeksOnTarget({'2026-12-21', '2026-12-24'}, 2, now: now),
      1,
    );
  });

  test('weeks on target stops at the week the hobby was created', () {
    expect(
      HobbyStats.weeksOnTarget(
        {'2026-12-28'},
        1,
        now: now,
        since: DateTime(2026, 12, 29),
      ),
      1,
    );
  });

  test('consistency is measured against the goal and capped', () {
    // 3x a week over 7 days expects 3 sessions.
    final keys = {'2026-12-28', '2026-12-30'};
    expect(
      HobbyStats.consistency(keys, 3, days: 7, now: now),
      closeTo(2 / 3, 1e-9),
    );
    final lots = {for (var d = 26; d <= 31; d++) '2026-12-$d'};
    expect(HobbyStats.consistency(lots, 3, days: 7, now: now), 1);
  });

  test('weekly totals and weekday counts aggregate across hobbies', () {
    final a = {'2026-12-28', '2026-12-21'};
    final b = {'2026-12-29'};
    expect(HobbyStats.weeklyTotals([a, b], weeks: 3, now: now), [0, 1, 2]);
    final counts = HobbyStats.weekdayCounts([a, b]);
    expect(counts[0], 2); // Mondays
    expect(counts[1], 1); // Tuesday
  });

  test('hobby maps weekly goal and pause with safe defaults', () {
    final base = {
      'id': 1,
      'name': 'Guitar',
      'created_at': '2026-01-01T00:00:00.000',
    };
    final legacy = Hobby.fromMap(base);
    expect(legacy.weeklyGoal, 7);
    expect(legacy.isDaily, isTrue);
    expect(legacy.archived, isFalse);

    final paused = Hobby.fromMap({...base, 'weekly_goal': 3, 'archived': 1});
    expect(paused.weeklyGoal, 3);
    expect(paused.archived, isTrue);
    expect(paused.toMap()['weekly_goal'], 3);
    expect(paused.toMap()['archived'], 1);
    expect(Hobby.fromMap({...base, 'weekly_goal': 12}).weeklyGoal, 7);
  });

  test('best run of weeks finds the longest met stretch', () {
    final keys = {
      '2026-11-30', '2026-12-01', // met (wk of Nov 30)
      '2026-12-07', // missed (goal 2)
      '2026-12-14', '2026-12-15', // met
      '2026-12-21', '2026-12-22', // met
      '2026-12-29', // current week, unfinished
    };
    expect(HobbyStats.longestWeeksOnTarget(keys, 2, now: now), 2);
    expect(HobbyStats.longestWeeksOnTarget({}, 2, now: now), 0);
    expect(
      HobbyStats.longestWeeksOnTarget({...keys, '2027-01-01'}, 2, now: now),
      3,
    );
  });
}
