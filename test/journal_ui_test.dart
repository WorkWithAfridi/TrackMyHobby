import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackmyhobby/controllers/settings_controller.dart';
import 'package:trackmyhobby/views/log_entry_editor_page.dart';
import 'package:trackmyhobby/widgets/year_month_heatmap.dart';

void main() {
  test('saved palette and lighting survive the visual upgrade', () async {
    SharedPreferences.setMockInitialValues({
      'theme_id': 'slate',
      'theme_mode': 'dark',
    });
    final settings = SettingsController();
    await settings.init();
    expect(settings.selectedThemeId.value, 'slate');
    expect(settings.themeMode.value, ThemeMode.dark);
  });

  testWidgets('leap day opens the correct date and future days stay disabled', (
    tester,
  ) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MonthHeatmapCard(
              title: 'February',
              year: 2024,
              month: 2,
              completionKeys: const {'2024-02-29'},
              notesByDateKey: const {'2024-02-29': 'A good session'},
              onDateTap: (d) => selected = d,
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('29'));
    await tester.tap(find.text('29'));
    expect(selected, DateTime(2024, 2, 29));
    expect(find.text('30'), findsNothing);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MonthHeatmapCard(
              title: 'January',
              year: 2100,
              month: 1,
              completionKeys: const {},
              notesByDateKey: const {},
              onDateTap: (d) => selected = d,
            ),
          ),
        ),
      ),
    );
    selected = null;
    await tester.tap(find.text('1'));
    expect(selected, isNull);
  });

  testWidgets('empty reflection still completes a historical day', (
    tester,
  ) async {
    LogEntryEditorResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showLogEntryEditorPage(
                  context: context,
                  hobbyName: 'Reading',
                  date: DateTime(2024, 2, 29),
                  currentlyCompleted: false,
                  initialNote: '',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('today'), findsNothing);
    await tester.ensureVisible(find.text('Mark done'));
    await tester.tap(find.text('Mark done'));
    await tester.pumpAndSettle();
    expect(result?.action, LogEntryEditorAction.saveCompleted);
    expect(result?.note, '');
  });

  testWidgets('narrow large-text calendar offers accessible date editing', (
    tester,
  ) async {
    tester.view.resetPhysicalSize();
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: MonthHeatmapCard(
                  title: 'February',
                  year: 2024,
                  month: 2,
                  completionKeys: const {},
                  notesByDateKey: const {},
                  onDateTap: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Choose a date to edit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
