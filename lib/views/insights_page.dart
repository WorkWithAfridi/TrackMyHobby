import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import '../utils/hobby_stats.dart';
import '../widgets/journal.dart';
import '../widgets/motion.dart';

/// A gentle look back: totals, consistency against each hobby's own goal,
/// the best day of the week and a 12-week rhythm.
class InsightsPage extends GetView<HobbyController> {
  const InsightsPage({super.key});

  static const _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights'), titleSpacing: 24),
    body: Obx(() {
      final theme = Theme.of(context);
      final active = controller.activeSummaries;
      final keySets = active.map((s) => s.completionKeys).toList();
      final now = DateTime.now();
      final today = AppDate.dateOnly(now);
      final weekTotal = keySets.fold(
        0,
        (sum, k) => sum + HobbyStats.completionsInWeek(k, today),
      );
      final monthStart = DateTime(today.year, today.month);
      final monthTotal = keySets.fold(
        0,
        (sum, k) => sum + HobbyStats.completionsBetween(k, monthStart, today),
      );
      final consistency = active.isEmpty
          ? 0.0
          : active
                    .map(
                      (s) => HobbyStats.consistency(
                        s.completionKeys,
                        s.hobby.weeklyGoal,
                      ),
                    )
                    .reduce((a, b) => a + b) /
                active.length;
      final weekdayCounts = HobbyStats.weekdayCounts(keySets);
      final bestCount = weekdayCounts.fold(0, (a, b) => a > b ? a : b);
      final bestDay = bestCount == 0
          ? null
          : _weekdayNames[weekdayCounts.indexOf(bestCount)];
      final weekly = HobbyStats.weeklyTotals(keySets, now: today);

      if (active.isEmpty) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            JournalHeading('Nothing to look back on yet.'),
            Text('Log a few sessions and your rhythm will start to show here.'),
          ],
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          Row(
            children: [
              Expanded(
                child: StatFigure(value: '$weekTotal', label: 'this week'),
              ),
              Expanded(
                child: StatFigure(value: '$monthTotal', label: 'this month'),
              ),
              Expanded(
                child: StatFigure(
                  value: '${(consistency * 100).round()}%',
                  label: 'of goals, 30 days',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (bestDay != null)
            Text(
              '$bestDay is your strongest day.',
              style: theme.textTheme.titleMedium,
            ),
          const JournalHeading('Last 12 weeks'),
          _WeeklyBars(totals: weekly),
          const JournalHeading('By hobby'),
          Text(
            'Last 30 days, measured against each hobby’s own weekly goal.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (final (i, summary) in active.indexed) ...[
            FadeSlideIn(
              index: i,
              child: _HobbyProgress(summary: summary, today: today),
            ),
            const SizedBox(height: 20),
          ],
          const JournalHeading('Days of the week'),
          _WeekdayBars(counts: weekdayCounts),
        ],
      );
    }),
  );
}

class _HobbyProgress extends StatelessWidget {
  const _HobbyProgress({required this.summary, required this.today});

  final HobbySummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hobby = summary.hobby;
    final keys = summary.completionKeys;
    final from = DateTime(today.year, today.month, today.day - 29);
    final done = HobbyStats.completionsBetween(keys, from, today);
    final expected = HobbyStats.expectedDays(hobby.weeklyGoal, 30).round();
    final share = HobbyStats.consistency(keys, hobby.weeklyGoal);
    final weeks = HobbyStats.weeksOnTarget(
      keys,
      hobby.weeklyGoal,
      since: hobby.createdAt,
    );
    final run = hobby.isDaily
        ? '${summary.insight.currentStreak}-day streak'
        : '$weeks ${weeks == 1 ? 'week' : 'weeks'} on target';
    return Semantics(
      label:
          '${hobby.name}: $done of about $expected sessions in 30 days, $run',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hobby.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('$done / $expected', style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: share),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${hobby.isDaily ? 'Daily' : '${hobby.weeklyGoal}× a week'} · $run',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple columns: ink for past weeks, accent for the current week.
class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({required this.totals});

  final List<int> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final peak = totals.fold(0, (a, b) => a > b ? a : b);
    return Semantics(
      label:
          'Sessions per week for the last 12 weeks: ${totals.join(', ')}. This week: ${totals.last}.',
      excludeSemantics: true,
      child: SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < totals.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        totals[i] == 0 ? '' : '${totals[i]}',
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: peak == 0 ? 0 : totals[i] / peak,
                        ),
                        duration: Duration(milliseconds: 500 + 45 * i),
                        curve: Curves.easeOutCubic,
                        builder: (context, f, child) =>
                            SizedBox(height: 4 + f * 112, child: child),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: i == totals.length - 1
                                ? scheme.secondary
                                : totals[i] == 0
                                ? scheme.surfaceContainerHighest
                                : scheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        i == totals.length - 1 ? 'Now' : '',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayBars extends StatelessWidget {
  const _WeekdayBars({required this.counts});

  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final peak = counts.fold(0, (a, b) => a > b ? a : b);
    return Column(
      children: [
        for (var i = 0; i < 7; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Semantics(
              label: '${InsightsPage._weekdayNames[i]}: ${counts[i]} sessions',
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      AppDate.weekdays[i],
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => Align(
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 0,
                            end: peak == 0 ? 0 : counts[i] / peak,
                          ),
                          duration: Duration(milliseconds: 500 + 60 * i),
                          curve: Curves.easeOutCubic,
                          builder: (context, f, child) => SizedBox(
                            height: 14,
                            width: 4 + f * (constraints.maxWidth - 4),
                            child: child,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: counts[i] == peak && peak > 0
                                  ? scheme.secondary
                                  : scheme.primary,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${counts[i]}',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
