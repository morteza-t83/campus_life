# 16: Edit the student Profile and reach settings

**What to build:** Designed Profile with editable academic identity and real optional image selection.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** resolved

**Authorization:** Ticket 16 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 41.

- [x] Persist name, field of study, faculty, optional student number and optional image; share the media boundary when available, handle cancel/failure and retain images after restart.
- [x] Profile/settings entries navigate to implemented preference, Semester, data, notification and lock surfaces as those slices land; final delivery has no inert entries.
- [x] Verify edit/cancel/reload and localized layout using fake native selection with real persistence.

**Recommended order (not a blocker):** Coordinate media selection with 11; Event completion is not required for Profile development. Each surface owns its wiring and tests.

## Comments

- 2026-12-10: Explicitly authorized ticket 16 only; prerequisite 05 is resolved. Fetched origin and started `feat/16-student-profile` from current master `4374ce7`.
- Added editable student identity and optional image selection/removal, reusing ticket 11's in-progress `PosterPicker` contract and production image_picker adapter without importing Event functionality. Selected bytes are embedded in atomic JSON storage, independent of temporary picker paths and suitable for later portable backup.
- Existing appearance controls and Semester navigation remain reachable. Data, notification and lock surfaces are not yet implemented on master; their entries belong to those future slices as stipulated by this ticket. No inert security toggles or placeholder routes were added.
- Profile uses approved rounded surfaces, palette and typography; the edit form extends existing form controls. Restored ignored local B Nazanin fonts for validation. No application identity or design-source changes.

## Verification

- Profile persistence and UI tests first failed for the missing interfaces, then passed after implementation. Real temporary-file tests cover identity/image round-trip, preference/Semester preservation, failed atomic save, retry, and image removal.
- 16 widget variants cover edit, cancel, picker selection/cancel/failure and reopening across Persian/English, light/dark and 320/360/393/412dp. Fake native selection uses real JSON persistence. Existing navigation and live preference tests pass.
- `dart format --output=none --set-exit-if-changed lib test`: passed, 20 files unchanged. `flutter analyze`: no issues. `flutter test`: all 52 host tests passed.
- Inspected the light Figcraft Profile and actual 412dp dark English Profile screenshot with bundled fonts. Existing appearance controls are extended rather than importing future security/data slices.
- No emulator, device test or APK build. Native picker execution and iOS compatibility remain unverified; iOS photo-library purpose text is configured. Existing B Nazanin distribution limitation remains.
- Code review against `4374ce7`: Standards identified repeated image decoding and the missing completion record; Spec identified the Persian avatar position. All findings were resolved and both reviewers confirmed no new actionable issues. Committed Profile state is cached only after successful persistence; the avatar stays at the left in both languages.
- Strengthened UI tests verify real save/cancel route dismissal, long text and a simulated 300dp keyboard. Shell tests assert avatar placement in both languages at every target width.
- 2026-12-10: Merged `origin/master` at `bd4f55d` into the ticket branch as requested. Resolved overlapping app constructors, shell picker injection, storage initialization, image-picker dependency and iOS photo-library purpose text while preserving Course, Event and Profile functionality.
- Merge validation: formatter check passed (35 files unchanged), analyzer passed with no issues, and all 96 host tests passed. Extended persistence coverage to reopen Profile, Course, Event, Semester credits and preferences together; adapted Course-to-Semester navigation coverage to scroll the longer Profile list. No device/emulator or APK build performed.
