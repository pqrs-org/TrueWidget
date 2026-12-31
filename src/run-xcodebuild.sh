#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")"
project=TrueWidget.xcodeproj
identity=$(bash ../scripts/get-codesign-identity.sh)

if [[ -n "$identity" ]]; then
    # Keep the project beside the original so relative source paths still work.
    work=$(mktemp -d "$PWD/.TrueWidget-distribution.XXXXXX")
    trap 'rm -rf "$work"' EXIT
    mv "$work" "$work.xcodeproj"
    work="$work.xcodeproj"
    cp "$project/project.xcproj" "$work/"
    project="$work"

    xcrun xcodeproj pkg link Sparkle --package Sparkle --target TrueWidget --project "$project"
    xcrun xcodeproj setting set CODE_SIGN_ENTITLEMENTS TrueWidget/TrueWidget.entitlements \
        --target TrueWidget --project "$project"
    xcrun xcodeproj setting set SWIFT_ACTIVE_COMPILATION_CONDITIONS "USE_SPARKLE DEBUG" \
        --config Debug --target TrueWidget --project "$project"
    xcrun xcodeproj setting set SWIFT_ACTIVE_COMPILATION_CONDITIONS USE_SPARKLE \
        --config Release --target TrueWidget --project "$project"
fi

xcodebuild -project "$project" -configuration Release -alltargets SYMROOT="$PWD/build" "$@"
