#!/usr/bin/env python3
"""pdx245-i2c-pull.py - read or set the SoC's strong I2C pull-up on the
camera power chip's bus (GPIO 72 and 73) of the Xperia 1 VI, on the
running kernel, without a new device tree.

It writes the pin controller's configuration registers through /dev/mem,
which the K15 kernel allows to root (DEVMEM on, IO_STRICT_DEVMEM off).
The layout is the mainline pin driver's (drivers/pinctrl/qcom/
pinctrl-msm.c and pinctrl-sm8650.c): one register per pin at
0x0f100000 + 0x1000 * pin; bits 1..0 the pull (3 = pull-up), bits 5..2 the
function, bits 8..6 the drive strength, bit 13 the strong I2C pull-up,
the bit Sony's kernel sets for "qcom,i2c_pull".

Only GPIO 72 and 73 can be touched, only bit 13 is changed, and only when
the pin already reads as a pull-up on a function other than plain GPIO and
the kernel's own listing of the pins (debugfs, pinconf-groups) says the
same about pull and drive strength, which shows the registers read here
are the right ones.
The change lasts until the next restart, or until "plain" is given.

"lines" (added 8 December 2026) answers one question: does the board
itself hold the two bus lines up? It reads each line's level as it
stands, then with the SoC pulling the line down (its weak pull-down in
place of the pull-up, strong bit off), then with no SoC pull at all, and
puts each register back exactly as it was. A line that stays high against
the SoC's pull-down has a pull-up on the board fed from a live rail; a
line that goes low has none that is powered. Each changed state lasts
about 20 ms. Run it with the chip's driver not bound, so nothing is using
the bus. The level is bit 0 of the pin's second register (offset 4).

usage: sudo python3 pdx245-i2c-pull.py status | strong | plain | lines

Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.
"""
import mmap
import os
import struct
import sys
import time

TLMM_BASE = 0x0F100000
REG_SIZE = 0x1000
PINS = (72, 73)
I2C_PULL = 1 << 13
PULLS = {0: "none", 1: "pull-down", 2: "keeper", 3: "pull-up"}
MEM = os.environ.get("PDX245_MEM", "/dev/mem")  # test hook
LISTING = os.environ.get("PDX245_PINCONF",
                         "/sys/kernel/debug/pinctrl/f100000.pinctrl/pinconf-groups")


def kernel_view(pin):
    """(pull-up?, drive in mA) as the kernel's pin listing gives them."""
    with open(LISTING) as f:
        for line in f:
            if line.strip().startswith("%d (gpio%d):" % (pin, pin)):
                drive = None
                if "drive strength (" in line:
                    drive = int(line.split("drive strength (")[1].split(" ")[0])
                return "pull up" in line, drive
    return None, None


def access(pin, new=None):
    """Return the pin's register; write `new` first when given."""
    addr = TLMM_BASE + REG_SIZE * pin
    fd = os.open(MEM, os.O_RDWR | os.O_SYNC)
    try:
        m = mmap.mmap(fd, mmap.PAGESIZE, mmap.MAP_SHARED,
                      mmap.PROT_READ | mmap.PROT_WRITE,
                      offset=addr & ~(mmap.PAGESIZE - 1))
        off = addr & (mmap.PAGESIZE - 1)
        try:
            if new is not None:
                m[off:off + 4] = struct.pack("<I", new)
            return struct.unpack("<I", m[off:off + 4])[0]
        finally:
            m.close()
    finally:
        os.close(fd)


def level(pin):
    """The line's level as the pin controller reads it (io register, bit 0)."""
    addr = TLMM_BASE + REG_SIZE * pin + 4
    fd = os.open(MEM, os.O_RDONLY | os.O_SYNC)
    try:
        m = mmap.mmap(fd, mmap.PAGESIZE, mmap.MAP_SHARED, mmap.PROT_READ,
                      offset=addr & ~(mmap.PAGESIZE - 1))
        off = addr & (mmap.PAGESIZE - 1)
        try:
            return struct.unpack("<I", m[off:off + 4])[0] & 1
        finally:
            m.close()
    finally:
        os.close(fd)


def lines(vals):
    """Levels of both lines: as set, SoC pulling down, no SoC pull."""
    hl = {0: "low", 1: "high"}
    seen = {p: [hl[level(p)]] for p in PINS}
    try:
        for pull in (1, 0):                      # 1 pull-down, 0 none
            for p in PINS:
                access(p, (vals[p] & ~I2C_PULL & ~3) | pull)
            time.sleep(0.02)
            for p in PINS:
                seen[p].append(hl[level(p)])
    finally:
        bad = []
        for p in PINS:
            if access(p, vals[p]) != vals[p]:
                bad.append(p)
    for p in PINS:
        print("gpio%d: as set: %s; SoC pulling down: %s; no SoC pull: %s" % (
            p, seen[p][0], seen[p][1], seen[p][2]))
    for p in PINS:
        print("after   " + describe(p, access(p)))
    if bad:
        print("NOT restored: gpio %s; restart the phone" % ", ".join(map(str, bad)))
    elif all(seen[p][1] == "high" for p in PINS):
        print("Both lines stay high against the SoC's pull-down: "
              "the board holds them up from a live rail.")
    elif all(seen[p][1] == "low" for p in PINS):
        print("Both lines go low with the SoC pulling down: "
              "no powered pull-up on the board.")
    else:
        print("The two lines differ; read the three levels of each.")


def describe(pin, val):
    pull = PULLS[val & 3]
    if val & I2C_PULL:
        pull += " (strong, 2.2 kOhm)" if (val & 3) == 3 else " (strong bit set)"
    elif (val & 3) == 3:
        pull += " (plain)"
    return "gpio%d: register 0x%08x, function %d, drive %d mA, %s" % (
        pin, val, (val >> 2) & 15, (((val >> 6) & 7) + 1) * 2, pull)


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("status", "strong", "plain", "lines"):
        sys.exit(__doc__.strip().split("usage: ")[1].split("\n")[0].join(["usage: ", ""]))
    what = sys.argv[1]
    try:
        vals = {p: access(p) for p in PINS}
    except (OSError, ValueError) as e:
        sys.exit("cannot read the pin registers through %s: %s" % (MEM, e))
    for p in PINS:
        print("before  " + describe(p, vals[p]))
    if what == "status":
        return
    for p in PINS:
        v = vals[p]
        if (v & 3) != 3 or ((v >> 2) & 15) == 0:
            sys.exit("gpio%d is not an I2C line on a pull-up; nothing written" % p)
        try:
            up, drive = kernel_view(p)
        except OSError as e:
            sys.exit("cannot read the kernel's pin listing (%s); nothing written" % e)
        if up is not True or drive != (((v >> 6) & 7) + 1) * 2:
            sys.exit("gpio%d: the register does not agree with the kernel's pin listing; nothing written" % p)
    if what == "lines":
        lines(vals)
        return
    for p in PINS:
        v = vals[p]
        new = (v | I2C_PULL) if what == "strong" else (v & ~I2C_PULL)
        if new != v:
            access(p, new)
    for p in PINS:
        print("after   " + describe(p, access(p)))


if __name__ == "__main__":
    main()
