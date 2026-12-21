#!/bin/zsh
# Double-click on macOS. Pass --test to play through the stock campaign in both packs.
set -euo pipefail
cd "${0:A:h}"
root="$PWD"
dist="${WDE_DIST:-$root/../dist}"
dist="${dist:a}"
engine="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then
    engine="$(command -v godot)" || { echo "Install Godot 4.8 or set GODOT to its executable." >&2; exit 1; }
fi
engine="${engine:a}"
if (( $# > 1 )) || [[ -n "${1:-}" && "$1" != --test ]]; then
    echo "Usage: ./Build\\ Releases.command [--test]" >&2
    exit 2
fi

# Signing in a local temp folder avoids Finder metadata from cloud-backed folders.
stage="$(mktemp -d "${TMPDIR:-/tmp}/dawn-releases.XXXXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
exe="$stage/WhereDawnEchoes.exe"
app="$stage/WhereDawnEchoes.app"
win_out="$dist/windows/${exe:t}"
mac_out="$dist/macos/${app:t}"

run_check() {
    local label="$1"
    shift
    echo "$label"
    if ! "$@" > "$stage/run.log" 2>&1 || grep -Eq '^(SCRIPT ERROR|ERROR):' "$stage/run.log"; then
        cat "$stage/run.log" >&2
        return 1
    fi
    grep 'WARNING:' "$stage/run.log" >&2 || true
}
run_check "Importing Godot resources" "$engine" --headless --import
run_check "Building Windows x64" "$engine" --headless --export-release "Windows Desktop" "$exe"
run_check "Building macOS Universal" "$engine" --headless --export-release macOS "$app"

# Check both self-contained distributions outside the source project.
cd "$stage"
file "$exe" | grep -q 'PE32+ executable.*x86-64'
[[ "$(tail -c 4 "$exe")" == GDPC ]] || { echo "Missing embedded Windows game data." >&2; exit 1; }
codesign --verify --strict --deep "$app"
binary="$app/Contents/MacOS/Where Dawn Echoes"
archs="$(lipo -archs "$binary")"
[[ "$archs" == *arm64* && "$archs" == *x86_64* ]] || { echo "Missing Mac architecture." >&2; exit 1; }
run_check "Checking Mac launch" "$binary" --headless --quit-after 8
if [[ "${1:-}" == --test ]]; then
    for pack in "$exe" "$app/Contents/Resources/Where Dawn Echoes.pck"; do
        run_check "Testing ${pack:t}" "$engine" --headless --main-pack "$pack" \
            --script "$root/godot/test_campaign.gd" --quit-after 120
        grep '^PASS' "$stage/run.log" || { cat "$stage/run.log" >&2; exit 1; }
    done
fi

# Replace only this game's two outputs after all selected checks pass.
mkdir -p "${win_out:h}" "${mac_out:h}"
if [[ -e "$mac_out" ]]; then
    [[ ! -L "$mac_out" && "$(plutil -extract CFBundleIdentifier raw "$mac_out/Contents/Info.plist")" == com.satxsam.wheredawnechoes ]] || {
        echo "Unexpected existing app at $mac_out. Leaving it untouched." >&2
        exit 1
    }
    mv "$mac_out" "$stage/old.app"
fi
if ! mv "$app" "$mac_out"; then
    if [[ -d "$stage/old.app" ]]; then mv "$stage/old.app" "$mac_out"; fi
    exit 1
fi
mv -f "$exe" "$win_out"
du -sh "$win_out" "$mac_out"
