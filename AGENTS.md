# AGENTS.md

## Project Overview

Track My Hobby is a privacy-focused, offline-first Flutter app for tracking daily hobby completion, reminders, streaks, heatmaps, and short reflections. The app keeps user data local with SQLite and supports JSON/Excel backup and restore.

Primary product goals from `README.md`:

- Fast daily logging
- Clear progress visibility
- Gentle reminder support
- Local-first data ownership
- Emotionally supportive UX rather than punitive productivity mechanics

Current release context from `tracker.md`:

- `v1.1.1` added reflection notes and a fuller records flow
- `v1.1.0` added drag-and-drop hobby ordering with persistence
- `v1.0.1` added reminder scheduling and visual refreshes

## Stack

- Flutter / Dart
- GetX for dependency injection and reactive state
- `sqflite` for local persistence
- `shared_preferences` for onboarding and theme state
- `flutter_local_notifications` + `timezone` for reminders
- `file_picker`, `share_plus`, `path_provider`, `excel` for backup workflows
- `vibration` for tactile feedback

## Repo Map

- `lib/main.dart`: bootstraps services and registers GetX singletons
- `lib/controllers/`: app state and user flows
- `lib/data/database_service.dart`: SQLite schema, migrations, CRUD, import/export snapshot logic
- `lib/models/`: `Hobby`, `HobbyLogEntry`, `HobbyInsight`
- `lib/services/notification_service.dart`: reminder permissions and scheduling
- `lib/views/`: app screens
- `lib/widgets/`: heatmaps and shared UI pieces
- `lib/utils/app_date.dart`: date key formatting and reminder/date helpers
- `lib/utils/hobby_stats.dart`: pure weekly/goal/insight calculations (Monday-start weeks)
- `test/`: lightweight unit/widget coverage
- `tracker.md`: release history
- `SECRET/`: signing material; do not modify or expose unless explicitly asked

## Architecture Notes

### Startup flow

`main()` initializes in this order:

1. `DatabaseService.init()`
2. `NotificationService.init()`
3. `SettingsController.init()`
4. `AppFlowController.init()`
5. `AppFlowController.ensureDefaultHobbies()`
6. `Get.put(...)` singletons

The app starts at `SplashPage`, which routes into onboarding or home flow.

### State ownership

- `SettingsController` owns palette and theme mode state
- `AppFlowController` owns onboarding completion and default hobby seeding
- `HobbyController` is the central state coordinator for hobbies, log entries, streak insight, reorder persistence, and reminder resync

When changing hobby behavior, start in `HobbyController` and make sure UI, database state, and reminder scheduling still stay in sync.

### Data model

Important entities:

- `Hobby`: id, name, description, sort order, reminder settings, weekly goal (1-7), archived/paused flag, created time
- `HobbyLogEntry`: hobby/date completion with optional `note`
- `HobbyInsight`: derived totals and streaks, not persisted directly

Completion is stored by `date_key` in `YYYY-MM-DD` form. Use `AppDate.storageKey()` and `AppDate.parseStorageKey()` instead of inventing new date formatting.

### Persistence

`DatabaseService` currently uses database version `6` (adds `weekly_goal` and `archived` to `hobbies`).

Schema highlights:

- `hobbies` table stores reminder settings and `sort_order`
- `hobby_logs` stores unique `(hobby_id, date_key)` rows
- deleting a hobby cascades to log deletion

If you add persisted fields:

- update `onCreate`
- add a safe migration in `onUpgrade`
- update import/export code
- update model mapping code

### Reminders

Reminder behavior is intentionally smart:

- reminders are only scheduled when enabled and a time is set
- if today is already completed, the reminder moves to the next day
- `HobbyController.loadHobbies()` triggers a full reminder sync
- single-entry updates call reminder sync for that hobby
- app resume and midnight rollover also refresh schedules

If you touch completion logic or reminder fields, verify scheduling still behaves correctly.

### Backup and restore

Backup/restore lives in `lib/views/settings_page.dart`, while snapshot creation/import lives in `DatabaseService`.

Current formats:

- JSON
- Excel (`hobbies` and `logs` sheets)

Any schema change that affects hobbies/logs must be reflected in:

- `DatabaseService.exportSnapshot()`
- `DatabaseService.importSnapshot()`
- Excel build/parse helpers in `SettingsPage`

## UI Conventions

- The app uses Material 3 with theme generation from a seed color
- Typography uses Google Fonts (`Manrope` body, `Outfit` headings)
- Screens lean heavily on gradient hero cards, rounded surfaces, and supportive copy
- Navigation is primarily `Navigator.of(context).push(...)`, not GetX route APIs

When editing UI, preserve the product tone from the README: warm, encouraging, and non-punitive.

## Testing and Validation

Useful commands:

```bash
flutter pub get
flutter analyze
flutter test
```

Current automated coverage is light. When changing logic, prefer adding focused tests around:

- `AppDate` helpers
- `HobbyLogEntry` note behavior
- streak calculations in `HobbyController`
- import/export compatibility when schema changes

## Known High-Risk Areas

- Database migrations and backward compatibility
- Reminder rescheduling after completion toggles, restore, and app resume
- Backup/import format drift between DB schema and Excel/JSON handlers
- Date handling around local midnight and `date_key`
- Reordering logic and persisted `sort_order`

## Agent Working Guidance

- Read `README.md` and `tracker.md` before making feature-level changes
- Check whether a change affects all three layers: UI, controller, persistence
- Prefer small, localized changes over broad refactors in `lib/views/`
- Avoid touching generated platform files unless the task truly requires it
- Treat `SECRET/` and signing files as sensitive; do not print contents into chat
- Do not remove or reset local user data paths unless explicitly requested

## Good Entry Points

- New feature affecting hobby behavior: `lib/controllers/hobby_controller.dart`
- New persisted field: `lib/data/database_service.dart` plus related models/views
- Theme or visual system work: `lib/controllers/settings_controller.dart`
- Reminder issues: `lib/services/notification_service.dart`
- Reflection/calendar UX: `lib/views/hobby_detail_page.dart` and `lib/views/log_entry_editor_page.dart`
