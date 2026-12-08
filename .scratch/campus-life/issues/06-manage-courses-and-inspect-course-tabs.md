# 06: Manage Courses and inspect Course tabs

**What to build:** Create/edit a Course in the active Semester and open its original details.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R06; stories 13–15.

- [ ] Save title, code, instructor, 1–6 credits, accent color, default room and creation metadata; validate inputs and preserve ownership on reload.
- [ ] Course cards and Overview/Assignments/Projects/Exams tabs match the design; unimplemented activity types have useful empty entry points rather than fabricated counts.
- [ ] Editing updates the same Course in list/details; derive credits and available summaries from canonical records. Test create/edit/reload and invalid credit bounds.
