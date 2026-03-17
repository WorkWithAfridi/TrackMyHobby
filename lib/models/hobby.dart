class Hobby {
  const Hobby({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.description,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final String description;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;

  factory Hobby.fromMap(Map<String, Object?> map) {
    return Hobby(
      id: map['id'] as int,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      description: (map['description'] as String?) ?? '',
      reminderEnabled: ((map['reminder_enabled'] as int?) ?? 0) == 1,
      reminderHour: map['reminder_hour'] as int?,
      reminderMinute: map['reminder_minute'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
      'description': description,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
    };
  }
}
