# 07: Track Assignment work with explicit completion

**What to build:** Create/edit an Assignment and track checklist work independently from completion.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** resolved

**Authorization:** Ticket 07 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R07/R18; stories 19–24, 26.

- [x] Persist title, description, definition/creation date, question information, ordered checklist, original deadline and explicit completion under its Course.
- [x] Check/uncheck updates progress; last outstanding check offers complete/defer. Deferral retains 100% and completion false; normal completion remains available. Reopening preserves checked work.
- [x] Derive Not Started/In Progress/Overdue/Completed correctly; completed work remains completed after its deadline, while unconfirmed 100% work can become overdue. Test deadline equality versus later time, modal outcomes and reload.
- [x] Course summaries and original details agree after each transition.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed after formatting.
- `flutter analyze`: no issues.
- `flutter test test/assignment_test.dart`: domain, persistence reload, deferral, confirmation and reopening passed.
- `flutter test --concurrency=1`: full host suite passed (99 tests); the parallel run showed timing interference in unrelated widget tests.
- Device execution and visual comparison remain unverified by host tests.

### Course Details checklist fidelity follow-up

- FigCraft's checked count, green check circles and muted unchecked rows are available directly under each Assignment in Course Details. The same checklist remains available in Assignment Details.
- Host checks covered 320, 360, 393 and 412dp in Persian and English, light and dark. The Assignment widget test exercises the inline checklist, last-question deferral, explicit completion and reopening.
- Formatting and analysis passed. The full suite passed 173 of 175 tests at default concurrency and 174 of 175 serially. The App Shell preference test also failed on an isolated copy of unchanged master.
