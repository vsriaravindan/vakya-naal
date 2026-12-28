# Testing Vakya Naal

Everything runs on the studio's GitHub Actions rig
(`.github/workflows/android-e2e.yml`); test infrastructure is ephemeral and
nothing stays running after a job.

## Jobs

| Job | What it runs |
| --- | --- |
| `unit` | `flutter analyze` (0 issues) + `flutter test test/` — 109 Dart tests (38 engine, 32 core, 9 controller, 9 app, 7 Tamil, 14 features) |
| `e2e` | debug APK build, KVM Android API 34 emulator (pixel_6, x86_64, google_apis), `flutter test integration_test/app_flows_test.dart -d emulator-5554` (up to 3 attempts — the live binding occasionally hangs at 0 tests passed), host-side `adb screencap` watcher (tag `VKNAAL`), relaunch + alarm/file checks, logcat |

The e2e job uploads `artifacts/`:

- `screenshots/*.png` — one real capture per checkpoint (64 captures,
- `widget-home.png` — real emulator home screen after pinning the panchangam widget via More → Add widget to home screen, plus `home_ui.xml`, `appwidget.txt` and `widget_step*.xml`,
  rendered in-app via `RepaintBoundary` and pulled with `run-as`),
- `integration-test.txt`, `logcat*.txt`, `alarms.txt`, `wallpaper.txt`,
  `app-files.txt`, `vakyanaal_state.json`, `checks.txt`.

The job fails on a test assertion, a non-zero `flutter test` exit, fewer than
62 screenshots, or a native crash line in logcat. `scripts/ci_e2e.sh` drives
the emulator step: it hides boot ANR dialogs, keeps the screen on, tries the
flow up to three times, then installs the saved debug APK fresh to check a
normal launch, `vakyanaal_state.json` and both registered alarms
(`DailyReceiver`, `ChandraAlertReceiver`) for `app.vakyanaal.calendar`. It
then opens the app's More tab, taps **Add widget to home screen**, confirms
Pixel Launcher's pin sheet, and fails the job unless `dumpsys appwidget`
lists `CalendarWidgetProvider` and the home-screen UI (`home_ui.xml`)
contains the widget's live text; `widget-home.png` is the actual home screen
captured after pinning.

## Local commands

```bash
export ANDROID_HOME=/home/ubuntu/android-sdk
cd /home/ubuntu/projects/vakya-naal
flutter pub get
flutter analyze
flutter test test/ --reporter expanded
flutter build apk --debug
flutter build apk --release
```

## Unit / controller / widget tests (`test/`)

