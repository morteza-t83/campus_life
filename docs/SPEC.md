# CampusLife Project Specification

Status: specification updated with the confirmed product scope and the user's host-only testing requirements. Application implementation has not started and requires a separate instruction.

## Problem Statement

Students keep course schedules, homework deadlines, project milestones, assessments, and personal events in separate places. They need a coherent view of their academic term and a reliable way to track progress and upcoming obligations offline.

This university assignment requires converting the approved CampusLife design into a usable Flutter application. Success depends on assignment compliance, visual fidelity, working interactions, clear code, an installable Android APK, and an explanation of the implementation. A collection of static screens does not satisfy the assignment.

## Solution

Build a personal, offline academic planner with a dashboard, timetable, courses and course details, calendar, events, notifications, profile, semester management, data management, and global search. Preserve the approved design and complete missing forms using its existing components.

Support Persian with RTL layout and Jalali dates by default, English with LTR layout and Gregorian dates, and light and dark themes. Persist user changes locally. Include real local notifications, JSON backup/restore, and optional PIN/biometric locking. Deliver an installable Android APK; verify application behavior with host-only automated tests and check the build separately. Retain modest-effort iOS compatibility and configuration while deferring iOS builds and testing.

### Authority and scope

| Source | Authority |
| --- | --- |
| Assignment | Mandatory evaluation, interaction, responsiveness, naming, and delivery requirements. |
| Approved Figcraft design | Visual identity, screen composition, components, navigation, and depicted behavior. The user selected the typography guide over conflicting named styles. |
| Requirements review and confirmed conversation decisions | Resolved ambiguities and approved exceptions, all preserved below. |
| Domain glossary | Canonical vocabulary, especially Course versus Timetable Session, and Assignment Progress versus Assignment Completion. |
| Existing ADR 0001 | Approved Android application ID correction. |
| Product overview | Academic workflows and behavior where not superseded by confirmed decisions. |
| Proposed database schema and embedded handoff | Starting data relationships and technical guidance; extend omissions minimally to satisfy confirmed behavior. They do not mandate a library choice. |

The original mandatory naming pattern is `ir.sharif.mp.{std_id}`, with the display name equal to `{std_id}`. For student `401105764`, the user approved application ID `ir.sharif.mp.s401105764` because the literal numeric pattern fails local Android package validation. Display name remains exactly `401105764`. This is a documented exception, not evidence that the instructor has accepted the correction.

### Requirement priorities

Priority determines implementation order, not permission to drop confirmed scope. **A** means assignment-mandatory; **C** means a confirmed product requirement, also mandatory for this project; **C*** means confirmed but conditional on modest effort; **O** means discretionary; **B** means bonus. A feature being optional for the student to enable or populate does not make its implementation optional.

| Priority | Purpose and order |
| --- | --- |
| P0 | Establish prerequisites and protect delivery: rendered design references, actual fonts, simple foundations, durable data, application identity, host test setup, and APK build viability. Delivery and presentation remain release gates. |
| P1 | Build and polish the core UI flows, with correct domain behavior, localization, themes, and responsive layouts. Complete these before investing in secondary capabilities. |
| P2 | Complete supporting screens and confirmed secondary functionality after the core is stable. These remain required before declaring the confirmed scope complete. |
| P3 | Add the confirmed modest-effort iOS compatibility/configuration after Android requirements; optional extras and bonus work come last and require a separate scope decision. |

The four main scoring areas each carry 10 points: visual accuracy, code quality, APK execution, and presentation. Establish build viability early, keep code simple throughout, and prioritize polished core screens over lower-priority features. Reserve time for final visual comparison and presentation; do not consume it on bonus work.

The following matrix applies to all detailed requirements in the matching sections below.

