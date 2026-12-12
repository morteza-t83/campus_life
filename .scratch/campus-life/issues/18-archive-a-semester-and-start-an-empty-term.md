# 18: Archive a Semester and start an empty term

**What to build:** Designed end-term confirmation and read-only history with a clean new active Semester.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md); [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md)

**Status:** resolved

**Authorization:** Ticket 18 explicitly authorized on 2026-12-12. The implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R13; stories 10–12.

- [x] Cancellation changes nothing; confirmed archival retains Courses, activities, unfinished work and metadata. Enforce read-only behavior in state mutations and every detail/form/shortcut route, not only hidden buttons.
- [x] Create a new Semester without carryover or sample reseeding; maintain one active Semester and retain historical inspection.
- [x] Host integration verifies archive/reload/new-term isolation; widget checks cover confirmation and blocked edits. Later search/reminder/restore routes must respect this contract.

## Verification

- Dart formatting and Flutter analysis passed. All 143 host Flutter tests passed.
- Host integration confirmed that an unfinished Assignment survives archive and reload, the new Semester starts empty, and archived records reject writes.
- Widget coverage confirmed cancellation, the confirmation-to-new-term flow, and read-only Course navigation.
- Compared Persian light and dark captures at 412 x 892 with both approved Figcraft frames. The live screen retains the date range and empty-state copy. The native modal dims the live management screen and uses accessible themed controls.
