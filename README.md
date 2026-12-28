# Vakya Naal — traditional Vakya panchangam for Android

**Vakya Naal** (வாக்கிய நாள்) is an offline Tamil panchangam and jyotish
companion built on the **Vakya (Vakyakarana) method** — not a Drik /
Swiss Ephemeris app with a new label. Tithi, nakshatra, yoga, karana, the
Tamil solar month, sunrise and sunset, the Lagna, all nine grahas,
Vimshottari dasha, Ashtakavarga, gochara and the calendar are computed from
the Vakya arithmetic: Kali ahargana, the Sun's Bhupajna table, the Moon's
248-row table, the star-planet Mandala/Cycle tables, and the Vakya
precession, Cara and Rasimanas.

No account, no ads, **no `INTERNET` permission**. Built by **Sri Aravindan**.
The mark is a golden sun rising above a cream palm-leaf manuscript
(`design/logo.svg`).

| | |
| --- | --- |
| Android package | `app.vakyanaal.calendar` (installs alongside other apps) |
| Version | 1.2.0+3 |
| Stack | Flutter 3.50.2 / Dart 3.14.2; thin Kotlin layer for alarms, receivers, wallpaper and notifications |
| Android | minSdk 26, targetSdk 35, compileSdk 36 |
| Permissions | `SET_WALLPAPER`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` (≤ API 32) — **no `INTERNET`** |
| Model | Vakya (Vakyakarana with Laghuprakasika by Sundararaja, 1962); tables 50 KB; no Swiss Ephemeris data |
| Tests | 105 Dart tests (`flutter test test/`) + Android API 34 emulator e2e flow |

[![android-e2e](https://github.com/vsriaravindan/vakya-naal/actions/workflows/android-e2e.yml/badge.svg)](https://github.com/vsriaravindan/vakya-naal/actions/workflows/android-e2e.yml)

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | **109/109 passed** — 38 engine, 32 core, 9 controller, 9 app, 7 Tamil localization/UI, 14 new-feature tests |
| Accuracy audit (28 Dec 2026) | 1,460/1,460 days exact vs PyJHora `vakya_panchanga` (tithi, nakshatra, yoga, karana at noon and at sunrise; Tamil month · day); 0 mismatches in a 1,460-day recomputation of Kalam/Gowri/Abhijit/Brahma/good windows; muhurta finder 7/7 purposes verified — see [`docs/ACCURACY.md`](docs/ACCURACY.md) |
| Vakyakarana book examples | Sun, Moon, Rahu, Ketu, Mars, Venus, precession, Rasimanas and Lagna (Ex. 2, 3, 5, 7, 8, 15, 16, 22, 23, 24) match the book's worked answers within its own rounding |
| Engine vs PyJHora 5.0.8.5 `vakya_panchanga` | 13 panchanga cases (1900–2149): tithi, nakshatra, yoga, karana exact; nine graha signs exact, degrees ≤ 0.002°; Lagna ≤ 0.01°; Vakya sunrise/sunset within 1 minute. 3 birth charts: Rasi ≤ 0.01°, Navamsa exact, Moon nakshatra/pada exact, Vimshottari (Vakya year) lords and dates, BAV & SAV exact |
| `flutter build apk --release` | built, 52.6 MB (52,576,125 bytes); sha256 `78379da7c837e7837a605e18eeccf36e3968e275c10eb2d9d371f2bc4239769d` |
| Release manifest | `app.vakyanaal.calendar`, label **Vakya Naal** (Tamil launcher label **வாக்கிய நாள்**), versionName `1.2.0`, versionCode `3`, targetSdk 35, compileSdk 36; permissions SET_WALLPAPER, READ_EXTERNAL_STORAGE (≤32), RECEIVE_BOOT_COMPLETED, READ_MEDIA_IMAGES, POST_NOTIFICATIONS — **no `INTERNET`** |
| CI `unit` job + `e2e` job (Android API 34 emulator) | **green** — [run 52221898499](https://github.com/vsriaravindan/vakya-naal/actions/runs/52221898499) on commit `2f9ed70`; 64 in-app captures (including 14 Tamil screens) plus `65_widget_home.png`, the real Android 34 home screen after **More → Add widget to home screen** (live text verified via uiautomator and `dumpsys appwidget`), real WallpaperManager apply + restore, `DailyReceiver` + `ChandraAlertReceiver` registered for `app.vakyanaal.calendar`, `vakyanaal_state.json` written by a normal launch, no crash lines in logcat |

Screens from the emulator run are committed under [`shots/e2e/`](shots/e2e)
(64 in-app rendered captures: startup frame + 63 checkpoints, including 14
Tamil screens and the 1.2 features, plus `65_widget_home.png` — the actual
home screen with the pinned panchangam widget). Release notes: [`docs/RELEASE-1.2.0.md`](docs/RELEASE-1.2.0.md).
Full method and sources: [`docs/DATA.md`](docs/DATA.md).

## Vakya vs Drik — what changes

Vakya panchangams are traditional arithmetic almanacs, so values differ from
Drik (modern ephemeris) panchangams by minutes to hours, and sometimes by a
day for festivals. Vakya Naal follows the Vakya result deliberately:

| Example (Dindigul, 27 Dec 2026) | Vakya Naal | Drik |
| --- | --- | --- |
| Tithi at sunrise 06:35 / sunset 17:58 (Vakya times) | Krsna **Chaturthi** | Krsna Panchami at sunset (`06:33` / `18:04`) |
| Karana at sunrise / sunset | Bava / Balava | Kaulava at sunset |
| Vakya Makara sankranti (Thai 1, Pongal 2027) | **15 Jan 2027** 06:23 IST → Pongal 15 Jan, Maatu Pongal 16 Jan | 14 Jan 2027 21:04 IST → Pongal 14 Jan |
| Thiruvonam, Dec 2026 | 13–14 Dec | 13–14 Dec (different timing) |
| Amavasya, Dec 2026 | 8 **and** 9 Dec (vriddhi) | 8 Dec |
| Karana at 27 Dec 2026 noon | Bava (37) | Kaulava (39) |

Every feature in Vakya Naal reads from the Vakya model: panchanga, month
calendar, festival rules, muhurta, vratham wallpaper swap, shraddha dates,
jathagam charts, dasha, gochara and Ashtakavarga. The Kotlin background
receivers read `tithi.json` / `moon.json` generated by the same Dart Vakya
model, and compute Vakya sunrise/sunset themselves.

## What is in it

Five navigation tabs:

- **Today** — live tithi hero (moon disc, paksha, Tamil script, tithi
  progress, **Vakya sunrise/sunset toggle**, default sunrise), seven-day moon
  strip, panchangam card (tithi, nakshatra, yoga, karana, sunrise, sunset,
  Rahu kalam / Yamagandam / Kuligai), full panchangam sheet (both readings,
  Abhijit, Brahma muhurta, good windows, 16-part Gowri), For You card
  (gochara, tara bala, Moon house, running dasha, Chandra Ashtamam), quick
  tiles and next observance.
- **Calendar** — month grid with tithi short names and festival / fast / moon
  / star dots, solar month range in English and Tamil, selected-day card,
  "This month" highlights, day panchangam sheet.
- **Jathagam** — birth details with the birth place's coordinates; Rasi D1
  and Navamsa D9 South Indian charts; nine grahas with degree, nakshatra
  pada, house, dignity and retrograde; lagna lord; panchanga at birth; Kuja
  dosha; janma nakshatra day; three-level Vimshottari dasha with running
  period and progress; Sade Sati; gochara panel; Chandra Ashtamam windows;
  Peyarchi; Sarvashtakavarga and Bhinnashtakavarga.
- **Vratham** — wallpaper observances (tithi presets or custom), apply and
  restore through Android `WallpaperManager`, daily 00:10 background swap.
- **More** — Shraddham dates (any year, vriddhi/kshaya), Muhurta windows,
  Gochara for all 12 rasis on any day, Vratham shortcut, preferences
  (location, panchangam basis, appearance, **app language English / தமிழ்**,
  notifications) and About & sources.

Porutham marriage matching (ten poruthams + Kuja dosha), muhurta finder for
seven purposes, home-screen widget (add it from More → Add widget to home
screen, or from the launcher's widget list; CI pins it and checks its live
text on the home screen), optional morning panchangam and personal
transit alerts, shareable Jathagam and monthly panchangam cards (image/PDF),
JSON backup/restore, 12 added Tamil festivals with filters and “+ Vratham”,
elder-friendly mode, good-time-now banner, Today date picker and Namakaranam
name letters — all computed with the Vakya model.

Full Tamil interface: switch English / தமிழ் in More → App language; every tab,
sheet, dialog, picker, panchangam/jathagam term, reading sentence, alert and
notification follows, the choice is persisted, Tamil month/weekday names and
ordinals are used, and the Android launcher label is **வாக்கிய நாள்** on Tamil
devices. Place names, your own names and technical references stay as
entered/named.

Also: 6,540 Indian places (GeoNames via PyJHora + Tamil Nadu additions),
Chandra Ashtamam notifications, boot receiver, custom adaptive icon /
monochrome / notification / splash vectors, and the animated in-app splash.

## Exact commands

Prerequisites: Flutter 3.50.2 on `PATH`, JDK 17, Android SDK at
`/home/ubuntu/android-sdk` (platform 36, build-tools 36.1.1).

```bash
cd /home/ubuntu/projects/vakya-naal

