# 03: Establish Android identity and early APK viability

**What to build:** An early release APK with the approved student identity.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R03; story 55 (early gate).

- [ ] Apply application ID `ir.sharif.mp.s401105764` and exact display name `401105764`, preserving ADR 0001 and its instructor-acceptance limitation.
- [ ] Run a release APK build separately from tests; inspect actual artifact package/display metadata and record output and any build blockers.
- [ ] Keep source changes small and readable; do not report the starter build as feature completion or installed execution evidence.
