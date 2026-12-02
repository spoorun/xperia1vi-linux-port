#!/bin/bash
# port-add.sh - appends the status entry for the headphones and headset
# rundown of 23 November 2026 to docs/status.md in the port repository and
# stages it. It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 23 November 2026.
set -eu
SRC=/home/storm/Downloads/pdx245-rundown2
PORT=/home/storm/xperia/port
[ -f "$PORT/docs/status.md" ] || { echo "Stop: $PORT/docs/status.md not found. Nothing changed."; exit 1; }
mkdir -p "$PORT/scripts"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-rundown2.sh"
if ! grep -q 'about 22:20: rundown of headphones and headset against Sony' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add docs scripts
echo "Staged, $(git -C "$PORT" diff --cached --name-only | wc -l) files (expected 2):"
git -C "$PORT" diff --cached --name-status
