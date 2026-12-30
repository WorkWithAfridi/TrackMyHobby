# Track My Hobby UI upgrade plan

Status: implemented in the working tree; device visual and platform-interaction review remains outstanding.
Basis: source audit of all screens, shared widgets, theme controller, README, and release tracker at `d7cd31e`, plus the supplied screenshot. This is a source-level audit; device rendering and interaction have not been assessed.

## 1. Design direction

Make the app feel like a personal activity journal: warm paper, strong black typography, generous margins, circular calendar marks, and a small vivid accent. The screenshot's appeal comes from composition and restraint. Changing the seed color alone will not achieve it.

Carry across:

- An oversized day number as the signature element on date-led screens.
- Heavy, tightly set headings alongside quieter month/year metadata.
- An uninterrupted warm neutral canvas with very few raised surfaces.
- Circular days that make consistency visible as a pattern.
- Orange used sparingly for the current moment and active controls.
- Thin rules, small metadata, and simple outlined circular controls.

Adapt for this app:

- Home serves multiple hobbies; its primary content must remain the actionable hobby list.
- The hobby detail screen is the strongest match for the screenshot's single calendar composition.
- Keep readable dates, visible action labels, and accessible contrast. The reference's tiny low-contrast labels are not a usability target.
- Use existing completion, reflection, and reminder data. The screenshot's word count and “Contexts / Focus” destinations do not map to existing functionality.
- Keep supportive copy brief: “A little time for what you love.” Empty days are neutral, without failure labels or red warnings.

## 2. Screen audit and proposed changes

| Screen / surface | Current source findings | Upgrade |
| --- | --- | --- |
| Splash — `lib/views/splash_page.dart` | Full-screen gradient, halo, logo badge, multiple copy lines, loader; fixed 1.6-second timer. | Paper canvas, existing brand mark, bold wordmark, one quiet privacy line. Small loading indicator only while needed. Review artificial delay separately from visual styling. |
| Onboarding — `lib/views/onboarding_page.dart` | Four pages with glow orbs, gradient icon blocks, large hero cards, two supporting cards per page, and substantial copy. | Keep the four topics and skip/continue flow. Give each page one typographic headline, one sentence, and a simple dot-based illustration demonstrating logging, rhythm, reminders, or local ownership. Scrollable at larger text sizes. |
| Dashboard — `lib/views/home_page.dart` | Status-chip row, headline/subheadline, momentum hero, repeated completion summaries, and large hobby cards containing badges, metrics, progress bars, and mini calendars. | Date-led masthead, one completion summary, flat reorderable hobby rows, and direct completion controls. Move detailed history into hobby detail. Keep settings and add-hobby clearly reachable. |
| Hobby detail — `lib/views/hobby_detail_page.dart` | Dense top panel mixes description, completion, reflections, streaks, totals, time windows, and reminders before the current-month calendar; additional records panel repeats context. | Make this the reference-inspired flagship: hobby name, large date, month/weekday, clear completion action, dot calendar, restrained monthly statistics, reflections, then secondary history/reminder details. |
| All records — `_CalendarPage` in `hobby_detail_page.dart` | A bordered parent container wraps explanatory copy, year dropdown, and all twelve month cards with embedded reflection rows. | Large year heading, compact year picker, flat monthly sections, shared dot calendar, and dated reflection rows. Retain full-year browsing and direct entry editing. Avoid repeated instructions and nested card framing. |
| Create / edit hobby — `lib/views/hobby_editor_page.dart` | Promotional gradient hero precedes fields; rounded form surfaces, reminder panel, permission feedback, and delete action. | Clear title, name field, optional description, ruled reminder section with switch/time, one save action, and separated delete action. Keep validation and permission feedback visible beside the relevant control. |
| Daily reflection — `lib/views/log_entry_editor_page.dart` | Large gradient introduction and explanation compete with the text field; save and remove completion are both large bottom actions. Header copy says “today” even when editing another date. | Date/hobby metadata, “Reflection” heading, generous writing area, one primary save/mark-done action, and quieter “Mark not done” action. Use date-accurate copy for historical logs. Keyboard must leave save reachable. |
| Settings — `lib/views/settings_page.dart` | Promotional hero, separate cards, long descriptions, and trailing tonal buttons. | Typographic heading and simple grouped rows: Appearance, Backup, Restore, Reset. Keep file format/save/share choices, progress, errors, and replacement consequences explicit. Reset stays visually separated. |
| Appearance — `lib/views/theme_settings_page.dart` | Mode selector followed by eleven separate palette cards with two small swatches each. | Live preview showing date/dots/button, System/Light/Dark selector, compact labelled accent choices. Clear selection semantics. Existing saved palette IDs and mode continue to work. |
| Calendar components — `lib/widgets/year_month_heatmap.dart`, `_MiniMonthHeatmap` in home | Numbered square cells with multiple treatments; current month and year share one implementation, while dashboard renders a separate miniature version. | One shared day-state vocabulary and reusable circular calendar primitives. Interactive calendar dates retain visible numerals. Any retained miniature calendar is decorative and uses the same state rules. |
| Dialogs and transient UI | Custom gradient reset dialog, standard delete dialog, backup choice surfaces, snackbars, native time/file/share flows. | Consistent neutral dialogs, typography, spacing, and action order; concise outcome messages. Style Flutter time picker through theme; respect platform file/share UI. |
| Legacy widgets — `lib/widgets/heatmap.dart`, `hobby_name_dialog.dart` | No active call sites found in `lib`; older square heatmap and gradient dialog remain in repository. | Confirm unused before implementation cleanup. Do not spend redesign effort on unreachable surfaces; remove separately if appropriate. |