| Requirement group | Obligation | Priority | Dependency or scoring rationale |
| --- | --- | --- | --- |
| R01: Figcraft rendering, typography authority, Inter/B Nazanin preparation | A/C | P0 gate; P1 visual acceptance | Required before screen visuals; directly protects the 10 UI points. |
| R02: Readable structure, minimal state/storage choices, host-only test setup | A/C | P0, maintained throughout | Supports the 10 code-quality points and every subsequent flow. No mandated Riverpod/Drift adoption. |
| R03: Approved package/display name, Android build, source/APK/presentation delivery | A/C | P0 viability and release gate | Protects APK and presentation points; preserve ADR 0001 and explain deviations. |
| R04: Offline use, stable records, persistent profile/settings/academic state, required schema corrections | C | P0 | Shared basis for every functional screen; mocks alone cannot replace durable data. |
| R05: Active Semester and new-term setup | C | P0 | Course/activity ownership and consistent summaries depend on it. |
| R06: Primary navigation, dashboard, Course list/details, add/edit/detail forms | A/C | P1 | Main evaluation/demo paths; requires shared state and visual prerequisites. |
| R07: Assignments, checklist progress, confirmation/deferral, completion/reopening, statuses, extension history | C | P1 | Central interactive flow; feeds dashboard, Calendar, and later reminder reconciliation. |
| R08: Timetable management and weekly view | C | P1; overlap warning P2 | Depends on Courses and canonical weekday handling; core schedule view comes before the extra warning behavior. |
| R09: Projects/Phases, Assessments, Events and associated fields/progress | C | P1 | Completes Course tabs and Calendar source records; phase confirmation reuses Assignment behavior. |
| R10: Monthly/weekly Calendar, filters, source-detail navigation | C | P1 | Depends on activity records and deadline rules; integration of the main academic flows. |
| R11: Persian/English, RTL/LTR, Jalali/Gregorian, light/dark, responsive layouts and empty states | A/C | P1, designed from P0 | Cross-cutting fidelity and usability; apply while building core flows rather than retrofit. |
| R12: Splash/onboarding, Global Search, Profile, Notifications screen/settings | A/C | P2 | Required supporting design surfaces; build on stable navigation and content. |
| R13: Read-only archive and empty new Semester without carryover | C | P2 | Depends on academic relationships and read-only enforcement across core flows. |
| R14: Real local notifications, timing, rescheduling/cancellation, permission states | C | P2 | Depends on completed deadline/status behavior; automated tests use fake platform services only. |
| R15: JSON export, validated/confirmed replacement, failure preservation, media and reminder reconciliation | C | P2 | Depends on a stable persisted model, extension history, and device-service contracts. |
| R16: Optional-to-enable real PIN/biometric lock, 30-second relock, verified PIN change and recovery policy | C | P2 | Required implementation despite default-off setting; host tests fake authentication and lifecycle inputs. |
| R17: Modest-effort shared iOS compatibility and platform configuration | C* | P3 | Keep dependency choices compatible early; dedicated configuration follows required Android work. Builds/testing remain deferred. |
| R18: Automated domain, state, persistence, critical-flow and UI checks | C | P0 setup; P1/P2 alongside features | Every automated test runs locally through `flutter test`, without devices or emulators. |
| R19: Initial sample dataset | O | P1 if useful | Useful for fidelity/demo; empty states are required even if seeding is omitted. Never overwrite user data. |
| R20: Additional unrequested features or optimization beyond required quality | B | P3, after required work | Up to 10 bonus points; none committed by this specification. Avoid speculative features or architecture. |

Optional field values, poster/profile-image selection, lock activation, reminder activation, and onboarding skip are user choices within required capabilities. Existing GPA data may be retained, but a new grade-entry/GPA-calculation subsystem remains out of scope. P2 requirements are not reclassified as optional or bonus because they are less central to the UI assignment.

### Dependency order

1. Prepare rendered design references and font assets; establish identity/build viability, minimal local state/persistence, and host test infrastructure. These are preparation/implementation tasks for a later authorized phase.
2. Establish Semester/Course ownership, shared navigation, theme/locale foundations, and the dashboard/Course shell.
3. Implement Assignment progress/completion/deadlines, then Project Phases, Assessments, Events, and Timetable records. Feed the Calendar and dashboard from the same state.
4. Polish P1 interactions and screen fidelity across both themes, languages, and target widths before secondary feature work.
5. Complete P2 supporting screens, archive behavior, native integrations, backup/restore, and locking against the established contracts.
6. Address modest-effort iOS configuration, then review required acceptance coverage, APK artifact/metadata, source, visual evidence, and presentation. Leave bonus work until required quality is secured.

## User Stories

Story numbers are stable. Every story is assigned below; detailed wording and confirmed functionality are preserved.

