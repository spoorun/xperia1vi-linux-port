#!/bin/bash
# port-add.sh - copies the start-of-recording test into the port
# repository, adds the status entry, and stages them. It commits nothing
# and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-micstart1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/scripts"
cp "$SRC/scripts/pdx245-mic-start.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-micstart1.sh"
if ! grep -q 'about 10:15: voice microphone installed as a service' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
