#!/bin/sh
# Builds build/Clot.app and build/Clot-VERSION.dmg, for Apple silicon and Intel.
#
# Without settings the app is signed for local use, and macOS warns people who download it. With an
# Apple Developer ID, set these and the warning goes away:
#   CLOT_SIGN_ID          "Developer ID Application: NAME (TEAM)"
#   CLOT_NOTARY_PROFILE   a profile saved with `xcrun notarytool store-credentials`
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
SIGN=${CLOT_SIGN_ID:--}
APP=build/Clot.app
DMG=build/Clot-$VERSION.dmg

rm -rf "$APP" "$DMG" build/dmg
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/dmg

# generic: runs on any Mac with that kind of processor, not only this model.
one() { BLOOD_CPU=generic blood build --release --target "$1-apple-darwin" -o "build/clot-$1" </dev/null; }
one aarch64 & arm=$!
one x86_64 & intel=$!
wait $arm
wait $intel
lipo -create -output "$APP/Contents/MacOS/clot" build/clot-aarch64 build/clot-x86_64
rm -f build/clot-aarch64 build/clot-x86_64

cp app/Info.plist "$APP/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$VERSION" "$APP/Contents/Info.plist"
cp app/Clot.icns "$APP/Contents/Resources/"
cp -R app/licenses "$APP/Contents/Resources/licenses"
cp LICENSE "$APP/Contents/Resources/licenses/Clot-LICENSE.txt"

if [ "$SIGN" = - ]; then
    codesign --force --sign - "$APP"
else
    codesign --force --options runtime --timestamp --sign "$SIGN" "$APP"
fi
codesign --verify --strict "$APP"

cp -R "$APP" build/dmg/
ln -s /Applications build/dmg/Applications
hdiutil create -quiet -volname Clot -srcfolder build/dmg -format UDZO -ov "$DMG"
rm -rf build/dmg

if [ "$SIGN" != - ]; then codesign --force --timestamp --sign "$SIGN" "$DMG"; fi
if [ -n "${CLOT_NOTARY_PROFILE:-}" ]; then
    xcrun notarytool submit "$DMG" --keychain-profile "$CLOT_NOTARY_PROFILE" --wait
    xcrun stapler staple "$DMG"
fi
shasum -a 256 "$DMG"
