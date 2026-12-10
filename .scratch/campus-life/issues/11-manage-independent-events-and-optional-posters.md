# 11: Manage independent Events and optional posters

**What to build:** Reachable create/edit/detail forms for personal and university Events without requiring a Course.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** claimed

**Authorization:** Ticket 11 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; story 35.

- [ ] Persist title, description, date/time, location/link, optional organizer/poster and reminder preference; offer academic/workshop/seminar/cultural/sports/personal/other categories.
- [ ] Use a real production media-selection boundary and durable local media ownership; cancelled/failed selection keeps existing data usable. Scheduling is delivered in 20.
- [ ] Test independent ownership, field/category round-trip and media-selection outcomes using a fake platform picker.
