#!/bin/bash
# port-add.sh - adds to the port repository the word-for-word record of the
# notes taken out of the Overview's Roadmap on 22 November 2026, and the
# status entry of about 12:40 that day, and stages them. It commits nothing
# and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-records1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/scripts" "$PORT/docs"
cp "$SRC/docs/roadmap-notes-2026-11-22.md" "$PORT/docs/roadmap-notes-2026-11-22.md"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-records1.sh"
if ! grep -q 'about 12:40: headphone wake confirmed; Nura to be dropped' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
