# 26: Verify required coverage and prepare Android delivery/presentation

**What to build:** Complete source, final release APK and presentation evidence aligned with all four scoring areas.

**Blocked by:** [03: Establish Android identity and early APK viability](03-establish-android-identity-and-early-apk-viability.md); [14: Complete the live dashboard and P1 visual acceptance](14-complete-the-live-dashboard-and-p1-visual-acceptance.md); [15: Complete splash and skippable onboarding](15-complete-splash-and-skippable-onboarding.md); [17: Find content through Global Search](17-find-content-through-global-search.md); [19: Warn about Timetable Conflicts while permitting save](19-warn-about-timetable-conflicts-while-permitting-save.md); [23: Unlock biometrically with PIN fallback](23-unlock-biometrically-with-pin-fallback.md); [24: Restore by validated, confirmed, atomic replacement](24-restore-by-validated-confirmed-atomic-replacement.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** mandatory Android release gate, A/C; after P2. **Coverage:** R01/R02/R03/R11/R18; story 55.

- [ ] Audit every mandatory Android requirement/ticket and all interactive routes, supporting screens, forms, tabs, menus and settings. Resolve required gaps; no bonus work displaces them.
- [ ] Compare P2 surfaces as well as core screens with rendered references; record intentional corrections/identity exception and verify both languages/themes and target widths, empty states and overlays.
- [ ] Run required formatter/analyzer/local `flutter test` checks; cover critical offline workflows with real temporary persistence and necessary fake native boundaries. Record actual results and native/device verification limits.
- [ ] Separately run final release APK build and inspect actual application identity/artifact. Prepare complete source and presentation demonstrating structure, implemented flows, four scoring areas and explained deviations. Neither build nor host checks proves installed execution; iOS remains untested.
- [ ] Verify notification-to-original-detail navigation while locked and unlocked, including authentication failure, using fake native services through local `flutter test`.
- [ ] Include representative isolated demo data and visual evidence without modifying user-owned records. Conditional iOS work is neither an Android release blocker nor evidence of tested iOS execution.
