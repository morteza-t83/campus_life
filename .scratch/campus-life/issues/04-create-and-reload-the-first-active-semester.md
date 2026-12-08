# 04: Create and reload the first active Semester

**What to build:** An offline first-run Semester form that saves a single current term and survives restart.

**Blocked by:** [01: Render and verify the phone-frame design references](01-render-and-verify-the-phone-frame-design-references.md); [02: Prepare the actual B Nazanin and Inter font assets](02-prepare-the-actual-b-nazanin-and-inter-font-assets.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, C (R02 also A). **Coverage:** R02/R04/R05/R18; stories 1, 8, 9, 44.

- [ ] Validate title/start/end dates; retain stable ID, creation date, archival state, total credits and any supplied GPA without adding GPA calculation.
- [ ] Empty first-run state leads to creation; prevent a second active Semester. Retain settings without seeding over user data.
- [ ] Establish minimal shared state/storage and host-test boundaries through this real flow; reconstruct the store/application against temporary persisted data and recover the same Semester.
