#!/bin/bash
# port-add.sh - puts into the port repository, and stages: sound profile
# version 9 (version 8 goes to sound/ucm/history/v8), version 2 of the
# headset microphone script, and a status entry.
# It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 24 November 2026.
set -eu
SRC=/home/storm/Downloads/pdx245-ucm9
PORT=/home/storm/xperia/port
U=$PORT/sound/ucm/PDX245
[ -f "$U/SM8650-PDX245.conf" ] || { echo "Stop: $U/SM8650-PDX245.conf not found. Nothing changed."; exit 1; }
if grep -q 'Sound profile version 8 ' "$U/SM8650-PDX245.conf"; then
	mkdir -p "$PORT/sound/ucm/history/v8"
	cp "$U/HiFi.conf" "$U/SM8650-PDX245.conf" "$PORT/sound/ucm/history/v8/"
elif grep -q 'Sound profile version 9 ' "$U/SM8650-PDX245.conf"; then
	:
else
	echo "Stop: the profile in sound/ucm/PDX245 is neither version 8 nor version 9. Nothing changed."; exit 1
fi
cp "$SRC/ucm/HiFi.conf" "$SRC/ucm/SM8650-PDX245.conf" "$U/"
H=$PORT/sound/README-history.md
if [ -f "$H" ] && ! grep -q 'Version 8 (24 November 2026' "$H"; then
	printf '\nVersion 8 (24 November 2026; adds the Headset device) is in `sound/ucm/history/v8/`. Its Headset device asked for one capture channel, which the mainline driver does not offer, so PipeWire offered no usable card profile while it was installed. Version 9 (the same day) drops that setting.\n' >> "$H"
fi
cp "$SRC/scripts/pdx245-headset-mic.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-ucm9.sh"
if ! grep -q 'about 18:45: sound profile version 9' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add sound scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-status
echo "---- summary ----"
echo "Staged now: $(git -C "$PORT" diff --cached --name-only | wc -l) files (expected 8)"
