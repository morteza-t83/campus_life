# CampusLife ticket acceptance and coverage

The [local ticket index](../.scratch/campus-life/README.md) and individual tickets record scope, authorization, dependencies, and verification. This document retains shared acceptance rules, the requirement-to-ticket map, and publication history.

Authority: [SPEC](SPEC.md), [development guide](../AGENTS.md), [glossary](../GLOSSARY.md), [requirements review](REQUIREMENTS_REVIEW.md), [assignment](ASSIGNMENT.md), and [identity ADR](adr/0001-student-application-id.md). The product overview and proposed schema are supporting references only.

## Execution and acceptance rules

- **Blocked by** lists only hard technical prerequisites, with transitive edges omitted. **Recommended order** is sequencing guidance, not a blocking edge. Prioritize P0, complete/polish P1 before P2, and address conditional iOS work at P3 after mandatory Android work. Independent slices within each priority may run in parallel when their hard blockers are resolved; coordinate shared boundaries. Priority scheduling is distinct from the technical dependency graph. Implementation requires explicit authorization.
- A/C and C requirements are mandatory. C* is conditional on modest effort. Optional field values and user activation do not make their capabilities optional. R19 representative samples are now selected by the user for isolated comparison/testing/demo use in 14 and extended by later slices; runtime seeding remains optional; R20 bonus scope is excluded.
- Each product slice includes its UI, canonical state, necessary durable data, validation, and appropriate host tests. Extend storage as slices land; do not build a speculative full schema or separate framework. Choose minimal state/storage mechanisms; Riverpod/Drift are not mandated. Keep necessary native calls behind narrow replaceable boundaries, with real production adapters.
- Every screen/form/dialog includes Persian/RTL/Jalali by default, English/LTR/Gregorian, both themes, useful empty states, working save/cancel/back behavior, and usable 320/360/393/412dp layouts with long text, keyboard and safe areas. Bundle actual fonts; use the approved components for missing designs. Persist changes across reconstruction/restart; use stable identities and relationships, Gregorian storage dates and canonical weekdays. No network/account is required.
- For relevant application changes, run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test`. All automated unit, host integration, widget and focused visual tests run through local `flutter test`; no devices, emulators or device integration runner. Use fixed clocks and fake native boundaries, but real serialization/persistence on temporary host-supported storage. An in-memory repository alone does not establish persistence correctness.
- Test rule edges at the domain boundary, critical collaborations through host integration, and UI-specific behavior through focused widget tests. Avoid duplicate tests across layers. Each published ticket supplements these shared criteria.
- Android release builds and artifact inspection are separate checks. Host tests and builds cannot establish installed APK execution, OS notification delivery or biometric hardware behavior. iOS execution remains untested. Do not introduce device smoke tests.
- Tickets 01 and 02 are necessary preparation exceptions to vertical slicing; 03 protects early delivery.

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

All stories 1–56 remain assigned in the published tickets. Story 3 includes required empty states and the selected safe sample-data work. No mandatory scope is classified as bonus.

## Refinements and publication

The original 13/14 are merged into 13; later tickets shift down by one. Original 12/20 remain separate (now 12/19) to preserve P1 core timetable and P2 conflict-warning priorities. Original 9/17/18/24 now depend only on their actual source or authentication prerequisites; shared UI reuse is recommended coordination. Original 27 is now 26 and excludes conditional iOS as a blocker. The local tracker indexes the original 26 tickets and subsequent follow-ups. The shared acceptance rules above continue to apply. Tracker publication does not authorize implementation.
