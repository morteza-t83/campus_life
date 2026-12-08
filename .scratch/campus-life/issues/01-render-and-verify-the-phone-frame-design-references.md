# 01: Render and verify the phone-frame design references

**What to build:** A usable visual baseline before any screen visuals are implemented.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R01.

- [ ] Render all 34 phone frames (11 main and six supporting frames per theme) from the supplied Figcraft archive; record provenance and frame mapping.
- [ ] Inspect direction, wrapping, clipping, icons, geometry, overlays, scrolling and prototype destinations; distinguish link inspection from unverified native playback.
- [ ] Record genuine corrections and any unrenderable frame explicitly; the brand-board thumbnail cannot serve as a phone reference or satisfy this gate.
