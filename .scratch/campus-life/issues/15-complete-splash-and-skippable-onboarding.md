# 15: Complete splash and skippable onboarding

**What to build:** Designed splash and both onboarding steps with usable skip/setup routes.

**Blocked by:** [05: Navigate the app and persist appearance preferences](05-navigate-the-app-and-persist-appearance-preferences.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, A/C. **Coverage:** R12; story 2.

- [x] Follow first-run/completed setup state into the existing Semester/home flow; skip allows entry without registration/network or forced sample data.
- [x] Persist relevant setup choices, preserve existing data and prevent onboarding from reinitializing records on later launches. Test skip, completion and returning use.

## Verification

- Host widget flows exercised Skip into an empty Home and Finish with English and dark appearance. Reopening the same temporary JSON store with the system theme set to light verified the saved dark English splash and Home, dismissal, and the original Semester identity. Version 1 stores without a setup marker continue directly to Home.
- While local settings are loading, the splash uses the default Persian copy and system appearance. Saved preferences apply as soon as the store opens.
- Compared six 412dp host captures with the light and dark splash and onboarding frames in the [render manifest](../../../docs/design-reference/manifest.json). The archive hash matches the manifest. The splash uses the embedded logo asset. The screens use the approved app fonts, respect the device safe areas, preview language/theme changes live, and provide Back on the preferences step. The book, sun, and crescent reuse bundled Material glyphs in the design palette, with simplified fills relative to Figcraft. Checked the welcome flow at 360dp and preferences at 320/393dp, including RTL and LTR.
- To reproduce the visual comparison in PowerShell, set `$env:CAMPUS_CAPTURE_STARTUP='1'` and run `flutter test test/onboarding_flow_test.dart`. The six local captures are written under `.scratch/campus-life/`.
- Dart formatting, Flutter analysis, and all 139 host Flutter tests passed. Startup was verified on the host.
