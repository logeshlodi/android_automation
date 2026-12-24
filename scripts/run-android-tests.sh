#!/usr/bin/env bash
# Starts a local Appium server, waits until it is ready, runs a Cucumber profile, then stops the server.
# Used by CI inside the emulator step; works the same on a laptop with an emulator or phone connected.
#   scripts/run-android-tests.sh            -> default profile
#   scripts/run-android-tests.sh ci         -> any profile from cucumber.yml
set -euo pipefail

PROFILE="${1:-default}"
APPIUM_URL="${APPIUM_SERVER_URL:-http://127.0.0.1:4723}"
mkdir -p reports

npx appium --log-timestamp --log-no-colors >reports/appium.log 2>&1 &
APPIUM_PID=$!
trap 'kill "$APPIUM_PID" 2>/dev/null || true' EXIT

for _ in $(seq 1 60); do
  if curl -sf "$APPIUM_URL/status" >/dev/null; then break; fi
  sleep 1
done
curl -sf "$APPIUM_URL/status" >/dev/null || { echo "Appium did not start; see reports/appium.log"; exit 1; }

adb devices
bundle exec cucumber --profile "$PROFILE"
