#!/usr/bin/env bash
# Generates the ios/ and android/ platform folders with `flutter create`
# in a temporary directory and copies ONLY those two folders into the
# project. It never overwrites lib/, pubspec.yaml, assets/ or test/.
#
# Why: the platform folders were not generated on the authoring machine
# (no local Flutter), so CI generates them reproducibly from the pinned
# Flutter version. Once they are generated locally and reviewed, commit
# ios/ and android/, remove them from .gitignore, and drop this step.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -d ios ] && [ -d android ]; then
  echo "ios/ and android/ already exist; nothing to generate."
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

flutter create \
  --platforms=ios,android \
  --org com.discoverislam \
  --project-name discover_islam \
  "$TMP_DIR/app"

cp -R "$TMP_DIR/app/ios" ./ios
cp -R "$TMP_DIR/app/android" ./android

# Set the Arabic display name on both platforms.
python3 - <<'PY'
import pathlib
import plistlib
import re

plist_path = pathlib.Path("ios/Runner/Info.plist")
with plist_path.open("rb") as f:
    plist = plistlib.load(f)
plist["CFBundleDisplayName"] = "اكتشف الإسلام"
plist["CFBundleName"] = "اكتشف الإسلام"
with plist_path.open("wb") as f:
    plistlib.dump(plist, f)

manifest = pathlib.Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text(encoding="utf-8")
text = re.sub(r'android:label="[^"]*"', 'android:label="اكتشف الإسلام"', text, count=1)
manifest.write_text(text, encoding="utf-8")
print("Display name set to اكتشف الإسلام on iOS and Android.")

# Pin a safe iOS deployment target for current plugins (audioplayers).
podfile = pathlib.Path("ios/Podfile")
if podfile.exists():
    text = podfile.read_text(encoding="utf-8")
    text = re.sub(
        r"^#?\s*platform :ios,.*$",
        "platform :ios, '13.0'",
        text,
        count=1,
        flags=re.MULTILINE,
    )
    podfile.write_text(text, encoding="utf-8")

pbxproj = pathlib.Path("ios/Runner.xcodeproj/project.pbxproj")
if pbxproj.exists():
    text = pbxproj.read_text(encoding="utf-8")
    text = re.sub(
        r"IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;",
        "IPHONEOS_DEPLOYMENT_TARGET = 13.0;",
        text,
    )
    pbxproj.write_text(text, encoding="utf-8")
print("iOS deployment target pinned to 13.0.")
PY

echo "Generated ios/ and android/."
