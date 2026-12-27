# Vakya Naal 1.2.0

Porutham, muhurta finder, home widget, alerts, share cards, backup, richer
festival calendar and elder-friendly mode on the Vakya model.

## What changed

- **Porutham (marriage matching)**: ten poruthams, score out of 10, item
  details and Kuja dosha from both charts (Vakya Moon nakshatra / rasi).
- **Muhurta finder**: 30/60/90-day search for seven purposes using Vakya
  tithi, nakshatra, weekday and good Gowri windows.
- **Home-screen widget** (Vakya tithi, nakshatra/marks, Tamil month day,
  Vakya sunrise/sunset, Rahu kalam, first good time) from a 45-day plan.
- **Morning panchangam alert** (configurable time) and **personal transit
  alerts** at 08:05 (dasha/antardasha change, Sade Sati, peyarchi, janma
  nakshatra, Chandra Ashtamam), computed from Vakya positions.
- **Share Jathagam and monthly panchangam cards** as image or one-page PDF.
- **Backup and restore** all local data as one JSON file.
- **Richer festival calendar**: Puthandu, Chitra Pournami, Vaikasi Visakam,
  Aadi Pooram, Aadi Velli, Thai Poosam, Thai Amavasai, Purattasi Saturday,
  Karthigai Somavaram, Vaikunta Ekadasi, Hanuman Jayanthi, Thiruvathirai;
  filters; “+ Vratham” on day marks.
- **Elder-friendly mode** (larger text, simpler Today, high contrast),
  good-time-now banner, Today date picker and Namakaranam name letters.

## Verification

- `flutter analyze`: 0 issues; `flutter test test/`: 105/105 passed.
- Android API 34 emulator e2e: CI run PENDING, 64 captures including the new
  features; WallpaperManager apply/restore, alarms, widget/alert receivers
  and native state checked.
- Release APK: 52,558,673 bytes, sha256
  `f15e4e23724db741b32731c1c7337272d781454bdff2e710b5a255460f61509a`;
  manifest versionName 1.2.0, versionCode 3, label Vakya Naal (Tamil: வாக்கிய நாள்), no `INTERNET`.

APK: `vakya-naal-1.2.0-release.apk`, signed with the local debug key (not
for Play).
