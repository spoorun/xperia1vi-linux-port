#!/bin/bash
# port-add.sh - copies the vibration try-out program into the port
# repository, adds the status entry, and stages them. It commits nothing
# and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-haptic1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/scripts"
cp "$SRC/scripts/pdx245-haptic-try.c" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-haptic1.sh"
if ! grep -q 'first results of sound profile 6' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