| Story IDs | Obligation | Priority | Dependency/interpretation |
| --- | --- | --- | --- |
| 1, 8, 9, 44 | C | P0 | Offline foundation, active Semester ownership, and durable data. |
| 55 | A/C | P0 viability; release gate | Application identity/build early; complete source/APK/presentation after required flows. |
| 3 | C for empty states; O for seeding | P1 | Helpful empty states are required; a sample dataset is discretionary. |
| 4–7, 13–17 | A/C | P1 | Main shell, dashboard, Courses, Course tabs, and Timetable; depend on P0 data and visual assets. |
| 19–28 | C | P1 | Assignments and Projects; domain rules precede summaries/reminders and feed phase behavior. |
| 29–35 | C | P1 | Assessments and Events supply Calendar records; Calendar filters/detail links follow those records. |
| 42, 43, 54 | A/C | P1, foundations from P0 | Locale/theme/responsive behavior applies to every screen, including later P2 screens. |
| 2, 36, 40, 41 | A/C | P2 | Supporting designed surfaces; depend on working navigation/content. |
| 10–12, 18 | C | P2 | Semester history and overlap warnings extend stable academic flows. |
| 37–39 | C | P2 | Real reminder functionality follows source records and deadline/completion rules. |
| 45–47 | C | P2 | Backup/restore requires stable persisted relationships and failure-safe replacement. |
| 48–53 | C | P2 | Real but optional-to-enable security; host tests cover logic through fake device boundaries. |
| 56 | C* | P3 | Preserve modest-effort iOS compatibility; no iOS builds or tests. |

No existing story is bonus-only. New bonus stories require separate scope agreement after mandatory requirements are satisfied.

### Getting started and daily overview

1. As a student, I want to open CampusLife without registering or connecting to a server, so that I can manage my academic life offline.
2. As a student, I want the designed splash and onboarding flow, with the option to skip setup, so that I can start using the app quickly.
3. As a student, I want initial sample content and a meaningful empty state when no content exists, so that I can understand the app and add my own information.
4. As a student, I want the dashboard to show the current date and active Semester, so that I know which term I am viewing.
5. As a student, I want counts of Courses and activities, my nearest deadline, today's Timetable Sessions, and upcoming Assessments and Events, so that I can prioritize my day.
6. As a student, I want dashboard shortcuts to create relevant activities, so that common actions take few steps.
7. As a student, I want the five primary destinations and working back navigation, so that I can move between Home, Timetable, Courses, Calendar, and Profile predictably.

### Semesters, courses, and timetable

8. As a student, I want to create a Semester with a title and start/end dates, so that my academic information has a clear term boundary.
9. As a student, I want only one active Semester, so that current summaries and activity lists remain consistent.
10. As a student, I want to confirm end-of-term archival, so that I do not archive the current Semester accidentally.
11. As a student, I want archived Semesters and their unfinished activities to remain available for read-only inspection, so that I can review history without changing it.
12. As a student, I want a new Semester to begin empty without automatically moving unfinished work, so that each term remains independent.
13. As a student, I want to manage a Course's title, code, instructor, credits, color, and default room, so that my course list represents my actual studies.
14. As a student, I want Course cards to show relevant activity summaries, so that I can identify outstanding work.
15. As a student, I want Course details with Overview, Assignments, Projects, and Exams tabs, so that all work for one Course is grouped together.
16. As a student, I want to add and edit Timetable Sessions with their Course, weekday, times, location, and recurrence, so that I can maintain my class schedule.
17. As a student, I want a weekly timetable with the designed Saturday-to-Friday default and configurable week start, so that I can inspect my week naturally.
18. As a student, I want a warning when sessions overlap while still being allowed to save them, so that the app represents real schedule conflicts.

### Assignments and projects

19. As a student, I want to create and edit Assignments with a title, description, definition date, deadline, question count, and checklist, so that I can break homework into manageable work.
20. As a student, I want checking and unchecking checklist items to update Assignment Progress, so that I can see how much work is done.
21. As a student, I want checking the last outstanding item to offer a completion modal, so that I can confirm completion or keep the Assignment open for review.
22. As a student, I want declining that modal to preserve 100% progress without marking the Assignment complete, so that I can check my work later.
23. As a student, I want explicit completion and reopening actions, so that I control Assignment Completion independently of checklist progress.
24. As a student, I want accurate Not Started, In Progress, Extended, Overdue, and Completed states, so that I can identify what needs attention.
25. As a student, I want deadline extensions to preserve the original deadline, every successive extension, and optional explanations, so that the history remains understandable.
26. As a student, I want a completed Assignment to remain completed after its deadline passes, so that finished work is not incorrectly shown as overdue.
27. As a student, I want Projects with ordered Project Phases, descriptions, deadlines, and tasks, so that I can organize multi-stage coursework.
28. As a student, I want each Project Phase to show task progress and use the same explicit completion confirmation as Assignments, so that a fully checked phase can remain open for review.

### Assessments, calendar, and events

