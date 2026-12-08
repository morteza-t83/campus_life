# 09: Plan Projects and explicitly complete Project Phases

**What to build:** Course Projects with ordered phases, deadlines and task-based progress.

**Blocked by:** [06: Manage Courses and inspect Course tabs](06-manage-courses-and-inspect-course-tabs.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; stories 27, 28.

- [ ] Create/edit/view Project and phase titles/descriptions, phase order/deadlines and tasks with durable Course/Project ownership.
- [ ] Derive phase/project progress from actual tasks; last phase task offers complete/defer with the same explicit-completion semantics as Assignments, including retained 100% open progress.
- [ ] Course summaries and phase details agree; test ordering, persistence, confirmation and deferral without duplicating independent progress values.

**Recommended order (not a blocker):** After 7 to reuse its confirmation interaction. The same semantics can be implemented independently against the approved contract.
