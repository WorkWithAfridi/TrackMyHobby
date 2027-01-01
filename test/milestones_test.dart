import 'package:flutter_test/flutter_test.dart';
import 'package:trackmyhobby/models/hobby.dart';
import 'package:trackmyhobby/utils/milestones.dart';

Hobby _hobby({int goal = 7}) => Hobby(
  id: 1,
  name: 'Guitar',
  createdAt: DateTime(2026, 1, 1),
  sortOrder: 0,
  description: '',
  reminderEnabled: false,
  reminderHour: null,
  reminderMinute: null,
  weeklyGoal: goal,
);

void main() {
  final now = DateTime(2027, 1, 1, 20); // Friday

  test('celebrates a 7-day streak when today completes it', () {
    final before = {for (var d = 26; d <= 31; d++) '2026-12-$d'};
    final after = {...before, '2027-01-01'};
    final m = Milestones.afterLogging(
      hobby: _hobby(),
      before: before,
      after: after,
      now: now,
    );
    expect(m?.message, contains('7 days in a row'));
  });

  test('celebrates meeting a weekly goal exactly once', () {
    final before = {'2026-12-28', '2026-12-30'};
    final after = {...before, '2027-01-01'};
    final m = Milestones.afterLogging(
      hobby: _hobby(goal: 3),
      before: before,
      after: after,
      now: now,
    );
    expect(m?.message, contains('Weekly goal met'));
    // Logging beyond the goal is not re-celebrated.
    expect(
      Milestones.afterLogging(
        hobby: _hobby(goal: 2),
        before: before,
        after: after,
        now: now,
      ),
      isNull,
    );
  });

  test('un-logging or ordinary days stay quiet', () {
    expect(
      Milestones.afterLogging(
        hobby: _hobby(),
        before: {'2027-01-01'},
        after: {},
        now: now,
      ),
      isNull,
    );
    expect(
      Milestones.afterLogging(
        hobby: _hobby(),
        before: {},
        after: {'2027-01-01'},
        now: now,
      ),
      isNull,
    );
  });

  test('daily line is stable for a day', () {
    expect(
      Milestones.lineFor(DateTime(2027, 1, 1, 8)),
      Milestones.lineFor(DateTime(2027, 1, 1, 23)),
    );
  });
}
