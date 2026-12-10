# Local typography setup

Ticket 02 prepares fonts only. Screen implementation and language switching remain separate tickets.

## After cloning

Inter 4.1 Regular/Bold and its SIL Open Font License 1.1 are versioned in `assets/fonts/inter/`. They were extracted unchanged from the [official Inter 4.1 release](https://github.com/rsms/inter/releases/tag/v4.1), `Inter-4.1.zip`, entries `extras/ttf/Inter-Regular.ttf`, `extras/ttf/Inter-Bold.ttf`, and `LICENSE.txt`.

B Nazanin binaries are deliberately **not versioned**. Before running Flutter, supply your local Regular and Bold files at these exact paths:

```text
assets/fonts/b_nazanin/BNazanin-Regular.ttf
assets/fonts/b_nazanin/BNazanin-Bold.ttf
```

For the locally provided Windows fonts, run this PowerShell from the repository root:

```powershell
$fontSource = Join-Path $env:LOCALAPPDATA 'Microsoft/Windows/Fonts'
New-Item -ItemType Directory -Force assets/fonts/b_nazanin | Out-Null
Copy-Item -LiteralPath (Join-Path $fontSource 'B-NAZANIN.TTF') -Destination assets/fonts/b_nazanin/BNazanin-Regular.ttf
Copy-Item -LiteralPath (Join-Path $fontSource 'B Nazanin Bold.ttf') -Destination assets/fonts/b_nazanin/BNazanin-Bold.ttf
git check-ignore assets/fonts/b_nazanin/BNazanin-Regular.ttf assets/fonts/b_nazanin/BNazanin-Bold.ttf
flutter pub get
flutter test test/typography_test.dart
```

On other machines, copy the locally supplied fonts from their actual location to the same destinations. Flutter's declared assets intentionally fail to bundle when either file is absent; do not replace them with another font. The entire B Nazanin directory is ignored. Do not force-add its binaries or publish an archive containing them.

## Provenance and distribution limitation

The supplied fonts identify family `B Nazanin`, styles `Regular` / `Bold`, and copyright `(c) 2000 Borna Rayaneh`. Their name tables contain no license description or license URL. Both have OS/2 `fsType=0`; this embedding flag does not establish a redistribution license or the files' acquisition history.

On 2026-12-09 the user explicitly authorized these local files for development, required their exclusion from Git, and accepted unresolved redistribution terms as an APK distribution limitation. Local development may proceed. Flutter embeds these local assets in builds: ignoring them in Git does **not** remove them from an APK. Establish appropriate rights before distributing APKs containing B Nazanin. This work does not claim those rights are established.

SHA-256 of the prepared assets:

| File | SHA-256 |
| --- | --- |
| B Nazanin Regular | `7ae508e94fbbf35f1a43f7a93d125f003debcf0e0af64805309f3a3ebac4188c` |
| B Nazanin Bold | `2293311d5738f48bf7dbf3bb38e1b7fa1475e955893e0b026258493ac1d4658c` |
| Inter Regular | `40d692fce188e4471e2b3cba937be967878f631ad3ebbbdcd587687c7ebe0c82` |
| Inter Bold | `288316099b1e0a47a4716d159098005eef7c0066921f34e3200393dbdb01947f` |

## Family, script and weight mapping

`pubspec.yaml` registers actual 400 Regular and 700 Bold files for both families. `CampusTypography.forLocale` uses B Nazanin first for Persian (`fa`) and Inter first for English, with the other family as fallback. Fallback only applies to missing glyphs; explicit English labels or Latin runs in Persian text should select Inter using a `TextSpan`, as shown by the specimen. This preserves Latin typography even if B Nazanin contains a Latin glyph.

The approved typography guide in `CampusLife_inspect.figcraft` overrides conflicting named styles. The prepared roles in `lib/theme/typography.dart` are:

| Guide role | Flutter role | Size / line height | Weight |
| --- | --- | --- | --- |
| Display | displayLarge | 30 / 38 | 700 |
| Headline | headlineMedium | 22 / 28 | 700 |
| Body large | bodyLarge | 14 / 22 | 400 |
| Body medium | bodyMedium | 12 / 18 | 400 |
| Caption | bodySmall | 10 / 14 | 400 |

Sizes are logical pixels and Flutter `TextStyle.height` is line-height divided by size. The ticket 04 Semester flow uses these roles for its Persian and English themes. Language preference controls remain deferred to ticket 05; ticket 02 itself implemented font preparation only. Other guide roles, including the 15/22 Medium title, are not configured by this ticket: the supplied B Nazanin files do not include a genuine Medium weight, so do not claim one is bundled.

## Host specimen

`flutter test test/typography_test.dart` loads all four real assets through Flutter's `FontLoader` and renders joined Persian, Persian numerals, ZWNJ, punctuation, mixed Persian/Latin runs, and English labels in both weights. It writes the ignored `.scratch/campus-life/typography-specimen.png` for visual inspection. Inspect this image after font changes; successful asset loading alone does not prove correct shaping. No B Nazanin rendering or specimen image is committed.

The specimen is a focused host check, not screen fidelity acceptance, device execution, or an APK redistribution clearance.
