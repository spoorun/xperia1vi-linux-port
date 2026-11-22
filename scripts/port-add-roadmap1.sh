#!/bin/bash
# port-add.sh - adds the status entry on Batch III's stock-take and the
# roadmap changes of 22 November 2026 to the port repository and stages it.
# It commits nothing and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/pdx245-roadmap1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/scripts"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-roadmap1.sh"
if ! grep -q 'about 11:05: Batch III taken stock of' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
