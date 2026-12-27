#!/usr/bin/env bash
# Saves one emulator screenshot per 'SHOT:<name>' logcat line written by the
# integration test (tag VKNAAL, see MainActivity's app.vakyanaal/e2e channel).
# Run this in the background before `flutter test`, then `touch artifacts/.test-done`
# (or let the script stop on the 'DONE' marker) when the test ends.
#
#   bash scripts/capture_screenshots.sh [timeout-seconds]
set -u
out="artifacts/screenshots"
mkdir -p "$out"
done_file="artifacts/.test-done"
rm -f "$done_file"
timeout="${1:-1500}"
deadline=$(( $(date +%s) + timeout ))
seen=" "
while [ "$(date +%s)" -lt "$deadline" ]; do
  if [ -f "$done_file" ]; then break; fi
  # No -t here: it would cut the last N lines of the busy emulator log before
  # tag filtering; the VKNAAL tag keeps this to our own markers.
  # Markers come from the app.vakyanaal/e2e channel (logcat tag VKNAAL); stdout
  # markers in integration-test.txt are a redundant fallback.
  names=$({ adb logcat -d -s VKNAAL:I 2>/dev/null | grep -o 'SHOT:[A-Za-z0-9._-]*'; grep -o 'VKNAAL_SHOT:[A-Za-z0-9._-]*' artifacts/integration-test.txt 2>/dev/null | sed 's/^VKNAAL_//'; } | sed 's/^SHOT://' | awk '!s[$0]++')
  for n in $names; do
    case "$seen" in *" $n "*) continue ;; esac
    seen="$seen$n "
    png="$out/$n.png"
    rm -f "$png" "$png.tmp"
    # Prefer the PNG the integration test rendered in-app and wrote to
    # files/e2e_shots/<name>.png (pulled through run-as on a debug build);
    # it is guaranteed to show the app's real widget tree. Fall back to a raw
    # device screencap when the file is not there.
    ok=0
    for _ in 1 2 3 4; do
      adb exec-out run-as app.vakyanaal.calendar cat "files/e2e_shots/$n.png" > "$png.tmp" 2>/dev/null
      if [ -s "$png.tmp" ]; then
        mv "$png.tmp" "$png"
        ok=1
        break
      fi
      sleep 0.2
    done
    rm -f "$png.tmp"
    if [ "$ok" -eq 1 ]; then
      echo "$(date -u +%H:%M:%S) captured in-app screenshot $n"
    else
      adb exec-out screencap -p > "$png" 2>/dev/null || true
      echo "$(date -u +%H:%M:%S) captured device screencap $n"
    fi
  done
  if adb logcat -d -s VKNAAL:I 2>/dev/null | grep -q 'DONE'; then
    # Give the last captured screenshot a moment to flush, then stop.
    sleep 1
    break
  fi
  sleep 0.25
done
