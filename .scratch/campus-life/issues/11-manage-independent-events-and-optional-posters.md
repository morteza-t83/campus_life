# 11: Manage independent Events and optional posters

**What to build:** Reachable create/edit/detail forms for personal and university Events without requiring a Course.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** resolved

**Authorization:** Ticket 11 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, C. **Coverage:** R09; story 35.

- [x] Persist title, description, date/time, location/link, optional organizer/poster and reminder preference; offer academic/workshop/seminar/cultural/sports/personal/other categories.
- [x] Use a real production media-selection boundary and durable local media ownership; cancelled/failed selection keeps existing data usable. Scheduling is delivered in 20.
- [x] Test independent ownership, field/category round-trip and media-selection outcomes using a fake platform picker.

## Comments

- 2026-12-10: Fetched master and confirmed ticket 05 is resolved at `4374ce7`. Created `feat/11-independent-events` from that commit. Only ticket 11 is implemented.
- Home and Calendar provide Event creation and original-detail routes without a Course or Semester prerequisite. Forms retain localized dates, time, all seven categories, optional organizer/poster and reminder timing; edits retain stable identity.
- Production gallery selection uses image_picker behind PosterPicker. Image bytes are decoded before accepting selection, bounded to 10 MiB and embedded as base64 in the existing atomic local JSON store. Committed media survives picker cache deletion and restart. Cancellation, picker errors and failed saves preserve committed data. Unsaved drafts can be discarded on process death; existing Events remain intact.
- Reminder preferences are persisted only; device scheduling remains ticket 20. Unified Calendar behavior remains ticket 13. Added the iOS photo-library usage description for the shared picker; iOS remains untested.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed, 22 files unchanged. `flutter analyze`: passed, no issues. Final `flutter test`: passed all 54 host tests; no device/emulator or APK build.
- Real temporary-file tests cover all seven categories and Event fields across reconstruction, independent ownership, stable edits, poster/reminder removal and failed atomic save/retry. Existing Semester/preferences tests remain passing.
- Widget tests exercise Home creation, Calendar-to-original-detail editing/reload and fake picker cancellation/failure/success/removal. Forms and details run at 320/360/393/412dp in both locales/themes, with long text and simulated keyboard in edit forms. Focused Event widget suite: 17 passing tests.
- Restored ignored local B Nazanin assets from the documented source and copied previously rendered Figcraft references into ignored local output. Inspected 412dp Persian light and English dark Event details against the approved Calendar component palette/typography/navigation. Event-specific forms/details have no supplied dedicated frame and extend existing application controls. No design-source or font substitutions.
- Two-axis review against `4374ce7`: Spec 0 findings; Standards identified duplicated numeral normalization, extracted to a shared helper and confirmed resolved. Final Standards 0 remaining findings. Parent read tracker/domain/triage guidance; supplementary reviewer reads were limited by its tool infrastructure.
- Staged diff/whitespace inspected; generated references/screenshots and local font binaries remain excluded. Host checks do not prove native picker/device execution or iOS compatibility. Existing font distribution limitations remain documented in TYPOGRAPHY.md.

- 2026-12-10 merge validation: merged `origin/master` at `db523d6` (ticket 06 Course management). Resolved shared storage, localization and Home conflicts while retaining Course credit derivation, Course routes and independent Event flows. Reused the incoming `normalizeDigits` helper and shared ID generation. Added a real-file regression test showing alternating Course/Event saves and reconstruction preserve both records and derived credits. Formatter passed (31 files unchanged), analyzer passed, and the final full local `flutter test` suite passed all 78 host tests. No device/emulator or APK build performed.
