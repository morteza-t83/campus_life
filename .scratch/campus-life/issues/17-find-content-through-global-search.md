# 17: Find content through Global Search

**What to build:** Designed Global Search for the content represented in the supplied search design.

**Blocked by:** [07: Track Assignment work with explicit completion](07-track-assignment-work-with-explicit-completion.md); [09: Plan Projects and explicitly complete Project Phases](09-plan-projects-and-explicitly-complete-project-phases.md); [10: Manage Assessments and preparation progress](10-manage-assessments-and-preparation-progress.md); [11: Manage independent Events and optional posters](11-manage-independent-events-and-optional-posters.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 36.

- [ ] Match the reference result categories/controls against canonical stored records, with useful empty/no-result states and original-detail navigation.
- [ ] Edits and reloads update results consistently with Course/dashboard/Calendar; no duplicated search-only records. Verify representative queries and source routing.

**Recommended order (not a blocker):** After 13 for convenient consistency review. Search depends on source records and detail routes, not the Calendar UI.
