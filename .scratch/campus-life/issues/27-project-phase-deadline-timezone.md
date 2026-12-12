# 27: Keep Project Phase deadlines on the selected calendar day

**Status:** needs-triage

**Authorization:** Bug-fixing work awaits a separate request.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply.

## Observed behavior

The Project Phase form stores the selected day at UTC midnight. Dashboard converts this value to local time. Calendar, Global Search, and Project Phase Details read the date components directly. In a timezone west of UTC, a phase due December 12 can display December 11 on Dashboard and December 12 elsewhere.

## Acceptance

- Agree on how date-only Project Phase deadlines are displayed and how their reminder time is determined.
- Preserve version-1 stored data and verify the selected day across Dashboard, Calendar, Global Search, and Project Phase Details after reload.
- Add a host regression covering a timezone west of UTC and verify reminder behavior.
