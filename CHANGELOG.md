# Changelog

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
