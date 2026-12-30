import 'package:flutter/material.dart';

import '../utils/app_date.dart';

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