flutter pub get
flutter analyze                 # 0 issues
flutter test test/              # 105 tests

flutter build apk --debug       # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Emulator end-to-end flow (real Android; ~5–8 min on a KVM emulator):
flutter test integration_test/app_flows_test.dart -d emulator-5554
```

### Regenerating Vakya data (only when changing the model)

```bash
# Python 3.12 venv with pyswisseph, PyJHora, cairosvg, pillow (see docs/DATA.md)
/home/ubuntu/tools/dinam-venv/bin/python tools/gen_vakya_reference.py
dart run tools/gen_vakya_events.dart
/home/ubuntu/tools/dinam-venv/bin/python design/make_android_icons.py
flutter test test/engine_test.dart
```

## How it is built

```
lib/
  main.dart                     app entry
  core/
    vakya.dart                  the Vakya model (Kali ahargana, Bhupajna Sun, Moon table,
                                Rahu, star-planet Mandala/Cycle tables, precession, Cara,
                                Rasimanas, Vakya sunrise/sunset, udayamana Lagna)
    ephemeris.dart              facade over VakyaModel (nirayana longitude, sunrise/sunset, Lagna)
    tithi.dart                  panchanga lookups + boundary search from Vakya longitudes/sunrise
    names.dart                  English + Tamil names, graha lists, rasi lords
    panchangam.dart             kalam, Abhijit, Brahma muhurta, Gowri, good windows
    jyotisha.dart               BirthChart, navamsa, Ashtakavarga, Gochara, Sade Sati
    dasha.dart                  three-level Vimshottari tree on the Vakya Moon (Vakya year)
    ashtakavarga_tables.dart    Parashari benefic-place tables (via PyJHora)
    astro.dart                  guidance narrative, star birthdays, shraddha, next observance
    festivals.dart              rule-based festival marks (Vakya sankranti civil-date rule)
    chandra_alerts.dart         Chandra Ashtamam message text
    formats.dart, models.dart, prefs_store.dart, dinam_controller.dart, dinam_platform.dart
  ui/
    home_shell.dart, palette.dart, kit.dart, logo.dart, display.dart
    today_tab.dart, calendar_tab.dart, jathagam_tab.dart, vratham_tab.dart, more_tab.dart
    panchangam_sheet.dart, muhurta_screen.dart, rasi_phala_screen.dart, about_screen.dart
    shraddham_tab.dart, dialogs_extra.dart, widgets.dart, glyphs.dart, splash_overlay.dart
