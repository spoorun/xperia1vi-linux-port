#!/usr/bin/env python3
# pdx245-haptic-cal.py - read the vibration motor's factory calibration from
# the trim-area dump on the laptop (Sony Xperia 1 VI, pdx245).
#
# Background: LineageOS's vibration service for this phone reads two
# trim-area units and gives them to the driver at start-up
# (android_hardware_sony, aidl/vibrator/common/HardwareBase.cpp):
#   unit 4732 (0x127C)  the motor coil's measured resistance  -> redc_stored
#   unit 4733 (0x127D)  the motor's measured resonance        -> f0_stored
# Our Linux set-up gives the driver neither, so it runs on the device
# tree's default values.
#
# This script only reads the dump file. It writes nothing to the dump and
# knows nothing about the phone.
#
#   python3 pdx245-haptic-cal.py check
#       Says whether both units are there, their sizes, whether each value
#       lies inside the range the driver accepts, and roughly how far it is
#       from the default. It does not print the values themselves.
#
#   python3 pdx245-haptic-cal.py values
#       Prints "redc f0" on one line, for piping into a file on the phone.
#       These are this phone's calibration: do not paste them anywhere and
#       do not put them in git.
#
# The dump's path can be given as a second argument; the default is the
# one recorded in the port's guide.
import sys

DUMP = "/home/storm/xperia/dump/ta/tadump/tadump_2.ta"

# From the phone's device tree (Sony's values).
F0_DEFAULT, F0_MIN, F0_MAX = 2768896, 2605056, 2932736        # Q10.14, Hz * 16384
REDC_DEFAULT, REDC_MIN, REDC_MAX = 355821, 302112, 409530     # Q7.17

UNITS = {"0000127C": "redc", "0000127D": "f0"}


def read_units(path):
    found = {}
    with open(path, "r", errors="replace") as f:
        for line in f:
            parts = line.split()
            if len(parts) < 3 or parts[0].upper() not in UNITS:
                continue
            try:
                size = int(parts[1], 16)
                data = bytes.fromhex("".join(parts[2:]))
            except ValueError:
                continue
            found[UNITS[parts[0].upper()]] = (size, data)
    return found


def decode(data, lo, hi):
    """4-byte integer; little-endian is what the Android service reads."""
    if len(data) != 4:
        return None, "not 4 bytes"
    le = int.from_bytes(data, "little")
    if lo <= le <= hi:
        return le, "little-endian"
    be = int.from_bytes(data, "big")
    if lo <= be <= hi:
        return be, "big-endian (unexpected)"
    return None, "outside the accepted range in either byte order"


def bucket(diff, steps, unit):
    a = abs(diff)
    prev = 0
    for s in steps:
        if a < s:
            return "between %g and %g %s from the default" % (prev, s, unit)
        prev = s
    return "more than %g %s from the default" % (steps[-1], unit)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "check"
    path = sys.argv[2] if len(sys.argv) > 2 else DUMP
    if mode not in ("check", "values"):
        sys.exit("Use: pdx245-haptic-cal.py check|values [dump file]")

    try:
        units = read_units(path)
    except OSError as e:
        sys.exit("Cannot read %s: %s" % (path, e))

    vals = {}
    report = []
    for name, lo, hi in (("redc", REDC_MIN, REDC_MAX), ("f0", F0_MIN, F0_MAX)):
        if name not in units:
            report.append("%-4s unit not found in the dump" % name)
            continue
        size, data = units[name]
        v, how = decode(data, lo, hi)
        line = "%-4s unit present, declared size %d, data %d bytes, %s" % (
            name, size, len(data), how)
        if v is not None:
            vals[name] = v
            if name == "f0":
                line += "; " + bucket((v - F0_DEFAULT) / 16384.0,
                                      (1, 3, 6, 10), "Hz")
            else:
                line += "; " + bucket(100.0 * (v - REDC_DEFAULT) / REDC_DEFAULT,
                                      (2, 5, 10, 15), "per cent")
        report.append(line)

    if mode == "check":
        print("\n".join(report))
        print("usable: %s" % ("yes" if len(vals) == 2 else "no"))
        return

    if len(vals) != 2:
        sys.exit("Not usable; run the check first:\n" + "\n".join(report))
    print("%d %d" % (vals["redc"], vals["f0"]))


if __name__ == "__main__":
    main()
