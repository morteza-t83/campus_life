# 10: Manage Assessments and preparation progress

**What to build:** Create/edit/view midterm, final and quiz Assessments from the Exams tab.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** resolved

**Authorization:** Ticket 10 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; stories 29, 30.

- [x] Persist title, type, scheduled date/time, location, optional seat, topics, notes and preparation percentage linked to the Course.
- [x] Enforce 0–100 preparation bounds; updating details/preparation refreshes Course summaries and survives reload.
- [x] Verify all three types, validation and original-detail navigation with host checks.

## Comments

- 2026-12-10: Implemented ticket 10 only on `feat/10-assessment-progress` from fetched master. Ticket 06 was resolved; ownership remains unspecified. Assessment forms and original details are reached through the Course Exams tab. The Course overview derives its Assessment count from stored records.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed. `flutter analyze`: passed with no issues. `flutter test --concurrency=1`: passed all 101 host tests. Focused Assessment store and UI checks cover all three types, 0/100 bounds, reload, edit, original-detail navigation and form validation.
- The first parallel full-suite attempt exposed test timing failures across existing app, profile and Event tests; the serial full suite passed. No device or emulator execution and no APK build were requested. Local B Nazanin assets were copied from the user's authorized installation into ignored paths for host testing.
- Code review against `master` found unrelated Event copy inheritance and a Course Overview summary that did not reflect Assessment edits. Shared clock parsing now lives in `SemesterCopy`, and the Overview shows each Assessment's title, schedule, location and preparation. The focused UI test verifies the refreshed summary. After these corrections, `flutter analyze` and all 101 serial host tests passed again.
