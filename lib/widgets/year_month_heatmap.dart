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
  @override
  Widget build(BuildContext context) => Column(
    children: List.generate(
      12,
      (i) => MonthHeatmapCard(
        title: AppDate.monthYearLabel(year, i + 1),
        year: year,
        month: i + 1,
        completionKeys: completionKeys,
        notesByDateKey: notesByDateKey,
        onDateTap: onDateTap,
        showMonthlyReflections: showMonthlyReflections,
      ),
    ),
  );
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
  final int year, month;
  final Set<String> completionKeys;
  final Map<String, String> notesByDateKey;
  final ValueChanged<DateTime> onDateTap;
  final bool showMonthlyReflections;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = AppDate.dateOnly(DateTime.now());
    final offset = DateTime(year, month).weekday - 1;
    final days = DateTime(year, month + 1, 0).day;
    final slots = ((offset + days) / 7).ceil() * 7;
    final notes =
        notesByDateKey.entries
            .where(
              (e) =>
                  e.key.startsWith(
                    '${year.toString()}-${month.toString().padLeft(2, '0')}-',
                  ) &&
                  e.value.trim().isNotEmpty,
            )
            .toList()
          ..sort((a, b) => b.key.compareTo(a.key));
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Text(title.toUpperCase(), style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: AppDate.weekdays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d.substring(0, 1),
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = (constraints.maxWidth - 24) / 7 < 48;
              return Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 6,
                        ),
                    itemCount: slots,
                    itemBuilder: (context, index) {
                      final day = index - offset + 1;
                      if (day < 1 || day > days) return const SizedBox.shrink();
                      final date = DateTime(year, month, day);
                      final key = AppDate.storageKey(date);
                      final done = completionKeys.contains(key);
                      final today = date == now;
                      final future = date.isAfter(now);
                      final note =
                          notesByDateKey[key]?.trim().isNotEmpty ?? false;
                      final label =
                          '${AppDate.prettyLabel(date)}, ${done ? 'completed' : 'not completed'}${today ? ', today' : ''}${note ? ', has reflection' : ''}${future ? ', future' : ''}';
                      final foreground = done
                          ? scheme.onPrimary
                          : scheme.onSurface;
                      return Semantics(
                        label: label,
                        button: !future && !compact,
                        enabled: !future,
                        excludeSemantics: true,
                        child: Tooltip(
                          message: label,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: future || compact
                                ? null
                                : () => onDateTap(date),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done
                                    ? scheme.primary
                                    : future
                                    ? Colors.transparent
                                    : scheme.surfaceContainerHighest,
                                border: Border.all(
                                  color: today
                                      ? scheme.secondary
                                      : future
                                      ? scheme.outlineVariant
                                      : Colors.transparent,
                                  width: today ? 2.5 : 1,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: future
                                              ? scheme.onSurfaceVariant
                                              : foreground,
                                        ),
                                  ),
                                  if (note)
                                    Positioned(
                                      bottom: 5,
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: foreground,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (compact)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.edit_calendar_outlined),
                        label: const Text('Choose a date to edit'),
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime(year, month).isAfter(now)
                                ? now
                                : DateTime(year, month),
                            firstDate: DateTime(
                              year < now.year ? year : now.year,
                            ),
                            lastDate: now,
                          );
                          if (date != null) onDateTap(date);
                        },
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            _monthSummary(
              List.generate(
                days,
                (i) => AppDate.storageKey(DateTime(year, month, i + 1)),
              ).where(completionKeys.contains).length,
              notes.length,
            ),
            style: theme.textTheme.bodySmall,
          ),
          if (showMonthlyReflections && notes.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Reflections', style: theme.textTheme.titleMedium),
            ...notes.map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  AppDate.prettyLabel(AppDate.parseStorageKey(e.key)),
                ),
                subtitle: Text(
                  e.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onDateTap(AppDate.parseStorageKey(e.key)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _monthSummary(int sessions, int reflections) =>
      '$sessions ${sessions == 1 ? 'session' : 'sessions'} · '
      '$reflections ${reflections == 1 ? 'reflection' : 'reflections'}';
}
