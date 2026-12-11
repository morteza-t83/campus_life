# 09: Plan Projects and explicitly complete Project Phases

**What to build:** Course Projects with ordered phases, deadlines and task-based progress.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** resolved

**Authorization:** Ticket 09 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; stories 27, 28.

- [x] Create/edit/view Project and phase titles/descriptions, phase order/deadlines and tasks with durable Course/Project ownership.
- [x] Derive phase/project progress from actual tasks; last phase task offers complete/defer with the same explicit-completion semantics as Assignments, including retained 100% open progress.
- [x] Course summaries and phase details agree; test ordering, persistence, confirmation and deferral without duplicating independent progress values.

## Comments

- 2026-12-10: Ticket 09 explicitly authorized. Verified ticket 06 is resolved, fetched current master, and created `feat/09-project-phases`. Ownership remains unspecified.
- Added Course-owned Projects and ordered Project Phases with stable task identities, descriptions, deadlines, editable tasks, and task-derived progress. The Projects tab and Course summary read the same stored records. Phase completion is explicit; checking the last open task offers completion or deferral. Reopening retains task checks.
- Phase deadlines use the existing localized Jalali/Gregorian date entry and are stored as Gregorian UTC dates. Missing Project and phase forms use the approved Course component style.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed, 42 files unchanged. `flutter analyze`: passed with no issues. Final default `flutter test`: passed all 101 host tests. Focused Project store and widget tests also passed.
- Host tests cover Course/Project ownership, phase order and reload, task-derived progress, create flow, last-task confirmation, deferral at 100%, explicit completion, reopening, and persistence. The Project Phase detail/form matrix covers 320/360/393/412dp, Persian/English dates and direction, both themes, long text and keyboard insets. Existing Course matrix checks the Projects tab empty state.
- Branch review against `origin/master` found no hard standards violations. Removed a placeholder task title from form draft state, centralized phase replacement in the Project model, added the Project layout matrix, and synchronized widget tests to persisted outcomes. The final default full suite passed after these corrections.
- Local-only B Nazanin assets were copied into ignored paths according to `docs/TYPOGRAPHY.md`; they are not included in Git. No device, emulator, APK build, or dedicated Project screenshot comparison was performed in this ticket.
- 2026-12-10 master integration: merged `origin/master` at `b2c1fbf`, retaining ticket 07 Assignments alongside ticket 09 Projects in Course summaries, tabs, and storage. A combined-record reload/UI test passes. Replaced the incoming Assignment widget test's fixed IO delays with persisted-state waits after the parallel suite exposed a timing failure. `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and default `flutter test` passed; the full suite has 107 host tests.

**Recommended order (not a blocker):** After 7 to reuse its confirmation interaction. The same semantics can be implemented independently against the approved contract.
