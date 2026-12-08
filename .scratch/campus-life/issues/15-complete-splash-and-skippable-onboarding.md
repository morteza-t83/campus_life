# 15: Complete splash and skippable onboarding

**What to build:** Designed splash and both onboarding steps with usable skip/setup routes.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 2.

- [ ] Follow first-run/completed setup state into the existing Semester/home flow; skip allows entry without registration/network or forced sample data.
- [ ] Persist relevant setup choices, preserve existing data and prevent onboarding from reinitializing records on later launches. Test skip, completion and returning use.
