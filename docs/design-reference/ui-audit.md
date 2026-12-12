# CampusLife UI audit

Reassessment baseline is branch merge `84bfb2f`, which includes PR #32 at `c6d31e5` and PR #33's Assignment checklist at `5d8ddbe`. The reassessment used the original FigCraft archive and its 34 verified phone exports. [Reference inventory](README.md)

## Prioritized findings and disposition

| Priority | Surface | Reassessment and changes |
| --- | --- | --- |
| High | Courses | Added combinable class-day and project filters alongside search. Cards show scheduled days and times, an accent stripe, credits and activity summaries. The creation shortcut stays visible above the cards. |
| High | Course Details | All four tabs fit at 320dp, and longer course titles may wrap. The Assignments tab keeps the checked count and individual checklists, with an amber extension badge and a direct action that opens the existing extension sheet. |
| High | Notifications | PR #32 resolved the reminder icon semantics and shortened the English title. Timing controls now move below the content at narrow widths or larger text sizes. Opening the source and editing its timing remain separate actions. |
| Medium | Home and Profile | PR #32 resolved the header, card hierarchy and settings density. The follow-up improves light-theme deadline label contrast and distinguishes the backup row with its secondary accent. The live summary, saved settings and Profile edit and lock entry points remain available. |
| Medium | Timetable and Calendar | Timetable places the term in the app bar and gives the time its own line when long session metadata would crowd it. Calendar uses the shared card color and eliminates reserved space beneath the weekly grid. Monthly and weekly selection, filters, current-time marker and source routes remain available. |
| Medium | Semester, archive, Data Management and Global Search | Added styled back controls, a Semester subtitle and an archive term panel. Long archive room labels are bounded. Search uses direction-aware back navigation, mixed-script result text and activity-colored badges. Restore and other dialogs use the design surfaces and destructive palette. |
| Medium | Academic and Event details | Wrapped standalone metadata in the shared surface, exposed Assessment preparation with progress, and aligned Project Phase task rows with the Assignment checklist. Existing record actions, completion, reopening and reordering remain in their original routes. |
| Polish | Splash, onboarding and lock | Retained the existing brand asset and startup progression. Adjusted intro spacing, matched the System tile surface to the active theme and refined keypad glyph styling. System still follows the device preference when selected. |
| Polish | Extension sheet, end-Semester modal and forms | Used common dialog and sheet geometry, the dark destructive accent, and shared date and time controls in the Assignment form and a shared date control in the Project Phase form. The extension panel stacks on narrow layouts so the date picker, original deadline and reason remain readable. |
| Polish | Navigation and empty states | Reused the five original FigCraft glyph paths in the bottom bar. Added icon treatments to empty Courses, Timetable and Search states. Existing route semantics, names and direction are preserved. |

## Newly identified issues

- Global Search hard-coded a left-pointing back icon in Persian. It now uses the same direction-aware back control as the other detail headers.
- Long mixed-script Course names and Timetable metadata competed with trailing controls. Course headers can use two lines and narrow timetable cards give the time its own line.
- The extension sheet's date becomes cramped beside the original date when the calendar picker is added. Its responsive layout preserves both dates and the existing reason and validation controls.

## Scope and evidence

- Compared the phone frames and component library for primary navigation, all four Course tabs, activities and details, Semester and Data Management, Search, Notifications, startup and lock, forms, and overlays. Home has English FigCraft frames. Other English screens use the corresponding Persian frames as the composition reference. Screens without a phone frame use the shared design components.
- Used bundled fonts and checked Persian/RTL and English/LTR in light and dark at 320, 360, 393 and 412dp. Reused the archive exports, captured changed surfaces, and refreshed only the affected primary screens after the final navigation and layout adjustments. Form checks included a simulated keyboard inset.
- Kept the approved full monthly Calendar, live Semester totals and reminder data, explicit completion, default-off App Lock and real authentication, edit and create actions, and accessible touch targets. Material control states and platform back semantics support those interactions. FigCraft sample records, simulated system bars, and prototype authentication shortcuts remain reference material.
- Device keyboard behavior, OS reminder delivery, file-picker behavior and device biometrics require native verification. The visual review and automated interaction checks used Flutter's host runner.

## Validation

- The required Dart format check and Flutter analyzer passed. The full host suite passed 176 tests.
- A focused follow-up checked the final four-tab spacing across both themes and directions, along with Course filters, the inline deadline action and Assignment completion.
- The App Shell preference coverage now waits for the selected setting to persist before asserting the rebuilt interface. It passed in the full run.
