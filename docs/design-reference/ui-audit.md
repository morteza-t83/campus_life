# CampusLife UI audit

Baseline is master at `28d28ba` plus this PR's Assignment checklist fix. The separate Home, Profile, and Notifications changes in PR #32 were outside this baseline.

## Prioritized findings

| Priority | Surface | Remaining discrepancy |
| --- | --- | --- |
| High | Courses | Search works, but the FigCraft weekday and has-project filters are absent. Cards omit the timetable summary and use uniform activity summary colors. |
| High | Course Details | At 320dp, the initial tab strip hides Exams without a cue. Horizontal scrolling reaches it. The Assignments tab now shows the checklist, while the amber extension badge and direct extension action still differ from the frame. Extension remains available after opening the Assignment. |
| High | Notifications | The English header truncates with both actions visible. At 320dp the timing button compresses the title column, causing mid-word wrapping and clipped titles. Assessment and quiz cards use different glyphs from the reference star. |
| Medium | Home and Profile | On master, Home places date and term in the body and groups activities inside generic panels. Profile stacks appearance settings in a large form panel. FigCraft uses a greeting header, individual agenda cards, and compact identity and settings rows. PR #32 covers much of this gap. |
| Medium | Timetable and Calendar | Timetable retains the weekday strip, accent bars and current-time rule. Its header and selected-day treatment differ from the reference, and long metadata wraps densely at 320dp. Calendar's weekly view has the expected grid and activity colors, with extra controls and noticeable blank space inside the weekly panel. |
| Medium | Semester, archive, Data Management and Global Search | Main cards and actions are recognizable. Semester and Data Management use stock back arrows and a shorter header hierarchy. Search results align with the frame, while the focused field treatment and category badge palette vary. Archive and restore use different card and dialog treatments from the framed Semester flow. |
| Medium | Course tabs and standalone details | Assignment, Project, Project Phase, Assessment and Event details vary between bare text, stock cards and outlined action buttons. Status, date and progress hierarchy is weaker than on the academic cards. Project Phase uses trailing square checkboxes, while Assignment now uses leading status glyphs. |
| Polish | Splash, onboarding and lock | Brand placement and flow are close. The onboarding System tile previews the device preference, so it remains light when the app is dark on a light-system host. The dark FigCraft frame shows a dark System tile. Intro spacing and keypad, fingerprint and delete glyphs differ from the originals. |
| Polish | Extension sheet, end-Semester modal and forms | The extension sheet retains the amber date and save treatment, with extra height from the editable date and reason controls. The end-Semester dialog is close, with a different dark destructive fill and backdrop. Create/edit forms reuse outlined fields, with inconsistent field density, picker affordances and secondary-action placement. |
| Polish | Shared navigation and empty states | The five destinations mirror correctly. The Material navigation and action icons differ from the FigCraft silhouettes. Empty Courses, Timetable and search states rely on text where the component board supplies illustrations. |

## Coverage and decisions

- Reviewed all 34 existing phone-frame exports and the archive's navigation, button, field, academic card, icon, empty-state and token references. Compared the app's primary destinations, all four Course tabs, startup and lock, Semester and Data Management, Notifications and Search, standalone details, forms, and supporting sheets and dialogs. The English Home has its own frames. Other English layouts were compared with the Persian frames for the corresponding screen. Where no phone frame exists, the shared component library guided the review. [FigCraft reference inventory](README.md)
- Captured 39 screen and component states at 412dp with the bundled fonts in Persian/RTL and English/LTR, light and dark. Checked 320, 360, 393 and 412dp for layout exceptions and inspected selected 320dp captures and a simulated keyboard inset on forms. The crop and discoverability issues above were visible without a layout exception.
- Kept the approved full monthly Calendar, app lock default-off behavior and PIN confirmation, live reminder and Semester data, and create/edit controls. FigCraft depicts sample data and shorter prototype paths. The shorter mock checklist rows also expand to a 48dp touch target in Flutter.
- Host validation covers Flutter rendering and tested interaction paths. Native keyboard behavior, OS reminder delivery, file-picker behavior and device biometrics require device verification.
