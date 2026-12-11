# 17: Find content through Global Search

**What to build:** Designed Global Search for the content represented in the supplied search design.

**Blocked by:** [07: Track Assignment work with explicit completion](07-track-assignment-work-with-explicit-completion.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 36.

- [x] Match the reference result categories/controls against canonical stored records, with useful empty/no-result states and original-detail navigation.
- [x] Edits and reloads update results consistently with Course/dashboard/Calendar; no duplicated search-only records. Verify representative queries and source routing.

**Recommended order (not a blocker):** After 13 for convenient consistency review. Search depends on source records and detail routes, not the Calendar UI.

## Verification

- Global Search opens from Courses. The existing inline Course filter remains available. Search uses the active Semester's Courses and related records plus independent Events, matching the scope of Courses, Dashboard and Calendar.
- The host search test checks persisted records after reopening storage, query normalization, category filtering, clear and no-result states, original-record routes, and a Course title edit reflected on return.
- Compared 412dp Persian light and dark captures against the two rendered Global Search references with the bundled fonts. Longer stored titles wrap and extend the result card. Timetable Session results use the stored Course title, weekday, time range and room to distinguish overlapping records. Filter chips can wrap at narrow widths. The runtime view lets the OS supply status-bar contents.
- The host layout test covers 320/360/393/412dp in both directions and both themes.
- Dart format and Flutter analyze passed. Full host suite passed 141 tests.
