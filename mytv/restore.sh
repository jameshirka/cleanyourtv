#!/usr/bin/env bash
# Undo everything done to the Sony BRAVIA 4K VH22: remote helper off, theme removed, stock Google TV home back,
# every disabled package re-enabled (packages already disabled at the factory stay disabled).
# Usage: TV_HOST=<tv ip> mytv/restore.sh      (needs the TV's ADB on; see README, "Reconnecting")
set -euo pipefail
cd "$(dirname "$0")/.."
: "${TV_HOST:?set TV_HOST to the TV IP}"
PY=tools/venv/bin/python
# 1. Remote helper off, accessibility list back to what it was (QuickBars only).
ORIG="$(cat backup/a11y-before-helper.txt 2>/dev/null || echo null)"
$PY tools/tv.py "settings put secure enabled_accessibility_services '$ORIG'"
# 2. Theme off.
tools/theme.sh --reset || true
# If the recovery records from tools/disable.sh are not on this computer (a fresh clone), re-enable by package name (the records are keyed to work/ list paths).
if [ ! -f work/b4-stock-launcher.txt ] || [ ! -d "$HOME/.cleanyourtv" ]; then
  echo "No recovery records here: re-enabling every package in mytv/lists with pm enable."
  for list in mytv/lists/b4-stock-launcher.txt mytv/lists/b[1235]-*.txt; do
    grep -vE '^\s*(#|$)' "$list" | sed 's/[[:space:]]*#.*//' | while read -r pkg; do
      $PY tools/tv.py "pm enable $pkg"
    done
  done
  $PY tools/tv.py 'cmd package set-home-activity --user 0 com.google.android.apps.tv.launcherx/com.google.android.apps.tv.launcherx.home.HomeActivity' || true
  exit 0
fi
# 3. Stock launcher and setup wizard first, so Home is never left with nothing.
tools/restore.sh work/b4-stock-launcher.txt com.google.android.apps.tv.launcherx
# 4. The rest.
for list in work/b1-telemetry.txt work/b2-ads-demo.txt work/b3-apps.txt work/b5-extras.txt; do
  tools/restore.sh "$list"
done
echo "Done. Optionally remove the new launcher: tools/tv.py 'pm uninstall --user 0 com.gathin.tvhome'"
