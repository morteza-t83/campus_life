# 25: Preserve modest-effort iOS compatibility/configuration

**What to build:** Shared code and practical iOS platform configuration for a future validation phase.

**Blocked by:** [21: Export a complete portable JSON backup](21-export-a-complete-portable-json-backup.md); [23: Unlock biometrically with PIN fallback](23-unlock-biometrically-with-pin-fallback.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P3, C*. **Coverage:** R17; story 56.

- [ ] Review chosen dependencies/shared code and configure practical iOS requirements for notifications, authentication, protected storage and files/media; avoid Android-only assumptions in shared flows.
- [ ] Record completed configuration and remaining limits. If an item exceeds modest effort, document the concrete conflict for scope resolution rather than silently dropping it.
- [ ] Do not build, sign, distribute or test iOS; describe support as untested compatibility. Compatible choices are considered throughout earlier slices, not postponed until this review.

**Recommended order (not a blocker):** After mandatory Android delivery (26), at P3. Configuring shared adapters technically depends on 21 and 23; conditional iOS work never blocks 26.
