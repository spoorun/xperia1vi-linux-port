#!/bin/bash
# port-add.sh - copies the voice-microphone configuration and the
# microphone power check into the port repository, adds the status entries
# of the morning of 22 November 2026 (the first only if it is not there
# yet), and stages them. It commits nothing and pushes nothing. Safe to
# run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-voice2
PORT=/home/storm/xperia/port

mkdir -p "$PORT/configs/arch" "$PORT/scripts"
cp "$SRC/arch/pdx245-voice-mic.conf" "$PORT/configs/arch/"
cp "$SRC/scripts/pdx245-mic-power.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-voice2.sh"
if ! grep -q 'morning: calibration loads at start-up' "$PORT/docs/status.md"; then
	cat "$SRC/status-add-1.md" >> "$PORT/docs/status.md"
fi
if ! grep -q 'mid-morning: voice microphone tried on the phone' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add configs scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
