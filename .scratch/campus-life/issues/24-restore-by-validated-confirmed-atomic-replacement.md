# 24: Restore by validated, confirmed, atomic replacement

**What to build:** Data Management import that safely replaces rather than merges local records.

**Blocked by:** [21: Export a complete portable JSON backup](21-export-a-complete-portable-json-backup.md); [22: Enable and unlock with a real four-digit PIN](22-enable-and-unlock-with-a-real-four-digit-pin.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R15; stories 46, 47.

- [ ] Real file selection feeds validation of supported version/format, required fields, ranges, identities and relationship integrity before explicit replacement confirmation.
- [ ] Invalid/cancelled imports preserve current data; failed replacement leaves no partial dataset or broken media. Valid replacement restores complete portable data and removes stale records rather than merging.
- [ ] Reconcile pending device Reminders with restored records; retain current-device lock/authentication protection and never import another device's PIN/biometric secrets.
- [ ] Host tests use real persistence/serialization and temporary media storage for full round-trip, cancellation, malformed/dangling data, injected replacement failure, stale-reminder reconciliation and lock preservation.


**Recommended order (not a blocker):** Coordinate with 23 for biometric-protection review. Restore needs the current-device lock contract from 22, not biometric completion; 26 verifies all integrations.
