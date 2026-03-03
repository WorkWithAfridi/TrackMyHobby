import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import 'hobby_detail_page.dart';
import 'settings_page.dart';

class HomePage extends GetView<HobbyController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track My Hobby'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _DashboardCard(controller: controller)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Text('Your Hobbies', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    Text(
                      '${controller.hobbyCount} total',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (controller.summaries.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                sliver: SliverList.separated(
                  itemCount: controller.summaries.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final summary = controller.summaries[index];
                    final insight = summary.insight;
                    final last30 = controller.completionsInLastDays(
                      summary.completionKeys,
                      30,
                    );
                    final doneToday = summary.completionKeys.contains(
                      AppDate.storageKey(DateTime.now()),
                    );

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        await controller.selectHobby(summary.hobby.id);
                        if (!context.mounted) return;
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                HobbyDetailPage(hobbyName: summary.hobby.name),
                          ),
                        );
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.surfaceContainerHigh,
                              theme.colorScheme.surfaceContainer,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      summary.hobby.name,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  _TodayBadge(doneToday: doneToday),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: 'Delete hobby',
                                    onPressed: () => _confirmDelete(
                                      context,
                                      summary.hobby.id,
                                    ),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _MetricChip(
                                    icon: Icons.local_fire_department_outlined,
                                    label: 'Current',
                                    value: '${insight.currentStreak}d',
                                  ),
                                  const SizedBox(width: 8),
                                  _MetricChip(
                                    icon: Icons.workspace_premium_outlined,
                                    label: 'Best',
                                    value: '${insight.longestStreak}d',
                                  ),
                                  const SizedBox(width: 8),
                                  _MetricChip(
                                    icon: Icons.check_circle_outline,
                                    label: 'Total',
                                    value: '${insight.totalCompletions}',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '$last30 / 30 days completed',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: math.min(last30 / 30, 1),
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              const SizedBox(height: 12),
                              _MiniMonthHeatmap(
                                completionKeys: summary.completionKeys,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Hobby'),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final textController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create hobby'),
          content: TextField(
            controller: textController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'e.g., Guitar practice',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) {
              controller.addHobby(textController.text);
              Navigator.of(context).pop();
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                controller.addHobby(textController.text);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, int hobbyId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete hobby?'),
          content: const Text(
            'This removes all logs for this hobby from local storage.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await controller.removeHobby(hobbyId);
    }
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.controller});

  final HobbyController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = controller.todayCompletionRate;
    final percent = (rate * 100).round();
    final gradientEnd =
        Color.lerp(
          theme.colorScheme.primary,
          theme.colorScheme.tertiary,
          0.45,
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Today\'s Momentum',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${controller.completedTodayCount}/${controller.hobbyCount} hobbies done today',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foreground.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: rate,
                  minHeight: 10,
                  backgroundColor: foreground.withValues(alpha: 0.22),
                  valueColor: AlwaysStoppedAnimation<Color>(foreground),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _DashboardPill(
                    label: 'Completion',
                    value: '$percent%',
                    icon: Icons.pie_chart_outline,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'Active streaks',
                    value: '${controller.activeStreakCount}',
                    icon: Icons.local_fire_department_outlined,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'Best streak',
                    value: '${controller.strongestCurrentStreak}d',
                    icon: Icons.bolt_outlined,
                    foreground: foreground,
                  ),
                  _DashboardPill(
                    label: 'All-time logs',
                    value: '${controller.totalCompletionsAcrossHobbies}',
                    icon: Icons.bar_chart_outlined,
                    foreground: foreground,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardPill extends StatelessWidget {
  const _DashboardPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.foreground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: foreground.withValues(alpha: 0.13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: theme.colorScheme.surface,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$label $value',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMonthHeatmap extends StatelessWidget {
  const _MiniMonthHeatmap({required this.completionKeys});

  final Set<String> completionKeys;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    const rowCount = 2;
    final columnCount = (daysInMonth / rowCount).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This month',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          primary: false,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            childAspectRatio: 1,
          ),
          itemCount: daysInMonth,
          itemBuilder: (context, index) {
            final day = index + 1;
            final date = DateTime(now.year, now.month, day);
            final done = completionKeys.contains(AppDate.storageKey(date));
            final isToday = AppDate.storageKey(date) == AppDate.storageKey(now);
            final isFuture = day > now.day;

            return Tooltip(
              message:
                  '${now.month}/$day ${done ? 'completed' : 'not completed'}',
              child: Container(
                decoration: BoxDecoration(
                  color: isFuture
                      ? theme.colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        )
                      : done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(1.5),
                  border: isToday
                      ? Border.all(
                          color: theme.colorScheme.tertiary,
                          width: 0.8,
                        )
                      : null,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TodayBadge extends StatelessWidget {
  const _TodayBadge({required this.doneToday});

  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: doneToday
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
      ),
      child: Text(
        doneToday ? 'Done today' : 'Not done',
        style: theme.textTheme.labelMedium?.copyWith(
          color: doneToday
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant),
          color: theme.colorScheme.surfaceContainerLow,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.track_changes,
                size: 42,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'No hobbies yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create your first hobby to begin daily tracking and build streak momentum.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
