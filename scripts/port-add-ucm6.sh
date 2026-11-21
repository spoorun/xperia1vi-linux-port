#!/bin/bash
# port-add.sh - copies sound profile version 6, the profile it replaces,
# the speech test script and feedbackd's device rule into the port
# repository, adds the status entry, and stages them. It commits nothing
# and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-ucm6
PORT=/home/storm/xperia/port

mkdir -p "$PORT/sound/ucm/PDX245" "$PORT/sound/ucm/PDX245-previous-v4" \
	"$PORT/configs/arch" "$PORT/scripts"
cp "$SRC/ucm/HiFi.conf" "$SRC/ucm/SM8650-PDX245.conf" "$PORT/sound/ucm/PDX245/"
cp "$SRC/ucm-previous-v4/HiFi.conf" "$SRC/ucm-previous-v4/SM8650-PDX245.conf" \
	"$PORT/sound/ucm/PDX245-previous-v4/"
cp "$SRC/arch/72-pdx245-feedbackd.rules" "$PORT/configs/arch/"
cp "$SRC/scripts/pdx245-mic-speech.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-ucm6.sh"
if ! grep -q 'evening: sound profile 6' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add sound configs scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
