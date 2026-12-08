# 22: Enable and unlock with a real four-digit PIN

**What to build:** Default-off security with protected PIN storage, cold-open lock and verified PIN changes.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R16; stories 48, 49, 51–53 (PIN route).

- [ ] Explicit activation explains no in-app recovery if PIN and biometric routes are unavailable; validate four digits and store verification material through real appropriate protected storage.
- [ ] Designed lock protects cold-open and deep-linked content; wrong PIN does not unlock. PIN change requires current PIN at this stage; no unauthenticated reset/account recovery.
- [ ] Returning after more than 30 seconds in background relocks; below or exactly 30 seconds does not relock solely for that transition. Persist preference and handle normal lifecycle transitions.
- [ ] Fixed-clock/fake lifecycle/protected-storage tests cover activation, cold start, failed/successful verification, timing boundaries and PIN change; runtime uses the real storage bridge.

**Recommended order (not a blocker):** Follow 16 for settings polish if convenient; use the existing settings route and canonical preferences without waiting for Profile editing.
