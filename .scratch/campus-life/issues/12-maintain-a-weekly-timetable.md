# 12: Maintain a weekly Timetable

**What to build:** Add/edit Timetable Sessions and inspect the designed weekly view.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** resolved

**Authorization:** Ticket 12 explicitly authorized by the user.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R08; stories 16, 17.

- [x] Persist Course, canonical weekday, local start/end time, room and weekly-recurrence setting; reject invalid time ordering.
- [x] Show Course/instructor/color and Saturday-to-Friday default; configured week start rearranges presentation only.
- [x] Verify reload, recurrence representation and that language/week-start switches never move the actual class day. Overlap warnings follow in 19.

**Recommended order (not a blocker):** Keep conflict warnings in 19 at P2, preserving the approved P1 weekly-view/P2-warning split. Merging would either delay the core schedule or advance secondary work; the small warning slice stays independently verifiable.

## Verification

- Dart format and Flutter analyze passed. The full host suite passed all 113 tests.
- The timetable host test verified rejected equal start/end times, persistence and edit identity after reload, the recurrence flag, edit-form prefilling, default Saturday-first order and weekday stability after switching language and week start.
- Inspected 412dp Persian light and dark widget previews against the Figcraft Timetable content. The add action and edit form use existing application controls. Widget layout checks also passed at 320, 360 and 393dp. Previews cover timetable content; the shell has separate navigation tests.
