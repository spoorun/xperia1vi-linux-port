#!/bin/bash
# port-add.sh - puts into the port repository, and stages: the 26 kernel
# patches 0002 to 0027 with their co-author line, the device tree as a whole
# file with its README, a README section and the status entry of
# 23 November 2026. It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 23 November 2026.
#
# What it changes in /home/storm/xperia/port:
#   patches/linux-7.3.5/0002-... to 0027-...          replaced (26 files)
#   patches/linux-7.3.5/README.md                     a section appended
#   device-tree/sm8650-sony-xperia-asahi-pdx245.dts   added
#   device-tree/README.md                             added
#   scripts/port-add-series3.sh                       this script, kept
#   docs/status.md                                    an entry appended
# It stops, changing nothing, if the patch folder is not as expected.
set -eu
SRC=/home/storm/Downloads/pdx245-series3
PORT=/home/storm/xperia/port
D=$PORT/patches/linux-7.3.5
SUM=84d8656726a46dcbea3ac41327725735247a8a6a1a1425adac3b9cf79b13da95

[ -d "$D" ] || { echo "Stop: $D not found. Nothing changed."; exit 1; }
missing=0
while read -r f; do
	[ -f "$D/$f" ] || { echo "Not in the repository: patches/linux-7.3.5/$f"; missing=1; }
done < "$SRC/expected-files.txt"
[ "$missing" = 0 ] || { echo "Stop: the patch folder is not as expected. Nothing changed."; exit 1; }
n=$(ls "$D"/*.patch | wc -l)
[ "$n" = 56 ] || { echo "Stop: $n patch files in the folder, expected 56. Nothing changed."; exit 1; }
got=$(sha256sum "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" | cut -d' ' -f1)
[ "$got" = "$SUM" ] || { echo "Stop: the device tree file in the download is not the expected one. Nothing changed."; exit 1; }

cp "$SRC"/patches/linux-7.3.5/*.patch "$D/"
if ! grep -q '23 November 2026: co-author lines on 0002 to 0027' "$D/README.md" 2>/dev/null; then
	cat "$SRC/README-add.md" >> "$D/README.md"
fi
mkdir -p "$PORT/device-tree" "$PORT/scripts" "$PORT/docs"
cp "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" "$SRC/device-tree/README.md" "$PORT/device-tree/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-series3.sh"
if ! grep -q 'about 21:00: gyroscope reads; co-author lines' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add patches device-tree scripts docs
echo "Patch files in the folder: $(ls "$D"/*.patch | wc -l) (expected 56)"
echo "Patch files without a co-author line: $(grep -L '^Co-Authored-By:' "$D"/*.patch | wc -l) (expected 8, Igor's)"
echo "Staged:"
git -C "$PORT" diff --cached --name-status
