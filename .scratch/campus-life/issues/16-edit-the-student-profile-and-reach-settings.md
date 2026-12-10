# 16: Edit the student Profile and reach settings

**What to build:** Designed Profile with editable academic identity and real optional image selection.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** claimed

**Authorization:** Ticket 16 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 41.

- [ ] Persist name, field of study, faculty, optional student number and optional image; share the media boundary when available, handle cancel/failure and retain images after restart.
- [ ] Profile/settings entries navigate to implemented preference, Semester, data, notification and lock surfaces as those slices land; final delivery has no inert entries.
- [ ] Verify edit/cancel/reload and localized layout using fake native selection with real persistence.

**Recommended order (not a blocker):** Coordinate media selection with 11; Event completion is not required for Profile development. Each surface owns its wiring and tests.