| File | Count | Covers |
| --- | --- | --- |
| `engine_test.dart` | 38 | Vakyakarana book worked examples (Sun, Moon, Rahu, Ketu, Mars, Venus, precession, Rasimanas, Lagna Ex. 23/24); 13 panchanga cases against PyJHora `vakya_panchanga` (1900–2149: tithi, nakshatra, yoga, karana, nine grahas, Lagna, Vakya sunrise/sunset); 3 birth charts (Rasi, Navamsa, Moon nakshatra/pada, Vimshottari dasha, BAV/SAV); tithi spans, sunrise/sunset ranges, retrograde, next Saturn transit, Moon-sign windows, navamsa rule, 120 Vakya-year cycle, gochara scores, Sade Sati |
| `core_test.dart` | 32 | Vakya 27 Dec 2026 panchangam (Krsna Chaturthi, Ayilyam, Vishkambha, Bava/Balava, 06:35 / 17:58, Margazhi 12), week strip tithis 4–10, December 2026 Vakya marks (Ekadasi 4/20, Pradosham 6/21, Amavasya 8 and 9, Purnima 24, Thiruvonam 13–14, Kiruthigai 22), Vakya Pongal 15 Jan 2027 / Maatu Pongal 16 Jan, Pradosham basis, kalam octants, Abhijit (noon ± day/30), Brahma muhurta (last two of 15 night muhurtas), Gowri, good windows, no Abhijit on Wednesdays, Tamil solar calendar (Nadu sunset rule for Vakya sankranti + 1,095-day sequential numbering), dasha, Chandra alerts, shraddha, star birthday, guidance, gochara scoring, Kuja dosha/navamsa, observance JSON, date/time parsing, next observance, IST day start |
| `controller_test.dart` | 9 | Fresh load (default basis **sunrise**, Dindigul, 6,540 places with states), stored prefs round trip, theme/basis/location persistence, birth save + notification permission, observance CRUD + wallpaper calls + image pick, shraddha record CRUD, wipe, navigation/overlay/calendar helpers, moon phase extremes |
| `app_test.dart` | 8 | 360×760 dp widget tests: Today hero (Chaturthi, சதுர்த்தி, At sunrise, 6:35 AM / 5:58 PM, Bava), basis toggle to sunset (Balava), theme cycle, panchangam sheet (sunrise/sunset readings), week strip, location search; Today after birth details; Calendar month grid/selection/day sheet/January 2027 Pongal; Jathagam birth flow + Chart/Dasha/Transits/Gochara/Ashtakavarga; Gochara screen arrows & expansion; More (Muhurta, Shraddham add/year/edit/remove, About, wipe); Vratham add/picker/apply/restore/rename/remove; dark mode across tabs. Every step asserts no render exception |
| `tamil_test.dart` | 7 | Tamil core localization (names, dates, tithi/yoga/karana, gochara, Sade Sati, shraddha, alerts, persisted language, wipe keeps language), every main tab/sub-tab and dialogs/pickers rendered in Tamil without overflow, English↔Tamil switch from More. |
| `features_test.dart` | 14 | Porutham engine and rules, muhurta finder, 45-day alert/widget plan, 108 Namakaranam syllables, new Vakya festival marks, controller alert/backup persistence, UI for porutham/muhurta finder/filters/share sheets/+ Vratham/alerts/elder mode/Today date picker |

## Emulator flow (`integration_test/app_flows_test.dart`)

Boots the app with in-memory prefs, the real `NativeDinamPlatform`
(`app.vakyanaal/native` MethodChannel) and a fixed clock (27 Dec 2026, 10:00
IST). Each checkpoint renders the widget tree to a PNG with a
`RepaintBoundary`, writes it to `files/e2e_shots/<name>.png`, logs `SHOT:<name>`
through `app.vakyanaal/e2e` (tag `VKNAAL`) and holds ~1.7 s.
`scripts/capture_screenshots.sh` pulls each PNG with `adb exec-out run-as`
and falls back to a raw `screencap`.

Checkpoints (same journey as the widget tests):

`00_splash` (startup frame) · `01_home_today` · `02_home_bottom` ·
`03_home_dark` · `04_panchangam_sheet` · `05_home_sunset_basis` ·
`06_location_dialog` · `07_calendar` · `08_calendar_january` ·
`09_calendar_day` · `10_day_panchangam` · `11_jathagam_empty` ·
`12_birth_dialog` · `13_jathagam_chart` · `14_jathagam_grahas` ·
`15_jathagam_navamsa` · `16_jathagam_dasha` ·
`17_jathagam_dasha_expanded` · `18_jathagam_transits` · `19_gochara` ·
`20_gochara_tomorrow` · `21_gochara_rasi_detail` ·
`22_jathagam_ashtakavarga` · `23_jathagam_bav_sani` · `24_more` ·
`25_muhurta` · `26_shraddham_empty` · `27_add_record` ·
`28_shraddham_record` · `29_shraddha_year` · `30_shraddha_result` ·
`31_about` · `32_clear_confirm` · `33_home_after_wipe` ·
`34_vratham_empty` · `35_tithi_picker` · `36_add_observance` ·
`37_vratham_item` · `38_wallpaper_applied` · `39_wallpaper_restored` ·
`40_rename_dialog`.

## Not covered by automation

- Picking a wallpaper through the system photo picker (apply/restore are
  covered with a real image file written to the app's files dir).
- Actual 00:10 / 08:00 alarm firings on a physical phone; alarms are asserted
  in `dumpsys alarm` and the Kotlin path shares the Dart-verified Vakya
  formulas and event tables.
- No physical phone was used; verification is emulator-only.
