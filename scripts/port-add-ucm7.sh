#!/bin/bash
# port-add.sh - copies sound profile version 7, version 2 of the speech
# test script and the microphone chooser into the port repository, adds
# the status entry, and stages them. It commits nothing and pushes
# nothing. Safe to run twice. Version 6 of the profile stays in the
# repository's history.
set -eu
SRC=/home/storm/Downloads/pdx245-ucm7
PORT=/home/storm/xperia/port

mkdir -p "$PORT/sound/ucm/PDX245" "$PORT/scripts"
cp "$SRC/ucm/HiFi.conf" "$SRC/ucm/SM8650-PDX245.conf" "$PORT/sound/ucm/PDX245/"
cp "$SRC/scripts/pdx245-mic-speech.sh" "$SRC/scripts/pdx245-mic-choose.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-ucm7.sh"
if ! grep -q 'night: stock camera tables match' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add sound scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
