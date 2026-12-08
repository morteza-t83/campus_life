# 02: Prepare the actual B Nazanin and Inter font assets

**What to build:** Offline typography assets ready for faithful screen implementation.

**Blocked by:** None (technically independent; priority and authorization rules still apply).

**Status:** resolved

**Authorization:** Ticket 02 explicitly authorized by the user on 2026-12-09; implementation hold remains for other tickets.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P0, A/C. **Coverage:** R01.

- [x] Obtain Inter from its authoritative distribution; establish B Nazanin provenance/usage terms and prepare required regular/bold weights. Record licenses/sources; do not silently substitute fonts.
- [x] Prepare family/script/weight mapping and typography-guide values: display 30/38, headline 22/28, body 14/22 and 12/18, caption 10/14.
- [x] Verify asset readability and mixed-script/Persian numeral shaping in a focused host specimen before screen acceptance; record unresolved acquisition limits as blockers.

## Comments

- 2026-12-09: Verified there are no hard dependencies. Started from fetched, fast-forwarded `master` at `823f15b` on `chore/02-font-setup`.
- 2026-12-09: User approved local B Nazanin assets excluded from Git, tracked Inter and license, clone setup documentation, and treating unresolved B Nazanin redistribution terms as an APK distribution limitation rather than a local development blocker. This explicitly qualifies the acquisition/usage-terms criteria above; no redistribution license is claimed. No other ticket was implemented.
- Font provenance, SHA-256 values, family/script/weight mapping, setup steps, and the distribution limitation are recorded in [TYPOGRAPHY.md](../../../docs/TYPOGRAPHY.md). B Nazanin Regular/Bold identify `(c) 2000 Borna Rayaneh`; actual redistribution terms remain unresolved.

## Verification

- `flutter test test/typography_test.dart`: initially failed on missing B Nazanin assets; passed after all four real font assets were prepared and registered.
- `dart format --output=none --set-exit-if-changed lib test`: passed, four files unchanged (using the bundled Dart executable).
- `flutter analyze`: passed, no issues.
- `flutter test`: passed, two host tests; no device or emulator used.
- Inspected the generated 412px host specimen at ignored `.scratch/campus-life/typography-specimen.png`: connected Persian, ZWNJ separation, Persian numeral sequences and dates/times, explicit Inter Latin runs, readable English labels, distinct regular/bold weights, and all five prepared guide roles. No missing-glyph boxes or clipping observed.
- `git check-ignore` confirms both B Nazanin files are excluded. Inter Regular/Bold and the upstream SIL OFL 1.1 license are tracked; B Nazanin binaries and specimen image are not.
- Limits: this is font preparation and a focused host specimen, not screen acceptance or device execution. No APK was built or distributed. B Nazanin redistribution rights must be established before APK distribution.
- Code review of `823f15b...967ca71`: Standards 0 findings; Spec 0 findings, applying the user-authorized local B Nazanin exception.
