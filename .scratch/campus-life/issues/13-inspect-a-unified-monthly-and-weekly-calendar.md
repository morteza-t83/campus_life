# 13: Inspect a unified monthly and weekly Calendar

**What to build:** Monthly and weekly localized Calendar with source-linked activity markers and selected-day list.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R10; stories 31–34.

- [ ] Show today/selection and Assignment effective deadlines, phase deadlines, Assessments/quizzes and Events with recognizable markers.
- [ ] Filter by activity type or Course; selecting an item opens its original record. Editing that record updates Calendar without creating copies.
- [ ] Host integration verifies extension/date moves, filters, source identity and Jalali/Gregorian dates across month boundaries.

- [ ] Switching modes preserves meaningful selection/filter state; week start, today and selected date follow preferences and locale.
- [ ] Weekly activity list/detail links agree with monthly mode after edits; verify week/month boundary dates and narrow layouts.
