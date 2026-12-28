#!/usr/bin/env bash
# Emulator end-to-end driver, run by .github/workflows/android-e2e.yml inside
# reactivecircus/android-emulator-runner. It lives in a repo script because
# the action executes the `script:` input line by line, which cannot hold
# shell loops; here we get real bash control flow.
#
#   1. prepare the freshly booted emulator (hide/dismiss ANR dialogs, keep
#      the screen on and unlocked, wait for the launcher to settle)
#   2. run the integration flow up to 3 times (the live binding occasionally
#      hangs at "0 tests passed" right after boot; a retry is clean)
#   3. reinstall the built debug APK, launch it normally, and check the app
#      starts, writes its native state snapshot and has both daily alarms
set +e

mkdir -p artifacts/screenshots
: > artifacts/integration-test.txt

# ---------------------------------------------------------------- bootstrap
# A freshly booted emulator sometimes shows a launcher ANR dialog over
# everything while the launcher is still settling.
adb shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adb shell settings put secure anr_show_background 0 >/dev/null 2>&1
adb shell svc power stayon true >/dev/null 2>&1
adb shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
adb shell wm dismiss-keyguard >/dev/null 2>&1
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null 2>&1
adb shell input keyevent KEYCODE_BACK >/dev/null 2>&1
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1
sleep 12
adb shell input keyevent KEYCODE_BACK >/dev/null 2>&1
adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1
adb exec-out screencap -p > artifacts/pre-test-screen.png

# ------------------------------------------------------------ test attempts
code=1
for attempt in 1 2 3; do
  echo "=== attempt $attempt start $(date -u +%H:%M:%S) ===" | tee -a artifacts/integration-test.txt
  rm -rf artifacts/screenshots
  mkdir -p artifacts/screenshots
  rm -f artifacts/.test-done
  adb shell am force-stop app.vakyanaal.calendar >/dev/null 2>&1
  adb shell input keyevent KEYCODE_BACK >/dev/null 2>&1
  adb shell input keyevent KEYCODE_HOME >/dev/null 2>&1
  adb logcat -c >/dev/null 2>&1

  bash scripts/capture_screenshots.sh 700 >> artifacts/screenshots.log 2>&1 &
  watcher=$!
  timeout -k 10 480 bash -c "flutter test integration_test/app_flows_test.dart -d emulator-5554 >> artifacts/integration-test.txt 2>&1"
  code=$?
  touch artifacts/.test-done
  wait "$watcher" 2>/dev/null
  n=$(ls artifacts/screenshots 2>/dev/null | wc -l)
  echo "=== attempt $attempt exit=$code screenshots=$n at $(date -u +%H:%M:%S) ===" | tee -a artifacts/integration-test.txt
  adb logcat -d > "artifacts/logcat-test-attempt$attempt.txt"
  if [ "$code" -eq 0 ] && [ "$n" -ge 62 ]; then
    echo "E2E_OK attempt=$attempt screenshots=$n" | tee -a artifacts/integration-test.txt
    break
  fi
  code=1
  sleep 5
done
adb logcat -d > artifacts/logcat-test.txt

# ------------------------------------------- normal launch + native checks
# flutter test uninstalls its copy on exit, so install the real app APK
# (saved by the workflow before the test build overwrote the build path),
# start it the way a user would, and inspect its files and alarms.
echo "--- launch the real debug APK normally (fresh install) ---" >> artifacts/integration-test.txt
APP_APK=artifacts/app-debug.apk
if [ ! -f "$APP_APK" ]; then
  APP_APK=build/app/outputs/flutter-apk/app-debug.apk
fi
adb install -r "$APP_APK" > artifacts/install.txt 2>&1
adb shell am start -n app.vakyanaal.calendar/.MainActivity >> artifacts/install.txt 2>&1
for _ in $(seq 1 60); do
  adb shell run-as app.vakyanaal.calendar ls files 2>/dev/null | grep -q vakyanaal_state.json && break
  sleep 2
