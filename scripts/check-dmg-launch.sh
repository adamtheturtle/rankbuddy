#!/usr/bin/env bash
# Verify the actual disk image, including macOS entitlement enforcement at exec.
set -euo pipefail
dmg=${1:?supply the signed DMG}
codesign --verify --strict --verbose=2 "$dmg"
volume="$(mktemp -d)"
trap 'rmdir "$volume"' EXIT
hdiutil attach -readonly -nobrowse -mountpoint "$volume" "$dmg"
trap 'hdiutil detach "$volume" && { [[ ! -d "$volume" ]] || rmdir "$volume"; }' EXIT
apps=("$volume"/*.app)
[[ ${#apps[@]} == 1 && -d "${apps[0]}" ]] || exit 1
codesign --verify --deep --strict --verbose=2 "${apps[0]}"
swift "$(dirname "$0")/check-dmg-launch.swift" "${apps[0]}"
