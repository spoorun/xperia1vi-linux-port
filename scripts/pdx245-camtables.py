#!/usr/bin/env python3
# pdx245-camtables.py - count and fingerprint the camera-sensor register
# tables inside Sony's camera middleware library, libcammw.so (Sony Xperia
# 1 VI, pdx245). Run on the laptop; it only reads the file.
#
# Why: the tables were first read in the copy of the library that
# LineageOS's vendor-file repository carries, which LineageOS edits in two
# places (device tree, extract-files.py), so its checksum differs from the
# stock file's. This prints a fingerprint of the tables alone, so the two
# copies can be compared without sending the file anywhere.
#
# What it looks for: runs of 12-byte records of the form
#   16-bit register address, 16 bits of zero, 32-bit value, 0xFFFF0000
# which is how the library stores its register writes. A run of at least
# eight such records counts as a table.
#
# It prints: the file's size, the number of tables, the number of register
# writes, the sizes of the largest tables, and a SHA-256 of all the table
# bytes joined together. It prints no register values.
#
#   python3 pdx245-camtables.py /home/storm/xperia/pkg/vendor-root/lib64/libcammw.so
import hashlib
import sys

REC = 12
MIN_RUN = 8


def is_rec(b, i):
    return b[i + 2:i + 4] == b"\x00\x00" and b[i + 8:i + 12] == b"\x00\x00\xff\xff"


def find_tables(b):
    n = len(b)
    seen = bytearray(n)
    runs = []
    i = 0
    while i + REC <= n:
        if not seen[i] and is_rec(b, i):
            j = i
            count = 0
            while j + REC <= n and is_rec(b, j):
                seen[j] = 1
                j += REC
                count += 1
            if count >= MIN_RUN:
                runs.append((i, count))
            i = j
        else:
            i += 4
    return runs


def main():
    if len(sys.argv) != 2:
        sys.exit("Use: pdx245-camtables.py <path to libcammw.so>")
    with open(sys.argv[1], "rb") as f:
        b = f.read()
    runs = find_tables(b)
    h = hashlib.sha256()
    for off, count in runs:
        h.update(b[off:off + count * REC])
    sizes = sorted((c for _, c in runs), reverse=True)
    print("file size: %d bytes" % len(b))
    print("tables: %d" % len(runs))
    print("register writes: %d" % sum(sizes))
    print("largest tables (writes): %s" % " ".join(str(s) for s in sizes[:8]))
    print("tables sha256: %s" % h.hexdigest())


if __name__ == "__main__":
    main()
