# 13: Inspect a unified monthly and weekly Calendar

**What to build:** Monthly and weekly localized Calendar with source-linked activity markers and selected-day list.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** resolved

**Authorization:** Ticket 13 explicitly authorized by the user.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R10; stories 31–34.

- [x] Show today/selection and Assignment effective deadlines, phase deadlines, Assessments/quizzes and Events with recognizable markers.
- [x] Filter by activity type or Course; selecting an item opens its original record. Editing that record updates Calendar without creating copies.
- [x] Host integration verifies extension/date moves, filters, source identity and Jalali/Gregorian dates across month boundaries.

- [x] Switching modes preserves meaningful selection/filter state; week start, today and selected date follow preferences and locale.
- [x] Weekly activity list/detail links agree with monthly mode after edits; verify week/month boundary dates and narrow layouts.

## Verification

- Dart format and Flutter analyze passed. The full Flutter host suite passed all 119 tests.
- Host flows verify each activity type opens its original record, combined type and Course filters, Assignment extension across a Gregorian month boundary in both modes, an Event date edit, persistence after reopen, and week start and selection across a Jalali month boundary.
- Inspected 412dp Persian light and dark host captures in both modes against the [Calendar reference](../../../docs/design-reference/README.md). Responsive host checks covered 320, 360, 393 and 412dp.
- The supplied reference shows a single week row. The monthly grid extends the same date cells, and period navigation, mode controls, Today and filters use the app's existing controls. The period heading sits inside the calendar card so it stays with its navigation controls. Type icons accompany the reference's color strips and times to distinguish the required activity types.
- Validation was host-only.