29. As a student, I want to manage midterm, final, and quiz Assessments with title, date/time, location, optional seat, topics, and notes, so that I can prepare for each examination.
30. As a student, I want to record preparation progress between 0% and 100%, so that I can track readiness for an Assessment.
31. As a student, I want monthly and weekly Calendar views showing today and the selected date, so that I can inspect upcoming work at different time scales.
32. As a student, I want the Calendar to combine Assignment deadlines, Project Phase deadlines, Assessments, quizzes, and Events with recognizable type markers, so that I have one schedule.
33. As a student, I want a selected day's activity list and filters by activity type or Course, so that I can focus on relevant work.
34. As a student, I want a Calendar activity to open its original details, so that I can inspect or update the same record rather than a disconnected copy.
35. As a student, I want Events independent of Courses, with title, description, date/time, location or link, category, organizer where applicable, and an optional poster, so that university and personal plans are represented.
36. As a student, I want Global Search to find the content represented in the supplied search design and open its original record, so that I can locate information quickly.

### Reminders, settings, and local data

37. As a student, I want real device-local Reminders for Assignments, Project Phases, Assessments, quizzes, and Events, so that I receive alerts without a server.
38. As a student, I want to select reminder timing and a default reminder interval, so that alerts suit my routine.
39. As a student, I want a deadline change to update its Reminders and completion to cancel unnecessary pending alerts, so that notifications remain relevant.
40. As a student, I want the designed Notifications screen and usable notification settings, so that I can understand and control alerts.
41. As a student, I want my profile to contain my name, field of study, faculty, optional student number, and optional image, so that the app reflects my academic context.
42. As a student, I want language switching to update all labels, forms, messages, statuses, dates, and layout direction, so that the selected language works throughout the app.
43. As a student, I want light and dark themes across all screens and dialogs, so that the interface is visually consistent in either theme.
44. As a student, I want edits, progress, Semesters, profile, and settings to survive restarts, so that I can rely on the app.
45. As a student, I want readable JSON export containing my complete academic data and relationships, so that I can create a local backup.
46. As a student, I want a valid backup to replace current data only after explicit confirmation, so that restoration is deliberate.
47. As a student, I want an invalid or cancelled import to leave current data intact, so that a failed restore does not lose my work.

### App locking and quality

48. As a student, I want app locking disabled by default and enabled explicitly, so that I choose whether access requires authentication.
49. As a student, I want an enabled lock to require the designed four-digit PIN or successful biometric authentication when opening the app, so that casual access is restricted.
50. As a student, I want PIN authentication available when biometrics cannot be used, so that unavailable hardware does not prevent normal access.
51. As a student, I want the app to relock when I return after more than 30 seconds in the background, so that a short interruption and a longer absence are handled differently.
52. As a student, I want changing my PIN to require the existing PIN or successful biometric authentication, so that a PIN cannot be replaced without verification.
53. As a student, I want to be told when enabling the lock that no in-app recovery exists if I lose the PIN and cannot authenticate biometrically, so that I understand the consequence.
54. As a student, I want layouts usable on different mobile screen sizes with readable text, working forms, and reachable controls, so that the app remains usable beyond the reference device.
55. As an assignment evaluator, I want an installable Android APK with the approved identity, working main flows, readable source, and an implementation presentation, so that I can assess compliance and quality.
56. As the project owner, I want shared Flutter code and compatible dependencies/configuration for iOS at modest extra effort, so that later iOS testing remains possible without claiming unverified support.

## Implementation Decisions

### Scope, structure, and navigation

- Use Flutter and keep the structure readable, organized, and proportionate to a university UI assignment. Prefer a small shared application state/data surface over unnecessary layers or duplicate feature frameworks.
- Logical responsibilities are presentation/navigation, academic state and derived summaries, local persistence/backup, and thin device integrations for reminders and locking. These describe responsibilities, not a prescribed directory structure or mandatory architecture.
- Riverpod and Drift appear in the handoff but remain implementation-planning options. Durable local storage is mandatory; neither a mock-only runtime nor a particular database/state package is required by the confirmed decisions.
- Provide usable add/edit/detail flows, form validation, tabs, menus, filters, confirmation dialogs, and navigation. Represent committed changes consistently in dashboard summaries, lists, search, Calendar, and original detail views.
- Complete missing Event, Project, Assessment, and create/edit screens using the supplied component language and simple forms. Do not substitute an unrelated redesign.
- Initial sample content is allowed. It must remain consistent across screens and must not overwrite edits or replace a new empty Semester on later launches. Empty states must offer a useful next action.
- Semester archival makes its academic records read-only throughout the app. New Semesters receive no automatic carryover of unfinished work.

### Visual contract and preparation gates

