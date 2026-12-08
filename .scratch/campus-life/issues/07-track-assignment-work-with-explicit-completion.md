# 07: Track Assignment work with explicit completion

**What to build:** Create/edit an Assignment and track checklist work independently from completion.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R07/R18; stories 19–24, 26.

- [ ] Persist title, description, definition/creation date, question information, ordered checklist, original deadline and explicit completion under its Course.
- [ ] Check/uncheck updates progress; last outstanding check offers complete/defer. Deferral retains 100% and completion false; normal completion remains available. Reopening preserves checked work.
- [ ] Derive Not Started/In Progress/Overdue/Completed correctly; completed work remains completed after its deadline, while unconfirmed 100% work can become overdue. Test deadline equality versus later time, modal outcomes and reload.
- [ ] Course summaries and original details agree after each transition.
