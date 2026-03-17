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
  });

  final HobbyEditorAction action;
  final String name;
  final String description;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;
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
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final String initialDescription;
  final bool initialReminderEnabled;
  final int? initialReminderHour;
  final int? initialReminderMinute;

  @override
  State<HobbyEditorPage> createState() => _HobbyEditorPageState();
}

class _HobbyEditorPageState extends State<HobbyEditorPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;
  bool _saving = false;

  bool get _isEditing => widget.initialName.trim().isNotEmpty;

  String get _heroTitle =>
      _isEditing ? 'Refine your focus.' : 'Design a hobby you will return to.';

  String get _heroBody => _isEditing
      ? 'Tighten the name, sharpen the cue, and shape a reminder that actually fits your rhythm.'
      : 'A strong name and a clear cue make showing up feel easier. Build a space that feels worth opening again tomorrow.';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
    _reminderEnabled = widget.initialReminderEnabled;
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Container(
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
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      Color.lerp(
                            theme.colorScheme.primary,
                            theme.colorScheme.tertiary,
                            0.45,
                          ) ??
                          theme.colorScheme.primary,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.18),
                      blurRadius: 28,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      child: Text(
                        _isEditing ? 'Edit Mode' : 'New Hobby',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _heroTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _heroBody,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _HeroPill(
                          icon: Icons.auto_awesome_outlined,
                          label: _isEditing
                              ? 'Make it clearer'
                              : 'Name it well',
                        ),
                        _HeroPill(
                          icon: Icons.notifications_active_outlined,
                          label: _reminderEnabled
                              ? 'Reminder enabled'
                              : 'Optional reminder',
                        ),
                        _HeroPill(
                          icon: Icons.lock_outline_rounded,
                          label: 'Private on device',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identity',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Give this hobby a name that instantly tells future-you what showing up means.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'What do you want to keep showing up for?',
                        hintText: 'Reading, Sketching, Guitar, Evening Walk...',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      decoration: const InputDecoration(
                        labelText: 'What does a good session look like?',
                        hintText:
                            'Read 10 pages, practice chords for 20 minutes, sketch one idea...',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 50),
                          child: Icon(Icons.notes_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reminder rhythm',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Use reminders only when they help. The app will notify you at the chosen time, and only if this hobby is still undone today.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _reminderEnabled,
                          onChanged: (value) {
                            setState(() => _reminderEnabled = value);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InlineChip(
                          icon: _reminderEnabled
                              ? Icons.notifications_active
                              : Icons.notifications_off_outlined,
                          label: _reminderEnabled
                              ? 'Reminders on'
                              : 'Reminders off',
                        ),
                        if (_reminderEnabled)
                          _InlineChip(
                            icon: Icons.schedule_rounded,
                            label: _formatTimeOfDay(context, _reminderTime),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _reminderEnabled ? 1 : 0.55,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: _reminderEnabled ? _pickTime : null,
                        child: Ink(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            color: theme.colorScheme.surfaceContainerLow,
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: theme.colorScheme.primaryContainer,
                                ),
                                child: Icon(
                                  Icons.notifications_active_outlined,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Nudge me at',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTimeOfDay(context, _reminderTime),
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _reminderEnabled
                                          ? 'Only fires when today is still open.'
                                          : 'Turn reminders on to activate this.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : Text(
                        _isEditing ? 'Save the update' : 'Create this hobby',
                      ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete this hobby'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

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
      ),
    );
  }

  String _formatTimeOfDay(BuildContext context, TimeOfDay value) {
    return MaterialLocalizations.of(context).formatTimeOfDay(value);
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineChip extends StatelessWidget {
  const _InlineChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: theme.colorScheme.surface.withValues(alpha: 0.86),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: child,
    );
  }
}
