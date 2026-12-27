# Vakya Naal 1.0.0

A new, separate Android app for the **traditional Vakya panchangam**, built
entirely on the Vakyakarana arithmetic model. Offline, no `INTERNET`
permission, built by **Sri Aravindan**.

## Highlights

- **Real Vakya engine, no Drik underneath.** Kali ahargana; Sun's Bhupajna
  table; Moon's 248-row table; Rahu's fraction; Mars–Saturn Mandala/Cycle
  tables; Vakya precession; Cara, Rasimanas and the udayamana Lagna; Vakya
  sunrise/sunset. Packaged in 50 KB of tables (`assets/data/vakya_tables.json`).
- **Vakya panchangam** — tithi, nakshatra, yoga, karana, Tamil solar month,
  kalam, Abhijit, Brahma muhurta, 16-part Gowri, good windows; default
  reading at Vakya sunrise (sunset toggle).
- **Vakya calendar & festivals** — rule-based marks from Vakya values. For
  example December 2026: Ekadasi 4 & 20, Pradosham 6 & 21, Amavasya 8 & 9
  (vriddhi), Purnima 24, Thiruvonam 13–14, Kiruthigai 22; **Pongal 15 Jan
  2027** (Vakya Makara sankranti 15 Jan 06:23 IST).
- **Jathagam** — Rasi D1 and Navamsa D9 charts, nine grahas with degree,
  nakshatra pada, house, dignity and retrograde, Kuja dosha, janma nakshatra
  day; **Vimshottari dasha** in three levels from the Vakya Moon with the
  Vakya year 365.2587565 days; Sade Sati, Chandra Ashtamam, Peyarchi.
- **Gochara for all 12 rasis any day**, **Sarvashtakavarga** and
  **Bhinnashtakavarga** from Vakya positions.
- **Muhurta, Calendar, Shraddham, Vratham wallpapers** (real
  `WallpaperManager` apply/restore, daily 00:10 swap), Chandra Ashtamam
  alerts, 6,540 Indian places.
- **New identity** — Vakya Naal (வாக்கிய நாள்), sun-above-palm-leaf mark in
  `design/logo.svg`, plum-night palette, Android adaptive / monochrome /
  notification / splash vectors, separate package `app.vakyanaal.calendar`.

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | 84/84 passed — 38 engine, 29 core, 9 controller, 8 widget |
| Vakyakarana book | worked examples match (Sun, Moon, Rahu, Ketu, Mars, Venus, precession, Rasimanas, Lagna Ex. 23/24); PyJHora reports 68/68 checks on the same book |
| Vs PyJHora 5.0.8.5 `vakya_panchanga` | 13 panchanga cases 1900–2149 (tithi, nakshatra, yoga, karana exact; grahas ≤ 0.002°; Lagna ≤ 0.01°; sunrise/sunset within 1 min); 3 birth charts (Rasi, Navamsa, Moon nakshatra/pada, dasha, BAV/SAV exact) |
| Release APK | 51.7 MB (51,701,933 bytes), sha256 `d8d82ce69b5617240230db12afd149d42508d09b2c7401f7bf451bc50c3d5ad5` |
| Release manifest | `app.vakyanaal.calendar`, label **Vakya Naal**, versionName `1.0.0`, versionCode `1`, targetSdk 35, compileSdk 36; no `INTERNET` permission |
| CI (unit + Android API 34 emulator e2e) | **green** — [run 52095481994](https://github.com/vsriaravindan/vakya-naal/actions/runs/52095481994) on commit `9042fc9` (attempt 2 after the known live-binding hang; unit + unit/widget tests green); 41 captures in `shots/e2e/` including the About screen with the new Vakya Naal mark, real WallpaperManager apply + restore, both daily alarms and `vakyanaal_state.json`, no crash lines in logcat |

## Install

APK: `vakya-naal-1.0.0-release.apk` (signed with the local debug key; not a
Play upload key). Android 8.0+ (minSdk 26). Installs alongside Naal.

## Data and credits

Vakyakarana with Laghuprakasika by Sundararaja (Kuppanna Sastri & Sarma,
1962); tables/reference from PyJHora (AGPL-3.0-or-later); Ashtakavarga tables
via PyJHora; places from GeoNames (CC BY 4.0); Instrument Serif (SIL OFL 1.1).
Built by Sri Aravindan; AGPL-3.0-or-later. Details in `docs/DATA.md`,
`NOTICE` and `LICENSE`.
