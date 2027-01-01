class Hobby {
  const Hobby({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.sortOrder,
    required this.description,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    this.weeklyGoal = 7,
    this.archived = false,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final int sortOrder;
  final String description;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;

  /// Days per week the person is aiming for (1-7). 7 means every day.
  final int weeklyGoal;

  /// Paused hobbies keep their history but leave Today, widgets and reminders.
  final bool archived;

  bool get isDaily => weeklyGoal >= 7;

  factory Hobby.fromMap(Map<String, Object?> map) {
    return Hobby(
      id: map['id'] as int,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      sortOrder: (map['sort_order'] as int?) ?? 0,
      description: (map['description'] as String?) ?? '',
      reminderEnabled: ((map['reminder_enabled'] as int?) ?? 0) == 1,
      reminderHour: map['reminder_hour'] as int?,
      reminderMinute: map['reminder_minute'] as int?,
      weeklyGoal: ((map['weekly_goal'] as int?) ?? 7).clamp(1, 7),
      archived: ((map['archived'] as int?) ?? 0) == 1,
    );
  }

  Hobby copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    int? sortOrder,
    String? description,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? weeklyGoal,
    bool? archived,
  }) {
    return Hobby(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
      description: description ?? this.description,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
      archived: archived ?? this.archived,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
      'sort_order': sortOrder,
      'description': description,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
      'weekly_goal': weeklyGoal,
      'archived': archived ? 1 : 0,
    };
  }
}
