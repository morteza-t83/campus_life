# 08: Extend deadlines without losing history

**What to build:** The designed extension sheet saves successive accepted deadlines and optional reasons.

**Blocked by:** [07: Track Assignment work with explicit completion](07-track-assignment-work-with-explicit-completion.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R07; stories 24, 25.

- [ ] Preserve original deadline and ordered full history across reload; latest accepted extension determines effective deadline.
- [ ] Status precedence is Completed, Overdue, Extended, In Progress, Not Started. At the effective deadline unfinished extended work remains Extended; after it, Overdue.
- [ ] Detail/history and Course summaries refresh from the same record; test multiple extensions, cancellation, reasons and deterministic status boundaries. Derive displayed durations from actual dates.
