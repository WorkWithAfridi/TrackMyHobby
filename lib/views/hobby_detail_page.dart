import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import '../widgets/year_month_heatmap.dart';

class HobbyDetailPage extends GetView<HobbyController> {
  const HobbyDetailPage({super.key, required this.hobbyName});

  final String hobbyName;

  @override
  Widget build(BuildContext context) {
    final today = AppDate.dateOnly(DateTime.now());
    final currentYear = today.year;

    return Scaffold(
      appBar: AppBar(title: Text(hobbyName)),
      body: Obx(() {
        final insight = controller.selectedInsight.value;
        final todayCompleted = controller.isCompleted(today);
        final thisYear = _completionsForYear(
          controller.selectedCompletions.toSet(),
          currentYear,
        );
        final last30 = controller.completionsInLastDays(
          controller.selectedCompletions.toSet(),
          30,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _TopPanel(
              todayCompleted: todayCompleted,
              onToggleToday: () => controller.toggleDay(today),
              todayLabel: AppDate.prettyLabel(today),
              currentStreak: insight.currentStreak,
              longestStreak: insight.longestStreak,
              totalCompletions: insight.totalCompletions,
              thisYearCount: thisYear,
              last30DaysCount: last30,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  '$currentYear Calendar Heatmap',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Each month has its own calendar grid. Tap any past day to toggle completion.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            YearMonthHeatmap(
              year: currentYear,
              completionKeys: controller.selectedCompletions.toSet(),
              onDateTap: controller.toggleDay,
            ),
          ],
        );
      }),
    );
  }

  int _completionsForYear(Set<String> keys, int year) {
    var count = 0;
    for (final key in keys) {
      final date = AppDate.parseStorageKey(key);
      if (date.year == year) {
        count++;
      }
    }
    return count;
  }
}

class _TopPanel extends StatelessWidget {
  const _TopPanel({
    required this.todayCompleted,
    required this.onToggleToday,
    required this.todayLabel,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.thisYearCount,
    required this.last30DaysCount,
  });

  final bool todayCompleted;
  final VoidCallback onToggleToday;
  final String todayLabel;
  final int currentStreak;
  final int longestStreak;
  final int totalCompletions;
  final int thisYearCount;
  final int last30DaysCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradientEnd =
        Color.lerp(
          theme.colorScheme.primary,
          theme.colorScheme.tertiary,
          0.4,
        ) ??
        theme.colorScheme.primary;
    final gradientMid = Color.lerp(
      theme.colorScheme.primary,
      gradientEnd,
      0.5,
    )!;
    final foreground =
        ThemeData.estimateBrightnessForColor(gradientMid) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  todayCompleted
                      ? 'Marked complete for today'
                      : 'Today is still open',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: onToggleToday,
                icon: Icon(
                  todayCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
                label: Text(todayCompleted ? 'Completed' : 'Mark done'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            todayLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TopMetric(
                label: 'Current streak',
                value: '${currentStreak}d',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Longest streak',
                value: '${longestStreak}d',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Total logs',
                value: '$totalCompletions',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'This year',
                value: '$thisYearCount',
                foreground: foreground,
              ),
              _TopMetric(
                label: 'Last 30 days',
                value: '$last30DaysCount',
                foreground: foreground,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopMetric extends StatelessWidget {
  const _TopMetric({
    required this.label,
    required this.value,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: foreground.withValues(alpha: 0.12),
      ),
      child: Text(
        '$value $label',
        style: theme.textTheme.labelLarge?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
