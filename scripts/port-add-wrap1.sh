#!/bin/bash
# port-add.sh - puts into the port repository, and stages: kernel patch 0045
# (the device tree's title and copyright line), the device tree file with
# that header, the kernel settings as one file, the three sensor package
# recipes, 35 system files written from the System Config document, the
# status summary for 13 to 20 November 2026 and the status entry of
# 23 November 2026. It commits nothing and pushes nothing. Safe to run twice.
#
# Authors: Störm (spoorun) assisted by Claude, 23 November 2026.
#
# What it changes in /home/storm/xperia/port:
#   patches/linux-7.3.5/0045-...                      added
#   patches/linux-7.3.5/README.md                     a section appended
#   device-tree/                                      the file and README replaced
#   kernel-config/, packages/arch/                    added
#   configs/README.md, configs/arch/files/, configs/nura/files/   added
#   scripts/pdx245-ssc-make-set.sh                    added
#   scripts/port-add-wrap1.sh                         this script, kept
#   docs/status-2026-11-13-to-20.md                   added
#   docs/status.md                                    an entry appended
# It stops, changing nothing, if the repository is not as expected.
set -eu
SRC=/home/storm/Downloads/pdx245-wrap1
PORT=/home/storm/xperia/port
D=$PORT/patches/linux-7.3.5
P45=0045-arm64-dts-qcom-pdx245-add-the-title-and-a-copyright-l.patch
SUM=97e20850a33c2db9a1336a4202e14f00122026364c03b765ecb54de04ee1cb6c

[ -d "$D" ] || { echo "Stop: $D not found. Nothing changed."; exit 1; }
[ -f "$PORT/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" ] || { echo "Stop: device-tree/ is not in the repository (the commit of 23 November, 80fb0a6, should have added it). Nothing changed."; exit 1; }
n=$(ls "$D"/*.patch | grep -vc "/$P45\$" || true)
[ "$n" = 56 ] || { echo "Stop: $n patch files besides 0045, expected 56. Nothing changed."; exit 1; }
got=$(sha256sum "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" | cut -d' ' -f1)
[ "$got" = "$SUM" ] || { echo "Stop: the device tree file in the download is not the expected one. Nothing changed."; exit 1; }
bad=$(find "$SRC" -type f \( -name '*.img' -o -name '*.mbn' -o -name '*.bin' -o -name '*.ta' -o -name '*.wmfw' -o -name '*.apk' \) | wc -l)
[ "$bad" = 0 ] || { echo "Stop: the download holds a file type that must never be staged. Nothing changed."; exit 1; }

cp "$SRC/patches/linux-7.3.5/$P45" "$D/"
if ! grep -q '23 November 2026: patch 0045' "$D/README.md" 2>/dev/null; then
	cat "$SRC/README-add.md" >> "$D/README.md"
fi
mkdir -p "$PORT/device-tree" "$PORT/scripts" "$PORT/docs" "$PORT/configs"
cp "$SRC/device-tree/sm8650-sony-xperia-asahi-pdx245.dts" "$SRC/device-tree/README.md" "$PORT/device-tree/"
cp -r "$SRC/kernel-config" "$SRC/packages" "$PORT/"
cp -r "$SRC/configs/." "$PORT/configs/"
cp "$SRC/scripts/pdx245-ssc-make-set.sh" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-wrap1.sh"
cp "$SRC/docs/status-2026-11-13-to-20.md" "$PORT/docs/"
if ! grep -q 'about 21:45: Hardware Notes column' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add patches device-tree kernel-config packages configs scripts docs
echo "Patch files in the folder: $(ls "$D"/*.patch | wc -l) (expected 57)"
echo "Staged, $(git -C "$PORT" diff --cached --name-only | wc -l) files (expected 74):"
git -C "$PORT" diff --cached --name-status
