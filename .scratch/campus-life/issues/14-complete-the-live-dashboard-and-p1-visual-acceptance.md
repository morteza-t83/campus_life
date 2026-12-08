# 14: Complete the live dashboard and P1 visual acceptance

**What to build:** A polished daily overview fed by real academic records and working creation shortcuts.

**Blocked by:** [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md); [13: Inspect a unified monthly and weekly Calendar](13-inspect-a-unified-monthly-and-weekly-calendar.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R01/R06/R11/R18; stories 5, 6, 14, 42, 43, 54.

- [ ] Show Course/activity counts, nearest deadline, today's Timetable Sessions and upcoming Assessments/Events for the active context; shortcuts open relevant forms and committed changes refresh summaries.
- [ ] Test create/edit/reload consistency across dashboard, Course tabs, Calendar and original detail routes; verify genuinely empty data remains empty.
- [ ] Compare all completed P1 surfaces against rendered references with actual fonts; check 412dp and 320/360/393dp, both themes/directions, long content/forms/overlays. Record provenance and justified differences without an invented fidelity score.
- [ ] Fix P1 interaction/visual gaps before starting P2; this is a polish gate, not a deferral of per-ticket UI quality or tests.
- [ ] Provide representative deterministic sample data for visual comparison, host tests and demonstration: Courses, Timetable Sessions, all activity types, varied progress/completion, extension history, and long Persian/English content. Extend fixtures in later slices for archive, profile, notifications and backup scenarios. Derive dates from a fixed clock; keep empty-state coverage. Load samples into isolated temporary/demo storage, never overwrite user data, never seed on normal reload or populate a new empty Semester.
