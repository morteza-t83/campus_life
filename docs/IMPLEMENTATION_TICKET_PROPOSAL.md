# CampusLife implementation ticket proposal

Status: approved with requested refinements; published to the local Markdown tracker. Implementation remains on hold.

Authority: [SPEC](SPEC.md), [development guide](../AGENTS.md), [glossary](../GLOSSARY.md), [requirements review](REQUIREMENTS_REVIEW.md), [assignment](ASSIGNMENT.md), and [identity ADR](adr/0001-student-application-id.md). The product overview and proposed schema are supporting references only.

## Execution and acceptance rules

- **Blocked by** lists only hard technical prerequisites, with transitive edges omitted. **Recommended order** is sequencing guidance, not a blocking edge. Prioritize P0, complete/polish P1 before P2, and address conditional iOS work at P3 after mandatory Android work. Independent slices within each priority may run in parallel when their hard blockers are resolved; coordinate shared boundaries. Priority scheduling is distinct from the technical dependency graph. The implementation hold remains in force.
- A/C and C requirements are mandatory. C* is conditional on modest effort. Optional field values and user activation do not make their capabilities optional. R19 representative samples are now selected by the user for isolated comparison/testing/demo use in 14 and extended by later slices; runtime seeding remains optional; R20 bonus scope is excluded.
- Each product slice includes its UI, canonical state, necessary durable data, validation, and appropriate host tests. Extend storage as slices land; do not build a speculative full schema or separate framework. Choose minimal state/storage mechanisms; Riverpod/Drift are not mandated. Keep necessary native calls behind narrow replaceable boundaries, with real production adapters.
- Every screen/form/dialog includes Persian/RTL/Jalali by default, English/LTR/Gregorian, both themes, useful empty states, working save/cancel/back behavior, and usable 320/360/393/412dp layouts with long text, keyboard and safe areas. Bundle actual fonts; use the approved components for missing designs. Persist changes across reconstruction/restart; use stable identities and relationships, Gregorian storage dates and canonical weekdays. No network/account is required.
- For relevant application changes, run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test`. All automated unit, host integration, widget and focused visual tests run through local `flutter test`; no devices, emulators or device integration runner. Use fixed clocks and fake native boundaries, but real serialization/persistence on temporary host-supported storage. An in-memory repository alone does not establish persistence correctness.
- Test rule edges at the domain boundary, critical collaborations through host integration, and UI-specific behavior through focused widget tests. Avoid duplicate tests across layers. Replace irrelevant counter assertions when the first product flow lands. Each ticket's criteria below supplement these shared criteria.
- Android release builds and artifact inspection are separate checks. Host tests and builds cannot establish installed APK execution, OS notification delivery or biometric hardware behavior. iOS execution remains untested. Do not introduce device smoke tests.
- Tickets 01 and 02 are necessary preparation exceptions to vertical slicing; 03 protects early delivery. No broad prefactoring is needed for the counter starter.

## Published breakdown

[Open the local ticket index](../.scratch/campus-life/README.md).

### 1. Render and verify the phone-frame design references

**Priority / obligation:** P0, A/C. **Coverage:** R01.

**Blocked by:** None.

**What it delivers:** A usable visual baseline before any screen visuals are implemented.

- [ ] Render all 34 phone frames (11 main and six supporting frames per theme) from the supplied Figcraft archive; record provenance and frame mapping.
- [ ] Inspect direction, wrapping, clipping, icons, geometry, overlays, scrolling and prototype destinations; distinguish link inspection from unverified native playback.
- [ ] Record genuine corrections and any unrenderable frame explicitly; the brand-board thumbnail cannot serve as a phone reference or satisfy this gate.

### 2. Prepare the actual B Nazanin and Inter font assets

**Priority / obligation:** P0, A/C. **Coverage:** R01.

**Blocked by:** None.

**What it delivers:** Offline typography assets ready for faithful screen implementation.

- [ ] Obtain Inter from its authoritative distribution; establish B Nazanin provenance/usage terms and prepare required regular/bold weights. Record licenses/sources; do not silently substitute fonts.
- [ ] Prepare family/script/weight mapping and typography-guide values: display 30/38, headline 22/28, body 14/22 and 12/18, caption 10/14.
- [ ] Verify asset readability and mixed-script/Persian numeral shaping in a focused host specimen before screen acceptance; record unresolved acquisition limits as blockers.

### 3. Establish Android identity and early APK viability

**Priority / obligation:** P0, A/C. **Coverage:** R03; story 55 (early gate).

**Blocked by:** None.

**What it delivers:** An early release APK with the approved student identity.

- [ ] Apply application ID `ir.sharif.mp.s401105764` and exact display name `401105764`, preserving ADR 0001 and its instructor-acceptance limitation.
- [ ] Run a release APK build separately from tests; inspect actual artifact package/display metadata and record output and any build blockers.
- [ ] Keep source changes small and readable; do not report the starter build as feature completion or installed execution evidence.

### 4. Create and reload the first active Semester

**Priority / obligation:** P0, C (R02 also A). **Coverage:** R02/R04/R05/R18; stories 1, 8, 9, 44.

**Blocked by:** 1, 2.

**What it delivers:** An offline first-run Semester form that saves a single current term and survives restart.

- [ ] Validate title/start/end dates; retain stable ID, creation date, archival state, total credits and any supplied GPA without adding GPA calculation.
- [ ] Empty first-run state leads to creation; prevent a second active Semester. Retain settings without seeding over user data.
- [ ] Establish minimal shared state/storage and host-test boundaries through this real flow; reconstruct the store/application against temporary persisted data and recover the same Semester.

### 5. Navigate the app and persist appearance preferences

**Priority / obligation:** P1, A/C. **Coverage:** R06/R11/R18; stories 3 (empty state), 4, 7, 42, 43, 54.

**Blocked by:** 4.

**What it delivers:** Five reachable destinations, predictable back navigation, and persistent locale/theme/week-start choices.

- [ ] Home shows localized current date and active Semester; Home, Timetable, Courses, Calendar and Profile routes work with useful empty states. Supporting functionality is completed in later slices.
- [ ] Actual bundled fonts, approved palette/components and typography appear in shell and settings controls; switching preferences updates direction, dates, labels and overlays and survives reload.
- [ ] Focused widgets verify navigation, preference switching and narrow/reference widths; later tickets extend the same behavior to their surfaces.

### 6. Manage Courses and inspect Course tabs

**Priority / obligation:** P1, A/C. **Coverage:** R06; stories 13–15.

**Blocked by:** 5.

**What it delivers:** Create/edit a Course in the active Semester and open its original details.

- [ ] Save title, code, instructor, 1–6 credits, accent color, default room and creation metadata; validate inputs and preserve ownership on reload.
- [ ] Course cards and Overview/Assignments/Projects/Exams tabs match the design; unimplemented activity types have useful empty entry points rather than fabricated counts.
- [ ] Editing updates the same Course in list/details; derive credits and available summaries from canonical records. Test create/edit/reload and invalid credit bounds.

### 7. Track Assignment work with explicit completion

**Priority / obligation:** P1, C. **Coverage:** R07/R18; stories 19–24, 26.

**Blocked by:** 6.

**What it delivers:** Create/edit an Assignment and track checklist work independently from completion.

- [ ] Persist title, description, definition/creation date, question information, ordered checklist, original deadline and explicit completion under its Course.
- [ ] Check/uncheck updates progress; last outstanding check offers complete/defer. Deferral retains 100% and completion false; normal completion remains available. Reopening preserves checked work.
- [ ] Derive Not Started/In Progress/Overdue/Completed correctly; completed work remains completed after its deadline, while unconfirmed 100% work can become overdue. Test deadline equality versus later time, modal outcomes and reload.
- [ ] Course summaries and original details agree after each transition.

### 8. Extend deadlines without losing history

**Priority / obligation:** P1, C. **Coverage:** R07; stories 24, 25.

**Blocked by:** 7.

**What it delivers:** The designed extension sheet saves successive accepted deadlines and optional reasons.

- [ ] Preserve original deadline and ordered full history across reload; latest accepted extension determines effective deadline.
- [ ] Status precedence is Completed, Overdue, Extended, In Progress, Not Started. At the effective deadline unfinished extended work remains Extended; after it, Overdue.
- [ ] Detail/history and Course summaries refresh from the same record; test multiple extensions, cancellation, reasons and deterministic status boundaries. Derive displayed durations from actual dates.

### 9. Plan Projects and explicitly complete Project Phases

**Priority / obligation:** P1, C. **Coverage:** R09; stories 27, 28.

**Blocked by:** 6.

**What it delivers:** Course Projects with ordered phases, deadlines and task-based progress.

- [ ] Create/edit/view Project and phase titles/descriptions, phase order/deadlines and tasks with durable Course/Project ownership.
- [ ] Derive phase/project progress from actual tasks; last phase task offers complete/defer with the same explicit-completion semantics as Assignments, including retained 100% open progress.
- [ ] Course summaries and phase details agree; test ordering, persistence, confirmation and deferral without duplicating independent progress values.

**Recommended order (not a blocker):** After 7 to reuse its confirmation interaction. The same semantics can be implemented independently against the approved contract.

### 10. Manage Assessments and preparation progress

**Priority / obligation:** P1, C. **Coverage:** R09; stories 29, 30.

**Blocked by:** 6.

**What it delivers:** Create/edit/view midterm, final and quiz Assessments from the Exams tab.

- [ ] Persist title, type, scheduled date/time, location, optional seat, topics, notes and preparation percentage linked to the Course.
- [ ] Enforce 0–100 preparation bounds; updating details/preparation refreshes Course summaries and survives reload.
- [ ] Verify all three types, validation and original-detail navigation with host checks.

### 11. Manage independent Events and optional posters

**Priority / obligation:** P1, C. **Coverage:** R09; story 35.

**Blocked by:** 5.

**What it delivers:** Reachable create/edit/detail forms for personal and university Events without requiring a Course.

- [ ] Persist title, description, date/time, location/link, optional organizer/poster and reminder preference; offer academic/workshop/seminar/cultural/sports/personal/other categories.
- [ ] Use a real production media-selection boundary and durable local media ownership; cancelled/failed selection keeps existing data usable. Scheduling is delivered in 20.
- [ ] Test independent ownership, field/category round-trip and media-selection outcomes using a fake platform picker.

### 12. Maintain a weekly Timetable

**Priority / obligation:** P1, C. **Coverage:** R08; stories 16, 17.

**Blocked by:** 6.

**What it delivers:** Add/edit Timetable Sessions and inspect the designed weekly view.

- [ ] Persist Course, canonical weekday, local start/end time, room and weekly-recurrence setting; reject invalid time ordering.
- [ ] Show Course/instructor/color and Saturday-to-Friday default; configured week start rearranges presentation only.
- [ ] Verify reload, recurrence representation and that language/week-start switches never move the actual class day. Overlap warnings follow in 19.

**Recommended order (not a blocker):** Keep conflict warnings in 19 at P2, preserving the approved P1 weekly-view/P2-warning split. Merging would either delay the core schedule or advance secondary work; the small warning slice stays independently verifiable.

### 13. Inspect a unified monthly and weekly Calendar

**Priority / obligation:** P1, C. **Coverage:** R10; stories 31–34.

**Blocked by:** 8, 9, 10, 11.

**What it delivers:** Monthly and weekly localized Calendar with source-linked activity markers and selected-day list.

- [ ] Show today/selection and Assignment effective deadlines, phase deadlines, Assessments/quizzes and Events with recognizable markers.
- [ ] Filter by activity type or Course; selecting an item opens its original record. Editing that record updates Calendar without creating copies.
- [ ] Host integration verifies extension/date moves, filters, source identity and Jalali/Gregorian dates across month boundaries.

- [ ] Switching modes preserves meaningful selection/filter state; week start, today and selected date follow preferences and locale.
- [ ] Weekly activity list/detail links agree with monthly mode after edits; verify week/month boundary dates and narrow layouts.

### 14. Complete the live dashboard and P1 visual acceptance

**Priority / obligation:** P1, A/C. **Coverage:** R01/R06/R11/R18; stories 5, 6, 14, 42, 43, 54.

**Blocked by:** 12, 13.

**What it delivers:** A polished daily overview fed by real academic records and working creation shortcuts.

- [ ] Show Course/activity counts, nearest deadline, today's Timetable Sessions and upcoming Assessments/Events for the active context; shortcuts open relevant forms and committed changes refresh summaries.
- [ ] Test create/edit/reload consistency across dashboard, Course tabs, Calendar and original detail routes; verify genuinely empty data remains empty.
- [ ] Compare all completed P1 surfaces against rendered references with actual fonts; check 412dp and 320/360/393dp, both themes/directions, long content/forms/overlays. Record provenance and justified differences without an invented fidelity score.
- [ ] Fix P1 interaction/visual gaps before starting P2; this is a polish gate, not a deferral of per-ticket UI quality or tests.
- [ ] Provide representative deterministic sample data for visual comparison, host tests and demonstration: Courses, Timetable Sessions, all activity types, varied progress/completion, extension history, and long Persian/English content. Extend fixtures in later slices for archive, profile, notifications and backup scenarios. Derive dates from a fixed clock; keep empty-state coverage. Load samples into isolated temporary/demo storage, never overwrite user data, never seed on normal reload or populate a new empty Semester.

### 15. Complete splash and skippable onboarding

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 2.

**Blocked by:** 5.

**What it delivers:** Designed splash and both onboarding steps with usable skip/setup routes.

- [ ] Follow first-run/completed setup state into the existing Semester/home flow; skip allows entry without registration/network or forced sample data.
- [ ] Persist relevant setup choices, preserve existing data and prevent onboarding from reinitializing records on later launches. Test skip, completion and returning use.

### 16. Edit the student Profile and reach settings

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 41.

**Blocked by:** 5.

**What it delivers:** Designed Profile with editable academic identity and real optional image selection.

- [ ] Persist name, field of study, faculty, optional student number and optional image; share the media boundary when available, handle cancel/failure and retain images after restart.
- [ ] Profile/settings entries navigate to implemented preference, Semester, data, notification and lock surfaces as those slices land; final delivery has no inert entries.
- [ ] Verify edit/cancel/reload and localized layout using fake native selection with real persistence.

**Recommended order (not a blocker):** Coordinate media selection with 11; Event completion is not required for Profile development. Each surface owns its wiring and tests.

### 17. Find content through Global Search

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 36.

**Blocked by:** 7, 9, 10, 11.

**What it delivers:** Designed Global Search for the content represented in the supplied search design.

- [ ] Match the reference result categories/controls against canonical stored records, with useful empty/no-result states and original-detail navigation.
- [ ] Edits and reloads update results consistently with Course/dashboard/Calendar; no duplicated search-only records. Verify representative queries and source routing.

**Recommended order (not a blocker):** After 13 for convenient consistency review. Search depends on source records and detail routes, not the Calendar UI.

### 18. Archive a Semester and start an empty term

**Priority / obligation:** P2, C. **Coverage:** R13; stories 10–12.

**Blocked by:** 8, 9, 10, 11, 12.

**What it delivers:** Designed end-term confirmation and read-only history with a clean new active Semester.

- [ ] Cancellation changes nothing; confirmed archival retains Courses, activities, unfinished work and metadata. Enforce read-only behavior in state mutations and every detail/form/shortcut route, not only hidden buttons.
- [ ] Create a new Semester without carryover or sample reseeding; maintain one active Semester and retain historical inspection.
- [ ] Host integration verifies archive/reload/new-term isolation; widget checks cover confirmation and blocked edits. Later search/reminder/restore routes must respect this contract.

### 19. Warn about Timetable Conflicts while permitting save

**Priority / obligation:** P2, C. **Coverage:** R08; story 18.

**Blocked by:** 12.

**What it delivers:** Visible overlap warnings without rejecting real conflicting schedules.

- [ ] Detect overlapping sessions on the same canonical day, exclude the edited record itself and permit keeping both sessions.
- [ ] Test actual overlap, adjacent non-overlapping times, different weekdays and edited sessions; persisted weekly view retains both records after warning/save.

### 20. Schedule real Reminders and complete Notifications

**Priority / obligation:** P2, C (screen also A). **Coverage:** R12/R14; stories 37–40.

**Blocked by:** 8, 9, 10, 11.

**What it delivers:** Designed Notifications screen/settings and real Android local-device scheduling for every required activity type.

- [ ] Offer per-source timing and persistent default interval/preferences for Assignments, phases, Assessments/quizzes and Events; store source/type and device notification identity/state.
- [ ] Implement production scheduler and required permissions. Denied/unavailable/error states remain understandable without blocking academic use.
- [ ] Effective-deadline edits reschedule; completion cancels unnecessary pending alerts; changes/reloads reconcile stored scheduling state. Notification selection opens the original detail through the shared protected-entry boundary; once locking lands, its guard applies without exposing protected content.
- [ ] Host tests fake scheduling/permission boundaries and verify timing, source routing, reschedule/cancel and failure responses; no claim of OS delivery verification.

### 21. Export a complete portable JSON backup

**Priority / obligation:** P2, C. **Coverage:** R15; story 45.

**Blocked by:** 16, 18, 20.

**What it delivers:** Designed Data Management export action producing a readable local backup.

- [ ] Export version/application identity/time, all Semesters and relationships, academic fields/checklists/tasks/completion, full extension history and profile/settings needed for restoration, including reminder preferences.
- [ ] Include selected media in a proportionate portable representation, never just private temporary paths. Exclude PIN/biometric secrets and prevent backup settings from bypassing current-device protection.
- [ ] Use real production file export with cancel/error feedback; host tests check real serialization of a representative complete dataset and portable media using fake file selection.

### 22. Enable and unlock with a real four-digit PIN

**Priority / obligation:** P2, C. **Coverage:** R16; stories 48, 49, 51–53 (PIN route).

**Blocked by:** 5.

**What it delivers:** Default-off security with protected PIN storage, cold-open lock and verified PIN changes.

- [ ] Explicit activation explains no in-app recovery if PIN and biometric routes are unavailable; validate four digits and store verification material through real appropriate protected storage.
- [ ] Designed lock protects cold-open and deep-linked content; wrong PIN does not unlock. PIN change requires current PIN at this stage; no unauthenticated reset/account recovery.
- [ ] Returning after more than 30 seconds in background relocks; below or exactly 30 seconds does not relock solely for that transition. Persist preference and handle normal lifecycle transitions.
- [ ] Fixed-clock/fake lifecycle/protected-storage tests cover activation, cold start, failed/successful verification, timing boundaries and PIN change; runtime uses the real storage bridge.

**Recommended order (not a blocker):** Follow 16 for settings polish if convenient; use the existing settings route and canonical preferences without waiting for Profile editing.

### 23. Unlock biometrically with PIN fallback

**Priority / obligation:** P2, C. **Coverage:** R16/R14; stories 49, 50, 52, 53.

**Blocked by:** 22.

**What it delivers:** Real biometric authentication without losing PIN access or exposing notification-linked data.

- [ ] Configure production biometric authentication/permissions; successful authentication can unlock or authorize PIN change.
- [ ] Unavailable, failed, cancelled or errored biometric authentication keeps protected content locked and PIN usable; recovery explanation remains accurate.
- [ ] Protected deep-link entry waits for authentication and then opens the original record; tests inject authentication results and verify no protected-content bypass. Do not claim hardware validation.

**Recommended order (not a blocker):** Coordinate with 20 for notification entry. Biometric implementation needs only the PIN/lock boundary; 26 verifies the combined notification/authentication route.

### 24. Restore by validated, confirmed, atomic replacement

**Priority / obligation:** P2, C. **Coverage:** R15; stories 46, 47.

**Blocked by:** 21, 22.

**What it delivers:** Data Management import that safely replaces rather than merges local records.

- [ ] Real file selection feeds validation of supported version/format, required fields, ranges, identities and relationship integrity before explicit replacement confirmation.
- [ ] Invalid/cancelled imports preserve current data; failed replacement leaves no partial dataset or broken media. Valid replacement restores complete portable data and removes stale records rather than merging.
- [ ] Reconcile pending device Reminders with restored records; retain current-device lock/authentication protection and never import another device's PIN/biometric secrets.
- [ ] Host tests use real persistence/serialization and temporary media storage for full round-trip, cancellation, malformed/dangling data, injected replacement failure, stale-reminder reconciliation and lock preservation.


**Recommended order (not a blocker):** Coordinate with 23 for biometric-protection review. Restore needs the current-device lock contract from 22, not biometric completion; 26 verifies all integrations.

### 25. Preserve modest-effort iOS compatibility/configuration

**Priority / obligation:** P3, C*. **Coverage:** R17; story 56.

**Blocked by:** 21, 23.

**What it delivers:** Shared code and practical iOS platform configuration for a future validation phase.

- [ ] Review chosen dependencies/shared code and configure practical iOS requirements for notifications, authentication, protected storage and files/media; avoid Android-only assumptions in shared flows.
- [ ] Record completed configuration and remaining limits. If an item exceeds modest effort, document the concrete conflict for scope resolution rather than silently dropping it.
- [ ] Do not build, sign, distribute or test iOS; describe support as untested compatibility. Compatible choices are considered throughout earlier slices, not postponed until this review.

**Recommended order (not a blocker):** After mandatory Android delivery (26), at P3. Configuring shared adapters technically depends on 21 and 23; conditional iOS work never blocks 26.

### 26. Verify required coverage and prepare Android delivery/presentation

**Priority / obligation:** mandatory Android release gate, A/C; after P2. **Coverage:** R01/R02/R03/R11/R18; story 55.

**Blocked by:** 3, 14, 15, 17, 19, 23, 24.

**What it delivers:** Complete source, final release APK and presentation evidence aligned with all four scoring areas.

- [ ] Audit every mandatory Android requirement/ticket and all interactive routes, supporting screens, forms, tabs, menus and settings. Resolve required gaps; no bonus work displaces them.
- [ ] Compare P2 surfaces as well as core screens with rendered references; record intentional corrections/identity exception and verify both languages/themes and target widths, empty states and overlays.
- [ ] Run required formatter/analyzer/local `flutter test` checks; cover critical offline workflows with real temporary persistence and necessary fake native boundaries. Record actual results and native/device verification limits.
- [ ] Separately run final release APK build and inspect actual application identity/artifact. Prepare complete source and presentation demonstrating structure, implemented flows, four scoring areas and explained deviations. Neither build nor host checks proves installed execution; iOS remains untested.
- [ ] Verify notification-to-original-detail navigation while locked and unlocked, including authentication failure, using fake native services through local `flutter test`.
- [ ] Include representative isolated demo data and visual evidence without modifying user-owned records. Conditional iOS work is neither an Android release blocker nor evidence of tested iOS execution.

## Coverage audit

| Requirement | Tickets |
| --- | --- |
| R01 | 1, 2, 5, 14, 26 |
| R02 | 4; shared acceptance throughout; 26 |
| R03 | 3, 26 |
| R04 | 4; durable data in every product slice |
| R05 | 4 |
| R06 | 5–7, 14 |
| R07 | 7, 8 |
| R08 | 12, 19 |
| R09 | 9–11 |
| R10 | 13 |
| R11 | 5; shared UI acceptance throughout; 14, 26 |
| R12 | 15–17, 20 |
| R13 | 18 |
| R14 | 20, 23, 24, 26 |
| R15 | 21, 24 |
| R16 | 22–24 |
| R17 | 25; compatible choices throughout |
| R18 | 4; feature-specific host checks throughout; 14, 26 |
| R19 | Required empty states throughout; isolated samples in 14 and later slices; demonstration in 26 |
| R20 | Unrequested bonus work excluded |

All stories 1–56 remain assigned in ticket coverage above. Story 3 includes required empty states and the selected safe sample-data work. No mandatory scope is classified as bonus.

## Refinements and publication

The original 13/14 are merged into 13; later tickets shift down by one. Original 12/20 remain separate (now 12/19) to preserve P1 core timetable and P2 conflict-warning priorities. Original 9/17/18/24 now depend only on their actual source or authentication prerequisites; shared UI reuse is recommended coordination. Original 27 is now 26 and excludes conditional iOS as a blocker. The 26 published ticket files are indexed in the local tracker; their shared acceptance rules above remain binding. Tracker publication does not authorize implementation.
