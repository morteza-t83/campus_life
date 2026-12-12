# 21: Export a complete portable JSON backup

**What to build:** Designed Data Management export action producing a readable local backup.

**Blocked by:** [16: Edit the student Profile and reach settings](16-edit-the-student-profile-and-reach-settings.md); [18: Archive a Semester and start an empty term](18-archive-a-semester-and-start-an-empty-term.md); [20: Schedule real Reminders and complete Notifications](20-schedule-real-reminders-and-complete-notifications.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R15; story 45.

- [x] Export version/application identity/time, all Semesters and relationships, academic fields/checklists/tasks/completion, full extension history and profile/settings needed for restoration, including reminder preferences.
- [x] Include selected media in a proportionate portable representation, never just private temporary paths. Exclude PIN/biometric secrets and prevent backup settings from bypassing current-device protection.
- [x] Use real production file export with cancel/error feedback; host tests check real serialization of a representative complete dataset and portable media using fake file selection.

## Verification

- Dart formatting and Flutter analysis passed. All 155 host tests passed.
- The backup test used temporary files and a fake destination chooser to verify archived and active Semesters, their relationships, academic details, extension history, settings, and embedded media. It also checked that device-lock fields are excluded.
- Reviewed the light and dark Figcraft references for the export portion of Data Management. Widget tests checked Persian RTL at 412 dp and English LTR at 320 dp in both themes, including cancellation, error, and success feedback. The restore action belongs to ticket 24.
- The Android debug APK built successfully. Picker interactions were exercised through a host fake. Device and iOS execution remain unverified.
