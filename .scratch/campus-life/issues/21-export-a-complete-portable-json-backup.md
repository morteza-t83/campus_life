# 21: Export a complete portable JSON backup

**What to build:** Designed Data Management export action producing a readable local backup.

**Blocked by:** [16: Edit the student Profile and reach settings](16-edit-the-student-profile-and-reach-settings.md); [18: Archive a Semester and start an empty term](18-archive-a-semester-and-start-an-empty-term.md); [20: Schedule real Reminders and complete Notifications](20-schedule-real-reminders-and-complete-notifications.md)

**Status:** ready-for-agent

**Authorization:** Implementation is on hold until explicitly requested.

[Shared acceptance and testing rules](../../../docs/IMPLEMENTATION_TICKET_PROPOSAL.md#execution-and-acceptance-rules) apply in full, including host-only tests through local `flutter test`.

**Priority / obligation:** P2, C. **Coverage:** R15; story 45.

- [ ] Export version/application identity/time, all Semesters and relationships, academic fields/checklists/tasks/completion, full extension history and profile/settings needed for restoration, including reminder preferences.
- [ ] Include selected media in a proportionate portable representation, never just private temporary paths. Exclude PIN/biometric secrets and prevent backup settings from bypassing current-device protection.
- [ ] Use real production file export with cancel/error feedback; host tests check real serialization of a representative complete dataset and portable media using fake file selection.
