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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daily reflection')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          AppDate.prettyLabel(widget.date).toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 16),
        Text(
          widget.hobbyName,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 12),
        const Text('What would you like to remember?'),
        const SizedBox(height: 24),
        TextField(
          controller: _noteController,
          minLines: 8,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Reflection (optional)',
            alignLabelWithHint: true,
            hintText: 'A few words about your session…',
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            LogEntryEditorResult(
              action: LogEntryEditorAction.saveCompleted,
              note: _noteController.text.trim(),
            ),
          ),
          child: Text(widget.currentlyCompleted ? 'Save changes' : 'Mark done'),
        ),
        if (widget.currentlyCompleted)
          TextButton(
            onPressed: () => Navigator.of(context).pop(
              const LogEntryEditorResult(
                action: LogEntryEditorAction.clearCompleted,
                note: '',
              ),
            ),
            child: const Text('Mark not done'),
          ),
      ],
    ),
  );
}
