# CampusLife

A Flutter university UI assignment for an offline academic planner: Courses, Timetable Sessions, Assignments, Projects, Assessments, Calendar, and Events. The approved scope includes Persian/English, light/dark themes, durable local data, local notifications, backup/restore, and optional app locking.

Priorities are assignment compliance, fidelity to the supplied design, and simple, readable implementation. Android APK is the delivery target; modest-effort iOS compatibility is planned, with iOS builds and testing deferred.

## Current status

The specification is approved. The app remains the Flutter counter starter with prepared typography; it provides no CampusLife feature coverage.

Ticket 01 completed [rendered Figcraft phone references](docs/design-reference/README.md) for all 34 frames. Ticket 02 prepares Inter and locally supplied B Nazanin fonts; see [typography setup and distribution limits](docs/TYPOGRAPHY.md). Application visual acceptance and native integration verification remain pending.

The planned Android application ID is `ir.sharif.mp.s401105764`, with display name `401105764`; the starter configuration has not been changed. See [ADR 0001](docs/adr/0001-student-application-id.md) for the approved correction to the assignment's numeric package pattern.

## Setup

Install Flutter with a bundled Dart SDK satisfying [pubspec.yaml](pubspec.yaml). Android execution/builds additionally need the Android SDK and a compatible JDK; use the Flutter environment report to identify missing components.

Before running Flutter, follow the [local B Nazanin setup](docs/TYPOGRAPHY.md#after-cloning). Those binaries are ignored and must be supplied after every fresh clone; Inter and its license are tracked. Then, from the repository root:

```sh
flutter doctor
flutter pub get
```

Dependency resolution requires access to the configured package registry. The planned application's core functionality is offline.

The Gradle wrapper scripts, wrapper JAR, dependency lockfile, design reference, and local issue tracker are versioned. Flutter regenerates ignored package metadata and platform configuration during setup/builds; configure local SDK paths on each machine rather than copying `android/local.properties`. Keep credentials and signing keys outside Git.

The permanent default and integration branch is `master`. Follow the [Git workflow](AGENTS.md#git-workflow): work on dedicated branches and submit pull requests targeting `master`; never commit or push directly to `master`. Merging pull requests and force-pushing require explicit user approval.

## Run

For an interactive Android launch, select an available Android target:

```sh
flutter devices
flutter run -d <android-target-id>
```

This currently launches the starter counter. Interactive execution is separate from automated testing; no running device or emulator is required for the test suite.

## Tests and checks

All automated tests run locally with:

```sh
flutter test
```

Use focused unit tests for domain/state rules, host-side integration tests for persistence and critical flows, and focused widget tests. Mock or fake necessary platform services. Do not introduce device tests or emulator-based integration tests. See the [specification's testing strategy](docs/SPEC.md#testing-decisions) for required coverage and verification limits.

Static checks for Dart changes:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
```

## Android APK

When implementation is authorized and ready for delivery:

```sh
flutter build apk --release
```

The expected artifact is `build/app/outputs/flutter-apk/app-release.apk`. APK build/artifact checks are separate from tests and do not establish device execution. Final delivery also includes source and presentation material.

## Project documentation

- [Approved specification](docs/SPEC.md): scope, priorities, dependencies, and acceptance criteria.
- [Development guide](AGENTS.md): conventions, constraints, and validation commands.
- [Requirements review](docs/REQUIREMENTS_REVIEW.md), [glossary](GLOSSARY.md), and [ADRs](docs/adr/): confirmed decisions and terminology.
- [Assignment](docs/ASSIGNMENT.md), [product overview](docs/PRODUCT_OVERVIEW.md), [proposed schema](docs/DATABASE_SCHEMA.md), and [Figcraft design](docs/CampusLife_inspect.figcraft): original reference material.
