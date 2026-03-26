import '../utils/app_date.dart';

class HobbyLogEntry {
  const HobbyLogEntry({
    required this.hobbyId,
    required this.dateKey,
    required this.completed,
    required this.note,
  });

  final int hobbyId;
  final String dateKey;
  final bool completed;
  final String note;

  DateTime get date => AppDate.parseStorageKey(dateKey);

  bool get hasNote => note.trim().isNotEmpty;

  factory HobbyLogEntry.fromMap(Map<String, Object?> map) {
    return HobbyLogEntry(
      hobbyId: map['hobby_id'] as int,
      dateKey: map['date_key'] as String,
      completed: ((map['completed'] as int?) ?? 0) == 1,
      note: (map['note'] as String?) ?? '',
    );
  }

  HobbyLogEntry copyWith({
    int? hobbyId,
    String? dateKey,
    bool? completed,
    String? note,
  }) {
    return HobbyLogEntry(
      hobbyId: hobbyId ?? this.hobbyId,
      dateKey: dateKey ?? this.dateKey,
      completed: completed ?? this.completed,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'hobby_id': hobbyId,
      'date_key': dateKey,
      'completed': completed ? 1 : 0,
      'note': note,
    };
  }
}
