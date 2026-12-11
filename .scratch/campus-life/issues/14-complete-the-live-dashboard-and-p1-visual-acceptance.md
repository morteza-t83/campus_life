# 14: Complete the live dashboard and P1 visual acceptance

**What to build:** A polished daily overview fed by real academic records and working creation shortcuts.

**Blocked by:** [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md); [13: Inspect a unified monthly and weekly Calendar](13-inspect-a-unified-monthly-and-weekly-calendar.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R01/R06/R11/R18; stories 5, 6, 14, 42, 43, 54.

- [x] Show Course/activity counts, nearest deadline, today's Timetable Sessions and upcoming Assessments/Events for the active context; shortcuts open relevant forms and committed changes refresh summaries.
- [x] Test create/edit/reload consistency across dashboard, Course tabs, Calendar and original detail routes; verify genuinely empty data remains empty.
- [x] Compare all completed P1 surfaces against rendered references with actual fonts; check 412dp and 320/360/393dp, both themes/directions, long content/forms/overlays. Record provenance and justified differences without an invented fidelity score.
- [x] Fix P1 interaction/visual gaps before starting P2; this is a polish gate, not a deferral of per-ticket UI quality or tests.
- [x] Provide representative deterministic sample data for visual comparison, host tests and demonstration: Courses, Timetable Sessions, all activity types, varied progress/completion, extension history, and long Persian/English content. Extend fixtures in later slices for archive, profile, notifications and backup scenarios. Derive dates from a fixed clock; keep empty-state coverage. Load samples into isolated temporary/demo storage, never overwrite user data, never seed on normal reload or populate a new empty Semester.

## Verification

- Reference source is the approved Figcraft archive. Its SHA-256 matches the [render manifest](../../../docs/design-reference/manifest.json), which records the frame IDs and FigCraft CLI 0.20.0 export settings. Host captures load the bundled Inter and local B Nazanin regular and bold files.
- At 412dp, compared light and dark Dashboard (RTL and LTR), Courses, Course Details Assignments, Timetable, weekly Calendar, and deadline extension against the rendered references. Also reviewed monthly Calendar, long-content forms, and Event details using the existing host captures. The 320/360/393/412dp host matrix exercises both themes and directions with long mixed-script content, Assignment form keyboard insets, activity routes, and the extension sheet save control.
- The Dashboard uses the active Semester title and real date, three live counts, today's sessions, deadline progress, and upcoming entries. The reference's sample GPA is outside approved scope and its bell belongs to the Notifications ticket. The runtime keeps the operating system status area outside app chrome. Home uses scrollable creation actions and routes to the source details.
- Courses retain the add and search controls; Course Details lists Assignments and opens the original detail for checklist, progress, and extensions. Timetable includes the current-time marker and creation control. Calendar includes a true month grid and explicit filters in addition to the design's featured week. The extension form retains the date controls and amber action over the current detail, with room for history and localized input.
- The [demo fixture](../../../test/fixtures/dashboard_demo.dart) seeds only an empty store and uses a fixed date. To reproduce the visual demonstration, run `flutter test test/dashboard_flow_test.dart --plain-name "populated dashboard 412.0"` from the repository root. Inspect the generated `.scratch/campus-life/14-*.png` captures. The test removes its temporary data on teardown. Normal app startup and new Semester creation do not load samples.
- The cross-screen host flow creates and edits an Assignment in the original forms, reloads from disk, and verifies Home, the Course Assignments tab, and the Calendar detail. A separate Event flow creates from Home, edits through Calendar, and reopens the updated original from Home after reload. Empty storage is also exercised.
- Dart formatting and Flutter analysis passed. All 137 host Flutter tests passed. After analyzer-only cleanup, the 18 focused Dashboard tests passed again. Verified on the host.
