#!/bin/sh
# TEMPORARY, for developers: every iOS build gets the next build number, so
# the profile screen ("Build 27") shows which build is on the device.
#
# Runs from Xcode's "Thin Binary" build phase (ios/Runner.xcodeproj), after
# the app's Info.plist is written and before it is signed. It raises the
# counter in build_number.txt (shared with the Android build, see
# android/app/build.gradle.kts) and writes it into the built app's
# CFBundleVersion. The number after "+" in pubspec.yaml is the lowest it
# will use. To stop it, delete the line that calls this script there.
set -e

counter="${SRCROOT}/../build_number.txt"
plist="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"

current=$(tr -cd '0-9' < "$counter" 2>/dev/null || true)
[ -n "$current" ] || current=0
base=$(printf '%s' "${FLUTTER_BUILD_NUMBER:-0}" | tr -cd '0-9')
[ -n "$base" ] || base=0
[ "$base" -gt "$current" ] && current=$base
next=$((current + 1))
printf '%s\n' "$next" > "$counter"

if [ -f "$plist" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $next" "$plist"
  echo "Build number: $next"
else
  echo "warning: Info.plist not found at $plist; build number not set." >&2
fi
