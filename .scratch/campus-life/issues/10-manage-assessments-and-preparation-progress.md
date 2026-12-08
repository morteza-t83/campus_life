# 10: Manage Assessments and preparation progress

**What to build:** Create/edit/view midterm, final and quiz Assessments from the Exams tab.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; stories 29, 30.

- [ ] Persist title, type, scheduled date/time, location, optional seat, topics, notes and preparation percentage linked to the Course.
- [ ] Enforce 0–100 preparation bounds; updating details/preparation refreshes Course summaries and survives reload.
- [ ] Verify all three types, validation and original-detail navigation with host checks.
