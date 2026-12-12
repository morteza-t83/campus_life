# Phone-frame reference baseline — ticket 01

Rendered and visually inspected on 2026-12-09. All 34 supplied phone frames render successfully at 412 × 892. These are native design exports, not application screenshots. No archive edits or visual corrections were applied.

## Provenance and reproduction

Source: [CampusLife_inspect.figcraft](../CampusLife_inspect.figcraft). Renderer: installed FigCraft CLI 0.20.0, Windows, scale 1, default system-font discovery enabled. The archive SHA-256, frame IDs, page names, filenames, PNG dimensions and SHA-256 hashes are in [manifest.json](manifest.json). This maps all 11 main and six supporting frames in each theme; the brand-board thumbnail was not used.

Generated images in `docs/design-reference/frames/` are local-only and excluded by `.gitignore`. The original FigCraft archive, this documentation, the manifest and verification script remain tracked. A fresh clone contains no generated phone images.

On another machine, install FigCraft (the baseline used CLI 0.20.0) and PowerShell 7, make `figcraft-cli` available on PATH, then run these commands from the repository root. Create the output directory first. System fonts and renderer versions can change pixels; preserve the committed manifest if comparing hashes, and review any regenerated differences.

```powershell
New-Item -ItemType Directory -Force docs/design-reference/frames | Out-Null
figcraft-cli export docs/CampusLife_inspect.figcraft --page 'Page 06 — Main Screens (RTL Light & LTR)' --out docs/design-reference/frames
figcraft-cli export docs/CampusLife_inspect.figcraft --page 'Page 07 — Dark Mode Suite' --out docs/design-reference/frames
figcraft-cli export docs/CampusLife_inspect.figcraft --page 'Page 08 — Supporting Screens & Modals' --out docs/design-reference/frames
pwsh -File docs/design-reference/verify.ps1
```

The verification script regenerates the manifest from the archive and PNGs and rejects missing frames, wrong dimensions or dangling prototype destinations. Hashes describe this export; regeneration overwrites them and is not an immutable hash comparison.

The renderer includes bundled font fallbacks and can discover installed fonts. This export does not establish which exact font face each glyph used. Persian shaping, Persian numerals and mixed Latin text are visible, and the English dashboard renders readable Latin text. Exact font provenance, bundled application assets and host shaping specimens remain ticket 02's separate gate. Do not silently use these PNGs to justify a font substitution. The approved typography guide still overrides conflicting archive styles.

## Visual inspection

Both themes of every row below were inspected at native size, side by side. No missing raster, blank phone, visibly cut-off control, broken Persian shaping or unintended wrapping was observed in the supplied fixed-content frames. Sparse areas are present in the source; they are not evidence of missing export content. This says nothing about long-content or smaller-width application layouts.

| Frame family (light and dark) | Observed baseline |
| --- | --- |
| SCR_01_Dashboard | Right-aligned Persian header; bell at left; three summary cards; course stripe at right, progress bar, amber extension chip and purple assessment card; five bottom tabs, Home at right. Mixed AVL text remains readable. |
| SCR_02_CoursesList | Search icon at left, RTL filters, four stacked cards with colored right stripes and credit pills at left; Courses tab selected. |
| SCR_03_CourseDetails | Back chevron at right; four tabs; assignment checklist uses green check circles and gray cross; amber extension action; no bottom navigation. |
| SCR_04_Timetable | Seven compact day selectors, selected day filled; two session cards, left times and right stripes; red current-time rule; fixed bottom tabs. |
| SCR_05_Calendar | Large calendar surface depicts only one week row; selected date and dot markers; three activity rows below; bottom Calendar selected. This frame does not supply a full monthly grid. |
| SCR_06_Profile | Avatar at left, RTL identity, theme pills, settings rows and enabled security toggles; profile tab at left. Source enabled toggles are illustrative; approved default-off locking still applies. |
| SCR_07_Notifications | Four reminder cards with right-side icons (calendar, checklist, star, storage), left colored timing labels and readable secondary lines. |
| SCR_08_SemesterManagement | Highlighted current-term card, end-term action, two archive rows and full-width add button. |
| SCR_09_DataManagement | Teal privacy banner, storage panel, export/import panels; download and file icons; mixed JSON label readable. |
| SCR_10_GlobalSearch | Outlined query field, clear cross at left, search icon at right; filter pills and three result cards with left badges. |
| SCR_11_Dashboard_LTR | English header and content aligned left, bell at right; English bottom tabs with Home at left; Latin progress and badges fit. Content differs from RTL sample; it is not a literal mirrored screenshot. |
| SCR_Sup_00_Splash | Centered logo tile and bilingual name, version near top, progress line near bottom; no status bar. |
| SCR_Sup_01_Onboarding_Step1 | Large circular book icon, centered Persian text and bottom start/skip actions; long explanatory sentence fits. |
| SCR_Sup_02_Onboarding_Step2 | Persian and English language cards, three theme tiles, selected outlines and full-width start action; English script within RTL composition. |
| SCR_Sup_04_ExtendDeadlineSheet | Dimmed backdrop, bottom sheet with rounded top, handle, close cross, date panel, explanation and amber save action. Sheet fits above phone bottom. |
| SCR_Sup_05_EndSemesterConfirmModal | Centered rounded dialog over dimming; warning icon, Persian message and cancel/destructive actions fit. |
| SCR_Sup_06_LockScreen | Logo, Persian prompt, four PIN indicators, circular 3-column keypad, fingerprint and delete controls plus fingerprint pill; all fit within frame. |

