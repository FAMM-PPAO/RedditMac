#!/usr/bin/env bash
# Builds RedditMac and packages it as build/RedditMac-<version>.dmg,
# with an Applications shortcut so people can drag the app across.
set -euo pipefail

cd "$(dirname "$0")/.."
APP_NAME="RedditMac"
VERSION="$(sed -n 's/^VERSION="\(.*\)"$/\1/p' scripts/bundle.sh)"
DMG="build/${APP_NAME}-${VERSION}.dmg"
STAGING="build/dmg-staging"

bash scripts/bundle.sh

rm -rf "$STAGING" "$DMG"
mkdir -p "$STAGING"
cp -R "build/${APP_NAME}.app" "$STAGING/"
ln -s /Applications "$STAGING/Applications"

hdiutil create -volname "$APP_NAME" -srcfolder "$STAGING" -ov -format UDZO "$DMG"
rm -rf "$STAGING"
hdiutil verify "$DMG"

echo "Built $DMG"
shasum -a 256 "$DMG"
