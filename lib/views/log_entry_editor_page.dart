import 'package:flutter/material.dart';

import '../utils/app_date.dart';

enum LogEntryEditorAction { saveCompleted, clearCompleted }

class LogEntryEditorResult {
  const LogEntryEditorResult({required this.action, required this.note});

  final LogEntryEditorAction action;
  final String note;
}

Future<LogEntryEditorResult?> showLogEntryEditorPage({
  required BuildContext context,
  required String hobbyName,
  required DateTime date,
  required bool currentlyCompleted,
  required String initialNote,
}) {
  return Navigator.of(context).push<LogEntryEditorResult>(
    MaterialPageRoute(
      builder: (_) => LogEntryEditorPage(
        hobbyName: hobbyName,
        date: date,
        currentlyCompleted: currentlyCompleted,
        initialNote: initialNote,
      ),
    ),
  );
}

class LogEntryEditorPage extends StatefulWidget {
  const LogEntryEditorPage({
    super.key,
    required this.hobbyName,
    required this.date,
    required this.currentlyCompleted,
    required this.initialNote,
  });

  final String hobbyName;
  final DateTime date;
  final bool currentlyCompleted;
  final String initialNote;

  @override
  State<LogEntryEditorPage> createState() => _LogEntryEditorPageState();
}

class _LogEntryEditorPageState extends State<LogEntryEditorPage> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasExistingNote = widget.initialNote.trim().isNotEmpty;
    final title = widget.currentlyCompleted
        ? hasExistingNote
              ? 'Edit reflection'
              : 'Add reflection'
        : 'Log today\'s entry';
    final subtitle = widget.currentlyCompleted
        ? 'Update what this ${widget.hobbyName.toLowerCase()} session felt like, or remove the completion for ${AppDate.prettyLabel(widget.date)}.'
        : 'Mark ${AppDate.prettyLabel(widget.date)} as complete and optionally write a quick reflection.';

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Reflection')),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Container(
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
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      Color.lerp(
                            theme.colorScheme.primary,
                            theme.colorScheme.tertiary,
                            0.4,
                          ) ??
                          theme.colorScheme.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      blurRadius: 28,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: _HeroCopy(
                  title: title,
                  subtitle: subtitle,
                  hobbyName: widget.hobbyName,
                  date: widget.date,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: theme.colorScheme.surface.withValues(alpha: 0.78),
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
                      'Reflection',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Write a short note about what you did, how it felt, or why today mattered. Keep it brief and honest.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _noteController,
                      minLines: 8,
                      maxLines: 12,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText:
                            'Examples:\n- Read 18 pages before bed\n- Quick run, low energy but still showed up\n- Skipped distractions and finished a sketch',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.currentlyCompleted)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      const LogEntryEditorResult(
                        action: LogEntryEditorAction.clearCompleted,
                        note: '',
                      ),
                    );
                  },
                  child: const Text('Mark not done'),
                ),
              ),
            if (widget.currentlyCompleted) const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    LogEntryEditorResult(
                      action: LogEntryEditorAction.saveCompleted,
                      note: _noteController.text.trim(),
                    ),
                  );
                },
                child: Text(
                  widget.currentlyCompleted ? 'Save changes' : 'Mark done',
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.title,
    required this.subtitle,
    required this.hobbyName,
    required this.date,
  });

  final String title;
  final String subtitle;
  final String hobbyName;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        ThemeData.estimateBrightnessForColor(theme.colorScheme.primary) ==
            Brightness.dark
        ? Colors.white
        : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: foreground.withValues(alpha: 0.12),
          ),
          child: Text(
            AppDate.prettyLabel(date),
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          hobbyName,
          style: theme.textTheme.titleLarge?.copyWith(
            color: foreground.withValues(alpha: 0.96),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: foreground.withValues(alpha: 0.88),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