The archive contains 10 design pages and 34 phone frames at 412 by 892: 11 main frames in each theme and six supporting frames in each theme. The cover's claim of eight pages and 45+ screens is not the actual inventory.

| Main frame set, light and dark | Supporting frame set, light and dark |
| --- | --- |
| Dashboard, Courses List, Course Details, Timetable, Calendar, Profile, Notifications, Semester Management, Data Management, Global Search, LTR Dashboard | Splash, Onboarding Step 1, Onboarding Step 2, Extend Deadline Sheet, End Semester Confirmation, Lock Screen |

- Treat these frames as fidelity references, not 34 distinct product features. Support English and both themes throughout the app even where the archive provides only a specific example.
- Primary colors: light `#2563EB`, dark `#8AB4F8`; background: `#F8FAFC` / `#10141D`; surface: `#FFFFFF` / `#171E2A`; secondary: `#0D9488` / `#5EEAD4`. Match the rest of the supplied palette, spacing, icons, imagery, and component states.
- The typography guide overrides conflicting named/component styles: display size/line-height 30/38, headline 22/28, body 14/22 and 12/18, caption 10/14. Use the specified weights and scripts from the design, with B Nazanin and Inter. The general 16dp padding/radius convention does not override more specific component geometry.
- Preserve the approved identity and composition; document the reason for genuine corrections and approved deviations for the presentation.
- **Figcraft verification gate:** before implementing the screen visuals, obtain rendered phone-frame references through a suitable viewer/export workflow. Compare all main and supporting frame sets, inspect text direction, line wrapping, clipping, icon shapes, component geometry, scrolling, overlays, and prototype destinations. The [rendered reference inventory](design-reference/README.md) records the verified phone exports. A brand-board thumbnail or semantic parsing alone cannot satisfy phone-screen visual verification.
- If a frame cannot be rendered or interpreted, record the affected frame and limitation explicitly. Do not report its appearance as verified or invent a design change to conceal the gap.
- **Font preparation gate:** before visual implementation and screenshot comparison, obtain Inter from its authoritative distribution, record its source/license, and bundle the required font assets for offline use. Ticket 02 prepares tracked Inter and ignored, locally supplied B Nazanin Regular/Bold assets; see [typography setup](TYPOGRAPHY.md). On 2026-12-09 the user authorized local B Nazanin development with binaries excluded from Git. Its unresolved redistribution license limits APK distribution rather than blocking local development. Establish appropriate rights before distributing an APK containing those assets. A silent system-font substitution does not satisfy fidelity.
- Keep the B Nazanin/Inter family assignment and font weights consistent with the guide and frame content. Verify shaping, Persian numerals, mixed-script text, and English labels after the actual fonts are available.
- Use 412dp as the reference width and check the design's 320, 360, and 393dp examples. Adapt layout and scrolling to available width, height, keyboard, and safe areas rather than scaling a fixed screenshot.

### Data relationships and persistence

Retain the proposed schema's relationships: a Semester contains Courses; a Course owns Timetable Sessions, Assignments, Projects, and Assessments; Assignments contain checklist items; Projects contain Project Phases; phases contain tasks. Events do not require a Course. Reminders refer to their source activity.

| Area | Required retained data or minimal correction |
| --- | --- |
| Semester | Title, start/end dates, archival state, stable identity, creation date, total credits, and any supplied GPA value. One active Semester; preserve historical records. No new GPA calculation feature is implied. |
| Course | Semester relationship, title, code, instructor, credits, accent color, default room, and creation date. Preserve the supplied 1–6 credit constraint. |
| Timetable Session | Course, canonical weekday, local start/end time, room, and weekly-recurrence setting. Validate time ordering; report overlaps as warnings while permitting save. |
| Assignment | Course, title, description, definition/creation date, question information, ordered checklist, original deadline, explicit completion, and full extension history. |
| Project and Project Phase | Course/Project relationships, title/description, phase order, phase deadlines, tasks, and explicit phase completion. Derive progress from actual tasks; avoid contradictory independent progress values. |
| Assessment | Course, title, midterm/final/quiz type, scheduled date/time, location, optional seat, topics, notes, and preparation percentage constrained to 0–100. |
| Event | Title, description, category, date/time, location/link, optional organizer/poster, and reminder setting. Retain the supplied academic, workshop, seminar, cultural, sports, personal, and other categories. |
| Deadline Extension | Source activity, original deadline retained on that activity, successive deadline values, ordering, and optional reasons. The latest accepted extension determines the effective deadline. |
| Reminder | Source identity/type, scheduled timing and device notification identity/state sufficient to reschedule or cancel it. Include Project Phase reminders omitted from the original ERD. |
| Profile and settings | Persist profile, locale, theme, week start, notification preferences/default timing, and lock preferences; the proposed schema omits these records. |

