# 01: Render and verify the phone-frame design references

**What to build:** A usable visual baseline before any screen visuals are implemented.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** resolved

**Owner:** Codex

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R01.

- [x] Render all 34 phone frames (11 main and six supporting frames per theme) from the supplied Figcraft archive; record provenance and frame mapping.
- [x] Inspect direction, wrapping, clipping, icons, geometry, overlays, scrolling and prototype destinations; distinguish link inspection from unverified native playback.
- [x] Record genuine corrections and any unrenderable frame explicitly; the brand-board thumbnail cannot serve as a phone reference or satisfy this gate.

## Verification

2026-12-09 — Codex: no hard dependencies. Explicit implementation authorization received for ticket 01 only. Exported and inspected all 34 native phone frames with FigCraft CLI 0.20.0. Verified 412 × 892 dimensions, archive/frame provenance and 112 prototype actions with no dangling destinations. See [reference baseline](../../../docs/design-reference/README.md) and [manifest](../../../docs/design-reference/manifest.json) for mapping, observations, corrections and limits. Native playback remains unverified; font preparation belongs to ticket 02. No application changes; Flutter checks are not applicable.

2026-12-09 — Publication revision: generated phone images remain local and are ignored by Git. The original archive, mapping, inspection notes and regeneration instructions remain tracked. The unpublished commit was amended to exclude generated images from outgoing history.
