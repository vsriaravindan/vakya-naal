# Changelog

## [1.2.0] — 2026-12-27

Porutham, muhurta finder, home widget, alerts, share cards, backup, richer
festival calendar and elder-friendly mode — all on the Vakya engine.

### Added

- **Porutham (marriage matching)** with ten poruthams, score /10, details and
  Kuja dosha from both charts.
- **Muhurta finder** scanning 30/60/90 days for seven purposes using Vakya
  tithi, nakshatra, weekday and good Gowri windows.
- **Home-screen widget** (Vakya tithi, nakshatra/marks, Tamil month day,
  Vakya sunrise/sunset, Rahu kalam, first good time) from a Dart-precomputed
  45-day plan with native fallback. More → **Add widget to home screen** pins
  it through the launcher with a styled preview; the emulator CI flow adds
  the widget for real and checks its live text on the home screen.
- **Morning panchangam alert** (configurable time) and **personal transit
  alerts** at 08:05 (dasha change, Sade Sati, Sani/Guru/Rahu-Ketu peyarchi,
  janma nakshatra day, Chandra Ashtamam start) from Vakya calculations.
- **Share Jathagam and monthly panchangam cards** as PNG or one-page PDF.
- **Backup and restore** of all preferences as one JSON file.
- **Richer festival calendar**: Puthandu, Chitra Pournami, Vaikasi Visakam,
  Aadi Pooram, Aadi Velli, Thai Poosam, Thai Amavasai, Purattasi Saturday,
  Karthigai Somavaram, Vaikunta Ekadasi, Hanuman Jayanthi, Thiruvathirai;
  month filters; “+ Vratham” shortcut on panchangam marks.
- **Elder-friendly mode** (larger text, simpler Today, high contrast),
  good-time-now banner, Today date picker and Namakaranam name letters.

### Fixed

- **Accuracy audit (28 Dec 2026 — [`docs/ACCURACY.md`](docs/ACCURACY.md))**:
  Tamil solar month · day now follows the Tamil Nadu sunset rule and counts
  IST civil dates, fixing skipped/duplicated Tamil days and Vakya Margazhi 1
  (now 17 Dec 2027; 1,460/1,460 days match PyJHora's vakya_panchanga).
  Abhijit muhurta is now the 8th of 15 daytime muhurtas (noon ± day/30) and
  is left out on Wednesdays; Brahma muhurta is the last two of 15 night
  muhurtas (previous sunset → sunrise). About note corrected (Drik's Thai 1
  is also 15 Jan 2027 under the sunset rule). More → **Add widget to home
  screen** (launcher pin) with styled widget preview; CI now adds the widget
  for real and checks its live text on the home screen.

### Verified

- `flutter analyze`: 0 issues; `flutter test test/`: 109/109 passed.
- Release APK: version 1.2.0+3, 52,576,125 bytes, manifest no `INTERNET`,
  Tamil label வாக்கிய நாள்.
- Android 34 emulator e2e via GitHub Actions with 64 captures, plus
  home-screen widget pin + render check.

## [1.1.0] — 2026-12-27

Full Tamil interface across Vakya Naal.

### Added

- **English / தமிழ் language switch** in More → App language, persisted in
  preferences and applied immediately across the app.
- **Complete Tamil UI** — tabs, Today hero, week strip, Vakya calendar, day
  panchangam, jathagam chart/planets/dasha/transits/ashtakavarga, gochara,
  muhurta, vratham dialogs, shraddha dates/explanations, Vakya About page,
  pickers, toasts, alerts, dynamic sentences, Tamil month/weekday names, Tamil
  ordinals and Tamil calendar tithi codes.
- **Tamil Android notifications** — Chandra Ashtamam title, body, times,
  rasi names, notification channel name/description and the Tamil launcher
  label (`values-ta/strings.xml`: வாக்கிய நாள்).
- Tamil tests: core localization, persisted setting, all tabs/sub-tabs and
  dialogs/pickers rendered without overflow, and English↔Tamil switching.

### Verified

- `flutter analyze`: 0 issues; `flutter test test/`: 90/90 passed.
- Release APK: 51,948,073 bytes, sha256
  `90195017d6f68eb8add6bcdb26004a3624677c86dce7e9186723f25afdced473`;
  manifest versionName 1.1.0, versionCode 2, no `INTERNET`.
- Android 34 emulator e2e via GitHub Actions: 55 rendered captures in
  `shots/e2e/` including 14 Tamil screens; real WallpaperManager apply/restore;
  alarms and native state file verified.

## [1.0.0] — 2026-12-27

First release of Vakya Naal, a separate Android app for the traditional
Vakya panchangam. Built by Sri Aravindan.

### Added

- Vakya (Vakyakarana) engine in Dart: Kali ahargana, Sun's Bhupajna table,
  Moon's 248-row table, Rahu's fraction, Mars–Saturn Mandala/Cycle tables,
  Vakya precession, Cara, Rasimanas, Vakya sunrise/sunset and udayamana Lagna.
- Vakya panchangam (tithi, nakshatra, yoga, karana, Tamil solar month),
  calendar with Vakya festival marks, panchangam sheet, muhurta windows.
- Jathagam: Rasi/Navamsa charts, graha positions, Vimshottari dasha in three
  levels with the Vakya year, Sade Sati, gochara for all 12 rasis,
  Ashtakavarga (SAV and BAV).
- Vratham wallpapers, Shraddham dates, Chandra Ashtamam alerts, 6,540 Indian
  places, dark mode.
- New mark: sun rising over a palm-leaf manuscript; plum-night palette.
- 84 Dart tests; Android API 34 emulator flow with 41 captures.

### Notes

- Deliberately different from Drik panchangams where the Vakya rules differ
  (e.g. 27 Dec 2026 Krsna Chaturthi; Vakya Pongal 15 Jan 2027).
- Separate package `app.vakyanaal.calendar`; installs alongside Naal.
