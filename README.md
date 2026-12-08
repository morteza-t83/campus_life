# CampusLife

A Flutter university UI assignment for an offline academic planner: Courses, Timetable Sessions, Assignments, Projects, Assessments, Calendar, and Events. The approved scope includes Persian/English, light/dark themes, durable local data, local notifications, backup/restore, and optional app locking.

Priorities are assignment compliance, fidelity to the supplied design, and simple, readable implementation. Android APK is the delivery target; modest-effort iOS compatibility is planned, with iOS builds and testing deferred.

## Current status

The specification is approved. **Application implementation has not started.** The app and its widget test are still the Flutter counter starter; they provide no CampusLife feature coverage.

Remaining preparation includes rendered Figcraft phone-screen verification, obtaining Inter, and preparing the specified B Nazanin font assets. No phone-screen visual acceptance or native integration verification has been completed.

The planned Android application ID is `ir.sharif.mp.s401105764`, with display name `401105764`; the starter configuration has not been changed. See [ADR 0001](docs/adr/0001-student-application-id.md) for the approved correction to the assignment's numeric package pattern.

## Setup

Install Flutter with a bundled Dart SDK satisfying [pubspec.yaml](pubspec.yaml). Android execution/builds additionally need the Android SDK and a compatible JDK; use the Flutter environment report to identify missing components.

From the repository root:

```sh
flutter doctor
flutter pub get
```

Dependency resolution requires access to the configured package registry. The planned application's core functionality is offline.

The Gradle wrapper scripts, wrapper JAR, dependency lockfile, design reference, and local issue tracker are versioned. Flutter regenerates ignored package metadata and platform configuration during setup/builds; configure local SDK paths on each machine rather than copying `android/local.properties`. Keep credentials and signing keys outside Git. Inter and B Nazanin preparation remains pending under the existing tickets.

The existing default branch is `master`; the required workflow in [AGENTS.md](AGENTS.md#git-workflow) targets `main`. Before implementation begins, migrate the default branch to `main` and configure GitHub branch protection. Repository preparation does not change remote settings or merge branches.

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
