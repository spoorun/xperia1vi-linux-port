#!/bin/bash
# port-add.sh - puts into the port repository, and stages: kernel patch 0045
# written again (the copyright line with Störm's address), the device tree
# file with that line, the earlier sound profile and topology versions as
# history, and a status entry. It commits nothing and pushes nothing.
# Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 23 November 2026.
#
# What it changes in /home/storm/xperia/port:
#   patches/linux-7.3.5/0045-...            replaced
#   patches/linux-7.3.5/README.md           a section appended
#   device-tree/                            the file and README replaced
#   sound/ucm/history/v1 to v6, sound/topology/history/, sound/README-history.md   added
#   scripts/port-add-wrap2.sh               this script, kept
#   docs/status.md                          an entry appended
# It stops, changing nothing, if the repository is not as expected.
set -eu
SRC=/home/storm/Downloads/pdx245-wrap2
PORT=/home/storm/xperia/port
D=$PORT/patches/linux-7.3.5
P45=0045-arm64-dts-qcom-pdx245-add-the-title-and-a-copyright-l.patch
SUM=5d07c143ea804c71a28e4c7e105b23a094bf1fa06e2e920e030c13d02a2a58f0

[ -f "$D/$P45" ] || { echo "Stop: patch 0045 is not in the repository (the commit 2d2805f should have added it). Nothing changed."; exit 1; }
n=$(ls "$D"/*.patch | wc -l)
[ "$n" = 57 ] || { echo "Stop: $n patch files in the folder, expected 57. Nothing changed."; exit 1; }
[ -d "$PORT/sound/ucm/PDX245" ] || { echo "Stop: sound/ucm/PDX245 not found. Nothing changed."; exit 1; }
got=$(sha256sum "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" | cut -d' ' -f1)
[ "$got" = "$SUM" ] || { echo "Stop: the device tree file in the download is not the expected one. Nothing changed."; exit 1; }

cp "$SRC/patches/linux-7.3.5/$P45" "$D/"
if ! grep -q "the address in patch 0045's copyright line" "$D/README.md" 2>/dev/null; then
	cat "$SRC/README-add.md" >> "$D/README.md"
fi
cp "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" "$SRC/device-tree/README.md" "$PORT/device-tree/"
mkdir -p "$PORT/sound/ucm/history" "$PORT/sound/topology/history" "$PORT/scripts"
cp -r "$SRC/sound/ucm/history/." "$PORT/sound/ucm/history/"
cp "$SRC"/sound/topology/history/*.m4 "$PORT/sound/topology/history/"
cp "$SRC/sound/README-history.md" "$PORT/sound/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-wrap2.sh"
if ! grep -q "about 22:15: the address in the device tree's copyright line" "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add patches device-tree sound scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-status
echo "---- summary (paste these lines) ----"
prev=$PORT/sound/ucm/PDX245-previous-v4
if [ -d "$prev" ]; then
	same=""
	for v in v1 v2 v3 v4 v5 v6; do
		if cmp -s "$prev/HiFi.conf" "$PORT/sound/ucm/history/$v/HiFi.conf" && cmp -s "$prev/SM8650-PDX245.conf" "$PORT/sound/ucm/history/$v/SM8650-PDX245.conf"; then same="$same $v"; fi
	done
	echo "PDX245-previous-v4 is the same as:${same:- none of the history versions}"
fi
echo "Files in commit 80fb0a6: $(git -C "$PORT" show --format= --name-only 80fb0a6 2>/dev/null | wc -l) (expected 31)"
echo "Files in commit 2d2805f: $(git -C "$PORT" show --format= --name-only 2d2805f 2>/dev/null | wc -l) (expected 74)"
echo "Staged now: $(git -C "$PORT" diff --cached --name-only | wc -l) files (expected 21)"
