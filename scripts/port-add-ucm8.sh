#!/bin/bash
# port-add.sh - puts into the port repository, and stages: sound profile
# version 8 (version 7 goes to sound/ucm/history/v7), the headset microphone
# test script, the top-level README.md and LICENSE, and a status entry.
# It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 24 November 2026.
set -eu
SRC=/home/storm/Downloads/pdx245-ucm8
PORT=/home/storm/xperia/port
U=$PORT/sound/ucm/PDX245
[ -f "$U/SM8650-PDX245.conf" ] || { echo "Stop: $U/SM8650-PDX245.conf not found. Nothing changed."; exit 1; }
if grep -q 'Sound profile version 7 ' "$U/SM8650-PDX245.conf"; then
	mkdir -p "$PORT/sound/ucm/history/v7"
	cp "$U/HiFi.conf" "$U/SM8650-PDX245.conf" "$PORT/sound/ucm/history/v7/"
elif grep -q 'Sound profile version 8 ' "$U/SM8650-PDX245.conf"; then
	:
else
	echo "Stop: the profile in sound/ucm/PDX245 is neither version 7 nor version 8. Nothing changed."; exit 1
fi
cp "$SRC/ucm/HiFi.conf" "$SRC/ucm/SM8650-PDX245.conf" "$U/"
H=$PORT/sound/README-history.md
if [ -f "$H" ] && ! grep -q 'Version 7 (22 November 2026' "$H"; then
	printf '\nVersion 7 (22 November 2026; Speaker, Headphones, Mic1, Mic2, Mic3) is in `sound/ucm/history/v7/`; it was replaced by version 8, which adds the headset microphone, on 24 November 2026.\n' >> "$H"
fi
mkdir -p "$PORT/scripts"
cp "$SRC/scripts/pdx245-headset-mic.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-ucm8.sh"
cp "$SRC/repo/LICENSE" "$PORT/LICENSE"
if [ -f "$PORT/README.md" ] && ! grep -q "the port's files" "$PORT/README.md"; then
	cp "$SRC/repo/README.md" "$PORT/README.md.new"
	echo "Note: a README.md is already there; the new one was written beside it as README.md.new and is not staged."
else
	cp "$SRC/repo/README.md" "$PORT/README.md"
fi
if ! grep -q 'about 00:45: sound profile version 8' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add sound scripts docs LICENSE
[ -f "$PORT/README.md.new" ] || git -C "$PORT" add README.md
echo "Staged:"
git -C "$PORT" diff --cached --name-status
echo "---- summary ----"
echo "Staged now: $(git -C "$PORT" diff --cached --name-only | wc -l) files (expected 10)"
