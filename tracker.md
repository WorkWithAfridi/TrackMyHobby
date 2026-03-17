# Release Tracker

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
