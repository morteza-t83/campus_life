# 06: Manage Courses and inspect Course tabs

**What to build:** Create/edit a Course in the active Semester and open its original details.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** resolved

**Authorization:** Ticket 06 explicitly authorized by the user on 2026-12-10; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P1, A/C. **Coverage:** R06; stories 13–15.

- [x] Save title, code, instructor, 1–6 credits, accent color, default room and creation metadata; validate inputs and preserve ownership on reload.
- [x] Course cards and Overview/Assignments/Projects/Exams tabs match the design; unimplemented activity types have useful empty entry points rather than fabricated counts.
- [x] Editing updates the same Course in list/details; derive credits and available summaries from canonical records. Test create/edit/reload and invalid credit bounds.

## Comments

- 2026-12-10: Ticket 06 explicitly authorized. Fetched origin, fast-forwarded master to `4374ce7`, verified ticket 05 is resolved, and created `feat/06-course-management`. Scope is ticket 06 only; ownership remains unspecified.
- User confirmed app UI as the only new test seam and `4374ce7` as the code-review baseline. UI tests use real temporary-file storage and reconstruct the app/store; no Course store/model tests were added.
- Added Course create/edit, active-Semester list/search and original details with Overview/Assignments/Projects/Exams tabs. Stable identity, ownership, creation time, color and room survive edits/reload. Credit totals derive from Course records; legacy archived terms without Course records retain supplied credits/GPA.
- Activity tabs provide truthful empty states and a working return to Course information. Activity creation and timetable-based filters remain in their dependent tickets; no fabricated activity counts or schedule data are shown. Missing Course forms use existing input/button/palette components.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed, 24 files unchanged. `flutter analyze`: passed, no issues. Final `flutter test`: passed all 57 host tests, including 23 new Course UI tests; no device/emulator or APK build.
- Course UI coverage: create/edit/reconstruction, stable card identity and displayed creation date, all required fields and optional room, persisted accent choice, 1/6 credit bounds and invalid inputs, multiple-Course credit totals in list/Semester, local title/code/instructor search, failed-save preservation/retry, cancellation, four tabs, and long content with keyboard at 320/360/393/412dp in both locales/themes. Latin Course codes explicitly use Inter; record text preserves Latin runs in Inter inside Persian layouts.
- Regenerated light/dark Figcraft reference pages with the installed CLI and inspected Course list/details frames. Compared 412dp host captures with actual B Nazanin/Inter/icons: directional stripe, bordered rounded cards, credit pills, tab selection, palette and typography. Long Course headers ellipsize; complete titles remain readable on list cards. No source-design corrections. Dynamic empty content and missing forms intentionally replace illustrated activity samples; horizontal tab scrolling keeps labels readable at narrow widths.
- Local specimen PNGs are ignored under `.scratch/campus-life/course-{form,list,details}-{fa,en}-{light,dark}.png`; generated references and local B Nazanin binaries are excluded from Git. Existing font distribution limitations remain. Host checks do not establish device execution or iOS compatibility.
- Full-suite concurrency exposed a fixed test-delay assumption; the save helper now waits on the visible button's saving state before asserting, and the complete suite passes.
- Code review against confirmed baseline `4374ce7`: Standards identified Latin text styling in Persian input fields and noted completion status must change after acceptance; Spec identified blue credit pills that did not follow the Course accent. Fixed mixed-script editing with shared styling that preserves Flutter composing spans, derived stripe/pill colors from the Course accent in both themes, and set `resolved` after acceptance. Also shared numeral normalization and corrected English tab-label wrapping. Both reviewers confirmed no remaining actionable findings; final Standards 0, Spec 0.
- New UI regression failed before the mixed-script input fix and passes after it; accent-pill regression likewise failed before correction. Final width/theme matrix asserts teal/purple pills in light/dark modes and accepts Arabic-Indic as well as Persian/Latin credit input. Inspected regenerated Course specimens after corrections; English tab labels remain on one line and Course stripes/pills agree.
