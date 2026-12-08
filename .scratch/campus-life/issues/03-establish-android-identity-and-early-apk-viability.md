# 03: Establish Android identity and early APK viability

**What to build:** An early release APK with the approved student identity.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R03; story 55 (early gate).

- [x] Apply application ID `ir.sharif.mp.s401105764` and exact display name `401105764`, preserving ADR 0001 and its instructor-acceptance limitation.
- [x] Run a release APK build separately from tests; inspect actual artifact package/display metadata and record output and any build blockers.
- [x] Keep source changes small and readable; do not report the starter build as feature completion or installed execution evidence.

## Comments

- 2026-12-09: User explicitly authorized ticket 03 only. No hard dependencies are listed. Branched from fetched, fast-forwarded `master` at `6abdb45` as `build/03-android-identity`.
- ADR 0001 remains unchanged: the letter prefix is a user-approved Android compatibility correction, not evidence of instructor acceptance.

## Verification

- `dart format --output=none --set-exit-if-changed lib test`: passed, two files checked, zero changes.
- `flutter analyze`: passed, no issues.
- `flutter test`: passed, one existing starter counter widget test. No new application behavior or tests were introduced.
- Standards and specification reviews: no source-level findings.
- `flutter build apk --release`: passed separately from tests, `assembleRelease` completed in 81.7 seconds; output `build/app/outputs/flutter-apk/app-release.apk` (44,103,720 bytes; Flutter reports 42.1 MB). The initial invocation was stopped during the slow Gradle 9.3.1 `all` download. The successful invocation used a temporary local launcher calling the already installed Gradle 9.3.1 binary distribution; the checked-in wrapper was restored byte-for-byte afterward. A fresh environment still needs to download the configured distribution.
- Android SDK 36.0.0 `aapt dump badging` inspected the actual APK: package `ir.sharif.mp.s401105764`, application label `401105764`, launcher `ir.sharif.mp.s401105764.MainActivity`, version name `1.0.0`, version code `1`.
- APK SHA-256: `659A364CF92D9FA599A27E68926D6C61F61ED91B867774B13CB6B090800D0F92`. Generated APK remains local and is excluded from Git.
- `git diff --check`: passed; temporary wrapper changes are absent from the final diff.
- This ticket checks starter APK viability only. It does not establish feature completion, installed device execution, or iOS compatibility testing. The starter release configuration still uses the debug signing key.

### PR #3 merge validation — 2026-12-09

- Merged `origin/master` at `91a5bcb` into the ticket branch, preserving ticket 01 design-reference work and ticket 02 typography work. Combined the conflicting tracker summary to acknowledge all three completed tickets. Removed the agent owner field to follow the incoming ownership rule.
- Required checks after merging: `dart format --output=none --set-exit-if-changed lib test` passed (four files, zero changes); `flutter analyze` passed; `flutter test` passed (two host tests).
- Prepared ignored local B Nazanin assets using the documented setup; both hashes match `docs/TYPOGRAPHY.md` and both files remain ignored. No font binaries were added to Git.
- Confirmed incoming `lib`, `test`, `pubspec.yaml`, `docs`, `.gitignore`, `AGENTS.md`, and root `README.md` match `origin/master`; ticket 03 identity configuration remains present. No APK rebuild or device execution was performed for this merge resolution; earlier APK evidence above predates the merged typography assets.
