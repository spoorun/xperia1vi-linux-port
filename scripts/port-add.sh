#!/bin/bash
# port-add.sh - copies this round's files (K14d) from the unpacked archive
# into the port repository and stages them. It commits nothing and pushes
# nothing. Safe to run twice: the log entry is appended only once.
set -eu
SRC=/home/storm/Downloads/k14d-v2
PORT=/home/storm/xperia/port

mkdir -p "$PORT/patches/linux-7.3.5" "$PORT/sound/topology" "$PORT/scripts" "$PORT/configs/nura"
cp "$SRC"/patches/0042-*.patch "$SRC"/patches/0043-*.patch "$SRC"/patches/0044-*.patch \
   "$SRC"/patches/README.md "$PORT/patches/linux-7.3.5/"
cp "$SRC"/topology/SM8650-PDX245-v3.m4 "$SRC"/topology/SM8650-PDX245-v4.m4 "$PORT/sound/topology/"
cp "$SRC"/scripts/pdx245-mic-test.sh "$SRC"/port-add.sh "$PORT/scripts/"
cp "$SRC"/nura/91-pdx245-swclock-offset.rules "$PORT/configs/nura/"
if ! grep -q 'afternoon: microphones, K14d prepared' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add patches sound scripts configs docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
