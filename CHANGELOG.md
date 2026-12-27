# Changelog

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
