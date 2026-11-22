#!/bin/bash
# port-add.sh - adds the status entry with the microphone rundown and the
# start-of-recording result to the port repository and stages it. It
# commits nothing and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-rundown1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/scripts"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-rundown1.sh"
if ! grep -q 'about 10:45: the click is the microphones switching on' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
