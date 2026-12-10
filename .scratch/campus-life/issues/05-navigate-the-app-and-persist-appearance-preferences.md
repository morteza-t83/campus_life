# 05: Navigate the app and persist appearance preferences

**What to build:** Five reachable destinations, predictable back navigation, and persistent locale/theme/week-start choices.

**Blocked by:** [04: Create and reload the first active Semester](04-create-and-reload-the-first-active-semester.md)

**Status:** resolved

**Authorization:** Ticket 05 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R06/R11/R18; stories 3 (empty state), 4, 7, 42, 43, 54.

- [x] Home shows localized current date and active Semester; Home, Timetable, Courses, Calendar and Profile routes work with useful empty states. Supporting functionality is completed in later slices.
- [x] Actual bundled fonts, approved palette/components and typography appear in shell and settings controls; switching preferences updates direction, dates, labels and overlays and survives reload.
- [x] Focused widgets verify navigation, preference switching and narrow/reference widths; later tickets extend the same behavior to their surfaces.

## Comments

- 2026-12-10: Ticket 04 is resolved. Fetched origin, verified master was current at `3992a14`, and created `feat/05-navigation-preferences`. Only ticket 05 is implemented.
- Added five primary destinations with localized empty states, Home date/current Semester, Profile appearance controls and Semester navigation. System back from a primary destination returns Home; pushed Semester forms/screens use the existing Navigator behavior.
- Locale, theme and canonical week-start weekday persist through the existing atomic JSON store. Failed saves retain committed preferences and allow retry. Saturday remains the default; no academic records or sample data are seeded.
- Restored ignored B Nazanin assets from the documented local source and regenerated light/dark Figcraft reference frames using the existing installed CLI. No font substitutions or design-source edits.

## Verification

- Formatter check passed: 15 Dart files unchanged. `flutter analyze` passed with no issues. `flutter test` passed all 34 host tests; no device/emulator or APK build.
- New tests cover five destinations, system back to Home, live Persian-to-English direction changes, dark theme, weekday selection, and full app/store reconstruction at 320/360/393/412dp. Real temporary-file tests cover persistence with Semester preservation, invalid weekdays, failed save and retry.
- Existing 20 Semester widget tests continue to pass, including form creation, cancellation/back, error retry, long text and simulated keyboard in both locales/themes at all four widths.
- Inspected generated 412dp English dark Profile screenshot with actual fonts and icons against the reference component palette/spacing. Shell uses approved rounded bordered surfaces and primary colors; settings extend existing form controls for locale/week start. Later tickets supply populated dashboard, timetable/calendar, Course creation and Profile editing.
- `git diff --check` passed; staged file inspection excludes generated references, screenshots, local font binaries and unrelated files. Host checks do not establish device execution or iOS compatibility. Existing font distribution limitations remain.

- Code review against `3992a14`: Standards found one explicit Inter assignment issue; Spec found theme/navigation component geometry and an empty-state creation action issue. All were corrected and both reviewers confirmed resolution with no new actionable findings. Theme pills and full selected navigation tiles now follow the reference components. Language controls use localized labels and explicit Inter for English.
- Repeated formatter/analyzer/full suite after component fixes: passed, 34 host tests. Additional focused assertions verify Timetable/Calendar empty-state actions open creation and return to the same destination on back, plus the English option's explicit Inter style, at all four widths. Focused shell suite passed six tests. Inspected the regenerated dark Profile specimen with the corrected pills and full selected navigation tile.
