# CampusLife Requirements Review

Status: requirements clarification complete. Application implementation remains explicitly deferred.

## Sources inspected

| Source | Result |
| --- | --- |
| `ASSIGNMENT.md` | Read in full; defines evaluation, required interactions, naming, and delivery. |
| `PRODUCT_OVERVIEW.md` | Read in full; describes product behavior and the proposed initial feature set. |
| `DATABASE_SCHEMA.md` | Read in full; contains a proposed Drift/SQLite schema and partial JSON export example. |
| `CampusLife_inspect.figcraft` | ZIP archive successfully parsed, including the complete design JSON, embedded documentation, screen structure, and prototype links. Embedded thumbnail visually inspected; it shows the brand board rather than phone screens. |

The repository is the Flutter counter starter, with Android and iOS scaffolding and the starter widget test. Android currently uses `com.example.campus_life` and display name `campus_life`, which differ from the assignment. No application fonts or feature assets are configured.

## Explicit assignment requirements

- Match the approved design's screens, colors, typography, spacing, icons, and component details as closely as possible.
- Implement navigation and meaningful behavior for buttons, forms, tabs, and menus.
- Support different screen sizes and keep code readable and organized.
- Local data or mock data is permitted; a backend, authentication, and cloud synchronization are unnecessary.
- Use package name `ir.sharif.mp.{std_id}` and display name `{std_id}`. The user supplied student identifier `401105764`.
- Deliver source code, an installable APK, and a presentation explaining implementation and any design deviations.
- The four equally weighted main evaluation areas are UI accuracy, code quality, APK execution, and presentation. Additional features are bonus work.

## Design inventory

The design contains 10 pages and 34 phone frames at a reference size of 412 by 892.

Pages cover Brand & App Logo, Cover & Documentation, Design System Master Spec, Design Tokens, Iconography & Illustrations, Components Library, Main Screens, Dark Mode Suite, Supporting Screens & Modals, and Interactive Flows & Handoff. The cover's claim of eight pages and 45+ screens does not match the archive inventory.

There are 11 main screens in each of light and dark themes:

- Dashboard
- Courses list
- Course details
- Timetable
- Calendar
- Profile
- Notifications
- Semester management
- Data management
- Global search
- English/LTR dashboard

Supporting frames provide light and dark versions of splash, onboarding steps 1 and 2, deadline extension sheet, end-semester confirmation modal, and lock screen.

The primary navigation has five destinations: Home, Timetable, Courses, Calendar, and Profile. Prototype links are present. Their runtime behavior has not been exercised in a native design viewer.

Course details has Overview, Assignments, Projects, and Exams tabs. There are no separate page-level phone frames for event details, project details, exam details, or the full set of create/edit forms. The user approved completing these missing states with simple forms and details built from the existing component language.

Typography specifies B Nazanin and Inter. The archive includes one 1024 by 1024 image and a brand-board thumbnail, but no font files. Embedded guidance refers to 16dp padding/radius conventions and responsive examples at widths 320, 360, 393, and 412.

Primary colors are `#2563EB` (light) and `#8AB4F8` (dark); backgrounds are `#F8FAFC` and `#10141D`; surfaces are `#FFFFFF` and `#171E2A`; secondary colors are `#0D9488` and `#5EEAD4`. English onboarding explicitly specifies Gregorian/LTR, while Persian uses Jalali/RTL. Onboarding offers a skip option.

## Conflicts and missing specifications

| Topic | Evidence and consequence |
| --- | --- |
| Persistence scope | User confirmed durable local data across restarts. Initial sample data is acceptable. The storage library remains undecided. |
| Architecture | Embedded design handoff names Riverpod and Drift. These are not explicit assignment requirements. Select the simplest suitable storage/state mechanisms during implementation planning; no library choice is established by this review. |
| Deadline extensions | User confirmed preserving the original deadline and every extension. The schema's single extended-date/reason pair is insufficient; a minimal history representation is required. |
| Reminders | ERD references reminders without defining their table. Overview includes project-phase reminders, which are missing from the reminder relationships. |
| Profile/settings | Overview describes student profile and settings, but the schema has no corresponding tables. |
| Events and phases | Overview includes event descriptions/posters and phase descriptions; the proposed tables omit these fields. |
| Assessments | Overview includes assessment title and notes; the exam table does not define them. |
| Weekday identity | Schema changes the meaning of weekday numbers by language. Language-independent day identity must be resolved if scheduling is implemented. |
| Handoff/schema vocabulary | Embedded handoff uses semester `name`/`is_active`, `timetable_slots`, and assignment `tasks`; schema uses `title`/`is_archived`, `timetable_sessions`, and `assignments`. |
| Typography | User selected the typography guide as authority: display 30/38, headline 22/28, body 14/22 and 12/18, caption 10/14. These override conflicting named styles. |
| Additional capabilities | User retained real scheduled notifications and PIN/biometric locking in scope. JSON export/import remains in scope. Timetable overlaps must warn while allowing the user to save both sessions. |
| Locale/date behavior | Overview broadly describes Jalali display; design onboarding explicitly specifies Gregorian dates for English and Jalali dates for Persian. |
| Overdue status | Master design prose describes overdue as without extension; schema checks the effective deadline, including an extension. An unfinished extended assignment can therefore still become overdue. |
| Sample dates | Course details shows an extension from 22 to 25 Aban, while another sample describes a four-day extension. Sample labels and derived calculations need consistency. |
| Delivery platform | Android APK is required. User also requested modest-effort iOS compatibility and configuration, with iOS builds and testing deferred. |

## Interpretation limits

