#!/bin/bash
# port-add.sh - copies the K14d results into the port repository and stages
# them. It commits nothing and pushes nothing. Safe to run twice.
set -eu
SRC=/home/storm/Downloads/k14d-results
PORT=/home/storm/xperia/port
SNAP=/home/storm/Downloads/nura-final.txt

mkdir -p "$PORT/configs/arch" "$PORT/docs/readings" "$PORT/scripts"
cp "$SRC/arch/pdx245-qbootctl.service" "$PORT/configs/arch/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-k14d-results.sh"
if [ -s "$SNAP" ]; then
	cp "$SNAP" "$PORT/docs/readings/nura-final-2026-11-21.txt"
else
	echo "NOTE: $SNAP not found, so the Nura snapshot was not copied."
fi
if ! grep -q 'late afternoon: K14d results' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add configs docs scripts
echo "Staged:"
git -C "$PORT" diff --cached --name-only
