import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_date.dart';

class YearMonthHeatmap extends StatelessWidget {
  const YearMonthHeatmap({
    super.key,
    required this.completionKeys,
    this.notesByDateKey = const {},
    required this.year,
    required this.onDateTap,
    this.showMonthlyReflections = false,
  });

  final Set<String> completionKeys;
  final Map<String, String> notesByDateKey;
  final int year;
  final ValueChanged<DateTime> onDateTap;
  final bool showMonthlyReflections;

  static const _monthLabels = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 920
            ? 4
            : width >= 700
            ? 3
            : width >= 460
            ? 2
            : 1;
        final cardWidth = (width - ((columns - 1) * 12)) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(12, (i) {
            final month = i + 1;
            return SizedBox(
              width: cardWidth,
              child: MonthHeatmapCard(
                title: _monthLabels[i],
                year: year,
                month: month,
                completionKeys: completionKeys,
                notesByDateKey: notesByDateKey,
                onDateTap: onDateTap,
                showMonthlyReflections: showMonthlyReflections,
              ),
            );
          }),
        );
      },
    );
  }
}

class MonthHeatmapCard extends StatelessWidget {
  const MonthHeatmapCard({
    super.key,
    required this.title,
    required this.year,
    required this.month,
    required this.completionKeys,
    required this.notesByDateKey,
    required this.onDateTap,
    this.showMonthlyReflections = false,
  });

  final String title;
  final int year;
  final int month;
  final Set<String> completionKeys;
  final Map<String, String> notesByDateKey;
  final ValueChanged<DateTime> onDateTap;
  final bool showMonthlyReflections;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = AppDate.dateOnly(DateTime.now());
    final first = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final offset = (first.weekday + 6) % 7;
    final cells = math.max(42, offset + daysInMonth);
    final monthlyReflections = notesByDateKey.entries.where((entry) {
      final date = AppDate.parseStorageKey(entry.key);
      return date.year == year &&
          date.month == month &&
          entry.value.trim().isNotEmpty;
    }).toList()..sort((a, b) => b.key.compareTo(a.key));
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            primary: false,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemCount: 49,
            itemBuilder: (context, index) {
              if (index < 7) {
                return Center(
                  child: Text(
                    weekdays[index],
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }

              final daySlot = index - 7;
              if (daySlot >= cells ||
                  daySlot < offset ||
                  daySlot >= offset + daysInMonth) {
                return const SizedBox.shrink();
              }

              final day = daySlot - offset + 1;
              final date = DateTime(year, month, day);
              final key = AppDate.storageKey(date);
              final completed = completionKeys.contains(key);
              final note = notesByDateKey[key]?.trim() ?? '';
              final disabled = date.isAfter(now);

              return Tooltip(
                message: note.isEmpty
                    ? '${AppDate.prettyLabel(date)} ${completed ? 'completed' : 'not completed'}'
                    : '${AppDate.prettyLabel(date)} ${completed ? 'completed' : 'not completed'}\n$note',
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: disabled ? null : () => onDateTap(date),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: disabled
                          ? theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.35)
                          : completed
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                      border: Border.all(
                        color: date == now
                            ? theme.colorScheme.tertiary
                            : Colors.transparent,
                        width: 1.3,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            '$day',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: disabled
                                  ? theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.55)
                                  : completed
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (note.isNotEmpty)
                          Positioned(
                            right: 3,
                            top: 3,
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: completed
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.tertiary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (showMonthlyReflections && monthlyReflections.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Reflections',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Tap any note to open the full reflection.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            ...monthlyReflections.map((reflection) {
              final date = AppDate.parseStorageKey(reflection.key);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onDateTap(date),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${AppDate.prettyLabel(date)}: ',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.4,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: reflection.value.trim(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
