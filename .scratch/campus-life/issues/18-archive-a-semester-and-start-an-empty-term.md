# 18: Archive a Semester and start an empty term

**What to build:** Designed end-term confirmation and read-only history with a clean new active Semester.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md); [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R13; stories 10–12.

- [ ] Cancellation changes nothing; confirmed archival retains Courses, activities, unfinished work and metadata. Enforce read-only behavior in state mutations and every detail/form/shortcut route, not only hidden buttons.
- [ ] Create a new Semester without carryover or sample reseeding; maintain one active Semester and retain historical inspection.
- [ ] Host integration verifies archive/reload/new-term isolation; widget checks cover confirmation and blocked edits. Later search/reminder/restore routes must respect this contract.