Icons preserve the supplied silhouette and placement, including the simplified calendar/book bottom-tab symbols and multicolor brand image. Dark surfaces, borders, accent fills and shadows differ visibly from light exports as supplied. No icon replacement or geometry normalization is authorized by this baseline.

## Prototype destinations, overlays and scrolling

The manifest records all 112 prototype actions with source node IDs/names, triggers, transition records and resolved destination names. All are navigation actions and all destination IDs exist. Main tabs link to the five main destinations; bell opens Notifications; search opens Global Search; Course card opens Course Details; extension and end-term actions open the matching supporting frames. Close/save and cancel/archive return to the originating detail/management frame. Theme controls navigate to the other theme; the language row navigates to the LTR dashboard. These are design links, not persistence or implemented behavior.

Splash links to Lock Screen, while onboarding has separate start/skip/finish routes. Lock Screen's `Key1` and biometric controls navigate directly to Dashboard. These are prototype shortcuts: production must follow the approved first-run, default-off lock and real authentication requirements, never unlock on one digit. The archive's calendar week-row specimen likewise does not remove the required monthly view. These are recorded implementation interpretation corrections; the original exports remain intact.

The sheet and confirmation are full phone frames with drawn backdrops; this confirms appearance only, not a native overlay stack, dismissal gesture, keyboard adjustment or focus behavior. Fixed phone exports show no scrolling operation. No explicit overflow/scroll property appears in the archive node inventory; clipping and child geometry alone do not prove scroll interaction. Long content must scroll appropriately under the specification when implemented.

Native interactive playback, timing, scrolling, gestures and runtime mutations were not exercised. No frame is unrenderable. No visual correction was necessary for the supplied fixed-content geometry. The rendered-reference gate is complete; font preparation and later application visual acceptance remain separate.

## Validation

`verify.ps1`: 34 PNGs, each 412 × 892; 112 prototype actions, zero dangling destinations. All 34 images visually reviewed in paired-theme contact sheets at original pixel scale, with a separate full-frame Timetable inspection. Reference links and Git whitespace checked. No application code changed, so Flutter tests, analyzer and APK build are not applicable to this preparation ticket.

## Home, Profile, and Notifications fidelity follow-up

The follow-up compared all eight relevant frames with host captures using the bundled fonts. It reviewed the Persian and English layouts in light and dark themes at 412dp and checked for layout exceptions at 320, 360, 393, and 412dp. FigCraft supplies Persian Profile and Notifications frames, which also guided their English layouts.

- Home uses the frame's header, summary cards, timetable card, deadline progress, and assessment accent. Summary values, the nearest deadline, upcoming items, and creation shortcuts follow the approved live dashboard requirements.
- Profile uses the identity card and compact settings rows. Profile editing, week start, and Notifications remain accessible. The App Lock row opens the existing PIN and biometric setup, where the student enables locking.
- Notifications follows the frame's direction, icon circles, and timing placement. The cards use live reminder sources and retain timing and device-permission controls.
