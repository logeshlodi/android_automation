#!/usr/bin/env bash
# Downloads Appium's ApiDemos test app (used by features/learning/07) into features/support/apps/.
# Source: the npm package android-apidemos 5.0.0 (Apache-2.0), published by the Appium project.
# The APK's SHA-256 is checked, so a changed download never runs on your device.
set -euo pipefail

VERSION="5.0.0"
SHA256="5e59f42af4e89200fe33eb82a7c2a2a9224947a8aeb9af6e21b77d40827f7cbc"
DEST_DIR="$(cd "$(dirname "$0")/.." && pwd)/features/support/apps"
APK="$DEST_DIR/ApiDemos-debug.apk"

if [ -f "$APK" ] && echo "$SHA256  $APK" | sha256sum -c --status; then
  echo "ApiDemos $VERSION is already in $DEST_DIR"
  exit 0
fi

mkdir -p "$DEST_DIR"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://registry.npmjs.org/android-apidemos/-/android-apidemos-$VERSION.tgz" -o "$tmp/apidemos.tgz"
tar -xzf "$tmp/apidemos.tgz" -C "$tmp" package/apks/ApiDemos-debug.apk
echo "$SHA256  $tmp/package/apks/ApiDemos-debug.apk" | sha256sum -c -
mv "$tmp/package/apks/ApiDemos-debug.apk" "$APK"
echo "ApiDemos $VERSION saved to $APK"
