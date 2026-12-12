# 23: Unlock biometrically with PIN fallback

**What to build:** Real biometric authentication without losing PIN access or exposing notification-linked data.

**Blocked by:** [22: Enable and unlock with a real four-digit PIN](22-enable-and-unlock-with-a-real-four-digit-pin.md)

**Status:** resolved

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R16/R14; stories 49, 50, 52, 53.

- [x] Configure production biometric authentication/permissions; successful authentication can unlock or authorize PIN change.
- [x] Unavailable, failed, cancelled or errored biometric authentication keeps protected content locked and PIN usable; recovery explanation remains accurate.
- [x] Protected deep-link entry waits for authentication and then opens the original record; tests inject authentication results and verify no protected-content bypass. Do not claim hardware validation.

**Recommended order (not a blocker):** Coordinate with 20 for notification entry. Biometric implementation needs only the PIN/lock boundary; 26 verifies the combined notification/authentication route.

## Verification

2026-12-12 — Dart format and Flutter analysis passed. All 166 host tests passed. Injected biometric results covered unsuccessful and errored attempts, PIN fallback, successful unlock and PIN replacement, and rejection of a successful result from before backgrounding. The notification flow kept its event hidden while locked and reopened the original event after authentication. The activation form retains the no-recovery explanation.

Compared the 412dp Persian light and dark host renders with the [Figcraft phone references](../../../docs/design-reference/README.md). The biometric label covers device features such as Face ID as well as fingerprints. Both reference controls use the bundled Flutter fingerprint glyph for scalable rendering without an additional icon asset. Widget tests checked keypad usability at 320, 360, 393 and 412dp across both languages and themes.

The Android and iOS configuration uses the native biometric prompt with the device credential fallback disabled. Android prompt copy follows the app language. Biometric hardware, installed-app behavior, and iOS builds remain unverified.

Android release assembly passed using a temporary Gradle repository mirror after the default repository failed to resolve an Android Gradle Plugin artifact. APK inspection confirmed application ID `ir.sharif.mp.s401105764`, display name `401105764`, and the biometric permission.
