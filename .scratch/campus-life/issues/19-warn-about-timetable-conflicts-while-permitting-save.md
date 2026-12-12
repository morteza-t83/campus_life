# 19: Warn about Timetable Conflicts while permitting save

**What to build:** Visible overlap warnings without rejecting real conflicting schedules.

**Blocked by:** [12: Maintain a weekly Timetable](12-maintain-a-weekly-timetable.md)

**Status:** resolved

**Authorization:** Ticket 19 explicitly authorized by the user.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R08; story 18.

- [x] Detect overlapping sessions on the same canonical day, exclude the edited record itself and permit keeping both sessions.
- [x] Test actual overlap, adjacent non-overlapping times, different weekdays and edited sessions; persisted weekly view retains both records after warning/save.

## Verification

- Dart formatting and Flutter analysis passed. All 143 host tests passed.
- The Timetable widget test covers actual overlap, adjacent sessions, different weekdays, self-exclusion on edit, and retaining both conflicting sessions in the weekly view and on storage reload.
- The warning widget was exercised in Persian RTL and English LTR, in light and dark themes, at 320, 360, 393 and 412dp. The Figcraft Timetable frame depicts the weekly view. The warning uses the existing form's Material controls. Verification was host-side.
