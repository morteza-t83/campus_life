# 20: Schedule real Reminders and complete Notifications

**What to build:** Designed Notifications screen/settings and real Android local-device scheduling for every required activity type.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C (screen also A). **Coverage:** R12/R14; stories 37–40.

- [ ] Offer per-source timing and persistent default interval/preferences for Assignments, phases, Assessments/quizzes and Events; store source/type and device notification identity/state.
- [ ] Implement production scheduler and required permissions. Denied/unavailable/error states remain understandable without blocking academic use.
- [ ] Effective-deadline edits reschedule; completion cancels unnecessary pending alerts; changes/reloads reconcile stored scheduling state. Notification selection opens the original detail through the shared protected-entry boundary; once locking lands, its guard applies without exposing protected content.
- [ ] Host tests fake scheduling/permission boundaries and verify timing, source routing, reschedule/cancel and failure responses; no claim of OS delivery verification.