No supplied file failed to parse or was wholly uninterpretable. The Figcraft document's phone frames were inspected structurally and semantically, not rendered and visually verified. Its thumbnail only previews the brand board. Text layout, clipping, icon appearance, and exact rendered screen fidelity therefore remain unverified.

The archive has no font binaries. A bounded local check found B Nazanin Regular and Bold at `C:/Users/torab/AppData/Local/Microsoft/Windows/Fonts/B-NAZANIN.TTF` and `C:/Users/torab/AppData/Local/Microsoft/Windows/Fonts/B Nazanin Bold.ttf`. Font metadata identifies Borna Rayaneh; acquisition provenance and redistribution terms were not established by this check. Inter was not found in the repository, system Fonts, per-user Fonts, or font registry entries; obtain it from an authoritative source before implementation. No font files were copied or installed.

Prototype links can be inspected as data, but native transition playback and runtime behavior have not been verified.

## Decision tree

The user has established the priorities: assignment compliance, visual fidelity, and simplicity. Implementation is explicitly deferred.

Resolved branches cover visual authority and missing screen states, data persistence and activity lifecycle, semester archive and backup replacement, optional app security, Android delivery, and modest-effort iOS compatibility. Remaining tasks are implementation planning and asset preparation rather than unanswered product questions.

## Interview round 1 responses

Confirmed by the user:

- Persist user changes locally across application restarts.
- Keep real scheduled notifications and PIN/biometric app locking in scope rather than substituting simulated behavior.
- Complete missing create/edit and detail screens using the supplied component language, simple forms, necessary validation, and usable navigation.

Follow-up confirmations:

- The typography guide takes precedence over conflicting component/named-style values.
- Student identifier and required display name are `401105764`. The user approved application ID `ir.sharif.mp.s401105764` after the assignment's literal numeric pattern failed local Android validation. Record the deviation for the presentation; see [ADR 0001](adr/0001-student-application-id.md).
- The user wants iOS compatibility if it adds little work and does not intend to test iOS now. Keep application code and selected plugins compatible with Android and iOS, including necessary platform configuration. Verified iOS builds, device tests, signing, and distribution are outside the current requested delivery. Android APK remains the assignment deliverable.

For iOS, shared screen/domain code adds little separate UI work. Incremental work is concentrated in native plugin configuration for notifications, biometric authentication, secure storage, and file handling. A precise effort estimate is not established before dependency selection; untested compatibility must not be reported as verified support.

All interview decisions recorded here are confirmed. Implementation authorization has not been inferred from requirements confirmation.

## Activity behavior decisions

Confirmed by the user:

- Preserve the original deadline and the full history of successive extensions.
- Warn about overlapping timetable sessions while allowing the user to save them.
- When the student checks the last outstanding assignment checklist item, offer a confirmation modal to mark the assignment complete. Provide explicit completion and deferral choices.
- Deferring completion keeps the checklist at 100% and the assignment open for later review. Checking every item must not silently mark the assignment complete.

Suggested Persian modal copy: "همهٔ سؤال‌ها انجام شده‌اند؛ تکلیف را تکمیل‌شده علامت بزنیم؟" with "تکمیل تکلیف" and "فعلاً نه".

Further confirmed by the user:

- Project phases use the same completion confirmation pattern as assignments. A fully checked phase may remain open for review.
- Archived semesters are read-only. Their courses and activities remain viewable, and a new semester starts empty.
- Restore validates the backup and requests explicit confirmation before replacing current data. Backup merge is outside scope.
- App locking is optional and disabled by default. Once enabled, opening the app requires PIN or biometric authentication, with PIN available when biometrics cannot be used.
- After more than 30 seconds in the background, the app requests authentication again on return.
- Changing the PIN requires the current PIN or successful biometric authentication. Email/account recovery is outside scope. If neither authentication route is available, there is no in-app recovery; explain this when enabling the lock.

## Preparation remaining

All product questions raised in the interview and the application ID conflict have been resolved with the user.

Technical work to resolve without speculative changes:

- Apply the approved application ID during implementation and preserve the explanation in delivery documentation.
- Acquire the specified font assets before implementation; retain the typography guide as authority and do not silently substitute a font.
- Select minimal storage/state mechanisms during implementation planning. Treat the embedded handoff's technology names as suggestions unless compliance evidence establishes otherwise. Add only the fields needed for confirmed product behavior, including reminders, profile/settings, and extension history.

Established interpretation for data consistency: store weekday identity independently of language; use the effective latest deadline to calculate overdue status; preserve completed status after a deadline passes; and derive sample labels from consistent dates. Persian uses Jalali/RTL and English uses Gregorian/LTR, as stated in the design onboarding.

## Android application ID validation

Read-only investigation used the locally cached AAPT2 `9.1.0-14792394` with isolated scratch manifests. No application build or repository implementation changes were made.

| Application ID | Manifest package validation | Manifest package override validation |
| --- | --- | --- |
| `ir.sharif.mp.401105764` | Rejected, exit 1 | Rejected, exit 1 |
| `ir.sharif.mp.s401105764` | Accepted, exit 0 | Accepted, exit 0 |
| `ir.sharif.mp.bad-name` | Rejected, exit 1 | Rejected, exit 1 |

The numeric value produces `attribute 'package' in <manifest> tag is not a valid Android package name` and `invalid manifest package override`. This tests the Android package override itself, independently of Java/Kotlin namespace validity. It does not constitute a full APK build test.

Scratch evidence location: `C:/Users/torab/.codex/visualizations/2026/12/08/01a25728-c761-7c12-b89b-2a321d610742/android-id-validation`.

The user approved the corrected application ID; the authoritative decision is [ADR 0001](adr/0001-student-application-id.md). Instructor acceptance of this correction has not been established.
