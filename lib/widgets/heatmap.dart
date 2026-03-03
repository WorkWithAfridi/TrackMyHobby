import 'package:flutter/material.dart';

import '../utils/app_date.dart';

class Heatmap extends StatelessWidget {
  const Heatmap({super.key, required this.completionKeys, this.days = 140});

  final Set<String> completionKeys;
  final int days;

  @override
  Widget build(BuildContext context) {
    final end = AppDate.dateOnly(DateTime.now());
    final start = end.subtract(Duration(days: days - 1));
    final allDays = List<DateTime>.generate(
      days,
      (index) => start.add(Duration(days: index)),
    );

    final leading = (allDays.first.weekday + 6) % 7;
    final padded = [
      for (var i = 0; i < leading; i++)
        allDays.first.subtract(Duration(days: leading - i)),
      ...allDays,
    ];

    final weeks = <List<DateTime>>[];
    for (var i = 0; i < padded.length; i += 7) {
      final chunk = padded.skip(i).take(7).toList();
      if (chunk.length == 7) {
        weeks.add(chunk);
      }
    }

    final base = Theme.of(context).colorScheme;
    final weekdays = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Column(
            children: weekdays
                .map(
                  (label) => SizedBox(
                    width: 16,
                    height: 16,
                    child: Center(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: weeks.map((week) {
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Column(
                    children: week.map((day) {
                      final key = AppDate.storageKey(day);
                      final completed =
                          completionKeys.contains(key) && !day.isBefore(start);
                      final visible = !day.isBefore(start);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Tooltip(
                          message:
                              '${AppDate.prettyLabel(day)} ${completed ? 'completed' : 'not completed'}',
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: !visible
                                  ? Colors.transparent
                                  : completed
                                  ? base.primary
                                  : base.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
