import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart' as ex;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/hobby_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/database_service.dart';
import 'theme_settings_page.dart';

enum _BackupFormat { json, xlsx }

enum _BackupAction { share, save }

class _BackupChoice {
  const _BackupChoice({required this.format, required this.action});

  final _BackupFormat format;
  final _BackupAction action;
}

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hobbyController = Get.find<HobbyController>();
    final databaseService = Get.find<DatabaseService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Obx(() {
        final theme = Theme.of(context);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _HeroCard(
              title: 'Shape the app around your rhythm',
              subtitle:
                  'Tune the look, protect your data, and keep the experience feeling distinctly yours.',
            ),
            const SizedBox(height: 14),
            Text(
              'General',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Theme & appearance'),
                subtitle: Text(
                  '${controller.selectedPalette.label} palette • ${controller.themeModeLabel} mode',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ThemeSettingsPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Data',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.backup_outlined),
                title: const Text('Backup data'),
                subtitle: const Text(
                  'Export hobbies, reminders, and logs as JSON or Excel, then save or share the file.',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => _backupData(context, databaseService),
                  child: const Text('Backup'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.restore_page_outlined),
                title: const Text('Restore data'),
                subtitle: const Text(
                  'Import a backup and replace what is currently stored on this device.',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () =>
                      _restoreData(context, databaseService, hobbyController),
                  child: const Text('Restore'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: const Text('Reset all data'),
                subtitle: const Text(
                  'Remove every hobby, reminder, and activity log stored locally.',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => _confirmResetData(context, hobbyController),
                  child: const Text('Reset'),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _confirmResetData(
    BuildContext context,
    HobbyController hobbyController,
  ) async {
    final confirmed = await showDialog<bool>(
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
                              'Reset all data?',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'This will permanently remove every hobby and all completion history from local storage.',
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
                          child: const Text('Reset all'),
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

    if (confirmed == true) {
      await hobbyController.resetAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local hobby data has been reset.')),
      );
    }
  }

  Future<void> _backupData(
    BuildContext context,
    DatabaseService databaseService,
  ) async {
    try {
      final snapshot = await databaseService.exportSnapshot();
      if (!context.mounted) return;
      final choice = await _showBackupChoiceDialog(context);
      if (choice == null) return;

      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
      final extension = choice.format == _BackupFormat.json ? 'json' : 'xlsx';
      final defaultFileName = 'trackmyhobby_backup_$stamp.$extension';
      final bytes = choice.format == _BackupFormat.json
          ? utf8.encode(const JsonEncoder.withIndent('  ').convert(snapshot))
          : _buildExcelBackup(snapshot);

      if (choice.action == _BackupAction.share) {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$defaultFileName');
        await file.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles([XFile(file.path)]);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup file ready to share.')),
        );
        return;
      }

      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save backup file',
        fileName: defaultFileName,
        type: FileType.custom,
        allowedExtensions: [extension],
      );

      if (savePath == null) return;
      final file = File(savePath);
      await file.writeAsBytes(bytes, flush: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Backup saved to ${file.path}')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to create backup file.')),
      );
    }
  }

  Future<void> _restoreData(
    BuildContext context,
    DatabaseService databaseService,
    HobbyController hobbyController,
  ) async {
    final confirm = await _confirmRestoreDialog(context);
    if (confirm != true) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'xlsx'],
      );

      if (result == null || result.files.single.path == null) return;
      final path = result.files.single.path!;
      final bytes = await File(path).readAsBytes();
      final lowerPath = path.toLowerCase();
      final Map<String, dynamic> decoded;
      if (lowerPath.endsWith('.json')) {
        final raw = utf8.decode(bytes);
        final json = jsonDecode(raw);
        if (json is! Map<String, dynamic>) {
          throw const FormatException('Invalid JSON backup file.');
        }
        decoded = json;
      } else if (lowerPath.endsWith('.xlsx')) {
        decoded = _parseExcelBackup(bytes);
      } else {
        throw const FormatException('Unsupported backup file type.');
      }

      await databaseService.importSnapshot(decoded);
      await hobbyController.loadHobbies();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup restored successfully.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to restore backup data.')),
      );
    }
  }

  List<int> _buildExcelBackup(Map<String, Object?> snapshot) {
    final excel = ex.Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'hobbies') {
      excel.delete(defaultSheet);
    }

    final hobbiesSheet = excel['hobbies'];
    final logsSheet = excel['logs'];

    hobbiesSheet.appendRow([
      ex.TextCellValue('id'),
      ex.TextCellValue('name'),
      ex.TextCellValue('description'),
      ex.TextCellValue('reminder_enabled'),
      ex.TextCellValue('reminder_hour'),
      ex.TextCellValue('reminder_minute'),
      ex.TextCellValue('created_at'),
      ex.TextCellValue('sort_order'),
    ]);
    logsSheet.appendRow([
      ex.TextCellValue('id'),
      ex.TextCellValue('hobby_id'),
      ex.TextCellValue('date_key'),
      ex.TextCellValue('completed'),
      ex.TextCellValue('note'),
    ]);

    final hobbies = (snapshot['hobbies'] as List).cast<Map>();
    final logs = (snapshot['logs'] as List).cast<Map>();

    for (final row in hobbies) {
      hobbiesSheet.appendRow([
        ex.IntCellValue(_toInt(row['id'])),
        ex.TextCellValue('${row['name']}'),
        ex.TextCellValue('${row['description'] ?? ''}'),
        ex.IntCellValue(_toInt(row['reminder_enabled'] ?? 0)),
        ex.TextCellValue('${row['reminder_hour'] ?? ''}'),
        ex.TextCellValue('${row['reminder_minute'] ?? ''}'),
        ex.TextCellValue('${row['created_at']}'),
        ex.IntCellValue(_toInt(row['sort_order'] ?? 0)),
      ]);
    }

    for (final row in logs) {
      logsSheet.appendRow([
        ex.IntCellValue(_toInt(row['id'])),
        ex.IntCellValue(_toInt(row['hobby_id'])),
        ex.TextCellValue('${row['date_key']}'),
        ex.IntCellValue(_toInt(row['completed'])),
        ex.TextCellValue('${row['note'] ?? ''}'),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) {
      throw const FormatException('Failed to generate Excel backup.');
    }
    return bytes;
  }

  Map<String, dynamic> _parseExcelBackup(List<int> bytes) {
    final excel = ex.Excel.decodeBytes(bytes);
    final hobbiesTable = excel.tables['hobbies'];
    final logsTable = excel.tables['logs'];
    if (hobbiesTable == null || logsTable == null) {
      throw const FormatException('Invalid Excel backup format.');
    }

    final hobbies = <Map<String, Object?>>[];
    final logs = <Map<String, Object?>>[];

    for (var i = 1; i < hobbiesTable.rows.length; i++) {
      final row = hobbiesTable.rows[i];
      if (row.isEmpty) continue;
      hobbies.add({
        'id': _toInt(_cellValue(row, 0)),
        'name': '${_cellValue(row, 1)}',
        'description': '${_cellValue(row, 2) ?? ''}',
        'reminder_enabled': _toInt(_cellValue(row, 3) ?? 0),
        'reminder_hour': _nullableInt(_cellValue(row, 4)),
        'reminder_minute': _nullableInt(_cellValue(row, 5)),
        'created_at': '${_cellValue(row, 6)}',
        'sort_order': _toInt(_cellValue(row, 7) ?? (i - 1)),
      });
    }

    for (var i = 1; i < logsTable.rows.length; i++) {
      final row = logsTable.rows[i];
      if (row.isEmpty) continue;
      logs.add({
        'id': _toInt(_cellValue(row, 0)),
        'hobby_id': _toInt(_cellValue(row, 1)),
        'date_key': '${_cellValue(row, 2)}',
        'completed': _toInt(_cellValue(row, 3)),
        'note': '${_cellValue(row, 4) ?? ''}',
      });
    }

    return {
      'version': 4,
      'imported_at': DateTime.now().toIso8601String(),
      'hobbies': hobbies,
      'logs': logs,
    };
  }

  Object? _cellValue(List<ex.Data?> row, int index) {
    if (index >= row.length) return null;
    final cell = row[index];
    return cell?.value;
  }

  int _toInt(Object? value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is ex.IntCellValue) return value.value;
    final parsed = int.tryParse('$value');
    if (parsed == null) {
      throw const FormatException('Invalid numeric value in backup.');
    }
    return parsed;
  }

  int? _nullableInt(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    if (text.isEmpty) return null;
    return _toInt(value);
  }

  Future<_BackupChoice?> _showBackupChoiceDialog(BuildContext context) async {
    var format = _BackupFormat.json;
    var action = _BackupAction.share;

    return showDialog<_BackupChoice>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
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
                      Text(
                        'Create backup',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose format and whether to share or save the file.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<_BackupFormat>(
                        selected: {format},
                        segments: const [
                          ButtonSegment(
                            value: _BackupFormat.json,
                            label: Text('JSON'),
                          ),
                          ButtonSegment(
                            value: _BackupFormat.xlsx,
                            label: Text('Excel'),
                          ),
                        ],
                        onSelectionChanged: (selected) {
                          setState(() => format = selected.first);
                        },
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<_BackupAction>(
                        selected: {action},
                        segments: const [
                          ButtonSegment(
                            value: _BackupAction.share,
                            label: Text('Share'),
                          ),
                          ButtonSegment(
                            value: _BackupAction.save,
                            label: Text('Save'),
                          ),
                        ],
                        onSelectionChanged: (selected) {
                          setState(() => action = selected.first);
                        },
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
                              onPressed: () {
                                Navigator.of(context).pop(
                                  _BackupChoice(format: format, action: action),
                                );
                              },
                              child: const Text('Continue'),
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
      },
    );
  }

  Future<bool?> _confirmRestoreDialog(BuildContext context) async {
    return showDialog<bool>(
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
                          color: theme.colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.restore_page_outlined,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Restore backup?',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'This will replace your current hobbies and logs with data from a backup file.',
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
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Continue'),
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
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, gradientEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
