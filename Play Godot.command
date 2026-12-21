#!/bin/zsh
set -eu
cd "${0:A:h}"
engine="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then
    engine="$(command -v godot)" || { echo "Install Godot 4.8 or set GODOT to its executable."; exit 1; }
fi
"$engine" --headless --import
exec "$engine" "$@"