## 3. Proposed screen composition

### Home

Reading order:

1. Small Track My Hobby wordmark; labelled/semantic settings and circular add control.
2. Large day number, with month/year and weekday adjacent or below. Target 88–112 logical pixels on ordinary phones, scaled down when space is constrained.
3. “2 of 5 hobbies today” and one short supportive sentence.
4. “Your hobbies” with a visible reorder affordance.
5. Flat hobby rows divided by thin rules: name, optional one-line context, reminder time when enabled, and a trailing 48-pixel completion control. Show “Done” / “Mark done” alongside the state marker.

The date is smaller than on the flagship detail screen so the first hobby remains visible on a typical phone. Remove the momentum hero, repeated totals, per-row progress bars, and metric-chip collection. Existing streak/total data remains available in details. Keep reflection access through detail; optionally show one short note preview in the row when today's note exists.

Row tap opens details. Completion has its own hit region and never also navigates. Preserve reorder persistence and vibration; supply accessible move-up/move-down actions alongside drag interaction. At large text sizes, metadata wraps and the completion control gets its own aligned space.

### Hobby detail

Reading order:

1. Back control, hobby name, edit control.
2. Oversized current day, uppercase month, quieter year and weekday. Target 112–144 logical pixels with responsive bounds.
3. Clearly labelled “Mark done” / “Completed” control; keep its existing quick-toggle behavior.
4. Current month dot calendar with month/year header and weekday labels.
5. Compact line: monthly completions and monthly reflections, with scope explicitly labelled.
6. Today's reflection or a subtle “Add reflection” link when completed without a note; dated monthly reflection rows beneath.
7. “View all records” row; compact current/best streak and total sessions; reminder time and next scheduled reminder/countdown.

On a short viewport, prioritize completion and allow everything else to scroll. The oversized date must not force an unreachable primary action. Hobby names can wrap; they must not shrink into tiny type.

### Records

Use the same calendar and reflection rows as detail. Start with year and picker, followed by January–December sections. Month names and counts form the section headers; thin rules separate months. Preserve all reflection access without clipping notes into unreadable fragments. Tapping a reflection opens the existing editor with full text.

Use a lazy month list on phones if practical. On wider layouts, use columns only when each interactive calendar can retain adequate touch targets; compact overview calendars should open a full-size month rather than squeeze editable dates.

