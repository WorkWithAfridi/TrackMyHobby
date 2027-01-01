import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/hobby_controller.dart';
import '../models/hobby_log_entry.dart';
import '../utils/app_date.dart';
import '../widgets/motion.dart';
import 'log_entry_editor_page.dart';

/// Every reflection across all hobbies, newest first, with search.
class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _controller = Get.find<HobbyController>();
  final _search = TextEditingController();
  String _query = '';
  int? _hobbyFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Journal'), titleSpacing: 24),
    body: Obx(() {
      final theme = Theme.of(context);
      final names = {
        for (final s in _controller.summaries) s.hobby.id: s.hobby.name,
      };
      final query = _query.trim().toLowerCase();
      final entries = <HobbyLogEntry>[
        for (final s in _controller.summaries)
          if (_hobbyFilter == null || _hobbyFilter == s.hobby.id)
            ...s.logEntries.values.where(
              (e) =>
                  e.hasNote &&
                  (query.isEmpty ||
                      e.note.toLowerCase().contains(query) ||
                      s.hobby.name.toLowerCase().contains(query)),
            ),
      ]..sort((a, b) => b.dateKey.compareTo(a.dateKey));
      final withNotes = _controller.summaries
          .where((s) => s.logEntries.values.any((e) => e.hasNote))
          .toList();

      final children = <Widget>[
        TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search reflections',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _search.clear();
                      _query = '';
                    }),
                  ),
          ),
        ),
        if (withNotes.length > 1) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _hobbyFilter == null,
                    onSelected: (_) => setState(() => _hobbyFilter = null),
                  ),
                ),
                for (final s in withNotes)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s.hobby.name),
                      selected: _hobbyFilter == s.hobby.id,
                      onSelected: (_) =>
                          setState(() => _hobbyFilter = s.hobby.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
      ];

      if (entries.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Text(
              query.isEmpty
                  ? 'No reflections yet. After a session, jot down a thought and it will live here.'
                  : 'No reflections match “${_query.trim()}”.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        );
      }

      String? lastMonth;
      var shown = 0;
      for (final entry in entries) {
        final date = entry.date;
        final month = AppDate.monthYearLabel(date.year, date.month);
        if (month != lastMonth) {
          lastMonth = month;
          children.add(
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              child: Text(
                month.toUpperCase(),
                style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 1.2),
              ),
            ),
          );
        }
        final hobbyName = names[entry.hobbyId] ?? '';
        children.add(
          FadeSlideIn(
            key: ValueKey('${entry.hobbyId}-${entry.dateKey}'),
            index: shown++,
            child: Column(
              children: [
                const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  title: Text(
                    '$hobbyName · ${AppDate.prettyLabel(date)}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(entry.note, style: theme.textTheme.bodyLarge),
                  ),
                  onTap: () => _edit(entry, hobbyName),
                ),
              ],
            ),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: children,
      );
    }),
  );

  Future<void> _edit(HobbyLogEntry entry, String hobbyName) async {
    final result = await showLogEntryEditorPage(
      context: context,
      hobbyName: hobbyName,
      date: entry.date,
      currentlyCompleted: true,
      initialNote: entry.note,
    );
    if (result == null) return;
    await _controller.saveDayLog(
      hobbyId: entry.hobbyId,
      date: entry.date,
      completed: result.action == LogEntryEditorAction.saveCompleted,
      note: result.note,
    );
  }
}
