import 'package:flutter/material.dart';

class HobbyDialogResult {
  const HobbyDialogResult({required this.name, required this.description});

  final String name;
  final String description;
}

Future<HobbyDialogResult?> showHobbyNameDialog({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String confirmLabel,
  required IconData icon,
  String initialName = '',
  String initialDescription = '',
}) async {
  return showDialog<HobbyDialogResult>(
    context: context,
    builder: (context) {
      return _HobbyNameDialog(
        title: title,
        subtitle: subtitle,
        confirmLabel: confirmLabel,
        icon: icon,
        initialName: initialName,
        initialDescription: initialDescription,
      );
    },
  );
}

class _HobbyNameDialog extends StatefulWidget {
  const _HobbyNameDialog({
    required this.title,
    required this.subtitle,
    required this.confirmLabel,
    required this.icon,
    required this.initialName,
    required this.initialDescription,
  });

  final String title;
  final String subtitle;
  final String confirmLabel;
  final IconData icon;
  final String initialName;
  final String initialDescription;

  @override
  State<_HobbyNameDialog> createState() => _HobbyNameDialogState();
}

class _HobbyNameDialogState extends State<_HobbyNameDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(
      HobbyDialogResult(
        name: trimmed,
        description: _descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.surface,
              Color.lerp(
                    theme.colorScheme.surface,
                    theme.colorScheme.primary,
                    0.06,
                  ) ??
                  theme.colorScheme.surfaceContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.tertiary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(widget.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle,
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
              TextField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                decoration: InputDecoration(
                  hintText: 'Hobby name',
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descriptionController,
                textInputAction: TextInputAction.done,
                minLines: 2,
                maxLines: 3,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: 'Description (optional)',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 30),
                    child: Icon(Icons.notes_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(widget.confirmLabel),
                    ),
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
