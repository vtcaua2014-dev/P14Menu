#!/bin/bash
set -euo pipefail
device=$(xcrun simctl list -j devices available | python3 -c '
import json,sys
devices=json.load(sys.stdin)["devices"]
print(next(d["udid"] for runtime in reversed(sorted(devices)) if ".iOS-" in runtime for d in devices[runtime] if d["name"].startswith("iPhone")))')
xcrun simctl boot "$device" || xcrun simctl list devices booted | grep -F "$device"
bash scripts/build.sh iphonesimulator
app=build/Smoke.app
mkdir -p "$app/Frameworks"
cp build/iphonesimulator/P14Menu.dylib "$app/Frameworks/"
python3 - <<'PY'
import plistlib
with open("build/Smoke.app/Info.plist","wb") as f:
    plistlib.dump(dict(CFBundleExecutable="Smoke",CFBundleIdentifier="studio.vt14.smoke",CFBundleName="Smoke",
        CFBundlePackageType="APPL",CFBundleVersion="1",CFBundleShortVersionString="1.0",
        CFBundleSupportedPlatforms=["iPhoneSimulator"],MinimumOSVersion="15.0",LSRequiresIPhoneOS=True,
        UIDeviceFamily=[1,2],UILaunchScreen={},UIApplicationSceneManifest=dict(UIApplicationSupportsMultipleScenes=False,UISceneConfigurations={})),f)
PY
xcrun --sdk iphonesimulator clang -target "$(uname -m)-apple-ios15.0-simulator" \
  -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" -fobjc-arc \
  -framework Foundation -framework UIKit Tests/Smoke.m -o "$app/Smoke"
codesign -s - -f "$app"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$app"
xcrun simctl launch "$device" studio.vt14.smoke
container=$(xcrun simctl get_app_container "$device" studio.vt14.smoke data)
for i in {1..45}; do
  if [[ -f "$container/Documents/result.txt" ]]; then
    cat "$container/Documents/result.txt"
    grep -qx PASS "$container/Documents/result.txt"
    exit $?
  fi
  sleep 1
done
xcrun simctl spawn "$device" log show --last 2m --predicate 'process == "Smoke"' | tail -100
exit 1
