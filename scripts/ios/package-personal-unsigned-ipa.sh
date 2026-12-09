#!/usr/bin/env bash
# Build an unsigned device IPA for SideStore / AltStore re-signing (Personal Team path).
#
# CI and a local Mac use the same flow: Capacitor iOS App only (no Watch / Widgets /
# AnimationPacksDownloader), CODE_SIGNING_ALLOWED=NO, no Apple ID on the builder.
# SideStore (or AltStore) re-signs on the phone with the owner's free Apple ID.
#
# Usage (from repo root):
#   scripts/ios/package-personal-unsigned-ipa.sh [--skip-web]
#
#   --skip-web   skip `npm run build:mobile` (frontend already built + cap sync done)
#
# Output (gitignored):
#   dist/ios-personal/openGym-personal-unsigned.ipa
#   dist/ios-personal/App.app   (copy of the archived app, for inspection)
#
# Bundle ID stays com.zhangjiahao.opengym (see frontend/ios/PERSONAL_SIGNING.md).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
FRONTEND="$ROOT/frontend"
IOS_APP="$FRONTEND/ios/App"
OUT_DIR="$ROOT/dist/ios-personal"
IPA_NAME=openGym-personal-unsigned.ipa
SKIP_WEB=0

for arg in "$@"; do
  case "$arg" in
    --skip-web) SKIP_WEB=1 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "unknown arg: $arg" >&2; exit 2 ;;
  esac
done

cd "$FRONTEND"

if [ "$SKIP_WEB" = 0 ]; then
  echo "==> Phone web build + cap sync (pod install retried)"
  for i in 1 2 3; do
    npm run build:mobile && break
    [ "$i" = 3 ] && exit 1
    echo "build:mobile failed, retry $i" >&2
    sleep 30
  done
fi

# cap sync rewrites capacitor_pods from package.json (re-adds ML Kit). This personal
# branch pins KeychainSwift from Vendor/ and omits GoogleMLKit so CocoaPods does not
# need the flaky CDN; camera QR still uses the web jsqr path.
echo "==> Personal Podfile: Vendor KeychainSwift, no CapacitorMlkitBarcodeScanning"
PODFILE="$IOS_APP/Podfile"
python3 - "$PODFILE" <<'PY'
import pathlib, re, sys
path = pathlib.Path(sys.argv[1])
text = path.read_text()
text = re.sub(
    r"\n\s*pod 'CapacitorMlkitBarcodeScanning'[^\n]*\n",
    "\n",
    text,
)
needle = "target 'App' do\n  capacitor_pods"
keychain = (
    "target 'App' do\n  capacitor_pods\n"
    "  # Personal Team / SideStore: avoid CocoaPods CDN for KeychainSwift\n"
    "  pod 'KeychainSwift', :path => 'Vendor/KeychainSwift'"
)
if "Vendor/KeychainSwift" not in text:
    if needle not in text:
        sys.exit("Podfile missing expected App target block")
    text = text.replace(needle, keychain, 1)
path.write_text(text)
print("Podfile patched")
PY

echo "==> pod install"
(cd "$IOS_APP" && pod install --verbose 2>&1 | tail -40)

echo "==> Unsigned device archive (no Apple ID; SideStore will re-sign)"
# Do not invent a Development Team or pretend to use the owner's free Personal Team.
# Archive with signing disabled; the Payload zip is what SideStore expects.
mkdir -p "$IOS_APP/build"
rm -rf "$IOS_APP/build/App.xcarchive" "$IOS_APP/build/Payload" "$IOS_APP/build/$IPA_NAME"
set -o pipefail
(
  cd "$IOS_APP"
  xcodebuild -workspace App.xcworkspace -scheme App -configuration Release \
    -destination 'generic/platform=iOS' -archivePath build/App.xcarchive \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
    DEVELOPMENT_TEAM="" PROVISIONING_PROFILE_SPECIFIER="" \
    archive 2>&1 | tee build/archive-personal.log | grep -E "error:|warning: .*(App/|Swift)|BUILD|ARCHIVE" || true
)

APP="$IOS_APP/build/App.xcarchive/Products/Applications/App.app"
test -d "$APP" || {
  echo "archive did not produce App.app; see $IOS_APP/build/archive-personal.log" >&2
  exit 1
}

BID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist" 2>/dev/null || true)
echo "archived CFBundleIdentifier=$BID"
if [ -n "$BID" ] && [ "$BID" != "com.zhangjiahao.opengym" ]; then
  echo "unexpected bundle id (want com.zhangjiahao.opengym)" >&2
  exit 1
fi

# Keep repo 180 px exercise-media inside the IPA (SideStore install is offline-capable).
# Unlike scripts/ios/finish-ipa.sh / upstream CI App Store unsigned zip, do not strip media.
echo "==> Package Payload IPA"
rm -rf "$IOS_APP/build/Payload"
mkdir -p "$IOS_APP/build/Payload"
cp -R "$APP" "$IOS_APP/build/Payload/App.app"
(
  cd "$IOS_APP/build"
  echo "${GITHUB_SHA:-$(git -C "$ROOT" rev-parse HEAD)}" > ci-commit.txt
  rm -f "$IPA_NAME"
  zip -qry "$IPA_NAME" Payload ci-commit.txt
  ls -la "$IPA_NAME"
)

mkdir -p "$OUT_DIR"
rm -rf "$OUT_DIR/App.app"
cp -R "$APP" "$OUT_DIR/App.app"
cp "$IOS_APP/build/$IPA_NAME" "$OUT_DIR/$IPA_NAME"
ls -la "$OUT_DIR/$IPA_NAME"
echo "Wrote $OUT_DIR/$IPA_NAME (unsigned; import into SideStore)"
