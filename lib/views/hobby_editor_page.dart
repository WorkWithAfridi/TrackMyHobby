import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/notification_service.dart';

enum HobbyEditorAction { save, delete }

class HobbyEditorResult {
  const HobbyEditorResult({
    required this.action,
    required this.name,
    required this.description,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    this.weeklyGoal = 7,
  });

  final HobbyEditorAction action;
  final String name;
  final String description;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;
  final int weeklyGoal;
}

class HobbyEditorPage extends StatefulWidget {
  const HobbyEditorPage({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.initialName,
    required this.initialDescription,
    required this.initialReminderEnabled,
    required this.initialReminderHour,
    required this.initialReminderMinute,
    this.initialWeeklyGoal = 7,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final String initialDescription;
  final bool initialReminderEnabled;
  final int? initialReminderHour;
  final int? initialReminderMinute;
  final int initialWeeklyGoal;

  @override
  State<HobbyEditorPage> createState() => _HobbyEditorPageState();
}

class _HobbyEditorPageState extends State<HobbyEditorPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;
  late int _weeklyGoal;
  bool _saving = false;

  bool get _isEditing => widget.initialName.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
    _reminderEnabled = widget.initialReminderEnabled;
    _weeklyGoal = widget.initialWeeklyGoal.clamp(1, 7);
    _reminderTime = TimeOfDay(
      hour: widget.initialReminderHour ?? 20,
      minute: widget.initialReminderMinute ?? 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Hobby name'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _descriptionController,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Description (optional)',
          ),
        ),
        const Divider(),
        Text('Weekly goal', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          _weeklyGoal == 7
              ? 'Every day.'
              : '$_weeklyGoal ${_weeklyGoal == 1 ? 'day' : 'days'} a week. Rest days never break your run.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var goal = 1; goal <= 7; goal++)
              ChoiceChip(
                label: Text(goal == 7 ? 'Daily' : '$goal×'),
                selected: _weeklyGoal == goal,
                onSelected: _saving
                    ? null
                    : (_) => setState(() => _weeklyGoal = goal),
              ),
          ],
        ),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Gentle reminder'),
          subtitle: const Text('Only when today is still incomplete.'),
          value: _reminderEnabled,
          onChanged: _saving
              ? null
              : (v) => setState(() => _reminderEnabled = v),
        ),
        if (_reminderEnabled)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reminder time'),
            trailing: Text(_reminderTime.format(context)),
            onTap: _pickTime,
          ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Saving…' : widget.submitLabel),
        ),
        if (_isEditing) ...[
          const Divider(),
          TextButton.icon(
            onPressed: _saving ? null : _confirmDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete this hobby'),
          ),
        ],
      ],
    ),
  );

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _submit() async {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a hobby name.')),
      );
      return;
    }

    setState(() => _saving = true);

    if (_reminderEnabled) {
      final granted = await Get.find<NotificationService>()
          .ensurePermissionsGranted();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notification permission is required to enable reminders.',
              ),
            ),
          );
        }
        if (mounted) {
          setState(() => _saving = false);
        }
        return;
      }
    }

    if (!mounted) return;
    Navigator.of(context).pop(
      HobbyEditorResult(
        action: HobbyEditorAction.save,
        name: trimmed,
        description: _descriptionController.text.trim(),
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderEnabled ? _reminderTime.hour : null,
        reminderMinute: _reminderEnabled ? _reminderTime.minute : null,
        weeklyGoal: _weeklyGoal,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Delete hobby?'),
          content: const Text(
            'This removes the hobby, its logs, and any reminder scheduled for it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;
    Navigator.of(context).pop(
      HobbyEditorResult(
        action: HobbyEditorAction.delete,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderEnabled ? _reminderTime.hour : null,
        reminderMinute: _reminderEnabled ? _reminderTime.minute : null,
        weeklyGoal: _weeklyGoal,
      ),
    );
  }
}
