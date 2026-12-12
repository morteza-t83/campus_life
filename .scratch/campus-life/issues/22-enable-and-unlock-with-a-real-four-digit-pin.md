# 22: Enable and unlock with a real four-digit PIN

**What to build:** Default-off security with protected PIN storage, cold-open lock and verified PIN changes.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R16; stories 48, 49, 51–53 (PIN route).

- [x] Explicit activation explains no in-app recovery if PIN and biometric routes are unavailable; validate four digits and store verification material through real appropriate protected storage.
- [x] Designed lock protects cold-open and deep-linked content; wrong PIN does not unlock. PIN change requires current PIN at this stage; no unauthenticated reset/account recovery.
- [x] Returning after more than 30 seconds in background relocks; below or exactly 30 seconds does not relock solely for that transition. Persist preference and handle normal lifecycle transitions.
- [x] Fixed-clock/fake lifecycle/protected-storage tests cover activation, cold start, failed/successful verification, timing boundaries and PIN change; runtime uses the real storage bridge.

**Recommended order (not a blocker):** Follow 16 for settings polish if convenient; use the existing settings route and canonical preferences without waiting for Profile editing.

## Verification

2026-12-12 — Dart format check and Flutter analysis passed. All 164 host tests passed. The focused tests exercised opt-in, recovery copy, PIN confirmation and Persian digits, the cold-open guard, wrong and correct PINs, current-PIN verification and replacement, and deferred notification navigation on cold and warm entry. Fixed-clock widget tests checked 29 seconds, exactly 30 seconds, and 30.001 seconds through hidden/paused/resumed transitions. The interval uses the device wall clock, so a clock correction during backgrounding can alter when relocking occurs.

Compared 412dp Persian light and dark host renders with the [Figcraft phone references](../../../docs/design-reference/README.md) using the bundled fonts. Widget checks covered the keypad at 320, 360, 393 and 412dp across English/Persian and light/dark. The prototype's fingerprint controls are deferred to ticket 23. The OS draws the status bar.

The device-only verifier is the persisted lock preference and sits outside academic JSON. The app uses Android Keystore-backed storage and the iOS Keychain adapter. Android OS automatic backup is disabled. Host tests use a fake at the protected-storage boundary. Device execution and iOS signing/builds remain unverified.
