import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_date.dart';
import '../utils/hobby_stats.dart';
import 'motion.dart';

class DateMasthead extends StatelessWidget {
  const DateMasthead({super.key, required this.date, this.large = false});
  final DateTime date;
  final bool large;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JournalNumeral('${date.day}'.padLeft(2, '0'), size: large ? 136 : 100),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 24,
          children: [
            Text(
              '${AppDate.monthLabel(date.month).toUpperCase()} ${date.year}',
              style: theme.textTheme.titleLarge,
            ),
            Text(
              AppDate.weekdays[date.weekday - 1],
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class JournalHeading extends StatelessWidget {
  const JournalHeading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 16),
    child: Text(text, style: Theme.of(context).textTheme.headlineLarge),
  );
}

/// Keeps oversized editorial numerals out of Material's component text styles.
class JournalNumeral extends StatelessWidget {
  const JournalNumeral(this.text, {super.key, required this.size});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
        fontSize: size,
        height: 0.95,
        fontWeight: FontWeight.w900,
        letterSpacing: -size * 0.06,
      ),
    ),
  );
}

class JournalWordmark extends StatelessWidget {
  const JournalWordmark({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: 10),
        const Text('Track My Hobby'),
      ],
    ),
  );
}

/// Monday-to-Sunday dots for the current week, matching the calendars:
/// filled = done, ring = today, outline = still ahead.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.completionKeys,
    required this.today,
    this.showLabels = false,
    this.dotSize = 28,
  });

  final Set<String> completionKeys;
  final DateTime today;
  final bool showLabels;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = HobbyStats.weekDays(today);
    final todayOnly = AppDate.dateOnly(today);
    final done = days
        .where((d) => completionKeys.contains(AppDate.storageKey(d)))
        .length;
    return Semantics(
      label: '$done of 7 days done this week',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: showLabels
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          for (final day in days)
            Padding(
              padding: EdgeInsets.only(right: showLabels ? 0 : dotSize * 0.25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dot(
                    scheme,
                    completed: completionKeys.contains(AppDate.storageKey(day)),
                    isToday: day == todayOnly,
                    future: day.isAfter(todayOnly),
                  ),
                  if (showLabels) ...[
                    const SizedBox(height: 6),
                    Text(
                      AppDate.weekdays[day.weekday - 1].substring(0, 1),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot(
    ColorScheme scheme, {
    required bool completed,
    required bool isToday,
    required bool future,
  }) => AnimatedContainer(
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutBack,
    width: dotSize,
    height: dotSize,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: completed
          ? scheme.primary
          : future
          ? Colors.transparent
          : scheme.surfaceContainerHighest,
      border: Border.all(
        color: isToday
            ? scheme.secondary
            : future
            ? scheme.outlineVariant
            : Colors.transparent,
        width: isToday ? 2.5 : 1,
      ),
    ),
  );
}

/// A bold number with a quiet caption, used for streaks and totals.
class StatFigure extends StatelessWidget {
  const StatFigure({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CountUpText(
            value,
            builder: (context, text) => JournalNumeral(text, size: 40),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A large round one-tap check for logging today. Pops with a spring and
/// sends out an accent ring when it becomes done.
class CheckCircleButton extends StatefulWidget {
  const CheckCircleButton({
    super.key,
    required this.done,
    required this.label,
    required this.onPressed,
  });

  final bool done;
  final String label;
  final VoidCallback onPressed;

  @override
  State<CheckCircleButton> createState() => _CheckCircleButtonState();
}

class _CheckCircleButtonState extends State<CheckCircleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 1,
  );

  @override
  void didUpdateWidget(CheckCircleButton old) {
    super.didUpdateWidget(old);
    if (!old.done && widget.done && !reduceMotion(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = widget.done;
    return Semantics(
      container: true,
      button: true,
      checked: done,
      label: done
          ? '${widget.label} done today'
          : 'Mark ${widget.label} done today',
      excludeSemantics: true,
      child: InkResponse(
        onTap: widget.onPressed,
        radius: 28,
        child: SizedBox.square(
          dimension: 48,
          child: AnimatedBuilder(
            animation: _pop,
            builder: (context, child) {
              final t = _pop.value;
              final scale = 1 + 0.18 * math.sin(t * math.pi) * (1 - t * 0.5);
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (t < 1)
                    Container(
                      width: 48 + 36 * Curves.easeOut.transform(t),
                      height: 48 + 36 * Curves.easeOut.transform(t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.secondary.withValues(alpha: 1 - t),
                          width: 3 * (1 - t) + 0.5,
                        ),
                      ),
                    ),
                  Transform.scale(scale: scale, child: child),
                ],
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? scheme.primary : Colors.transparent,
                border: Border.all(
                  color: done ? scheme.primary : scheme.outline,
                  width: 2,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  Icons.check,
                  key: ValueKey(done),
                  size: 24,
                  color: done ? scheme.onPrimary : scheme.outlineVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