- Use stable relationships and one canonical representation for each record; reconcile the handoff's inconsistent names with the glossary rather than creating duplicate Assignment/task models.
- Store dates as standard Gregorian timestamps/instants and display them according to locale. Keep weekday identity independent of language and week-start preference; switching language must not move an existing class to another day.
- Persist edits and relationships across restarts. Store PIN verification material in appropriate protected local storage; ordinary academic backups must not provide a route around the current device's lock.
- The schema's single extended-deadline field is not a substitute for history. Its reminder, profile/settings, Event description/poster, Assessment title/notes, and phase-description omissions must be filled only as needed for this scope.
- Keep date-derived sample labels internally consistent; do not reproduce the conflicting extension-duration examples literally.

### Progress, completion, and deadline rules

| Condition, in precedence order | Assignment status |
| --- | --- |
| Explicit completion is set | Completed, even after the deadline passes |
| Not completed and the current instant is later than the effective deadline | Overdue, including after an extended deadline |
| Not completed, an extension exists, and the effective deadline has not passed | Extended |
| Not completed and checklist work has been checked | In Progress |
| Not completed and no checklist work has been checked | Not Started |

- Effective deadline is the latest accepted extension or, if none exists, the original deadline. Preserve all prior deadlines and reasons.
- Checking the last outstanding Assignment item opens a modal offering explicit completion or deferral. Suggested English meaning: "All questions are done. Mark this assignment complete?" with "Complete assignment" and "Not now". Localize the corresponding Persian copy.
- Deferral retains the checked items and 100% progress, leaves completion false, and keeps the normal completion action available. Status still follows deadline/extension precedence; 100% progress alone cannot prevent an overdue state.
- Project Phases use the same last-task confirmation and deferral behavior. Do not infer completion solely from checked tasks.
- Reopening an Assignment changes explicit completion; it does not erase checklist history as a side effect. Relevant views must refresh from the same record.

### Device notifications and app lock

- Use real local-device scheduling. Reminder controls must not be simulated. Configure required platform permissions and handle denied permission or unavailable capabilities with an understandable state while keeping academic data usable.
- Reschedule affected Reminders after deadline changes and cancel unnecessary alerts after completion. Use the source record for notification/detail navigation and respect an enabled lock before showing protected content.
- Locking is optional and off by default. When enabled, cold opening requires the designed four-digit PIN or successful biometric authentication; PIN remains the fallback when biometrics are unavailable or fail.
- Returning after **more than 30 seconds** in the background requires authentication again. A shorter interruption does not introduce another unlock request solely because of the background transition.
- PIN changes require the current PIN or successful biometric authentication. Explain during activation that forgotten-PIN recovery is unavailable inside the app if neither route is usable. Do not add email/account recovery or an unauthenticated PIN reset.
- Preserve these behaviors across normal lifecycle transitions. A backup import must not silently disable the lock or restore another device's biometric/PIN secrets.

### Backup and restore

- Export a readable, versioned JSON payload with application identity, export time, all Semesters, relationships, academic records, extension history, and profile/settings needed to restore user data. The supplied short JSON example is illustrative, not the complete export contract.
- Preserve user-selected local media in a portable representation if included in a backup; a device-private temporary path alone is not a usable restored image. Keep the mechanism proportionate to the assignment.
- Validate supported format, required data, value ranges, and relationship integrity before replacement. Confirm that existing data will be replaced; cancelled or invalid input leaves it intact.
- Restore by replacement, not merge. A failed replacement must not leave a partially replaced dataset. Reconcile pending Reminders with the restored academic data and retain current-device authentication protection.

### Platforms and delivery

- Android is the required APK delivery target. Apply application ID `ir.sharif.mp.s401105764` and display name `401105764`; preserve ADR 0001 and explain the exception during presentation. Check build output and artifact identity separately from host application tests; neither proves on-device execution.
- Retain shared code and Android/iOS-compatible dependencies, plus necessary iOS configuration where practical at modest effort. iOS build, signing, distribution, and device/simulator testing are deferred; describe iOS support as untested compatibility rather than verified execution.
- Deliver complete source, an installable working APK, and presentation material demonstrating structure, implemented features, main flows, and explained deviations.
- Allocate effort according to assignment priorities: visual accuracy, readable code, APK execution, and presentation each account for 10 of the 40 main points. Bonus features, up to 10 points, do not displace required work.

