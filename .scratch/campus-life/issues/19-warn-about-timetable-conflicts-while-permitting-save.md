# 19: Warn about Timetable Conflicts while permitting save

**What to build:** Visible overlap warnings without rejecting real conflicting schedules.

**Blocked by:** [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R08; story 18.

- [ ] Detect overlapping sessions on the same canonical day, exclude the edited record itself and permit keeping both sessions.
- [ ] Test actual overlap, adjacent non-overlapping times, different weekdays and edited sessions; persisted weekly view retains both records after warning/save.
