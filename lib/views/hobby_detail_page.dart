import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../utils/app_date.dart';
import '../widgets/hobby_name_dialog.dart';
import '../widgets/year_month_heatmap.dart';

class HobbyDetailPage extends StatefulWidget {
  const HobbyDetailPage({
    super.key,
    required this.hobbyId,
    required this.hobbyName,
    required this.hobbyDescription,
  });

  final int hobbyId;
  final String hobbyName;
  final String hobbyDescription;

  @override
  State<HobbyDetailPage> createState() => _HobbyDetailPageState();
}

class _HobbyDetailPageState extends State<HobbyDetailPage> {
  late String _hobbyName;
  late String _hobbyDescription;
  late HobbyController _controller;

  @override
  void initState() {
    super.initState();
    _hobbyName = widget.hobbyName;
    _hobbyDescription = widget.hobbyDescription;
    _controller = Get.find<HobbyController>();
  }

  @override
  Widget build(BuildContext context) {
    final today = AppDate.dateOnly(DateTime.now());
    final currentYear = today.year;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_hobbyName),
        actions: [
          IconButton(
            tooltip: 'Edit hobby',
            onPressed: _showEditDialog,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete hobby',
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Obx(() {
        final insight = _controller.selectedInsight.value;
        final todayCompleted = _controller.isCompleted(today);
        final thisYear = _completionsForYear(
          _controller.selectedCompletions.toSet(),
          currentYear,
        );
        final last30 = _controller.completionsInLastDays(
          _controller.selectedCompletions.toSet(),
          30,
        );

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.scaffoldBackgroundColor,
                Color.lerp(
                  theme.scaffoldBackgroundColor,
                  theme.colorScheme.primary,
                  0.05,
                )!,
                theme.scaffoldBackgroundColor,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _TopPanel(
                hobbyName: _hobbyName,
                hobbyDescription: _hobbyDescription,
                todayCompleted: todayCompleted,
                onToggleToday: () => _controller.toggleDay(today),
                todayLabel: AppDate.prettyLabel(today),
                currentStreak: insight.currentStreak,
                longestStreak: insight.longestStreak,
                totalCompletions: insight.totalCompletions,
                thisYearCount: thisYear,
                last30DaysCount: last30,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: theme.colorScheme.surface.withValues(alpha: 0.72),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$currentYear Calendar Heatmap',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap any past day to mark progress. A full year view makes consistency feel tangible.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    YearMonthHeatmap(
                      year: currentYear,
                      completionKeys: _controller.selectedCompletions.toSet(),
                      onDateTap: _controller.toggleDay,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showEditDialog() async {
    final result = await showHobbyNameDialog(
      context: context,
      title: 'Edit hobby',
      subtitle: 'Update the hobby title shown across your dashboard.',
      confirmLabel: 'Save',
      icon: Icons.edit_outlined,
      initialName: _hobbyName,
      initialDescription: _hobbyDescription,
    );

    if (result == null) return;
    await _controller.updateHobby(
      hobbyId: widget.hobbyId,
      name: result.name,
      description: result.description,
    );
    if (!mounted) return;
    setState(() {
      _hobbyName = result.name;
      _hobbyDescription = result.description;
    });
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.surfaceContainerHigh,
                  theme.colorScheme.surfaceContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.delete_forever_outlined,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delete hobby?',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'This removes all logs for this hobby.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.error,
                            foregroundColor: theme.colorScheme.onError,
                          ),
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (shouldDelete == true) {
      await _controller.removeHobby(widget.hobbyId);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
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
    required this.hobbyName,
    required this.hobbyDescription,
    required this.todayCompleted,
    required this.onToggleToday,
    required this.todayLabel,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.thisYearCount,
    required this.last30DaysCount,
  });

  final String hobbyName;
  final String hobbyDescription;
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: foreground.withValues(alpha: 0.12),
            ),
            child: Text(
              'Focus Area',
              style: theme.textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hobbyName,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          if (hobbyDescription.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hobbyDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: foreground.withValues(alpha: 0.88),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todayCompleted
                          ? 'Marked complete for today'
                          : 'Today is still open',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      todayLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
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
