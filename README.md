# Track My Hobby

Track My Hobby is a privacy-focused, offline-first Flutter app for building consistency around the hobbies and routines that matter most.

Instead of trying to be a bloated productivity system, the app focuses on one thing: helping people return to meaningful activities every day, see their progress clearly, and stay gently supported with reminders, streaks, heatmaps, and simple daily check-ins.

## App preview

![Track My Hobby: make time for what you love](docs/play-store/feature-graphic-1024x500.png)

<p>
  <img src="docs/play-store/01-today.png" alt="Today screen with one-tap hobby check-ins and weekly dots" width="180">
  <img src="docs/play-store/02-celebrate.png" alt="Confetti burst and a weekly goal message after checking off Guitar" width="180">
  <img src="docs/play-store/03-rhythm.png" alt="Reading detail in dark mode with streaks and a month dot calendar" width="180">
  <img src="docs/play-store/04-weekly-goals.png" alt="Hobby editor with weekly goal choices from 1x to daily" width="180">
</p>
<p>
  <img src="docs/play-store/05-insights.png" alt="Insights with 12 weeks of sessions and strongest weekday" width="180">
  <img src="docs/play-store/06-journal.png" alt="Journal of reflections grouped by month with search and filters" width="180">
  <img src="docs/play-store/07-widgets.png" alt="Month calendar and All hobbies Android home screen widgets" width="180">
  <img src="docs/play-store/08-private.png" alt="Settings with local JSON and Excel backup and restore" width="180">
</p>

## Why This App Exists

A lot of habit apps feel either too clinical or too demanding. Track My Hobby is meant to feel lighter and more personal:

- quick daily logging
- strong visual feedback
- reminders that respect attention
- local-first storage
- flexible backup and restore
- a polished dashboard that makes momentum visible

## Current Features

### Daily tracking

- Create, edit, and delete hobbies.
- Mark hobbies as done for today directly from the dashboard.
- Set a weekly goal per hobby (1–6 days a week, or daily); rest days never break a weekly run.
- Pause a hobby to rest it without losing history, then resume it any time.
- Insights: weekly and monthly totals, consistency against goals, best weekday and a 12-week rhythm.
- Gentle celebrations: a confetti burst and a short message for streak and session milestones or a weekly goal met.
- Fluid motion throughout (staggered lists, animated charts and check-offs) that respects the system reduce-motion setting.
- Journal: search every reflection across all hobbies.
- Open any hobby to see richer detail and historical progress.
- Tap days in the yearly heatmap to backfill or correct progress.

### Progress visibility

- Dashboard summary with completion rate, active streaks, best streak, and total logs.
- Per-hobby cards with current streak, longest streak, total completions, and last 30 day progress.
- Hobby detail with a monthly dot calendar, full-year records, and reflections.
- Android home screen widgets for one hobby’s month or recent activity across all hobbies.
- Smart status messaging that changes based on how the day is going.

### Reminders

- Per-hobby reminder controls.
- Reminder time selection per hobby.
- Smart scheduling that only nudges the user if that hobby is still incomplete for the day.
- Reminder visibility across the dashboard, editor, and hobby detail screen.
- Reminder countdown and next scheduled reminder in the detail page.

### Personalization

- Multiple theme palettes.
- Light, dark, and system theme support.
- Onboarding flow for first-time users.
- Dashboard hobby card sorting with drag-and-drop.
- Persistent custom hobby ordering saved locally.

### Data ownership

- Offline-first local database using SQLite.
- Backup and restore in JSON.
- Backup and restore in Excel.
- Saved hobby order preserved in exports and imports.
- Reset-all-data option from settings.

### Interaction polish

- Smooth card-based dashboard UI.
- Vibration feedback for hobby sorting.
- Vibration feedback for completion toggles on the dashboard and detail page.

## Tech Stack

- Flutter
- Dart
- GetX for app state and flow wiring
- `sqflite` for local persistence
- `shared_preferences` for app settings and onboarding state
- `flutter_local_notifications` for local reminders
- `vibration` for richer tactile feedback
- `excel`, `file_picker`, `share_plus`, and `path_provider` for backup workflows

## Project Structure

The codebase is intentionally small and straightforward:

- `lib/views/` UI screens such as dashboard, details, onboarding, and settings
- `lib/controllers/` app state, settings, flow logic, and hobby behavior
- `lib/data/` local database access and backup snapshot logic
- `lib/services/` notifications and platform-facing app services
- `lib/models/` app data models
- `lib/widgets/` shared visual components like heatmaps
- `tracker.md` release notes and version history

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or VS Code with Flutter support
- A connected device, emulator, or simulator

### Install

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Android Java setup

Use JDK 21 for the current Gradle wrapper. If Flutter selects an incompatible
Java runtime from Android Studio, point Flutter at an installed JDK 21:

```bash
flutter config --jdk-dir="<path-to-jdk-21>"
flutter doctor -v
flutter build apk --debug
```

This setting applies to the local Flutter installation. Restart an open IDE if
it continues to use the previous Java runtime.

The Android build uses Gradle 9.5.0, Android Gradle Plugin 9.3.1, and Kotlin
2.4.20 to meet Flutter 3.50.1's build-tool requirements. Legacy Android/Kotlin
compatibility flags remain enabled for the current Flutter plugin dependencies.

Contributors can run or build a debug APK without a keystore. For a signed
release, keep a private `android/key.properties` file with `storeFile`,
`storePassword`, `keyAlias`, and `keyPassword`. Use an absolute keystore path,
or set `TRACKMYHOBBY_KEYSTORE` to override it for the current build. Without
local signing configuration, Android release builds are unsigned.

### Test

```bash
flutter analyze
flutter test
```

## Current Product Direction

Track My Hobby already solves the basics well: log today, see your progress, set reminders, and keep your data local. The next stage should make the app feel more meaningful, not just more complex.

That means future work should prioritize:

- helping users understand why they miss days
- making small wins feel more emotionally rewarding
- helping people return after a gap without guilt
- turning raw logs into insight, reflection, and momentum

## High-Value Features To Build Next

These are the kinds of features most likely to make the app more useful and more appreciated by real users.

### 1. Notes and reflections per day

Let users add a short note when they mark a hobby complete or skip a day.

Why users would value it:

- gives context to progress
- helps users remember what worked
- makes the app feel more personal and less mechanical

Examples:

- “Read 18 pages before bed”
- “Skipped because of travel”
- “Best workout this week”

### 2. Flexible goals instead of only binary completion

Some hobbies are better measured with quantity or time.

Why users would value it:

- reading, exercise, sketching, meditation, and language practice all benefit from richer logging
- users can define success in a way that matches the hobby

Examples:

- read 20 minutes
- practice guitar for 15 minutes
- draw one sketch
- workout for 30 minutes

### 3. Weekly and monthly insights

Add reflection summaries beyond streaks and totals.

Why users would value it:

- turns data into understanding
- gives users a reason to come back even when they are not logging in the moment

Examples:

- strongest day of the week
- most consistent hobby this month
- number of comeback days after missing a streak
- trend versus last week

### 4. Gentle recovery mode

Support users after they miss a few days instead of making the app feel punishing.

Why users would value it:

- reduces guilt
- improves long-term retention
- makes the product feel supportive rather than judgmental

Examples:

- “Restart small today”
- “Pick one easy hobby to get moving again”
- recovery streaks or comeback badges

### 5. Milestones and meaningful celebration

Celebrate progress beyond raw streak length.

Why users would value it:

- gives emotional reward
- makes consistency feel visible and memorable

Examples:

- first 7-day streak
- 25 total sessions
- 100 completions
- best month so far

### 6. Smarter reminder modes

Reminders are already useful, but they could feel more helpful and more human.

Why users would value it:

- makes reminders less repetitive
- better matches real life

Examples:

- weekday-only reminders
- weekend-only reminders
- reminder windows instead of exact times
- escalating reminders only if nothing is logged
- quiet days or skip-today mode

### 7. Categories and focus views

Let users group hobbies into areas like health, learning, creative work, or personal reset.

Why users would value it:

- keeps the dashboard manageable as the list grows
- makes the app feel more intentional

Examples:

- grouped dashboards
- filters by category
- “today’s focus” category view

### 8. Better backup confidence

Users appreciate knowing their data is safe.

Why users would value it:

- improves trust
- makes local-first design feel more dependable

Examples:

- last backup timestamp
- backup reminders
- import preview before overwrite
- duplicate-protection and conflict handling

### 9. Lightweight achievements or motivation history

Track important moments in the user’s journey.

Why users would value it:

- creates emotional continuity
- reminds users how far they have come

Examples:

- “You returned after 5 days away”
- “This is your best reading month”
- “You completed 3 hobbies in one day for the first time”

### 10. Accessibility and comfort improvements

These do not sound flashy, but users notice them immediately.

Why users would value it:

- easier use in daily life
- better reach across more people

Examples:

- larger text resilience
- stronger contrast options
- reduced motion option
- better screen reader labeling
- haptic settings toggle

## Product Principles For Future Work

When adding new features, this app will stay strongest if it keeps these principles:

- local-first by default
- fast to use every day
- emotionally supportive, not punitive
- visually clear without feeling noisy
- meaningful insights over vanity metrics

## Release Notes

See [tracker.md](./tracker.md) for version history and release notes.

## Contributing and license

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md)
for local setup and checks.

Track My Hobby is licensed under the [MIT License](LICENSE). The bundled Inter
font is licensed separately under the [SIL Open Font License](assets/fonts/OFL.txt).