## Testing Decisions

### Confirmed host-only strategy

**All automated tests must run locally using `flutter test`.** They must not launch an Android emulator, require a physical device, use a device-targeted integration-test runner, or depend on real OS notification/biometric/file-picker services. Device tests and emulator-based integration tests are excluded from this plan.

| Test type | Purpose and boundary |
| --- | --- |
| Focused unit tests | Exercise domain rules and state transitions: status precedence, latest effective deadline and extension history, progress versus explicit completion, modal deferral, phase behavior, active/read-only Semesters, overlaps, canonical weekdays, and lock timing/authentication rules. Use fixed clocks and small representative inputs. |
| Host-side integration tests | Connect application state/use cases, the real serialization/persistence logic, and temporary host-supported storage to exercise critical workflows. Test create/edit/reload, dashboard/Calendar/search consistency, archive/new Semester, and backup replacement/failure without launching an app on a device. |
| Focused Flutter widget tests | Verify important UI contracts: navigation, form validation, completion/deferral modals, read-only views, locale/theme changes, and responsive layouts. Use fake platform services and deterministic state. These also run through `flutter test`. |
| Host visual comparisons | After rendered references and actual fonts are available, use host-rendered widget screenshots/goldens where useful and review them against Figcraft. Keep comparisons focused on fidelity rather than snapshotting every implementation detail. |

Use the smallest public domain/application/persistence boundaries needed for these tests; do not mandate a large architecture or an abstraction for every screen. Reuse shared state and real domain logic in integration tests. For persistence round-trips, exercise the production serialization/schema/storage logic with an appropriate host-capable temporary backend; an in-memory repository fake alone does not establish persistence correctness.

Fake or mock only necessary external boundaries: notification scheduling/cancellation, permission responses, biometric results, protected-storage bridge, lifecycle/time inputs, and file selection. Verify requests, responses, errors, and resulting application state. Runtime notifications and biometric/PIN features remain real product requirements; test doubles do not replace their production implementations.

The existing counter widget smoke test supplies basic Flutter-test infrastructure only. It establishes no existing CampusLife domain, persistence, or application-flow coverage. Replace irrelevant starter assertions during later implementation with meaningful tests for the specified behavior.

### Required behavioral coverage

| Area | Observable acceptance evidence |
| --- | --- |
| Navigation and creation | All five destinations, supporting screens, Course tabs, and missing-state forms can be reached; saving or cancelling has the expected visible effect. |
| Persistence and consistency | Create/edit records, dispose and reconstruct the application/store against the same temporary host data, and see the same records/settings; dashboard, Calendar, search, and detail routes agree. A new empty Semester stays empty. |
| Assignment and phase completion | Last-item check opens the modal; defer keeps 100% progress and leaves completion false; explicit confirmation completes; Assignment reopening preserves checklist work. Test the analogous phase deferral/confirmation. |
| Deadlines | Multiple extensions preserve history and original date; status changes at effective deadlines; completed work remains completed; a fully checked but unconfirmed Assignment can become overdue. Use fixed time for deterministic checks. |
| Semester lifecycle | Archive confirmation retains all records read-only; a new Semester is empty; unfinished archived work is not moved. |
| Timetable | Overlapping sessions warn and remain saveable; language and week-start changes preserve actual weekday identity. |
| Calendar and search | Filters select the correct records and selection opens the original detail view; both calendar modes and localized dates work. |
| Notifications | A fake scheduler records the expected source/timing; deadline edits reschedule it, completion cancels unnecessary alerts, and simulated permission denial produces a usable state. Host tests do not prove OS alert delivery. |
| Backup/restore | Complete data round-trips; valid confirmed import replaces rather than merges; invalid/cancelled import changes nothing; failure does not partially replace records or bypass the lock. |
| Lock | Default off; simulated authentication results drive activation/PIN fallback; injected background intervals test below, exactly at, and above 30 seconds; PIN changes require verification; unavailable/failed biometric authentication does not silently unlock. |
| Localization and appearance | Persian/English update every relevant surface and date mode; both themes cover screens and overlays; representative narrow/reference widths remain usable. |
| Delivery | Host tests exercise critical offline flows; separately inspect the APK build result/application identity and prepare source/presentation evidence. Device installation and launch are not tested by this plan. |