### Editors and settings

Treat editors as quiet workspaces: useful fields first, compact contextual metadata, no introductory hero. Save remains visually dominant. On reflection save, an empty note still completes the day; saving an existing entry still updates its note. Marking not done retains current removal semantics.

Treat settings as a short index with clear destinations and actions. Restore must continue to explain that it replaces local data. Do not imply a backup timestamp, cloud sync, or restore preview exists without implementing the underlying behavior.

## 4. Visual system

Provisional tokens, to be verified for contrast on rendered screens:

| Role | Light | Dark |
| --- | --- | --- |
| Canvas | `#E9E6DD` warm paper | `#191916` warm charcoal |
| Elevated surface / fields | `#F3F0E8` | `#242420` |
| Main text / completed dates | `#171715` | `#F0EDE5` |
| Secondary text | `#66645D` | `#B8B5AB` |
| Neutral day fill / separators | `#CCC9C0` | `#41413A` |
| Signature accent | `#F45B20` | `#FF7A47` |

Orange is a proposed signature accent for fresh installs. Retain all eleven saved palette IDs; apply their color to small accents on the new neutral system. Do not silently change existing users' selected palette or lighting mode. If a new default requires a new stored palette ID, add it explicitly and test the fallback path. Accent text and button foregrounds must be chosen by contrast; white on orange is not assumed safe.

Typography: trial a heavy grotesk such as Inter for display numerals/headings, a readable sans for body, and a restrained mono style for small counts/date metadata. Bundle the chosen fonts locally so offline first launch is consistent. Validate font assets/licenses before adoption. Suggested scale: display 88–144, page title 32–40, section title 20–24, body 16, metadata 12–14. Uppercase tracking belongs on short labels, not instructions or reflections.

Spacing: 4/8/12/16/24/32/48 scale, 20–24 phone page margins, larger gaps between sections than between related elements. Use flat surfaces and thin rules; reserve 12–16 corner radii for fields, sheets, and dialogs, with circles for date marks and icon controls. Routine content does not need shadows or gradients.

Motion: brief 120–200 ms state transitions, subtle completion change, restrained reorder elevation, normal route transitions. Honor reduced motion. Preserve existing haptics without making visual completion depend on vibration.

## 5. Calendar state and accessibility contract

Completion and selection are separate concepts:

| State | Treatment |
| --- | --- |
| Past/today, incomplete | Neutral filled circle, readable day numeral. No failure color. |
| Completed | Ink-filled circle with contrasting numeral; light ink in dark mode. |
| Today | Accent outline and “Today” semantics, independent of completion fill. |
| Selected date, if selection is introduced | Accent ring plus explicit selected-date label. Must not imply completion. |
| Has reflection | Small contrasting marker or notch within the cell, with “has reflection” semantics. |
| Future | Muted numeral/outline and disabled editing. |
| Outside month | Empty noninteractive slot. |

Keep visible day numbers as a deliberate usability adaptation of the screenshot. Use Monday-first alignment consistent with the current app. Render the actual 4/5/6 week count instead of forcing six rows for every month. Include a concise legend where needed.

Use 48-by-48 logical-pixel touch targets for interactive dates. On a 320-pixel viewport, seven columns cannot fit that target with normal margins: use a compact pattern overview plus a selected-date/accessible date-list control for editing, rather than silently shrinking hit areas. Recompute responsive records breakpoints from this requirement.

Screen readers announce full date, completion, today/selection, reflection presence, and disabled state. Do not put private reflection text into unsolicited announcements. Maintain 4.5:1 body-text contrast and 3:1 essential non-text control/state contrast. Support large text without clipped numerals, hidden labels, or fixed-height rows. Include keyboard focus and keyboard editing navigation where supported.

## 6. Implementation sequence

