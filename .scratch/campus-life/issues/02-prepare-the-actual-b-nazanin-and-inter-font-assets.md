# 02: Prepare the actual B Nazanin and Inter font assets

**What to build:** Offline typography assets ready for faithful screen implementation.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R01.

- [ ] Obtain Inter from its authoritative distribution; establish B Nazanin provenance/usage terms and prepare required regular/bold weights. Record licenses/sources; do not silently substitute fonts.
- [ ] Prepare family/script/weight mapping and typography-guide values: display 30/38, headline 22/28, body 14/22 and 12/18, caption 10/14.
- [ ] Verify asset readability and mixed-script/Persian numeral shaping in a focused host specimen before screen acceptance; record unresolved acquisition limits as blockers.
