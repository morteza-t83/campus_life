# 08: Extend deadlines without losing history

**What to build:** The designed extension sheet saves successive accepted deadlines and optional reasons.

**Blocked by:** [07: Track Assignment work with explicit completion](07-track-assignment-work-with-explicit-completion.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R07; stories 24, 25.

- [x] Preserve original deadline and ordered full history across reload; latest accepted extension determines effective deadline.
- [x] Status precedence is Completed, Overdue, Extended, In Progress, Not Started. At the effective deadline unfinished extended work remains Extended; after it, Overdue.
- [x] Detail/history and Course summaries refresh from the same record; test multiple extensions, cancellation, reasons and deterministic status boundaries. Derive displayed durations from actual dates.

## Verification

- `dart format --output=none --set-exit-if-changed lib test` and `flutter analyze --no-pub` passed after the final edits.
- `flutter test --no-pub --concurrency=1` passed all 113 host tests before the final review adjustments. `flutter test --no-pub test/assignment_test.dart` passed all three affected tests afterward, covering successive extensions, reload, optional reasons, cancellation, status boundaries, and detail and Course refresh.
- Inspected the rendered light and dark Figcraft references. The date field adapts the depicted new-deadline value for input and follows the depicted 23:59 cutoff. Application screenshot comparison and device execution remain unverified.