done
sleep 3
adb exec-out screencap -p > artifacts/final-screen.png
adb logcat -d > artifacts/logcat.txt
adb shell dumpsys alarm > artifacts/alarms.txt 2>/dev/null
adb shell dumpsys wallpaper > artifacts/wallpaper.txt 2>/dev/null
adb shell run-as app.vakyanaal.calendar ls -la files > artifacts/app-files.txt 2>&1
adb shell run-as app.vakyanaal.calendar cat files/vakyanaal_state.json > artifacts/vakyanaal_state.json 2>&1
adb shell dumpsys package app.vakyanaal.calendar > artifacts/package.txt 2>&1

# ---------------------- home-screen widget through the real user path
# Open the app (same install the user gets), tap 'Add widget to home screen'
# in More, confirm the launcher dialog, then prove the widget's live text is
# on the home screen (uiautomator) and that the provider is bound (dumpsys).
echo "--- add the home-screen widget ---" >> artifacts/integration-test.txt
adb shell am start -n app.vakyanaal.calendar/.MainActivity >> artifacts/install.txt 2>&1
sleep 2
APP_PKG=app.vakyanaal.calendar python3 scripts/ui_widget_e2e.py >> artifacts/integration-test.txt 2>&1
widget_code=$?
adb exec-out screencap -p > artifacts/widget-home.png
adb shell uiautomator dump /sdcard/home.xml >/dev/null 2>&1
adb shell cat /sdcard/home.xml > artifacts/home_ui.xml 2>&1
adb shell dumpsys appwidget > artifacts/appwidget.txt 2>&1
if [ "$widget_code" -ne 0 ] || ! grep -q "CalendarWidgetProvider" artifacts/appwidget.txt || ! grep -q "Rahu kalam" artifacts/home_ui.xml; then
  echo "home-screen widget check failed (code=$widget_code)" | tee -a artifacts/integration-test.txt
  code=1
else
  echo "WIDGET_OK: widget bound in appwidget service and rendering on the home screen" | tee -a artifacts/integration-test.txt
fi

{
  echo "--- alarms for Vakya Naal ---"
  grep -E "app.vakyanaal.calendar|DailyReceiver|ChandraAlertReceiver" artifacts/alarms.txt 2>/dev/null
  echo "--- app files ---"
  cat artifacts/app-files.txt
  echo "--- screenshots ---"
  ls artifacts/screenshots
} > artifacts/checks.txt

if ! grep -q "CalendarWidgetProvider" artifacts/package.txt || ! grep -q "androidx.core.content.FileProvider" artifacts/package.txt; then
  echo "widget provider or FileProvider missing from package" | tee -a artifacts/integration-test.txt
  code=1
fi
if ! grep -q "DailyReceiver" artifacts/alarms.txt || ! grep -q "ChandraAlertReceiver" artifacts/alarms.txt; then
  echo "scheduled alarms missing (DailyReceiver / ChandraAlertReceiver)" | tee -a artifacts/integration-test.txt
  code=1
fi
if ! grep -q "vakyanaal_state.json" artifacts/app-files.txt; then
  echo "vakyanaal_state.json missing in app files" | tee -a artifacts/integration-test.txt
  code=1
fi
n=$(ls artifacts/screenshots 2>/dev/null | wc -l)
if [ "$n" -lt 62 ]; then
  echo "expected 64 screenshots, found $n" | tee -a artifacts/integration-test.txt
  code=1
fi
if grep -qE "FATAL EXCEPTION|Fatal signal|Process: app\.vakyanaal\.calendar.*died" artifacts/logcat-test-attempt*.txt artifacts/logcat.txt; then
  echo "app crash detected in logcat" | tee -a artifacts/integration-test.txt
  code=1
fi

tail -40 artifacts/integration-test.txt
exit "$code"
