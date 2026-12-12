# CampusLife

CampusLife is an offline Flutter academic planner built for a university UI assignment. It organizes Semesters, Courses, Timetable Sessions, Assignments, Projects, Assessments, and Events. The app includes Calendar, global search, local reminders, portable JSON backup and restore, and optional PIN or biometric locking.

The interface supports Persian with RTL and Jalali dates, English with LTR and Gregorian dates, and light, dark, and system themes. Android is the delivery target. The iOS configuration is present for future validation.

## Setup and run

1. Install Flutter with a bundled Dart SDK that satisfies [pubspec.yaml](pubspec.yaml). For Android, set up the Android SDK and a compatible JDK.
2. Follow the [font setup](docs/TYPOGRAPHY.md#after-cloning) before running Flutter. Inter and its license are tracked. Supply the ignored B Nazanin files locally after a fresh clone.
3. Run these commands from the repository root. Replace the device ID with one reported by Flutter.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <android-target-id>
```

A fresh install opens skippable onboarding, then the app shell. Home provides an entry point to create the first Semester. New Semesters start empty. The app saves academic records and preferences on the device. Semester history is read-only, and JSON restore validates the backup and requests confirmation before replacement.

Keep local SDK paths, credentials, signing keys, and generated build output outside Git. Follow the [development guide](AGENTS.md) for branch, PR, and validation rules.

## Validation

Run the repository checks on the host. The test suite uses real serialization and temporary files with fakes at native boundaries.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

For Android release delivery, run `flutter build apk --release` separately. The expected artifact is `build/app/outputs/flutter-apk/app-release.apk`. Inspect its application ID `ir.sharif.mp.s401105764` and display name `401105764`. Host checks and a successful build leave installed execution, notification delivery, and device authentication to native verification. See the [app identity decision](docs/adr/0001-student-application-id.md) and the [font distribution limits](docs/TYPOGRAPHY.md#provenance-and-distribution-limitation) before distributing an APK.

## Project references

- [Approved specification](docs/SPEC.md), [requirements review](docs/REQUIREMENTS_REVIEW.md), and [glossary](GLOSSARY.md)
- [Original assignment](docs/ASSIGNMENT.md), [product overview](docs/PRODUCT_OVERVIEW.md), and [proposed schema](docs/DATABASE_SCHEMA.md)
- [Original FigCraft design](docs/CampusLife_inspect.figcraft) and [rendered reference inventory](docs/design-reference/README.md)
- [Local ticket index and verification history](.scratch/campus-life/README.md)
