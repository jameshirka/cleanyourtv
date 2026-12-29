#!/usr/bin/env bash
# Build the launcher, install it, push the theme (dock, hidden apps, Live TV, remote buttons) and turn on the
# remote-key helper. Does NOT disable any package; that was done by the lists in work/.
# Usage: TV_HOST=<tv ip> mytv/build-and-install.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${TV_HOST:?set TV_HOST to the TV IP}"
export JAVA_HOME="${JAVA_HOME:-$HOME/.cache/jdk17/jdk-17.0.21.1+2/Contents/Home}"   # needs JDK 17 with jlink
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export PATH="$JAVA_HOME/bin:$PATH"
(cd launcher && [ -f local.properties ] || echo "sdk.dir=$ANDROID_HOME" > launcher/local.properties
 cd launcher && ./gradlew assembleRelease -q --console=plain --no-daemon)
APK=launcher/app/build/outputs/apk/release/app-release.apk
PY=tools/venv/bin/python
# adb install works on this Android 12 set. On Android 14 it can hang on an on-screen prompt: push the APK
# with tools/b64push.py and run pm install -r from the shell instead.
adb connect "$TV_HOST:5555" >/dev/null
adb -s "$TV_HOST:5555" install -r "$APK"
$PY tools/tv.py 'cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity'
tools/theme.sh mytv/theme
# Remote-key helper (Settings, Bravia Core and Crunchyroll buttons). Keeps QuickBars in the list.
$PY tools/tv.py 's=$(settings get secure enabled_accessibility_services); case ":$s:" in *com.gathin.tvhome/.HomeKeyService*) ;; *) settings put secure enabled_accessibility_services "$s:com.gathin.tvhome/.HomeKeyService";; esac; settings put secure accessibility_enabled 1'
$PY tools/tv.py 'dumpsys activity activities | grep mFocusedApp'
