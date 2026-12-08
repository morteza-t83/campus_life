# 12: Maintain a weekly Timetable

**What to build:** Add/edit Timetable Sessions and inspect the designed weekly view.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R08; stories 16, 17.

- [ ] Persist Course, canonical weekday, local start/end time, room and weekly-recurrence setting; reject invalid time ordering.
- [ ] Show Course/instructor/color and Saturday-to-Friday default; configured week start rearranges presentation only.
- [ ] Verify reload, recurrence representation and that language/week-start switches never move the actual class day. Overlap warnings follow in 19.

**Recommended order (not a blocker):** Keep conflict warnings in 19 at P2, preserving the approved P1 weekly-view/P2-warning split. Merging would either delay the core schedule or advance secondary work; the small warning slice stays independently verifiable.
