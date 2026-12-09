#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Störm
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-campmic-test.py - does the camera power chip answer? (Sony Xperia 1
# VI, pdx245). Written 7 December 2026 by Störm, assisted by Claude Opus 5.5
# (claude.ai). Corrected the same day, twice: the pin settings are read from
# the pinctrl folder's pinconf-groups (the PMIC pin driver writes them there,
# not to pinconf-pins) and else from the GPIO debug file; the driver's padded
# "gpio4 :" is accepted; a line without the settings counts as not read.
#
# The chip: one Dialog (now Renesas) SLG51000 at I2C address 0x75 on the bus
# at 990000 (pins GPIO 72 and 73). It feeds all four cameras (Sony's
# pineapple-camera-sensor-asahi-common.dtsi: every camera's I/O supply is its
# output 7, and its outputs 1, 2, 3, 4 and 6 feed parts of cameras 0, 1 and
# 3). Under Linux it has never answered: its driver's first register read
# gets -6 (no answer to its address), on K15 and K15a.
#
# Sony's tree gives the chip two switched lines, both as fixed regulators:
#   select line   PM8550VS (SPMI unit 3) GPIO 4, Sony's name CAM_PWR_A_CS
#   converter     PM8550VE (SPMI unit 8) GPIO 8, Sony's name EXT_BOB_EN, an
#                 external converter that feeds the chip's input 7
# Our tree has the same two (the select line on the chip's own node, the
# converter as the regulator cam_pmic_vin7). Sony's camera power-up switches
# the select line on, waits 10 ms, and only later asks for output 7, which
# switches the converter on.
#
# What it does:
#   check  reads only: which I2C bus it is, how the bus pins and the two
#          PMIC pins are set, whether the chip's driver is bound, and the
#          converter regulator's state. Nothing is changed.
#   run    after the same checks, reads one byte from every address on that
#          bus (0x08 to 0x77) in these states:
#            A  select line low
#            B  select line high (20 ms after switching)
#            C  select line high and the converter on (20 ms after)
#            D  the other order (added 8 December 2026): converter off and
#               select line low for 500 ms, then the converter on, 50 ms,
#               then the select line high, 20 ms; and once more 200 ms
#               later. The chip's data sheet wants its select line low
#               before its own supply comes up; if that supply is the
#               converter, C broke that rule and D keeps it.
#          and in each case tries the chip's pattern-ID registers (0x1105
#          to 0x1107) at 0x75, the same kind of read its driver makes.
#          For C and D the converter regulator is unbound from its driver,
#          so that its pin is free, and bound again afterwards.
#          At the end: converter off, regulator bound again, select line low.
#
#   readback  K16 only (added 9 December 2026; drafts 0076 and 0089): with
#          the PMIC pin driver's switch read_back_outputs on, the select line
#          is held low for 1 s, raised once, its pad level read, one scan
#          made (and, if the chip answers, its registers 0x1109 and 0x1115
#          read), then taken low again and read; then the converter's
#          enable is raised, read and taken low the same way, its regulator
#          unbound and bound again as in run. Reads only on the bus; the
#          line levels come from the pad, not from the value written.
#
# It refuses to drive a pin unless the pin reads as set by our tree: a normal
# digital pin on power source 1, push-pull (Sony's and our setting). The
# select pin is set only when the chip's driver has been loaded once, so load
# it first:  sudo modprobe slg51000-regulator   (it fails as before).
#
# It prints addresses, register bytes, pin settings and fixed labels only.
# Nothing is written to storage.
#
# Usage (as root):  python3 pdx245-campmic-test.py check | run | readback
#
# Interfaces: /dev/i2c-N (I2C_RDWR), /dev/gpiochipN (GPIO character device,
# version 2), debugfs (pinctrl), sysfs (regulator class, platform bind and
# unbind). Structure sizes and request numbers are those of the 7.3.7 kernel
# headers (gpiochip_info 68 bytes, gpio_v2_line_info 256,
# gpio_v2_line_request 592, gpio_v2_line_values 16, i2c_msg 16).

import ctypes
import errno
import fcntl
import glob
import os
import struct
import sys
import time

BUS_DEVICE = "990000.i2c"
CHIP_ADDR = 0x75
ID_REG = 0x1105            # SLG51000_SYSCTL_PATN_ID_B0; B1 and B2 follow
SELECT = ("pmic@3:gpio@8800", 3, "gpio4", "select line (PM8550VS unit 3, GPIO 4)")
CONVERTER = ("pmic@8:gpio@8800", 7, "gpio8", "converter enable (PM8550VE unit 8, GPIO 8)")
REG_NAME = "cam_pmic_vin7"
FIXED_DRV = "/sys/bus/platform/drivers/reg-fixed-voltage"
READ_BACK = "/sys/module/pinctrl_spmi_gpio/parameters/read_back_outputs"
EXTRA_REGS = ((0x1109, "SYS_CONF_A (own address, bus off bit)"),
              (0x1115, "FAULT_LOG1 (reset reason)"))
DEBUGFS = "/sys/kernel/debug/pinctrl"

# GPIO character device, version 2 (linux/gpio.h)
GPIO_GET_CHIPINFO_IOCTL = 0x8044B401
GPIO_V2_GET_LINEINFO_IOCTL = 0xC100B405
GPIO_V2_GET_LINE_IOCTL = 0xC250B407
GPIO_V2_LINE_GET_VALUES_IOCTL = 0xC010B40E
GPIO_V2_LINE_SET_VALUES_IOCTL = 0xC010B40F
GPIO_V2_LINE_FLAG_USED = 0x1
GPIO_V2_LINE_FLAG_INPUT = 0x4
GPIO_V2_LINE_FLAG_OUTPUT = 0x8
GPIO_V2_LINE_ATTR_ID_OUTPUT_VALUES = 2

# I2C (linux/i2c.h, linux/i2c-dev.h)
I2C_RDWR = 0x0707
I2C_M_RD = 0x0001


class I2cMsg(ctypes.Structure):
    _fields_ = [("addr", ctypes.c_uint16), ("flags", ctypes.c_uint16),
                ("len", ctypes.c_uint16), ("buf", ctypes.POINTER(ctypes.c_uint8))]


class I2cRdwr(ctypes.Structure):
    _fields_ = [("msgs", ctypes.POINTER(I2cMsg)), ("nmsgs", ctypes.c_uint32)]


assert ctypes.sizeof(I2cMsg) == 16 and ctypes.sizeof(I2cRdwr) == 16


def read_text(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return None


def write_text(path, text):
    with open(path, "w") as f:
        f.write(text)


# ---------------------------------------------------------------- I2C ----

def find_bus():
    for dev in sorted(glob.glob("/sys/bus/i2c/devices/i2c-*")):
        if "/%s/" % BUS_DEVICE in os.path.realpath(dev) + "/":
            return int(dev.rsplit("-", 1)[1])
    return None


def i2c_transfer(fd, parts):
    """parts: list of ("w", bytes) or ("r", length). Returns the read bytes."""
    msgs = (I2cMsg * len(parts))()
    bufs = []
    for i, (kind, val) in enumerate(parts):
        if kind == "w":
            buf = (ctypes.c_uint8 * len(val))(*val)
            msgs[i] = I2cMsg(CHIP_ADDR, 0, len(val), buf)
        else:
            buf = (ctypes.c_uint8 * val)()
            msgs[i] = I2cMsg(CHIP_ADDR, I2C_M_RD, val, buf)
        bufs.append(buf)
    data = I2cRdwr(msgs, len(parts))
    fcntl.ioctl(fd, I2C_RDWR, data)
    return [bytes(b) for (k, _), b in zip(parts, bufs) if k == "r"]


def probe_addr(fd, addr):
    """One-byte read at addr. Returns None if it answered, else the errno."""
    buf = (ctypes.c_uint8 * 1)()
    msgs = (I2cMsg * 1)(I2cMsg(addr, I2C_M_RD, 1, buf))
    try:
        fcntl.ioctl(fd, I2C_RDWR, I2cRdwr(msgs, 1))
        return None
    except OSError as e:
        return e.errno


def scan(fd, label):
    found, other = [], {}
    for addr in range(0x08, 0x78):
        err = probe_addr(fd, addr)
        if err is None:
            found.append(addr)
        elif err != errno.ENXIO:
            other.setdefault(err, []).append(addr)
    line = "answers at: " + (" ".join("0x%02x" % a for a in found) if found else "none")
    for err, addrs in sorted(other.items()):
        line += "; error %d (%s) at %d addresses, first 0x%02x" % (
            err, errno.errorcode.get(err, "?"), len(addrs), addrs[0])
    try:
        (ident,) = i2c_transfer(fd, [("w", bytes([ID_REG >> 8, ID_REG & 0xFF])), ("r", 3)])
        line += "; chip at 0x75, pattern ID registers: " + " ".join("0x%02x" % b for b in ident)
    except OSError as e:
        line += "; chip at 0x75 does not answer (error %d, %s)" % (
            e.errno, errno.errorcode.get(e.errno, "?"))
    print("  %s %s" % (label, line))
    return found


# --------------------------------------------------------------- GPIO ----

def find_chip(suffix):
    """The one GPIO chip whose label ends with suffix; (None, None) if there
    is none or more than one."""
    hits = []
    for path in sorted(glob.glob("/dev/gpiochip*")):
        try:
            fd = os.open(path, os.O_RDWR | os.O_CLOEXEC)
        except OSError:
            continue
        buf = bytearray(68)
        try:
            fcntl.ioctl(fd, GPIO_GET_CHIPINFO_IOCTL, buf)
        except OSError:
            os.close(fd)
            continue
        label = bytes(buf[32:64]).split(b"\0", 1)[0].decode(errors="replace")
        if label.endswith(suffix):
            hits.append((fd, path))
        else:
            os.close(fd)
    if len(hits) == 1:
        return hits[0]
    for fd, _ in hits:
        os.close(fd)
    return None, None


def line_info(chip_fd, offset):
    buf = bytearray(256)
    struct.pack_into("<I", buf, 64, offset)
    fcntl.ioctl(chip_fd, GPIO_V2_GET_LINEINFO_IOCTL, buf)
    consumer = bytes(buf[32:64]).split(b"\0", 1)[0].decode(errors="replace")
    (flags,) = struct.unpack_from("<Q", buf, 72)
    used = bool(flags & GPIO_V2_LINE_FLAG_USED)
    direction = "out" if flags & GPIO_V2_LINE_FLAG_OUTPUT else (
        "in" if flags & GPIO_V2_LINE_FLAG_INPUT else "?")
    return used, consumer, direction


def request_output(chip_fd, offset, value):
    req = bytearray(592)
    struct.pack_into("<I", req, 0, offset)
    req[256:256 + 15] = b"pdx245-campmic\0"
    struct.pack_into("<Q", req, 288, GPIO_V2_LINE_FLAG_OUTPUT)
    struct.pack_into("<I", req, 296, 1)                              # num_attrs
    struct.pack_into("<IIQQ", req, 320, GPIO_V2_LINE_ATTR_ID_OUTPUT_VALUES, 0,
                     1 if value else 0, 1)                           # attrs[0]
    struct.pack_into("<I", req, 560, 1)                              # num_lines
    fcntl.ioctl(chip_fd, GPIO_V2_GET_LINE_IOCTL, req)
    (line_fd,) = struct.unpack_from("<i", req, 588)
    return line_fd


def set_value(line_fd, value):
    fcntl.ioctl(line_fd, GPIO_V2_LINE_SET_VALUES_IOCTL,
                struct.pack("<QQ", 1 if value else 0, 1))


def get_value(line_fd):
    """The line's value as the PMIC pin driver reports it: with the K16
    switch read_back_outputs on, the level on the pad."""
    buf = bytearray(struct.pack("<QQ", 0, 1))
    fcntl.ioctl(line_fd, GPIO_V2_LINE_GET_VALUES_IOCTL, buf)
    (bits,) = struct.unpack_from("<Q", buf, 0)
    return bits & 1


# ------------------------------------------------------------ debugfs ----

PIN_NOTES = {}


def pin_setting(chip_suffix, pin_name):
    """The pin's line from the PMIC pin driver, normalised to one space between
    words and "gpioN:" without the driver's padding. Tried in order: the
    pinctrl folder's pinconf-pins, then the GPIO debug file, whose section for
    the chip uses the same driver function (pmic_gpio_config_dbg_show).
    Why it failed is kept in PIN_NOTES for the report."""
    notes = []
    dirs = glob.glob(os.path.join(DEBUGFS, "*" + chip_suffix + "*"))
    notes.append("pinctrl folders matching: %d" % len(dirs))
    if len(dirs) == 1:
        # The PMIC pin driver hands its settings line to the group file only
        # (pinctrl-spmi-gpio.c: pin_config_group_dbg_show); each pin is its
        # own group, "N (gpioM): ...". pinconf-pins holds only the generic
        # part, which was the second fault of 7 December.
        try:
            with open(os.path.join(dirs[0], "pinconf-groups")) as f:
                text = f.read()
            for ln in text.splitlines():
                head = ln.split(":", 1)[0]
                if head.endswith("(%s)" % pin_name) and head.split(" ", 1)[0].isdigit():
                    line = norm(ln.split(":", 1)[1], pin_name)
                    if "vin-" in line:
                        return line
                    notes.append("group line without the driver's settings")
                    break
            else:
                notes.append("pin not listed in pinconf-groups")
        except OSError as e:
            notes.append("pinconf-groups read error %d" % e.errno)
    try:
        with open("/sys/kernel/debug/gpio") as f:
            text = f.read()
        inside = False
        for ln in text.splitlines():
            if ln.startswith("gpiochip"):
                inside = chip_suffix in ln
                continue
            if inside and ln.strip().startswith(pin_name) and \
                    ln.strip()[len(pin_name):].lstrip().startswith(":"):
                line = norm(ln, pin_name)
                if "vin-" in line:
                    return line
                notes.append("GPIO debug line without settings (pin disabled?)")
                break
        notes.append("not found in the GPIO debug file")
    except OSError as e:
        notes.append("GPIO debug file read error %d" % e.errno)
    PIN_NOTES[chip_suffix] = "; ".join(notes)
    return None


def norm(text, pin_name):
    words = " ".join(text.split())
    return words.replace("%s :" % pin_name, "%s:" % pin_name)


def pin_ok(setting, pin_name):
    if not setting:
        return False
    words = setting.split()
    return ("%s:" % pin_name in words and "normal" in words and "vin-1" in words
            and "push-pull" in words)


def bus_pins():
    out = []
    for d in glob.glob(os.path.join(DEBUGFS, "*f100000.pinctrl*")):
        text = read_text(os.path.join(d, "pinmux-pins")) or ""
        for ln in text.splitlines():
            if ln.startswith("pin 72 ") or ln.startswith("pin 73 "):
                out.append(" ".join(ln.split()))
    return out


# --------------------------------------------------------- regulator ----

def find_regulator():
    for d in sorted(glob.glob("/sys/class/regulator/regulator.*")):
        if read_text(os.path.join(d, "name")) == REG_NAME:
            dev = os.path.basename(os.path.realpath(os.path.join(d, "device")))
            return {"state": read_text(os.path.join(d, "state")),
                    "users": read_text(os.path.join(d, "num_users")),
                    "device": dev}
    return None


def find_regulator_device():
    for d in glob.glob("/sys/devices/platform/*cam-pmic-vin7-regulator*"):
        return os.path.basename(d)
    return None


# -------------------------------------------------------------- main ----

def report():
    """Print the state; return a dict of what run() needs."""
    st = {}
    bus = find_bus()
    st["bus"] = bus
    print("== bus %s: %s" % (BUS_DEVICE, "i2c-%d" % bus if bus is not None else "not found"))
    pins = bus_pins()
    for ln in pins or ["bus pins 72 and 73: not readable in debugfs"]:
        print("   " + ln)
    if bus is not None:
        client = "/sys/bus/i2c/devices/%d-%04x" % (bus, CHIP_ADDR)
        drv = os.path.join(client, "driver")
        st["bound"] = os.path.exists(drv)
        print("== chip device %d-%04x: %s; driver bound: %s" % (
            bus, CHIP_ADDR, "present" if os.path.exists(client) else "absent",
            os.path.basename(os.path.realpath(drv)) if st["bound"] else "no"))
    for key, (suffix, offset, pin, label) in (("select", SELECT), ("converter", CONVERTER)):
        setting = pin_setting(suffix, pin)
        st[key + "_ok"] = pin_ok(setting, pin)
        print("== %s: %s" % (label, setting or "setting not readable (%s)" % PIN_NOTES.get(suffix, "")))
        fd, path = find_chip(suffix)
        if fd is None:
            print("   GPIO chip: not found")
            st[key + "_free"] = False
            continue
        used, consumer, direction = line_info(fd, offset)
        os.close(fd)
        st[key + "_free"] = not used
        print("   GPIO line %d on %s: %s%s, %s" % (
            offset, os.path.basename(path), "in use by " if used else "free",
            consumer if used else "", direction))
    reg = find_regulator()
    st["reg"] = reg
    if reg:
        print("== regulator %s: %s, users %s, device %s" % (
            REG_NAME, reg["state"], reg["users"], reg["device"]))
    else:
        print("== regulator %s: not registered (device %s)" % (
            REG_NAME, find_regulator_device() or "not found"))
    return st


def run(st):
    problems = []
    if st.get("bus") is None:
        problems.append("the bus was not found")
    if st.get("bound"):
        problems.append("the chip's driver is bound, so it answers already; nothing to test")
    if not st.get("select_ok"):
        problems.append("the select pin is not set as our tree sets it; "
                        "load the chip's driver once first (sudo modprobe slg51000-regulator)")
    if not st.get("select_free"):
        problems.append("the select line is in use")
    if not st.get("converter_ok"):
        problems.append("the converter pin is not set as our tree sets it")
    reg = st.get("reg")
    if not reg or reg["state"] != "disabled" or reg["users"] != "0":
        problems.append("the converter regulator is not registered, off and unused")
    if problems:
        print("Not run: " + "; ".join(problems) + ".")
        return 1

    bus_fd = os.open("/dev/i2c-%d" % st["bus"], os.O_RDWR | os.O_CLOEXEC)
    sel_chip, _ = find_chip(SELECT[0])
    conv_chip, _ = find_chip(CONVERTER[0])
    sel_line = conv_line = None
    unbound = False
    print("== scans of i2c-%d, one-byte reads at 0x08 to 0x77" % st["bus"])
    try:
        sel_line = request_output(sel_chip, SELECT[1], 0)
        time.sleep(0.02)
        scan(bus_fd, "A, select low:")
        set_value(sel_line, 1)
        time.sleep(0.02)
        scan(bus_fd, "B, select high:")
        write_text(os.path.join(FIXED_DRV, "unbind"), reg["device"])
        unbound = True
        used, consumer, _ = line_info(conv_chip, CONVERTER[1])
        if used:
            print("  C not run: the converter line is still in use (%s)" % consumer)
        else:
            conv_line = request_output(conv_chip, CONVERTER[1], 1)
            time.sleep(0.02)
            scan(bus_fd, "C, select high, converter on:")
            set_value(conv_line, 0)
            set_value(sel_line, 0)
            time.sleep(0.5)
            set_value(conv_line, 1)
            time.sleep(0.05)
            set_value(sel_line, 1)
            time.sleep(0.02)
            scan(bus_fd, "D, converter on first, then select high:")
            time.sleep(0.2)
            scan(bus_fd, "D again, 200 ms later:")
    finally:
        msgs = []
        if conv_line is not None:
            set_value(conv_line, 0)
            os.close(conv_line)
            msgs.append("converter off")
        if unbound:
            try:
                write_text(os.path.join(FIXED_DRV, "bind"), reg["device"])
                msgs.append("regulator bound again")
            except OSError as e:
                msgs.append("regulator NOT bound again (error %d): restart the phone" % e.errno)
        if sel_line is not None:
            set_value(sel_line, 0)
            os.close(sel_line)
            msgs.append("select low")
        os.close(bus_fd)
        for fd in (sel_chip, conv_chip):
            if fd is not None:
                os.close(fd)
        print("== restored: " + ", ".join(msgs))
    time.sleep(0.2)
    reg = find_regulator()
    print("== regulator %s now: %s" % (REG_NAME, "%s, users %s" % (reg["state"], reg["users"])
                                         if reg else "not registered"))
    print("== select pin now: %s" % (pin_setting(SELECT[0], SELECT[2]) or "not readable"))
    print("== converter pin now: %s" % (pin_setting(CONVERTER[0], CONVERTER[2]) or "not readable"))
    return 0


def read_extra(fd):
    """Reads only (agreed 9 December, 3225 a): the chip's own address
    register and its reset-reason log, if it answers."""
    for reg, label in EXTRA_REGS:
        try:
            (val,) = i2c_transfer(fd, [("w", bytes([reg >> 8, reg & 0xFF])), ("r", 1)])
            print("  0x%04x %s: 0x%02x" % (reg, label, val[0]))
        except OSError as e:
            print("  0x%04x %s: no answer (error %d, %s)" % (
                reg, label, e.errno, errno.errorcode.get(e.errno, "?")))


def readback(st):
    """K16 only (drafts 0076 and 0089): the select line's and the
    converter enable's real levels. The select line is held low for 1 s,
    raised once, read, one scan made, and taken low again; then the
    converter's enable is raised, read and taken low, with its regulator
    unbound and bound again as in run. Nothing is written to the chip."""
    problems = []
    if read_text(READ_BACK) != "Y":
        problems.append("the read-back switch is off (%s reads %s)" % (
            READ_BACK, read_text(READ_BACK) or "nothing: not a K16 kernel?"))
    if st.get("bus") is None:
        problems.append("the bus was not found")
    if st.get("bound"):
        problems.append("the chip's driver is bound, so it answers already; nothing to test")
    if not st.get("select_ok"):
        problems.append("the select pin is not set as our tree sets it; "
                        "load the chip's driver once first (sudo modprobe slg51000-regulator)")
    if not st.get("select_free"):
        problems.append("the select line is in use")
    if not st.get("converter_ok"):
        problems.append("the converter pin is not set as our tree sets it")
    reg = st.get("reg")
    if not reg or reg["state"] != "disabled" or reg["users"] != "0":
        problems.append("the converter regulator is not registered, off and unused")
    if problems:
        print("Not run: " + "; ".join(problems) + ".")
        return 1

    bus_fd = os.open("/dev/i2c-%d" % st["bus"], os.O_RDWR | os.O_CLOEXEC)
    sel_chip, _ = find_chip(SELECT[0])
    conv_chip, _ = find_chip(CONVERTER[0])
    sel_line = conv_line = None
    unbound = False
    try:
        sel_line = request_output(sel_chip, SELECT[1], 0)
        time.sleep(1.0)
        print("== select line driven low for 1 s; pad reads %d" % get_value(sel_line))
        set_value(sel_line, 1)
        time.sleep(0.02)
        print("== select line driven high, 20 ms later; pad reads %d" % get_value(sel_line))
        found = scan(bus_fd, "one scan, select high:")
        if CHIP_ADDR in found:
            read_extra(bus_fd)
        print("== select line still driven high; pad reads %d" % get_value(sel_line))
        set_value(sel_line, 0)
        time.sleep(0.02)
        print("== select line driven low again; pad reads %d" % get_value(sel_line))
        os.close(sel_line)
        sel_line = None

        write_text(os.path.join(FIXED_DRV, "unbind"), reg["device"])
        unbound = True
        used, consumer, _ = line_info(conv_chip, CONVERTER[1])
        if used:
            print("== converter not read: its line is still in use (%s)" % consumer)
        else:
            conv_line = request_output(conv_chip, CONVERTER[1], 0)
            time.sleep(0.02)
            print("== converter enable driven low; pad reads %d" % get_value(conv_line))
            set_value(conv_line, 1)
            time.sleep(0.02)
            print("== converter enable driven high, 20 ms later; pad reads %d" % get_value(conv_line))
            set_value(conv_line, 0)
            time.sleep(0.02)
            print("== converter enable driven low again; pad reads %d" % get_value(conv_line))
    finally:
        msgs = []
        if conv_line is not None:
            set_value(conv_line, 0)
            os.close(conv_line)
            msgs.append("converter off")
        if unbound:
            try:
                write_text(os.path.join(FIXED_DRV, "bind"), reg["device"])
                msgs.append("regulator bound again")
            except OSError as e:
                msgs.append("regulator NOT bound again (error %d): restart the phone" % e.errno)
        if sel_line is not None:
            set_value(sel_line, 0)
            os.close(sel_line)
            msgs.append("select low")
        os.close(bus_fd)
        for fd in (sel_chip, conv_chip):
            if fd is not None:
                os.close(fd)
        print("== restored: " + (", ".join(msgs) if msgs else "nothing left to restore"))
    time.sleep(0.2)
    reg = find_regulator()
    print("== regulator %s now: %s" % (REG_NAME, "%s, users %s" % (reg["state"], reg["users"])
                                         if reg else "not registered"))
    print("== select pin now: %s" % (pin_setting(SELECT[0], SELECT[2]) or "not readable"))
    print("== converter pin now: %s" % (pin_setting(CONVERTER[0], CONVERTER[2]) or "not readable"))
    return 0


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("check", "run", "readback"):
        print("usage: sudo python3 pdx245-campmic-test.py check | run | readback")
        return 2
    if os.geteuid() != 0:
        print("Run it with sudo: the I2C bus, the pins and debugfs need root.")
        return 2
    st = report()
    if sys.argv[1] == "run":
        return run(st)
    if sys.argv[1] == "readback":
        return readback(st)
    return 0


if __name__ == "__main__":
    sys.exit(main())
