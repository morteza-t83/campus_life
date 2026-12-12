# CampusLife Development Guide

## Agent skills

- Before tracker operations, read [the local Markdown tracker conventions](docs/agents/issue-tracker.md).
- For triage status changes, use [the configured vocabulary](docs/agents/triage-labels.md).
- Never assign Codex, AI agents, or assistant names as ticket owners. Leave ticket ownership unspecified unless explicitly assigned by the user.
- Before domain exploration, follow [the domain-document guidance](docs/agents/domain.md).

## Scope and references

Consult the local ticket index and individual records for implementation status and verification evidence. New implementation and follow-up changes require explicit authorization. Keep documentation-only tasks limited to documentation.

Read relevant documentation sections and source files, expanding only for dependencies or unresolved questions; avoid routine repository-wide inspections. Preserve assignment requirements, acceptance criteria, visual fidelity, and required validation.

- Before planning or changing behavior, read [SPEC.md](docs/SPEC.md): approved scope, priorities, dependencies, acceptance criteria, and testing policy. Follow its P0–P3 order; lower-priority confirmed requirements remain required.
- For domain names and state semantics, use [GLOSSARY.md](GLOSSARY.md). For resolved ambiguities, consult [REQUIREMENTS_REVIEW.md](docs/REQUIREMENTS_REVIEW.md).
- Before changing a recorded decision, read the relevant [ADRs](docs/adr/). [ADR 0001](docs/adr/0001-student-application-id.md) defines the approved application identity exception.
- For assignment compliance, consult [ASSIGNMENT.md](docs/ASSIGNMENT.md). For visual work, use [the Figcraft design](docs/CampusLife_inspect.figcraft) and the specification's visual contract. The [product overview](docs/PRODUCT_OVERVIEW.md) and [proposed schema](docs/DATABASE_SCHEMA.md) supply supporting context, not overrides of approved decisions.

## Development conventions

- Prioritize core UI flows, visual fidelity, readable code, and Android delivery. Add bonus scope only when requested after required work is secure.
- Use standard Dart formatting and existing analyzer rules. Reuse widgets, styles, design tokens, and canonical state; keep widgets and application/domain logic focused.
- Use meaningful names and focused responsibilities; comment only on non-obvious constraints or decisions.
- Organize `lib/` by responsibility (`forms/`, `localization/`, `models/`, `screens/`, `storage/`, `theme/`). Keep small layers flat; add feature subdirectories such as `screens/courses/` when useful. Only application entry points belong directly under `lib/`; create directories as responsibilities emerge.
- Choose the simplest adequate persistence/state approach; Riverpod and Drift are optional. Keep changes scoped to the ticket; avoid unrelated refactoring, unnecessary abstractions, and speculative framework changes.
- Keep platform calls behind narrow, replaceable boundaries so domain rules, persistence, and application flows are testable on the host. Test fakes must not replace the required real production integrations.
- Use the existing [rendered FigCraft references](docs/design-reference/README.md) and [font setup](docs/TYPOGRAPHY.md) before changing screens. Inspect only frames and nodes relevant to the ticket; reuse exported references when their design source is unchanged. Render or repeat visual comparisons only for changed visuals, stale references, or unresolved discrepancies, while covering required visual acceptance checks. Follow the typography guide; record design corrections instead of silently substituting visuals or fonts.
- Preserve Persian/English, RTL/LTR, date, theme, and responsive behavior when changing UI. Follow the specification for details rather than restating feature rules here.
- Write communication and documentation in English. Keep product text localized as specified. Update the relevant documentation when an approved requirement or material decision changes.
- Keep command output and progress reports concise; inspect detailed logs when needed to diagnose failures or uncertainty. Complete required skill workflows; repeat reviews only for new changes or unresolved findings.

## Git workflow

- Follow lightweight GitHub Flow with `master` as the permanent default and integration branch. Keep `master` stable; never commit or push directly to it. Integrate changes through pull requests targeting `master`.
- Start each implementation ticket on a dedicated branch from the latest `master`. Fetch and fast-forward `master` before branching. Do not combine unrelated tickets in one branch.
- Every ticket branch MUST include its exact ticket ID and a short description: `<type>/<ticket-id>-<short-description>`. Use `<type>/<short-description>` for work unrelated to tickets.
- Use lowercase, kebab-case branch names with an appropriate prefix: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, or `build`. Examples: `feat/06-course-management`, `fix/12-timetable-overlap`, `chore/02-font-setup`, `docs/update-readme`.
- Always use Conventional Commits (`<type>[optional scope]: <description>`). Keep commits atomic, focused, and descriptive.
- After completing a ticket, validate the changes, record validation evidence and update its status in the corresponding local ticket within the same branch, then commit using Conventional Commits. Inspect the staged diff for unnecessary files and secrets before committing any changes.
- Push the working branch and open or update the applicable pull request targeting `master`. Include the exact ticket ID for ticket-related work, an implementation summary, and validation results in the pull request. For work unrelated to tickets, state that no ticket applies.
- Use Conventional Commits for pull request titles and ensure each title accurately describes the proposed changes.
- Integrate pull requests into `master` using squash merging to maintain a clean, linear commit history. Ensure every squash commit message follows Conventional Commits and accurately describes the integrated changes.
- Never merge pull requests without explicit user approval.
- Never force-push without explicit user approval.

## Validation

For Dart/application changes, run relevant and affected tests during implementation. Run the full `flutter test` suite once before creating a PR and again after resolving merge conflicts. Preserve required coverage; rerun affected checks for subsequent changes or failures. Required checks run from the repository root:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

All automated tests must run locally through `flutter test`, without an emulator or physical device. Use focused unit tests, host-side integration tests, and targeted widget tests. Fake necessary platform services; exercise real persistence/serialization logic against temporary host-supported storage. Device tests and emulator-based integration tests are excluded.

When APK delivery is requested, run `flutter build apk --release` separately from tests and inspect the artifact identity. Host tests and successful builds do not prove device execution; iOS remains untested compatibility work.

For documentation-only changes, check references and consistency; do not install dependencies, build the app, or add tests solely for prose edits. Report checks actually performed and any remaining verification limits.
