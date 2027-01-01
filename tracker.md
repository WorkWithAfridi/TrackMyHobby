# Release Tracker

## v2.1.0 (build 2001) — Weekly goals, Insights and motion

### Added
- Fluid motion: staggered fade-in lists, animated progress bar and charts, a tactile check-off with a ring pulse, count-up stats, and a gentle page transition. Motion honours the system reduce-motion setting.
- Celebrations: a confetti burst and a short message for streak milestones, session milestones and weekly goals met, plus an all-done note for the day.
- A rotating, supportive line under the date on Today.
- Weekly hobbies show their best run of weeks on target instead of a best day streak.
- Weekly goals: each hobby can aim for 1–6 days a week or every day. Non-daily hobbies track weeks on target, and an unfinished week never breaks the run.
- Pause and resume hobbies. Paused hobbies keep their history but leave Today, widgets and reminders.
- Insights tab with weekly and monthly totals, 30-day consistency against goals, strongest weekday, a 12-week rhythm and per-hobby progress.
- Journal tab listing every reflection across hobbies, with search and per-hobby filters.
- Bottom navigation for Today, Insights and Journal.

### Updated
- Today rows now have a one-tap check circle, this week's dots and weekly progress, plus a progress bar for the day.
- Hobby details show this week's strip and headline stats.
- Database schema v6 (`weekly_goal`, `archived`); JSON backup format v5 and Excel `weekly_goal`/`archived` columns. Older backups restore as daily, unpaused hobbies.

### Fixed
- Singular copy for one session and one week on target.
- Garbled punctuation (`â€¦`, `Â·`) on the hobby detail and editor screens.

## v2.0.0 (build 2000) — Journal UI refresh

### Updated
- Replaced gradient heroes and dense dashboard cards with warm neutral surfaces, bold date typography, and compact reorderable hobby rows.
- Added circular month calendars with independent today/completion states, reflection indicators, and a date picker for narrow layouts.
- Simplified hobby details, full-year records, hobby/reflection editors, settings, appearance, onboarding, and splash.
- Added Paper Orange for fresh installs while retaining existing saved palette and lighting preferences.
- Bundled the Inter font and its SIL Open Font License for offline typography.
- Added accessible hobby move actions and focused calendar, editor, and preference regression tests.

### Added
- Added Android home screen widgets for one hobby’s month calendar and recent activity across hobbies.

### Fixed
- Restored readable hour and minute digits in the reminder time picker.

### Validation
- Verified widget pinning, calendar updates, and reminder time entry on the Android emulator.


## v1.1.1 - 2026-03-26

### Added
- Added daily logging and reflection capture so each completed hobby session can include optional notes.
- Added a dedicated records flow from the hobby detail page:
  - current month calendar remains visible on the detail screen
  - `View all records` opens a full-year records screen
- Added per-month embedded reflection rows directly under calendar cards in both:
  - the current month section on the hobby detail page
  - the yearly records screen
- Added clearer reflection interaction cues in month cards:
  - bold `Reflections` header
  - helper text explaining that tapping opens the full reflection
  - bolded date prefix and trailing chevron on each row
- Added a small detail-page nudge to encourage adding a reflection when today is marked complete without a note.
- Added reflection insight chips on dashboard hobby cards to surface today’s note or the latest saved reflection.
- Added a refreshed app icon.

### Updated
- Updated the hobby detail page so the top `Completed` / `Mark done` control behaves as a quick toggle instead of opening the reflection editor.
- Updated calendar date interactions so tapping a logged date opens the edit page directly.
- Updated the daily log editor to use a single completion action:
  - if the text field is empty, the day is still marked done
  - if text is entered, the reflection is saved automatically with the completion
- Updated the fresh-start theme defaults to:
  - `Slate` as the default palette
  - `System` as the default theme mode
- Updated startup behavior so existing users keep their saved theme and mode preferences unchanged.

### Fixed
- Fixed dark mode color issues in the splash screen by replacing overly bright gradients and overlays with theme-aware dark styling.
- Fixed dark mode onboarding surfaces, glow colors, and card backgrounds so the onboarding flow remains readable and visually consistent.

## v1.1.0 - 2026-03-26

### Added
- Added drag-and-drop sorting for hobby cards on the dashboard.
- Added persistent custom hobby ordering so each user’s preferred card order is saved locally.
- Added backup and restore support for saved hobby order in both JSON and Excel exports/imports.
- Added vibration feedback for dashboard card sorting:
  - vibration when dragging starts
  - vibration when a card is dropped
- Added vibration feedback for completion toggles:
  - `Done today` / `Not done` chips on the dashboard
  - `Completed` / `Mark done` controls and heatmap day taps on the hobby detail page
- Added explicit device vibration support through the `vibration` package, including Android vibration permission.

### Updated
- Updated the dashboard so hobby cards can be reordered without leaving the home screen.
- Updated card order loading to respect saved `sort_order` instead of creation time.
- Updated newly created hobbies to be appended to the end of the user’s current custom order.
- Updated the dragged hobby card presentation so it matches the normal card styling more closely during reordering.

### Fixed
- Fixed hobby card spacing so dashboard cards align better with the `Today's Momentum` panel.
- Fixed drag-state visual glitches that introduced extra proxy backgrounds, odd borders, and clipped shadows while reordering.
- Fixed inconsistent haptic feedback by switching from generic Flutter haptics to explicit device vibration support.

## v1.0.1 - 2026-03-17

### Added
- Full visual refresh across the app with more modern layouts, richer gradients, improved spacing, and cleaner component styling.
- Upgraded global typography using Google Fonts with a richer display/body pairing for a more modern, premium feel.
- Redesigned splash, onboarding, dashboard, hobby detail, and hobby editor screens with smarter copy and stronger visual hierarchy.
- Added a new full-screen hobby create/edit flow to replace the old dialog-based form.
- Added per-hobby reminder settings with enable/disable control and time selection.
- Added local notification support for hobby reminders.
- Added reminder-aware scheduling so notifications only fire when a hobby is still not completed for the current day.
- Added automatic reminder resync on app resume and day rollover to keep schedules current.
- Added reminder visibility across the app:
  - reminder status in the hobby editor
  - reminder chip on hobby cards
  - reminder status, next scheduled reminder, and countdown in the hobby detail screen
- Added onboarding content to market the reminder system and explain how smart notifications behave.
- Added backup and restore support for reminder settings in both JSON and Excel exports/imports.
- Added Android notification scheduling setup, including required manifest and desugaring configuration.

### Updated
- Hobby cards now separate badge toggling from card navigation:
  - tapping `Done today` / `Not done` toggles completion
  - tapping the card opens the detail page
- Hobby list toggling now updates locally without reloading the whole screen.
- Dashboard now includes smarter status chips, more contextual daily messaging, and a more guided momentum panel.
- Edit flow now includes delete inside the full-screen editor instead of the detail page app bar.
- Splash screen loading glow layout was adjusted so the halo is no longer clipped.

### Fixed
- Restored proper persistence for `ThemeMode.system`.
- Fixed Android debug/release build compatibility for notifications by enabling core library desugaring.
