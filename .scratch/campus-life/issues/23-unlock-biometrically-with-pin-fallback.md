# 23: Unlock biometrically with PIN fallback

**What to build:** Real biometric authentication without losing PIN access or exposing notification-linked data.

**Blocked by:** [22: Enable and unlock with a real four-digit PIN](22-enable-and-unlock-with-a-real-four-digit-pin.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R16/R14; stories 49, 50, 52, 53.

- [ ] Configure production biometric authentication/permissions; successful authentication can unlock or authorize PIN change.
- [ ] Unavailable, failed, cancelled or errored biometric authentication keeps protected content locked and PIN usable; recovery explanation remains accurate.
- [ ] Protected deep-link entry waits for authentication and then opens the original record; tests inject authentication results and verify no protected-content bypass. Do not claim hardware validation.

**Recommended order (not a blocker):** Coordinate with 20 for notification entry. Biometric implementation needs only the PIN/lock boundary; 26 verifies the combined notification/authentication route.
