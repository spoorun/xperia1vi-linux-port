#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-lastlogs.py - look at Sony's "last logs" memory region.
#
# Sony's kernel reserves 256 KiB at 0xffcc0000 (pineapple.dtsi,
# last_log_region; our tree: last-log-region since K15a) and reads from it,
# at every start, a table of named logs left there for the start before:
# its last_logs module (kernel-modules/last_logs/last_logs.c) offers each as
# /proc/last_logs/<name>, and its TrustZone log driver takes one of them as
# the secure world's last log. The table's layout is in Sony's
# securemsm-kernel/tz_log/last_logs.h: version 0x00010000, magic 0x442474D4,
# a count, then entries of a 16-byte name, an offset and a size.
#
# Who fills the region is not in the kernel source (the boot chain, by the
# look of it); whether it is filled when Sony's kernel is not the one
# running is not known. This script finds out, reading only.
#
# Authors: Störm (spoorun), including assistance from Claude.
#
# Needs root (it maps /dev/mem, which the kernel allows for memory that is
# not ordinary RAM; the region is reserved with no-map). It writes nothing
# to the region (Sony's module clears it after reading; this does not).
#
# Usage:
#   sudo pdx245-lastlogs.py            the table: names and sizes only
#   sudo pdx245-lastlogs.py --save DIR also save each log's bytes in DIR
#                                      (mode 600; they may hold identifiers,
#                                      so they are private and never sent)
#   pdx245-lastlogs.py --selftest      check the parser against a made-up table

import mmap
import os
import struct
import sys

BASE = 0xFFCC0000
SIZE = 0x40000
VERSION = 0x00010000
MAGIC = 0x442474D4
MAX_REGIONS = 32
HEADER = 24                 # version, magic, count, three reserved words
REGION = 28                 # name[16], offset, size, reserved


def parse_header(read):
    """read(offset, length) -> bytes. Returns (problem, regions)."""
    version, magic, count = struct.unpack_from("<III", read(0, 12))
    if magic != MAGIC or version != VERSION:
        return ("no table: magic 0x%08x (want 0x%08x), version 0x%08x "
                "(want 0x%08x)" % (magic, MAGIC, version, VERSION)), []
    if count > MAX_REGIONS:
        return "table names %d logs, more than the format's %d" % (
            count, MAX_REGIONS), []
    regions = []
    for i in range(count):
        raw = read(HEADER + i * REGION, REGION)
        name = raw[:16].split(b"\0", 1)[0]
        offset, size = struct.unpack_from("<II", raw, 16)
        if not name:
            continue
        name = "".join(chr(c) if 32 < c < 127 and chr(c) != "/" else "_"
                       for c in name)
        ok = offset < SIZE and size <= SIZE - offset
        regions.append((name, offset, size, ok))
    return None, regions


def selftest():
    buf = bytearray(SIZE)
    struct.pack_into("<III", buf, 0, VERSION, MAGIC, 3)
    for i, (name, off, size) in enumerate(((b"tz_log", 0x1000, 0x2000),
                                           (b"hyp/log", 0x3000, 0x800),
                                           (b"bad", 0x3ffff, 0x10))):
        struct.pack_into("<16sII", buf, HEADER + i * REGION, name, off, size)
    problem, regions = parse_header(lambda o, n: bytes(buf[o:o + n]))
    assert problem is None, problem
    assert regions == [("tz_log", 0x1000, 0x2000, True),
                       ("hyp_log", 0x3000, 0x800, True),
                       ("bad", 0x3ffff, 0x10, False)], regions
    problem, regions = parse_header(lambda o, n: bytes(n))
    assert problem and not regions
    struct.pack_into("<I", buf, 8, 33)
    problem, regions = parse_header(lambda o, n: bytes(buf[o:o + n]))
    assert problem and not regions
    print("selftest passed: table, unsafe name, out-of-range entry, "
          "empty region and too-large count")


def main(argv):
    if "--selftest" in argv:
        selftest()
        return 0
    if os.geteuid() != 0:
        print("Needs root: sudo %s" % sys.argv[0])
        return 1
    if os.uname().machine != "aarch64":
        print("Not the phone: nothing done")
        return 1
    fd = os.open("/dev/mem", os.O_RDONLY | os.O_SYNC)
    try:
        m = mmap.mmap(fd, SIZE, mmap.MAP_SHARED, mmap.PROT_READ, offset=BASE)
    except (OSError, ValueError) as err:
        print("Could not map 0x%x: %s" % (BASE, err))
        return 1
    finally:
        os.close(fd)

    def read(offset, length):
        # Whole 8-byte words at aligned addresses only: the mapping is of
        # device type, where unaligned reads can fault.
        start = offset & ~7
        end = (offset + length + 7) & ~7
        out = bytearray()
        for a in range(start, end, 8):
            out += m[a:a + 8]
        return bytes(out[offset - start:offset - start + length])

    problem, regions = parse_header(read)
    if problem:
        print("Last-log region at 0x%x: %s" % (BASE, problem))
        first = read(0, 64)
        print("First 64 bytes all zero: %s" % ("yes" if not any(first) else "no"))
        return 0
    print("Last-log region at 0x%x: table with %d log(s)" % (BASE, len(regions)))
    for name, offset, size, ok in regions:
        print("  %-16s %7d bytes at +0x%05x%s" % (name, size, offset,
              "" if ok else "  (outside the region: not read)"))
    if "--save" in argv:
        d = argv[argv.index("--save") + 1]
        os.makedirs(d, mode=0o700, exist_ok=True)
        for name, offset, size, ok in regions:
            if not ok or not size:
                continue
            path = os.path.join(d, "last-log-" + name + ".bin")
            f = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
            os.write(f, read(offset, size))
            os.close(f)
        print("Saved in %s (private: not to be sent or put in git)" % d)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
