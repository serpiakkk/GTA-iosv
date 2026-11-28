#!/bin/bash
# Build the VANTA unsigned IPA from your own game files and your own server.
# Usage: ./build_ipa.sh https://your-server [--paid]
set -euo pipefail
SERVER="${1:?Usage: ./build_ipa.sh https://your-server [--paid]}"
ENTITLEMENTS=App/Free.entitlements
[ "${2:-}" = "--paid" ] && ENTITLEMENTS=App/Full.entitlements
cd "$(dirname "$0")/app"
JOBS="${JOBS:-$(sysctl -n hw.ncpu)}"
PY="${PYTHON:-/usr/bin/python3}"

"$PY" Scripts/fetch_game_files.py --server "$SERVER" --out Build/Inputs/mirror
"$PY" Scripts/prepare.py --mirror Build/Inputs/mirror
/usr/libexec/PlistBuddy -c "Set :PGDefaultAssetServer $SERVER" App/Info.plist

xcodebuild -project PlayGTA5Native.xcodeproj -scheme PlayGTA5Native \
  -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath Build/Release -jobs "$JOBS" \
  GCC_OPTIMIZATION_LEVEL=2 SWIFT_OPTIMIZATION_LEVEL=-O DEBUG_INFORMATION_FORMAT=dwarf \
  CODE_SIGNING_ALLOWED=NO CODE_SIGN_ENTITLEMENTS="$ENTITLEMENTS" build > Build/xcodebuild.log 2>&1 || {
  grep -E 'error:' Build/xcodebuild.log | head -20
  echo "Build failed; the full log is app/Build/xcodebuild.log"; exit 1; }
grep -E 'BUILD SUCCEEDED' Build/xcodebuild.log

APP=Build/Release/Build/Products/Release-iphoneos/PlayGTA5Native.app
codesign --force --sign - --entitlements "$ENTITLEMENTS" --generate-entitlement-der "$APP"
STAGE=Build/IPA
mkdir -p "$STAGE/Payload"
ditto "$APP" "$STAGE/Payload/PlayGTA5Native.app"
(cd "$STAGE" && zip -qry ../../../VANTA.ipa Payload)
echo "Done: $(cd .. && pwd)/VANTA.ipa"
