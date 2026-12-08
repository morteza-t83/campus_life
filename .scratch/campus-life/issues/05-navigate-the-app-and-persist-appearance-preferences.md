# 05: Navigate the app and persist appearance preferences

**What to build:** Five reachable destinations, predictable back navigation, and persistent locale/theme/week-start choices.

**Blocked by:** [04: Create and reload the first active Semester](04-create-and-reload-the-first-active-semester.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R06/R11/R18; stories 3 (empty state), 4, 7, 42, 43, 54.

- [ ] Home shows localized current date and active Semester; Home, Timetable, Courses, Calendar and Profile routes work with useful empty states. Supporting functionality is completed in later slices.
- [ ] Actual bundled fonts, approved palette/components and typography appear in shell and settings controls; switching preferences updates direction, dates, labels and overlays and survives reload.
- [ ] Focused widgets verify navigation, preference switching and narrow/reference widths; later tickets extend the same behavior to their surfaces.
