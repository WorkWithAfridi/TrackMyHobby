class AppDate {
  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static String storageKey(DateTime value) {
    final d = dateOnly(value);
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  static DateTime parseStorageKey(String value) {
    return DateTime.parse(value);
  }

  static String prettyLabel(DateTime value) {
    final weekday = weekdays[value.weekday - 1];
    final month = months[value.month - 1];
    return '$weekday, $month ${value.day}';
  }

  static String monthLabel(int month) {
    return months[month - 1];
  }

  static String monthYearLabel(int year, int month) {
    return '${monthLabel(month)} $year';
  }

  static DateTime? nextReminderDate({
    required bool reminderEnabled,
    required int? reminderHour,
    required int? reminderMinute,
    required Set<String> completionKeys,
    DateTime? now,
  }) {
    if (!reminderEnabled || reminderHour == null || reminderMinute == null) {
      return null;
    }

    final current = now ?? DateTime.now();
    final today = dateOnly(current);
    final todayCompleted = completionKeys.contains(storageKey(today));
    var scheduled = DateTime(
      current.year,
      current.month,
      current.day,
      reminderHour,
      reminderMinute,
    );

    if (todayCompleted || !scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static String countdownLabel(DateTime target, {DateTime? now}) {
    final current = now ?? DateTime.now();
    var diff = target.difference(current);
    if (diff.isNegative) {
      diff = Duration.zero;
    }

    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