tools/
  gen_vakya_reference.py        PyJHora vakya_panchanga -> vakya_reference.json + vakya_tables.json
  gen_vakya_events.dart         Dart: tithi.json + moon.json for the Kotlin receivers
design/
  logo.svg                      master mark (1024)
  make_android_icons.py         Android vectors + icon PNGs
assets/data/
  vakya_tables.json             Moon 249 rows + five star-planet cycle tables (50 KB)
  tithi.json, moon.json         event tables generated from the Vakya model (for Kotlin)
  places.json                   6,540 Indian places
assets/fonts/instrument_serif.otf
android/app/src/main/kotlin/app/vakyanaal/calendar/
  MainActivity.kt, TithiNative.kt, DinamNative.kt, Receivers.kt
  (TithiNative also carries the Vakya sunrise/sunset formulas for background jobs)
test/
  engine_test.dart              38 tests: book examples, PyJHora cases/charts, Vakya details
  core_test.dart                29 tests
  controller_test.dart          9 tests
  app_test.dart                 8 widget tests
integration_test/app_flows_test.dart   41-capture emulator flow
```

Internal Dart/Kotlin class names still carry the earlier working name
(`DinamController`, `DinamState`), while every user-visible string, launcher
label, package id, channel, file name and the repository itself are Vakya
Naal.

## Data, method and sources

See [`docs/DATA.md`](docs/DATA.md). In short:

- **Vakyakarana with Laghuprakasika by Sundararaja**, edited by T. S. Kuppanna
  Sastri and K. V. Sarma (Kuppuswami Sastri Research Institute, Madras, 1962)
  — the Kali ahargana and tables/rules used here.
- **PyJHora 5.0.8.5** (`jhora.panchanga.vakya_panchanga`, AGPL-3.0-or-later)
  — the open-source reference implementation, which passes all 68
  worked-example checks of the book. Its Vakya tables are exported to
  `vakya_tables.json`, and its outputs are the reference vectors for
  `test/engine_test.dart`.
- **Ashtakavarga** benefic-place tables via PyJHora (Parashara tradition).
- **GeoNames** (CC BY 4.0) for places; **Instrument Serif** (SIL OFL 1.1).
- No Swiss Ephemeris positions are shipped or computed. Eclipses,
  moonrise/moonset and heliacal visibility are not part of the Vakya engine
  and are not shown.

Vakya Naal is AGPL-3.0-or-later. Built by **Sri Aravindan**. Independent
project; not affiliated with or endorsed by any traditional panchangam
publisher.

## Known limits

- Vakya arithmetic is traditional and intentionally different from Drik;
  festival dates can differ by a day. Read any date's workings in the app.
- The Vakya engine supports 1900–2150 (the data tables are arithmetic and
  work for any Kali day, but tests cover this span).
- No eclipse, moonrise/moonset or heliacal computations.
- On modern Android, reading the current wallpaper is blocked for third-party
  apps; automatic restore relies on the restore image you pick.
- Wallpaper and notification jobs use inexact repeating alarms; opening the
  app re-evaluates a missed day.
- Android only. Not installed on a physical phone; verification is
  emulator-only (Android 14 in CI).
- The release APK is signed with the local debug key and cannot be uploaded
  to Play as an update.
