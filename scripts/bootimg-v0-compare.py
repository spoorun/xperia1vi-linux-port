#!/usr/bin/env python3
# bootimg-v0-compare.py: compare two Android boot images (header version 0)
# field by field, and the kernel, ramdisk and second parts by SHA-256.
# Reads only; writes nothing.
#
# Author: Störm, assisted by Claude Opus 5.5 (claude.ai), for the Xperia 1 VI port (pdx245).
# Date: 30 November 2026.
# Source of the header layout: AOSP system/tools/mkbootimg
#   (https://android.googlesource.com/platform/system/tools/mkbootimg/),
#   checked against mkbootimg as shipped in Ubuntu's package mkbootimg
#   1:34.0.4-1build3: write_header() for versions 0-2, parse_os_version()
#   and parse_os_patch_level() for the os_version packing.
# Left out of the comparison: the whole-file SHA-256 and the header's id
#   field, which change whenever the ramdisk does.
#
# Use: python3 bootimg-v0-compare.py A.img B.img
import hashlib
import struct
import sys

HDR = struct.Struct("<8s10I16s512s32s1024s")
NAMES = ("kernel_size", "kernel_addr", "ramdisk_size", "ramdisk_addr",
         "second_size", "second_addr", "tags_addr", "page_size",
         "header_version", "os_version")


def osv(v):
    if v == 0:
        return "0 (not set)"
    ver, lvl = v >> 11, v & 0x7FF
    a, b, c = (ver >> 14) & 0x7F, (ver >> 7) & 0x7F, ver & 0x7F
    return f"{v} (version {a}.{b}.{c}, patch level {2000 + (lvl >> 4)}-{lvl & 0xF:02d})"


def load(path):
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < HDR.size:
        sys.exit(f"{path}: too short for a boot image header")
    t = HDR.unpack_from(data)
    if t[0] != b"ANDROID!":
        sys.exit(f"{path}: no ANDROID! magic")
    h = dict(zip(NAMES, t[1:11]))
    if h["header_version"] != 0:
        sys.exit(f"{path}: header version {h['header_version']}, this script reads only 0")
    h["name"] = t[11].rstrip(b"\0").decode("ascii", "replace")
    h["boot_line"] = (t[12].rstrip(b"\0") + t[14].rstrip(b"\0")).decode("ascii", "replace")
    h["id"] = t[13].hex()
    p = h["page_size"]
    pages = lambda n: (n + p - 1) // p
    off = p
    for part in ("kernel", "ramdisk", "second"):
        n = h[part + "_size"]
        blob = data[off:off + n]
        if len(blob) != n:
            sys.exit(f"{path}: {part} part runs past the end of the file")
        h[part + "_sha256"] = hashlib.sha256(blob).hexdigest() if n else "(empty)"
        off += pages(n) * p
    h["file_size"] = len(data)
    h["bytes_after_parts"] = len(data) - off
    h["file_sha256"] = hashlib.sha256(data).hexdigest()
    return h


a, b = sys.argv[1], sys.argv[2]
A, B = load(a), load(b)
print(f"A = {a}\nB = {b}")
for k in ("file_size", "page_size", "header_version", "os_version",
          "kernel_addr", "ramdisk_addr", "second_addr", "tags_addr", "name",
          "kernel_size", "kernel_sha256", "ramdisk_size", "ramdisk_sha256",
          "second_size", "second_sha256", "bytes_after_parts", "boot_line"):
    va, vb = A[k], B[k]
    if k == "os_version":
        va, vb = osv(va), osv(vb)
    elif k.endswith("_addr"):
        va, vb = f"0x{va:08x}", f"0x{vb:08x}"
    if va == vb:
        print(f"same     {k}: {va}")
    else:
        print(f"DIFFERS  {k}:\n           A {va}\n           B {vb}")
