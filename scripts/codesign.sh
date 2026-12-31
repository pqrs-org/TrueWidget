#!/bin/bash

set -u # forbid undefined variables
set -e # forbid command failure

readonly PATH=/bin:/sbin:/usr/bin:/usr/sbin
export PATH

CODE_SIGN_IDENTITY=$(bash "$(dirname "$0")/get-codesign-identity.sh")
readonly CODE_SIGN_IDENTITY

if [[ -z $CODE_SIGN_IDENTITY ]]; then
    echo "Skip codesign"
    exit 0
fi

target_path="$1"
if [[ -n "${2:-}" ]]; then
    set -- --entitlements "$2"
else
    set --
fi

exec codesign --force --options runtime --timestamp --sign "$CODE_SIGN_IDENTITY" "$@" "$target_path"