1. **Establish the visual foundation.** Add semantic tokens through a theme extension, spacing/type helpers, locally bundled fonts, and neutral Material component themes. Update `SettingsController.buildTheme()` while preserving preference keys. Build shared date masthead, icon action, ruled section, completion control, and reflection row widgets.
2. **Build the calendar and flagship detail page.** Extract shared month/date primitives, implement the state contract, rebuild detail composition, and verify existing callbacks. This establishes the design at the screen closest to the reference.
3. **Rebuild the dashboard.** Replace hero/card stacks with date masthead and compact reorderable rows; preserve completion, navigation, loading/empty states, reminder labels, and accessible reorder behavior.
4. **Upgrade records and editors.** Reuse the calendar, simplify full-year framing, rebuild hobby and reflection forms, style picker/dialog surfaces, and fix historical-date copy. A dedicated records-page file is reasonable if it keeps the detail change localized.
5. **Complete the system.** Upgrade settings/appearance, onboarding, splash, dialogs, backup choice sheets, snackbars, and empty/error states. Check all palettes in both modes; confirm legacy-widget reachability before cleanup.
6. **Validate and document the release.** Run analyzer/tests, conduct device checks, then update release notes to describe completed work. Capture before/after screens for the same sample data and viewport.

Scope: presentation, shared components, and small interaction/accessibility improvements. No database migration is expected. Existing `HobbyController` commands, snapshot formats, date helpers, and notification service behavior remain the integration contract. Any discovered need for persisted settings or new data gets a separate design/compatibility decision.

## 7. Validation and completion criteria

- Compare old and new dashboard/detail with identical data: fewer competing surfaces, one clear primary action, calendar rhythm visible, hobby list reached with less scrolling.
- Review every audited screen in light/dark, default and existing accent palettes, narrow/ordinary/wide viewports, and large text settings.
- Cover zero hobbies, many hobbies, long names/descriptions, no history, long reflection, completed without note, historical edit, reminders denied, loading, backup cancellation, and restore failure.
- Exercise daily completion and undo, optional-note save, reflection edit/removal, past-day logging, future-day restriction, detail-to-records navigation, accessible reorder, and persistence after restart.
- Check February/leap years, months beginning on each weekday, month/year transitions, and midnight refresh. Confirm today's accent does not falsely signal a logged day.
- Confirm reminder sync still follows completion/edit/restore behavior and retains the next-day scheduling rule. Export and restore existing JSON/Excel backups without changing format.
- Add focused widget tests for day-state semantics, completion hit regions versus navigation, large-text layouts, and key editor actions; calendar date-mapping tests should cover alignment and leap years. Use a small set of stable visual snapshots if the project adopts bundled fonts and a fixed rendering environment.
- Run `flutter analyze` and `flutter test` for implementation. Device checks are required for keyboard, notifications, haptics, time picker, file picker, and share sheets.

The visual upgrade is complete when every reachable app-owned surface follows the same neutral/type/dot vocabulary, daily logging remains direct, saved preferences still apply, and no tracking/backup/reminder behavior regresses.


## Implementation validation

- Rebuilt all reachable screens using the journal visual direction and shared date/calendar components.
- Inter is bundled locally with its SIL Open Font License. Existing palette IDs and saved lighting remain supported; Paper Orange is the fresh-install default.
- Seven automated tests pass, including saved appearance preferences, leap-day selection, disabled future dates, historical empty-note completion, and narrow large-text calendar editing.
- `flutter analyze --no-pub --no-fatal-infos` passes with no errors/warnings. The installed prerelease Flutter SDK emits informational deprecations for Material imports and the existing reorder callback API; API migration is outside this visual change.
- No changes to database, backup formats, or notification service. The dependency lock was refreshed by the installed Flutter SDK's test dependency resolution.
- Device screenshots, physical-device contrast review, notification/haptic/file/share integration checks, and broad palette/viewport review have not been performed. These remain release QA tasks.
- Implementation uses the Material color scheme as the semantic token layer. A separate theme extension was unnecessary for the current components. Records render lazily by month. Unused legacy widgets are retained to keep cleanup separate.
