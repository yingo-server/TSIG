#!/usr/bin/env bash
# Runs inside reactivecircus/android-emulator-runner on the host.
# NOTE: the action executes each line of its `script` input via `/usr/bin/sh -c`
# separately, so multi-line shell constructs and variables must live in a script
# file like this one, invoked as a single line: `bash tools/emulator_dump.sh`.
set -ux

export PATH="$PATH:/usr/local/lib/android/sdk/platform-tools:${ANDROID_HOME:-/nonexistent}/platform-tools:${ANDROID_SDK_ROOT:-/nonexistent}/platform-tools"

mkdir -p analysis/dexdump analysis/logcat

adb root || true
timeout 90 adb wait-for-device || true
adb shell settings put global verifier_verify_adb_installs 0 || true
adb shell settings put global package_verifier_enable 0 || true

echo "== installing $APK"
timeout 240 adb install -r -t "$APK" || true
adb shell "pm list packages | grep kvenjoy" || true

echo "== preparing frida-server"
adb push /tmp/frida-server-x86_64 /data/local/tmp/frida-server || true
adb shell chmod 755 /data/local/tmp/frida-server || true
adb shell "/data/local/tmp/frida-server -D" || adb shell "nohup /data/local/tmp/frida-server > /data/local/tmp/frida.log 2>&1 &" || true
sleep 8
adb shell "ps -A | grep -i frida" | tee analysis/dexdump/frida-ps.txt || true

echo "== launching app"
timeout 60 adb shell monkey -p com.kvenjoy.kdraw -c android.intent.category.LAUNCHER 1 || true
sleep 25
adb shell "dumpsys activity activities | grep -i kvenjoy | head -8" > analysis/dexdump/activity.txt || true
adb shell "logcat -d -t 300" > analysis/dexdump/logcat-launch.txt || true
adb shell pidof com.kvenjoy.kdraw | tee analysis/dexdump/pid.txt || true

PID="$(adb shell pidof com.kvenjoy.kdraw | tr -d '\r' | head -1)"
if [ -n "$PID" ]; then
  echo "== custom Frida memory scanner pid=$PID"
  timeout 200 python3 tools/frida_dex_dump.py "$PID" analysis/dexdump || true
  echo "== frida-dexdump attach pid=$PID"
  timeout 240 frida-dexdump -U -p "$PID" -o analysis/dexdump || true
else
  echo "== app not running, trying spawn"
fi

if ! ls analysis/dexdump/*.dex >/dev/null 2>&1; then
  echo "== frida-dexdump spawn"
  timeout 300 frida-dexdump -U -f com.kvenjoy.kdraw -o analysis/dexdump || true
fi

echo "== post-mortem dumps"
adb shell "run-as com.kvenjoy.kdraw ls -R /data/data/com.kvenjoy.kdraw 2>/dev/null" > analysis/dexdump/run-as-list.txt || true
adb shell "ls -l /data/app/*kvenjoy*/ 2>/dev/null" > analysis/dexdump/data-app-list.txt || true
adb shell "cat /data/local/tmp/frida.log" > analysis/logcat/frida.log 2>&1 || true
adb logcat -d > analysis/logcat/logcat.txt || true
ls -la analysis/dexdump analysis/logcat || true
