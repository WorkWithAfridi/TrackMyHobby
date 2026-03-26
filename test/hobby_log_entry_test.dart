import 'package:flutter_test/flutter_test.dart';
import 'package:trackmyhobby/models/hobby_log_entry.dart';

void main() {
  test('log entry reports note presence and parses its date', () {
    const entry = HobbyLogEntry(
      hobbyId: 7,
      dateKey: '2026-03-26',
      completed: true,
      note: 'Read before bed',
    );

    expect(entry.hasNote, isTrue);
    expect(entry.date.year, 2026);
    expect(entry.date.month, 3);
    expect(entry.date.day, 26);
  });

  test('blank notes are treated as no reflection', () {
    const entry = HobbyLogEntry(
      hobbyId: 7,
      dateKey: '2026-03-26',
      completed: true,
      note: '   ',
    );

    expect(entry.hasNote, isFalse);
  });
}
