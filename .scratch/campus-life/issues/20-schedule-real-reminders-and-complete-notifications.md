# 20: Schedule real Reminders and complete Notifications

**What to build:** Designed Notifications screen/settings and real Android local-device scheduling for every required activity type.

**Blocked by:** [08: Extend deadlines without losing history](08-extend-deadlines-without-losing-history.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** resolved

**Authorization:** Ticket 20 explicitly authorized by the user.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C (screen also A). **Coverage:** R12/R14; stories 37–40.

- [x] Offer per-source timing and persistent default interval/preferences for Assignments, phases, Assessments/quizzes and Events; store source/type and device notification identity/state.
- [x] Implement production scheduler and required permissions. Denied/unavailable/error states remain understandable without blocking academic use.
- [x] Effective-deadline edits reschedule; completion cancels unnecessary pending alerts; changes/reloads reconcile stored scheduling state. Notification selection opens the original detail through the shared protected-entry boundary; once locking lands, its guard applies without exposing protected content.
- [x] Host tests fake scheduling/permission boundaries and verify timing, source routing, reschedule/cancel and failure responses; no claim of OS delivery verification.

## Verification

- Focused host tests cover persistent Event timing, default and per-source timing, deadline extension, explicit Assignment and Project Phase completion, Assessment and Quiz alerts, notification permission denial and retry, automatic reconciliation after a save, and selection of the original Event.
- Compared host screenshots at 412dp with the unchanged Figcraft light and dark Notifications references. The screen keeps the rounded reminder cards, opposing icon and timing positions, and RTL header. The settings action and editable timing labels provide the controls required by this ticket. Activity entries come from local records. Checked 320, 360, 393 and 412dp in both directions and themes.
- Notifications use generic device text. The shell resolves the stored source and sends it through the shared activity detail entry. The lock tickets own authentication and will guard that entry.
- Exact timing uses Android's Alarms & reminders access where required. The screen reports approximate scheduling if access is absent. Permission denial leaves timing preferences and academic records usable.
- Dart formatting and Flutter analysis passed. All 149 host tests passed with three workers, including six focused reminder tests. Two unrelated widget tests timed out on the earlier default-concurrency run. The Android debug APK compiled. No physical device or emulator was used, so OS delivery, installed app behavior and lock integration remain unverified.
- Standards review addressed localized Android channel names, activity model responsibilities and shared timing options. Spec review addressed legacy Events with reminders off and preserved matching Android alarms that are still pending after the requested time.