- Good tests assert domain outcomes, public state changes, persisted/reloaded data, adapter interactions, and relevant user-visible results. Do not mirror the implementation, couple tests to private structure, or repeat the same scenario across every layer.
- Prefer focused unit coverage for rule edge cases, host-side integration coverage for critical collaborations, and widget coverage for UI-specific behavior. Match effort to P0/P1 risks before adding P2 coverage.
- Visual comparisons require rendered Figcraft references and actual bundled fonts. Compare at the 412dp reference width and check 320/360/393dp layouts, light/dark, RTL/LTR, long content, forms, and overlays for overflow or inaccessible controls.
- Record reference provenance and intentional differences. Do not use the unverified brand-board thumbnail as a phone-screen golden or claim a numerical fidelity score without an agreed comparison method.
- Plan static analysis, the local `flutter test` suite, and Android APK build/artifact checks during later implementation. Build checks are separate from automated behavioral tests. No device/emulator test or smoke-test requirement is introduced.
- Report the verification limit explicitly: fake native services and host tests cannot establish actual OS notification delivery, biometric hardware behavior, or installed APK execution. Preserve the real runtime requirements without claiming those outcomes have been tested.
- No tests, dependency installation, app builds, or application implementation changes are part of this documentation task.

## Out of Scope

- Starting application implementation as part of this specification task.
- Backend/API services, registration/login accounts, cloud synchronization, user tracking, collaboration, university-system integration, automatic timetable ingestion, or AI features.
- An unrelated visual redesign or optional bonus work that compromises the approved design or main assignment requirements.
- Mock-only substitutes for the confirmed real notifications, durable local data, or PIN/biometric functionality.
- Backup merge, automatic migration of unfinished work into a new Semester, editing archived academic records, and email/account PIN recovery.
- A new grade-entry/GPA-calculation subsystem inferred only from a suggested schema field.
- Verified iOS builds, testing, signing, distribution, and claims that iOS execution has been validated.
- Physical-device tests, device smoke tests, emulator-based integration tests, and automated test workflows requiring anything beyond local `flutter test` execution.
- Prescribing Drift, Riverpod, or another architecture solely because it appears in the handoff.

## Further Notes

### Source traceability

Source names below identify reviewed artifacts, not implementation destinations. The specification intentionally prescribes no source-code file layout.

| Reviewed artifact | Incorporated requirements |
| --- | --- |
| ASSIGNMENT.md | Visual fidelity, meaningful interactions, responsiveness, organized code, identity, source/APK/presentation delivery, scoring and bonus priority. |
| PRODUCT_OVERVIEW.md | Dashboard, academic activities, Calendar linkage, Events, Reminders, profile/settings, semester lifecycle, offline behavior, locales/themes. |
| DATABASE_SCHEMA.md | Academic relationships, supplied fields and constraints, status precedence, JSON direction; omissions corrected only for required behavior. |
| CampusLife_inspect.figcraft | Actual screen inventory, composition/components, navigation, supporting states, fonts/tokens, lock/search/data management, and visual acceptance criteria. |
| REQUIREMENTS_REVIEW.md | Confirmed persistence, history, completion modals, conflict warnings, archival, restore, locking, typography authority, and platform scope. |
| GLOSSARY.md | Canonical academic vocabulary and distinction between progress and explicit completion. |
| ADR 0001 | User-approved letter prefix in the Android application ID; exact numeric display name and presentation explanation. |

### Readiness and outstanding preparation

- Functional decisions are preserved. The user explicitly selected the host-only unit/integration/widget testing strategy above; no earlier device-smoke proposal remains part of the test plan.
- The rendered reference inventory records the phone-frame exports and their visual inspection. Native prototype playback remains unverified. Application visual acceptance still requires comparison with the rendered references.
- Font preparation is recorded under ticket 02 and [typography setup](TYPOGRAPHY.md), including the approved local-only B Nazanin handling and unresolved APK redistribution limitation. This does not authorize unrelated implementation or font substitution.
- Library selection, precise storage layout, and platform dependency setup belong to subsequent implementation planning. Use the simplest adequate choices and record any newly discovered material conflict instead of silently weakening a confirmed requirement.
- Implementation tickets are published to the user-selected local Markdown tracker under `.scratch/campus-life/`, with default triage statuses and an explicit implementation hold. GitHub labels/issues are not used for this publication. See [shared ticket acceptance and coverage](IMPLEMENTATION_TICKET_PROPOSAL.md).
- The user selected representative sample data for visual comparison, host tests and demonstration in isolated temporary/demo storage. This does not require runtime seeding or permit overwriting user data or filling a new empty Semester.
- Specification approval or tracker labeling does not authorize implementation while the user's explicit implementation hold remains in effect.
