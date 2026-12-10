#!/usr/bin/env python3
# pdx245-touch.py - the touch screen's axes and ranges, and how many reports
# a second it sends (Sony Xperia 1 VI, pdx245).
#
# Why: to set our touch driver's figures beside Sony's. Under Android the
# same two readings come from "getevent -lp" (axes and ranges) and from
# "getevent -lt" (one line per event, with its time). This is their twin for
# Linux, with nothing to install.
#
# Needs: python3 only, and root (the input devices are readable by root and
# the input group).
#
#   sudo python3 pdx245-touch.py               each touch device: its name,
#                                              axes and ranges
#   sudo python3 pdx245-touch.py rate [SECONDS]
#                                              count the reports of each touch
#                                              device for SECONDS (default 8,
#                                              1 to 60) while a finger keeps
#                                              moving on the screen
#
# What it changes: nothing. It only reads; it does not grab the device, so
# the screen keeps working while it runs. Files written: none.
#
# What it prints: the kernel's device names, axis names and numbers. For
# "rate": how many reports came in each second, and the usual gap between
# two reports. No positions are printed.
#
# How: the kernel's event interface (linux/input.h): EVIOCGNAME, EVIOCGBIT
# and EVIOCGABS for the axes; "rate" counts EV_SYN/SYN_REPORT events, one of
# which closes each report, and uses the kernel's own time stamps.
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

import fcntl
import glob
import os
import select
import struct
import sys
import time

EV_SYN, EV_ABS = 0x00, 0x03
SYN_REPORT = 0
ABS_MT_POSITION_X = 0x35
ABS_NAMES = {
    0x00: "ABS_X", 0x01: "ABS_Y", 0x18: "ABS_PRESSURE", 0x19: "ABS_DISTANCE",
    0x2f: "ABS_MT_SLOT", 0x30: "ABS_MT_TOUCH_MAJOR", 0x31: "ABS_MT_TOUCH_MINOR",
    0x32: "ABS_MT_WIDTH_MAJOR", 0x33: "ABS_MT_WIDTH_MINOR",
    0x34: "ABS_MT_ORIENTATION", 0x35: "ABS_MT_POSITION_X",
    0x36: "ABS_MT_POSITION_Y", 0x37: "ABS_MT_TOOL_TYPE", 0x38: "ABS_MT_BLOB_ID",
    0x39: "ABS_MT_TRACKING_ID", 0x3a: "ABS_MT_PRESSURE", 0x3b: "ABS_MT_DISTANCE",
    0x3c: "ABS_MT_TOOL_X", 0x3d: "ABS_MT_TOOL_Y",
}
ABS_CNT = 0x40
EVENT = struct.Struct("llHHi")          # struct input_event on a 64-bit kernel


def ioc_read(nr, size):
    """_IOC(_IOC_READ, 'E', nr, size)"""
    return (2 << 30) | (size << 16) | (ord("E") << 8) | nr


def name_of(fd):
    buf = bytearray(256)
    fcntl.ioctl(fd, ioc_read(0x06, len(buf)), buf)          # EVIOCGNAME
    return bytes(buf).split(b"\0")[0].decode(errors="replace")


def abs_axes(fd):
    """The numbers of the absolute axes the device has."""
    buf = bytearray(ABS_CNT // 8)
    fcntl.ioctl(fd, ioc_read(0x20 + EV_ABS, len(buf)), buf)  # EVIOCGBIT(EV_ABS)
    return [code for code in range(ABS_CNT) if buf[code // 8] & (1 << (code % 8))]


def abs_info(fd, code):
    """(value, minimum, maximum, fuzz, flat, resolution) of one axis."""
    buf = bytearray(24)
    fcntl.ioctl(fd, ioc_read(0x40 + code, len(buf)), buf)    # EVIOCGABS
    return struct.unpack("6i", buf)


def touch_devices():
    """[(path, name, axes)] for every device with ABS_MT_POSITION_X."""
    found = []
    paths = sorted(glob.glob("/dev/input/event*"),
                   key=lambda p: int(p.rsplit("event", 1)[1]))
    for path in paths:
        try:
            fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
        except OSError as exc:
            print("%s: cannot open (%s)" % (path, exc.strerror))
            continue
        try:
            axes = abs_axes(fd)
            if ABS_MT_POSITION_X in axes:
                found.append((path, name_of(fd), [(c, abs_info(fd, c)) for c in axes]))
        except OSError:
            pass
        finally:
            os.close(fd)
    return found


def show(devices):
    for path, name, axes in devices:
        print("%s: %s" % (path, name))
        for code, (_value, low, high, fuzz, flat, res) in axes:
            print("  %-20s min %d max %d fuzz %d flat %d resolution %d"
                  % (ABS_NAMES.get(code, "ABS_0x%02x" % code), low, high, fuzz, flat, res))


def report_times(fd, seconds, clock=time.monotonic):
    """The kernel time stamps of the SYN_REPORT events read from fd."""
    times, pending, end = [], b"", clock() + seconds
    while True:
        left = end - clock()
        if left <= 0:
            break
        ready, _, _ = select.select([fd], [], [], min(left, 0.5))
        if not ready:
            continue
        try:
            data = os.read(fd, EVENT.size * 256)
        except BlockingIOError:
            continue
        if not data:
            break
        pending += data
        whole = len(pending) - len(pending) % EVENT.size
        for sec, usec, kind, code, _value in EVENT.iter_unpack(pending[:whole]):
            if kind == EV_SYN and code == SYN_REPORT:
                times.append(sec + usec / 1e6)
        pending = pending[whole:]
    return times


def summarise(times):
    """Lines for a list of report time stamps."""
    if len(times) < 2:
        return ["%d report(s): nothing to measure; was a finger moving on the screen?" % len(times)]
    first = times[0]
    per_second = {}
    for t in times:
        per_second[int(t - first)] = per_second.get(int(t - first), 0) + 1
    gaps = sorted(b - a for a, b in zip(times, times[1:]))
    middle = gaps[len(gaps) // 2]
    lines = ["%d reports in %.1f s" % (len(times), times[-1] - first)]
    lines.append("reports in each second: " +
                 " ".join(str(per_second.get(i, 0)) for i in range(max(per_second) + 1)))
    lines.append("most in one second: %d" % max(per_second.values()))
    if middle > 0:
        lines.append("usual gap between two reports: %.2f ms (%.0f a second)"
                     % (middle * 1000, 1 / middle))
    else:
        lines.append("usual gap between two reports: 0 ms (time stamps too coarse)")
    return lines


def main(argv):
    usage = "usage: pdx245-touch.py [rate [SECONDS]]"
    action = argv[1] if len(argv) > 1 else "show"
    if action not in ("show", "rate") or len(argv) > 3:
        print(usage)
        return 2
    try:
        seconds = int(argv[2]) if len(argv) > 2 else 8
    except ValueError:
        print(usage)
        return 2
    if not 1 <= seconds <= 60:
        print("SECONDS must be between 1 and 60")
        return 2
    devices = touch_devices()
    if not devices:
        print("no touch device found (no input device has ABS_MT_POSITION_X); run with sudo?")
        return 1
    if action == "show":
        show(devices)
        return 0
    for path, name, _axes in devices:
        print("%s: %s: counting for %d s; keep one finger moving on the screen now ..."
              % (path, name, seconds))
        sys.stdout.flush()
        fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
        try:
            times = report_times(fd, seconds)
        finally:
            os.close(fd)
        for line in summarise(times):
            print("  " + line)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
