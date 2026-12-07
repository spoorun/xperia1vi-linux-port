#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Störm
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-v4l2-info.py - ask each video device what it is and which formats
# it takes (Sony Xperia 1 VI, pdx245). Written 7 December 2026 by Störm,
# assisted by Claude Opus 5.5 (claude.ai).
#
# Why: the video unit's driver (qcom_iris) loads its firmware the first time
# one of its devices is opened, and prints nothing when that works. Opening
# each device and asking it two standard questions shows whether the video
# core started: what the device is (VIDIOC_QUERYCAP) and the formats on its
# two sides (VIDIOC_ENUM_FMT). A decoder takes compressed video on its
# "output" side (H.264, HEVC, VP9, AV1) and gives pictures on its "capture"
# side; an encoder the other way round.
#
# Usage: python3 pdx245-v4l2-info.py [/dev/videoN ...]   (default: all)
# Run as the ordinary user; it needs read access to the devices (group
# video, or the seat's access). It changes nothing; it only opens, asks and
# closes. Sizes and request numbers as in the 7.3.7 headers
# (v4l2_capability 104 bytes, v4l2_fmtdesc 64).

import errno
import fcntl
import glob
import os
import struct
import sys

VIDIOC_QUERYCAP = 0x80685600
VIDIOC_ENUM_FMT = 0xC0405602
SIDES = ((10, "output side (into the unit)"), (9, "capture side (out of the unit)"))
CAP_M2M_MPLANE = 0x4000
CAP_DEVICE_CAPS = 0x80000000


def cstr(b):
    return bytes(b).split(b"\0", 1)[0].decode(errors="replace")


def fourcc(v):
    return "".join(chr((v >> (8 * i)) & 0xFF) for i in range(4))


def show(path):
    try:
        fd = os.open(path, os.O_RDWR | os.O_CLOEXEC)
    except OSError as e:
        print("== %s: cannot open (error %d, %s)" % (path, e.errno, errno.errorcode.get(e.errno, "?")))
        return
    try:
        cap = bytearray(104)
        try:
            fcntl.ioctl(fd, VIDIOC_QUERYCAP, cap)
        except OSError as e:
            print("== %s: device query refused (error %d, %s)" % (
                path, e.errno, errno.errorcode.get(e.errno, "?")))
            return
        caps, dcaps = struct.unpack_from("<II", cap, 84)
        use = dcaps if caps & CAP_DEVICE_CAPS else caps
        print("== %s: driver %s, card %s, bus %s, memory-to-memory: %s" % (
            path, cstr(cap[0:16]), cstr(cap[16:48]), cstr(cap[48:80]),
            "yes" if use & CAP_M2M_MPLANE else "no"))
        for btype, label in SIDES:
            names = []
            for i in range(64):
                fd_ = bytearray(64)
                struct.pack_into("<II", fd_, 0, i, btype)
                try:
                    fcntl.ioctl(fd, VIDIOC_ENUM_FMT, fd_)
                except OSError as e:
                    if e.errno != errno.EINVAL:
                        names.append("(stopped: error %d)" % e.errno)
                    break
                pix, = struct.unpack_from("<I", fd_, 44)
                names.append("%s (%s)" % (fourcc(pix).strip(), cstr(fd_[12:44])))
            print("   %s: %s" % (label, ", ".join(names) if names else "none"))
    finally:
        os.close(fd)


def main():
    paths = sys.argv[1:] or sorted(glob.glob("/dev/video*"))
    if not paths:
        print("No video devices.")
        return 1
    for p in paths:
        show(p)
    return 0


if __name__ == "__main__":
    sys.exit(main())
