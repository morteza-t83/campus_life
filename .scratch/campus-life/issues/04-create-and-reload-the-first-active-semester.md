# 04: Create and reload the first active Semester

**What to build:** An offline first-run Semester form that saves a single current term and survives restart.

**Blocked by:** [01: Render and verify the phone-frame design references](01-render-and-verify-the-phone-frame-design-references.md); [02: Prepare the actual B Nazanin and Inter font assets](02-prepare-the-actual-b-nazanin-and-inter-font-assets.md)

**Status:** resolved

**Authorization:** Ticket 04 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, C (R02 also A). **Coverage:** R02/R04/R05/R18; stories 1, 8, 9, 44.

- [x] Validate title/start/end dates; retain stable ID, creation date, archival state, total credits and any supplied GPA without adding GPA calculation.
- [x] Empty first-run state leads to creation; prevent a second active Semester. Retain settings without seeding over user data.
- [x] Establish minimal shared state/storage and host-test boundaries through this real flow; reconstruct the store/application against temporary persisted data and recover the same Semester.

## Comments

- 2026-12-10: Ticket 04 explicitly authorized. Prerequisites 01 and 02 are resolved. Fetched origin and verified/fast-forwarded `master` before creating `feat/04-first-active-semester` from `146c787`.
- Implemented only this ticket. The new form extends the approved Semester-management component language; archival, primary navigation, appearance controls, and other tickets remain deferred. Existing persisted locale/theme values are honored without adding settings controls.
- Minimal storage: one application-owned `SemesterStore`, versioned local JSON, flushed temporary writes followed by rename, and `path_provider` only at the production directory boundary. No sample data is seeded; no framework or speculative full schema was added.

- 2026-12-10: Applied the user-requested comment and directory conventions to ticket 04. Added both rules to `AGENTS.md`; separated app composition, forms, localization, models, screens, storage, and theme responsibilities. Kept only `main.dart` at the `lib/` root. Removed descriptive comments and retained only the non-obvious asynchronous retry explanation.
- 2026-12-10: Follow-up fix claimed for both Semester date fields. Manual entry now uses a keyboard that accepts `/`; both calendar icons open a picker in the active calendar system. Returned to resolved after validation below.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed, nine files unchanged, using the Flutter-bundled Dart executable.
- `flutter analyze`: passed, no issues.
- `flutter test`: passed, 28 host tests; no device or emulator used.
- Real temporary-file persistence tests cover creation/reconstruction, stable identity and creation time, title/date validation, one active Semester including overlapping requests, same-day terms, settings/history/credit/GPA preservation, corrupted/unsupported data preservation, and failed-write retry.
- Widget tests exercise the real form/store flow, reconstruct the application and store from the saved file, verify cancellation/system back, load-error retry, save failure with retained input, disabled save/back while saving, and English/Gregorian plus Persian/Jalali behavior.
- Checked both themes and languages at 320/360/393/412dp with long titles and a simulated keyboard. Inspected local host screenshots with actual B Nazanin, Inter, and Material icon fonts, including light/dark form and active-term views. Compared colors, borders, spacing, and card structure with the ticket 01 Semester-management references. The first-run form has no supplied exact frame; it extends those components. No visual correction to the source design was required.
- `git diff --check`: passed. `git check-ignore` confirms locally supplied B Nazanin binaries and generated screenshots remain excluded. No APK was built; host tests do not establish device execution or iOS compatibility. Existing font distribution limitations remain unchanged.
- Code review of `146c787...14518bf`: Standards — 0 actionable findings; Spec — 0 actionable findings. Both axes reviewed independently using the `code-review` skill. No additional application changes were needed.
- Follow-up validation after the directory/comment refactor: `dart format --output=none --set-exit-if-changed lib test` passed (13 files unchanged), `flutter analyze` passed with no issues, and `flutter test` passed all 28 host tests. Imports and the typography documentation path were updated; stale-path and Git whitespace checks passed.
- Follow-up code review of `146c787...538c721`: Standards — 0 actionable findings; Spec — 0 actionable findings. Both requested conventions are enforced in `AGENTS.md` and applied without changing ticket 04 behavior.
- Date-input follow-up: focused widget tests verified both icons, manual keyboard configuration, and selected dates in Persian/Jalali and English/Gregorian. Final `flutter analyze` passed with no issues; final `flutter test` passed all 98 host tests. `git diff --check` passed. No device or emulator was used.
