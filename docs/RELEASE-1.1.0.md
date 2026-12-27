# Vakya Naal 1.1.0

Full Tamil interface for Vakya Naal.

## What changed

- **English / தமிழ் switch** in More → App language. The choice is saved in
  preferences and restored on every launch.
- **Every screen, sheet, dialog, picker, chart and message is translated**:
  Vakya panchangam terms, calendar (Tamil month/weekday names, Tamil ordinal
  numbers, Tamil tithi codes), jathagam (charts, grahas, dignity, dasha,
  transits, Sade Sati, Peyarchi, Ashtakavarga), gochara readings and factor
  sentences, muhurta, vratham, shraddha dates/explanations, Vakya About page
  (including "Vakya is not Drik"), toasts, errors and the Chandra Ashtamam
  notification (title, body, dates, rasi names, channel name/description).
- **Tamil launcher label** on Tamil devices (`values-ta/strings.xml`:
  வாக்கிய நாள்); English label stays Vakya Naal.
- 90 Dart tests: 38 engine, 29 core, 9 controller, 8 widget, 6 Tamil
  localization/UI; `flutter analyze` 0 issues.
- Android API 34 emulator e2e green: [run 52104297362](https://github.com/vsriaravindan/vakya-naal/actions/runs/52104297362)
  on commit `1f663f2`, 55 captures in `shots/e2e/` including 14 Tamil screens,
  WallpaperManager apply/restore, alarms and native state verified.

## Build

- Version 1.1.0+2 (versionCode 2); package `app.vakyanaal.calendar`.
- APK: `vakya-naal-1.1.0-release.apk`, 51,948,073 bytes,
  sha256 `90195017d6f68eb8add6bcdb26004a3624677c86dce7e9186723f25afdced473`.
- Manifest: label Vakya Naal (Tamil: வாக்கிய நாள்), targetSdk 35,
  compileSdk 36; no `INTERNET` permission.
- Signed with the local debug key (not for Play upload).
