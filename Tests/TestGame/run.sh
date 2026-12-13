#!/bin/bash
# Run from the repository root with an iOS simulator booted.
set -eu
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
xcodebuild -quiet -project BulbApp.xcodeproj -scheme BulbApp -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$build" ONLY_ACTIVE_ARCH=NO build
products="$build/Build/Products/Debug-iphonesimulator"
xcrun --sdk iphonesimulator swiftc -target "$(uname -m)-apple-ios26.0-simulator" -parse-as-library \
  -I "$products" -Xlinker -rpath -Xlinker "$products/BulbApp.app" \
  "$products/BulbApp.app/BulbApp.debug.dylib" "${1:-Tests/TestGame/Check.swift}" -o "$build/check"
xcrun simctl spawn booted "$build/check"
