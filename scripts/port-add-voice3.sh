#!/bin/bash
# port-add.sh - copies version 2 of the voice-microphone configuration and
# its user service into the port repository, adds the status entry, and
# stages them. It commits nothing and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-voice3
PORT=/home/storm/xperia/port

mkdir -p "$PORT/configs/arch" "$PORT/scripts"
cp "$SRC/arch/pdx245-voice-mic.conf" "$SRC/arch/pdx245-voice-mic.service" "$PORT/configs/arch/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-voice3.sh"
if ! grep -q 'late morning: microphones are powered only while recording' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add configs scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
