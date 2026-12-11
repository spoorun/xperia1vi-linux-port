#!/bin/sh
# pdx245-fresh-restore.sh - on the laptop: make a fresh copy of Sony's
# start-up images (Sony Xperia 1 VI, pdx245) from the untouched firmware
# download, and compare it with the copies kept since 13 November 2026.
#
# Why: the Overview's Rules, 3: flash only from a fresh copy of the
# untouched downloads in ~/xperia/BackupFirmware/. The Android run flashes
# Sony's boot, dtbo and vendor_boot images back to slot a. This script makes
# that fresh copy by the method recorded in the Central Guide (Part 3,
# Section U, item 8): a .sin file is a tar archive holding a signature and
# the image in pieces, and ~/xperia/sony_unsparse.py joins sparse pieces. For
# these small partitions the one piece is the plain image and is copied. It
# then checks each fresh image, byte for byte, against ~/xperia/restore/ and
# against the checksum note written on 13 November 2026.
#
# Needs: unzip, tar, python3 (with what sony_unsparse.py needs), sha256sum,
# cmp. It never talks to the phone.
#
#   sh pdx245-fresh-restore.sh
#
# What it changes: it makes the new folder ~/xperia/restore-fresh/ and
# writes only inside it. If that folder exists it stops and says so; it
# removes nothing. Everything in the folder is Sony's: never in git, never
# published.
#
# What it prints: file names, sizes and checksums of Sony's images, which
# are the same for every phone on this firmware. No identifier.
#
# Exit status: 0 only if the package matches its note and all four fresh
# images equal the kept copies and the note.
#
# SPDX-License-Identifier: GPL-3.0-or-later

set -u

X="${XPERIA_DIR:-$HOME/xperia}"
PKG="$X/BackupFirmware/XQ-EC54_EE_UK_69.2.A.4.110/FILE_21037148"
PKG_NOTE="$X/notes/backupfirmware-sha256.txt"
OLD="$X/restore"
OLD_NOTE="$X/notes/restore-sha256.txt"
NEW="$X/restore-fresh"
UNSPARSE="$X/sony_unsparse.py"
NAMES="boot dtbo vendor_boot init_boot"
SUFFIX="X-FLASH-ALL-88DF.sin"

stop() {
    echo "STOP: $1"
    echo "RESULT: STOP. Flash nothing from $NEW."
    exit 1
}

for tool in unzip tar python3 sha256sum cmp; do
    command -v "$tool" > /dev/null 2>&1 || stop "the program $tool is missing"
done
for file in "$PKG" "$PKG_NOTE" "$OLD_NOTE" "$UNSPARSE"; do
    [ -f "$file" ] || stop "missing file: $file"
done
if [ -e "$NEW" ]; then
    echo "The folder $NEW exists already, from an earlier run."
    echo "A fresh copy needs it gone. Remove it yourself, then run this again:"
    echo "    rm -r $NEW"
    echo "RESULT: STOP. Nothing done."
    exit 1
fi

# 1. The untouched download against its own note.
want=$(grep -E 'EE_UK.*FILE_21037148$' "$PKG_NOTE" | cut -d' ' -f1)
lines=$(printf '%s\n' "$want" | grep -c .)
[ "$lines" -eq 1 ] || stop "the package note has $lines lines for this file, not 1"
have=$(sha256sum < "$PKG" | cut -d' ' -f1)
if [ "$want" = "$have" ]; then
    echo "package: FILE_21037148 matches its checksum note"
else
    stop "the package does not match its checksum note"
fi

# 2. The fresh copy.
mkdir "$NEW" "$NEW/sin" "$NEW/pieces" || stop "cannot make $NEW"
for name in $NAMES; do
    unzip -q -j "$PKG" "${name}_${SUFFIX}" -d "$NEW/sin" ||
        stop "cannot take ${name}_${SUFFIX} out of the package"
    mkdir "$NEW/pieces/$name"
    tar -xf "$NEW/sin/${name}_${SUFFIX}" -C "$NEW/pieces/$name" ||
        stop "cannot open ${name}_${SUFFIX} as a tar archive"
    set --
    for piece in "$NEW/pieces/$name/$name".[0-9][0-9][0-9]; do
        [ -f "$piece" ] && set -- "$@" "$piece"
    done
    if [ "$#" -eq 0 ]; then
        echo "inside ${name}_${SUFFIX}:"
        ls -l "$NEW/pieces/$name"
        stop "no piece named $name.000 inside ${name}_${SUFFIX}"
    fi
    # A piece is either an Android sparse image (it starts with the bytes
    # 3a ff 26 ed), which sony_unsparse.py joins, or, for these small
    # partitions, the plain image itself (seen on 11 December 2026: boot.000
    # is not sparse). A plain image must be the only piece; it is copied.
    magic=$(od -An -tx1 -N4 "$1" | tr -d ' \n')
    if [ "$magic" = "3aff26ed" ]; then
        python3 "$UNSPARSE" "$NEW/$name.img" "$@" > "$NEW/pieces/$name.log" 2>&1 ||
            { tail -n 5 "$NEW/pieces/$name.log"; stop "sony_unsparse.py failed on $name"; }
        how="joined from $# sparse piece(s)"
    elif [ "$#" -eq 1 ]; then
        cp "$1" "$NEW/$name.img" || stop "cannot copy $1"
        how="the one piece is the plain image, copied"
    else
        stop "$name has $# pieces and the first is not a sparse image"
    fi
    [ -s "$NEW/$name.img" ] || stop "no $name.img was made"
    echo "made: $name.img ($how)"
done

# 3. Fresh against kept, and against the note of 13 November.
bad=0
for name in $NAMES; do
    fresh=$(sha256sum < "$NEW/$name.img" | cut -d' ' -f1)
    size=$(wc -c < "$NEW/$name.img")
    noted=$(grep -E "  $name\.img\$" "$OLD_NOTE" | cut -d' ' -f1)
    verdict="same as restore/ and as the note"
    if [ ! -f "$OLD/$name.img" ]; then
        verdict="DIFFERENT: no $name.img in restore/"
    elif ! cmp -s "$NEW/$name.img" "$OLD/$name.img"; then
        verdict="DIFFERENT from restore/$name.img"
    elif [ "$fresh" != "$noted" ]; then
        verdict="DIFFERENT from the note"
    fi
    case "$verdict" in DIFFERENT*) bad=1 ;; esac
    echo "$name.img $size bytes $fresh: $verdict"
done

if [ "$bad" -eq 0 ]; then
    echo "RESULT: all four fresh images equal restore/ and the note of 13 November."
    exit 0
fi
echo "RESULT: STOP. Flash nothing from $NEW."
exit 1
