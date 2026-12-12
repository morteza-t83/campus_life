# CampusLife implementation tickets

Tickets 01–24 are resolved. Tickets 25 and 26 are ready for agent work, and ticket 27 awaits triage. The individual records are the source for authorization, acceptance, and verification. New work requires explicit authorization.

[Specification](../../docs/SPEC.md) · [Shared acceptance rules, coverage, and publication history](../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md) · [Tracker conventions](../../docs/agents/issue-tracker.md)

Hard blockers are listed in each ticket. Recommended order is guidance only. Prioritize P0, then polished P1, then required P2; independent tickets within a priority can run in parallel after authorization. Conditional iOS work is P3 and does not block Android delivery.

| Ticket | Priority | Hard blockers |
| --- | --- | --- |
| [01: Render and verify the phone-frame design references](issues/01-render-and-verify-the-phone-frame-design-references.md) | P0, A/C | None. |
| [02: Prepare the actual B Nazanin and Inter font assets](issues/02-prepare-the-actual-b-nazanin-and-inter-font-assets.md) | P0, A/C | None. |
| [03: Establish Android identity and early APK viability](issues/03-establish-android-identity-and-early-apk-viability.md) | P0, A/C | None. |
| [04: Create and reload the first active Semester](issues/04-create-and-reload-the-first-active-semester.md) | P0, C (R02 also A) | 1, 2. |
| [05: Navigate the app and persist appearance preferences](issues/05-navigate-the-app-and-persist-appearance-preferences.md) | P1, A/C | 4. |
| [06: Manage Courses and inspect Course tabs](issues/06-manage-courses-and-inspect-course-tabs.md) | P1, A/C | 5. |
| [07: Track Assignment work with explicit completion](issues/07-track-assignment-work-with-explicit-completion.md) | P1, C | 6. |
| [08: Extend deadlines without losing history](issues/08-extend-deadlines-without-losing-history.md) | P1, C | 7. |
| [09: Plan Projects and explicitly complete Project Phases](issues/09-plan-projects-and-explicitly-complete-project-phases.md) | P1, C | 6. |
| [10: Manage Assessments and preparation progress](issues/10-manage-assessments-and-preparation-progress.md) | P1, C | 6. |
| [11: Manage independent Events and optional posters](issues/11-manage-independent-events-and-optional-posters.md) | P1, C | 5. |
| [12: Maintain a weekly Timetable](issues/12-maintain-a-weekly-timetable.md) | P1, C | 6. |
| [13: Inspect a unified monthly and weekly Calendar](issues/13-inspect-a-unified-monthly-and-weekly-calendar.md) | P1, C | 8, 9, 10, 11. |
| [14: Complete the live dashboard and P1 visual acceptance](issues/14-complete-the-live-dashboard-and-p1-visual-acceptance.md) | P1, A/C | 12, 13. |
| [15: Complete splash and skippable onboarding](issues/15-complete-splash-and-skippable-onboarding.md) | P2, A/C | 5. |
| [16: Edit the student Profile and reach settings](issues/16-edit-the-student-profile-and-reach-settings.md) | P2, A/C | 5. |
| [17: Find content through Global Search](issues/17-find-content-through-global-search.md) | P2, A/C | 7, 9, 10, 11. |
| [18: Archive a Semester and start an empty term](issues/18-archive-a-semester-and-start-an-empty-term.md) | P2, C | 8, 9, 10, 11, 12. |
| [19: Warn about Timetable Conflicts while permitting save](issues/19-warn-about-timetable-conflicts-while-permitting-save.md) | P2, C | 12. |
| [20: Schedule real Reminders and complete Notifications](issues/20-schedule-real-reminders-and-complete-notifications.md) | P2, C (screen also A) | 8, 9, 10, 11. |
| [21: Export a complete portable JSON backup](issues/21-export-a-complete-portable-json-backup.md) | P2, C | 16, 18, 20. |
| [22: Enable and unlock with a real four-digit PIN](issues/22-enable-and-unlock-with-a-real-four-digit-pin.md) | P2, C | 5. |
| [23: Unlock biometrically with PIN fallback](issues/23-unlock-biometrically-with-pin-fallback.md) | P2, C | 22. |
| [24: Restore by validated, confirmed, atomic replacement](issues/24-restore-by-validated-confirmed-atomic-replacement.md) | P2, C | 21, 22. |
| [25: Preserve modest-effort iOS compatibility/configuration](issues/25-preserve-modest-effort-ios-compatibility-configuration.md) | P3, C* | 21, 23. |
| [26: Verify required coverage and prepare Android delivery/presentation](issues/26-verify-required-coverage-and-prepare-android-delivery-presentation.md) | mandatory Android release gate, A/C; after P2 | 3, 14, 15, 17, 19, 23, 24. |
| [27: Keep Project Phase deadlines on the selected calendar day](issues/27-project-phase-deadline-timezone.md) | P1, C | Pending triage. |
