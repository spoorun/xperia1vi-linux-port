#!/bin/bash
# port-add.sh - puts the split kernel patch series of 22 November 2026, the
# gyroscope reader and the status entry into the port repository and stages
# them. It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 22 November 2026.
#
# What it changes in /home/storm/xperia/port:
#   patches/linux-7.3.5/0001-pdx245-patches-0001-to-0013.patch   removed (git rm)
#   patches/linux-7.3.5/0001-01-... to 0001-13-...               added
#   patches/linux-7.3.5/0017-... and 0028-... to 0044-...        replaced
#   patches/linux-7.3.5/README.md                                a section appended
#   scripts/pdx245-gyro-read.c, scripts/pdx245-gyro-read.sh      added
#   scripts/port-add-series2.sh                                  this script, kept
#   docs/status.md                                               an entry appended
# It stops, changing nothing, if the patch folder is not as expected.
set -eu
SRC=/home/storm/Downloads/pdx245-series2
PORT=/home/storm/xperia/port
D=$PORT/patches/linux-7.3.5

[ -d "$D" ] || { echo "Stop: $D not found. Nothing changed."; exit 1; }
missing=0
while read -r f; do
	[ -f "$D/$f" ] || { echo "Not in the repository: patches/linux-7.3.5/$f"; missing=1; }
done < "$SRC/expected-old-files.txt"
[ "$missing" = 0 ] || { echo "Stop: the patch folder is not as expected. Nothing changed."; exit 1; }
if [ ! -f "$D/0001-pdx245-patches-0001-to-0013.patch" ] && [ ! -f "$D/0001-01-arm64-bring-in-asahi.patch" ]; then
	echo "Stop: neither the old first patch nor the split one is there. Nothing changed."; exit 1
fi

if [ -f "$D/0001-pdx245-patches-0001-to-0013.patch" ]; then
	git -C "$PORT" rm -q "patches/linux-7.3.5/0001-pdx245-patches-0001-to-0013.patch"
fi
cp "$SRC"/patches/linux-7.3.5/*.patch "$D/"
if ! grep -q '22 November 2026: patch 0001 split' "$D/README.md" 2>/dev/null; then
	cat "$SRC/README-add.md" >> "$D/README.md"
fi
mkdir -p "$PORT/scripts" "$PORT/docs"
cp "$SRC/scripts/pdx245-gyro-read.c" "$SRC/scripts/pdx245-gyro-read.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-series2.sh"
if ! grep -q 'about 13:20: patch 1 split back into Igor' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add patches scripts docs
echo "Patch files now in the folder: $(ls "$D"/*.patch | wc -l) (expected 56)"
echo "Staged:"
git -C "$PORT" diff --cached --name-status
