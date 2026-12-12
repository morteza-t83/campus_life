# 24: Restore by validated, confirmed, atomic replacement

**What to build:** Data Management import that safely replaces rather than merges local records.

**Blocked by:** [21: Export a complete portable JSON backup](21-export-a-complete-portable-json-backup.md); [22: Enable and unlock with a real four-digit PIN](22-enable-and-unlock-with-a-real-four-digit-pin.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R15; stories 46, 47.

- [x] Real file selection feeds validation of supported version/format, required fields, ranges, identities and relationship integrity before explicit replacement confirmation.
- [x] Invalid/cancelled imports preserve current data; failed replacement leaves no partial dataset or broken media. Valid replacement restores complete portable data and removes stale records rather than merging.
- [x] Reconcile pending device Reminders with restored records; retain current-device lock/authentication protection and never import another device's PIN/biometric secrets.
- [x] Host tests use real persistence/serialization and temporary media storage for full round-trip, cancellation, malformed/dangling data, injected replacement failure, stale-reminder reconciliation and lock preservation.


**Recommended order (not a blocker):** Coordinate with 23 for biometric-protection review. Restore needs the current-device lock contract from 22, not biometric completion; 26 verifies all integrations.

## Verification

- Dart formatting and Flutter analysis passed. All 175 host tests passed with concurrency set to two. Earlier runs reported intermittent failures in existing preference/profile widget tests. All passed on the final full rerun.
- Real temporary-file persistence covered complete replacement across reload, including archived records, deadline history, settings, and embedded profile and poster images. Invalid and dangling input and an injected staging failure preserved the original dataset and media.
- The host app flow exercised the picker channel, picker cancellation, declining confirmation, and successful replacement. It verified that the scheduler received the restored alert in place of the old one and that the original PIN still gates entry after restart. Foreign authentication fields were discarded. Restored language, direction, and theme take effect while Data Management is open.
- New exports encode Event and Assessment timestamps in UTC and restore their original instants across zones. Legacy offsetless timestamps are interpreted in the restoring device's local time zone. Android applies the same heap-based size limit to backup import and export and reports oversized files before confirmation or file creation.
- Compared Persian 412dp light and dark host renders with the [Figcraft Data Management frames](../../../docs/design-reference/README.md). The restore panel follows the outlined file action shown in the reference. The replacement dialog uses the shared confirmation style because the archive does not depict it. Widget checks covered the action and dialog at 320, 360, 393, and 412dp in both languages and themes.
- Android debug assembly passed offline with a temporary Gradle mirror after the default repository failed to resolve an existing dependency. APK inspection confirmed application ID `ir.sharif.mp.s401105764` and display label `401105764`. Native picker and notification execution on a device and iOS execution remain unverified.
