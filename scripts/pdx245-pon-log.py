#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
#
# pdx245-pon-log.py - read and decode the PMIC's power-on log.
#
# The PMIC (PMK8550) keeps a ring of four-byte entries about power-on, reset
# and fault events in the FIFO part of its memory blocks 5 and 6. Qualcomm's
# downstream kernels print it at every start (drivers/soc/qcom/pmic-pon-log.c);
# mainline has no such driver. From kernel K16 the port's device tree offers
# the two blocks as read-only memory cells, and this script decodes them.
#
# The entry format and the tables of names are taken from that driver as
# published by Sony for the Xperia 1 VI (kernel 69.2.A.2.59,
# drivers/soc/qcom/pmic-pon-log.c; Copyright (c) 2020-2021 The Linux
# Foundation, 2022-2023 Qualcomm Innovation Center, Inc.; GPL-2.0-only),
# which is why this file is GPL-2.0-only and not under the repository's
# usual licence.
#
# Authors: Störm (spoorun), including assistance from Claude.
#
# It only reads. The log holds states, events and reason bits; no serial
# number or other identifier.
#
# Usage:
#   pdx245-pon-log.py            decode the log from the kernel's memory cells
#   pdx245-pon-log.py --all      also print the routine entries
#   pdx245-pon-log.py --save DIR also copy the raw cells into DIR
#   pdx245-pon-log.py --from DIR decode raw cells saved earlier
#   pdx245-pon-log.py --selftest check the decoder against a made-up log

import glob
import os
import sys

REG_SDAM_COUNT = 0x45
REG_FIFO_START = 0x4B
REG_FIFO_END = 0xBF
FIFO_SIZE = REG_FIFO_END - REG_FIFO_START + 1
ENTRY = 4

BLOCKS = (0x7400, 0x7500)
STATE_CELL = "pon-log-state@45,0"
FIFO_CELL = "pon-log-fifo@4b,0"

STATE = {0: "FAULT", 1: "PON", 2: "POFF", 3: "ON", 4: "RESET", 5: "OFF",
         6: "FAULT", 7: "WARM_RESET"}

RESET_TYPE = {1: "WARM_RESET", 4: "SHUTDOWN", 7: "HARD_RESET"}

FAULT1 = ["GP_FAULT0", "GP_FAULT1", "GP_FAULT2", "GP_FAULT3", "MBG_FAULT",
          "OVLO", "UVLO", "AVDD_RB"]
FAULT2 = ["UNKNOWN(0)", "UNKNOWN(1)", "PMIC_RB", "FAULT_N", "FAULT_WATCHDOG",
          "PBS_NACK", "RESTART_PON", "OVERTEMP_STAGE3"]
FAULT3 = ["GP_FAULT4", "GP_FAULT5", "GP_FAULT6", "GP_FAULT7", "GP_FAULT8",
          "GP_FAULT9", "GP_FAULT10", "GP_FAULT11"]
S3_REASON = ["UNKNOWN(0)", "UNKNOWN(1)", "UNKNOWN(2)", "UNKNOWN(3)", "FAULT_N",
             "FAULT_WATCHDOG", "PBS_NACK", "KPDPWR_AND/OR_RESIN"]
PBL_STATUS = ["UNKNOWN(0)", "UNKNOWN(1)", "UNKNOWN(2)", "UNKNOWN(3)",
              "UNKNOWN(4)", "UNKNOWN(5)", "XVDD", "DVDD"]

PON_TRIGGER = {0x0084: "PS_HOLD", 0x0085: "HARD_RESET", 0x0086: "RESIN_N",
               0x0087: "KPDPWR_N", 0x0202: "USB_CHARGER", 0x0621: "RTC_ALARM",
               0x0640: "SMPL", 0x18A0: "USB_CHARGER",
               0x18C0: "PMIC_SID1_GPIO5", 0x2763: "USB_CHARGER",
               0x31C2: "USB_CHARGER", 0x71C2: "USB_CHARGER",
               0x8732: "USB_CHARGER"}

RESET_TRIGGER = {0x0080: "KPDPWR_N_S2", 0x0081: "RESIN_N_S2",
                 0x0082: "KPDPWR_N_AND_RESIN_N_S2", 0x0083: "PMIC_WATCHDOG_S2",
                 0x0084: "PS_HOLD", 0x0085: "SW_RESET",
                 0x0086: "RESIN_N_DEBOUNCE", 0x0087: "KPDPWR_N_DEBOUNCE",
                 0x21E3: "PMIC_SID2_BCL_ALARM", 0x31F5: "PMIC_SID3_BCL_ALARM",
                 0x11D0: "PMIC_SID1_OCP", 0x21D0: "PMIC_SID2_OCP",
                 0x41D0: "PMIC_SID4_OCP", 0x51D0: "PMIC_SID5_OCP"}

# Events the driver prints at information level; the rest are routine.
IMPORTANT = {0x01, 0x06, 0x07, 0x09, 0x0A, 0x0C, 0x20} | set(range(0x10, 0x1D))


def bits(value, names):
    if value == 0:
        return "None"
    return ", ".join(names[i] for i in range(8) if value & (1 << i))


def trigger(data, data1, data0, table):
    if data in table:
        return table[data]
    return "SID=0x%X, PID=0x%02X, IRQ=0x%X" % (data1 >> 4, (data >> 4) & 0xFF,
                                               data0 & 0x7)


def decode(state, event, data1, data0):
    """Return (important, text) for one entry, close to the driver's wording
    (both fault reason words are always printed here)."""
    data = (data1 << 8) | data0
    important = event in IMPORTANT
    if event == 0x01:
        text = "PON Trigger: " + trigger(data, data1, data0, PON_TRIGGER)
    elif event == 0x02:
        text = "OTP Copy Complete: last addr written=0x%04X" % data
    elif event == 0x03:
        text = "Trim Complete: %u bytes written" % data
    elif event == 0x04:
        text = "XVLO Check Complete"
    elif event == 0x05:
        text = "PMICs Detected: SID Mask=0x%04X" % data
    elif event == 0x06:
        text = "Reset Trigger: " + trigger(data, data1, data0, RESET_TRIGGER)
    elif event == 0x07:
        text = "Reset Type: " + RESET_TYPE.get(data0, "UNKNOWN (%u)" % data0)
    elif event == 0x08:
        text = "Warm Reset Count: %u" % data
    elif event == 0x09:
        if not data0 and not data1:
            important = False
        text = "FAULT_REASON1=%s; FAULT_REASON2=%s" % (bits(data0, FAULT1),
                                                      bits(data1, FAULT2))
    elif event == 0x0A:
        if not data0:
            important = False
        text = "FAULT_REASON3=" + bits(data0, FAULT3)
    elif event == 0x0B:
        text = "PBS PC at Fault: 0x%04X" % data
    elif event == 0x0C:
        if not data0 and not data1:
            important = False
        text = "Fundamental Reset: PON_PBL_STATUS=%s; S3_RESET_REASON=%s" % (
            bits(data1, PBL_STATUS), bits(data0, S3_REASON))
    elif event == 0x0D:
        text = "Begin PON Sequence"
    elif event == 0x0E:
        text = "PON Successful"
    elif event == 0x0F:
        text = "Waiting on PS_HOLD"
    elif 0x10 <= event <= 0x1C:
        if not data0 and not data1:
            important = False
        text = "PMIC SID%u FAULT_REASON1=%s; FAULT_REASON2=%s" % (
            event - 0x10 + 1, bits(data0, FAULT1), bits(data1, FAULT2))
    elif event == 0x20:
        if not data:
            important = False
        text = "VREG Check: %sVREG_FAULT detected" % ("" if data else "No ")
    else:
        text = "Unknown Event (0x%02X): data=0x%04X" % (event, data)
    return important, "State=%s; %s" % (
        STATE.get(state, "Unknown (0x%02X)" % state), text)


def parse(state_cell, fifos):
    """state_cell: bytes 0x45..0x47 of block 5; fifos: the FIFO of each block.

    Returns the entries oldest first, as the driver reads them."""
    if len(state_cell) < 3:
        raise ValueError("state cell is %d bytes, 3 expected" % len(state_cell))
    count = state_cell[0] + 1
    addr_end = state_cell[1]
    sdam_end = state_cell[2]
    if count > len(fifos):
        raise ValueError("the PMIC uses %d blocks for the log, %d given"
                         % (count, len(fifos)))
    if not REG_FIFO_START <= addr_end <= REG_FIFO_END:
        raise ValueError("unexpected end address 0x%02X" % addr_end)
    if sdam_end >= count:
        raise ValueError("unexpected end block %d" % sdam_end)
    for fifo in fifos[:count]:
        if len(fifo) != FIFO_SIZE:
            raise ValueError("a FIFO cell is %d bytes, %d expected"
                             % (len(fifo), FIFO_SIZE))
    ring = b"".join(fifos[:count])
    total = len(ring)
    entries = total // ENTRY
    end = sdam_end * FIFO_SIZE + addr_end - REG_FIFO_START
    start = (end - entries * ENTRY) % total
    out = []
    for i in range(entries):
        pos = (start + i * ENTRY) % total
        raw = bytes(ring[(pos + k) % total] for k in range(ENTRY))
        if raw == b"\0\0\0\0":
            continue
        out.append(raw)
    return count, out


def find_cells():
    found = {}
    for dev in sorted(glob.glob("/sys/bus/nvmem/devices/*")):
        reg = None
        for rel in ("of_node/reg", "device/of_node/reg"):
            try:
                with open(os.path.join(dev, rel), "rb") as f:
                    reg = int.from_bytes(f.read()[:4], "big")
                break
            except OSError:
                continue
        if reg in BLOCKS:
            found[reg] = dev
    return found


def read_cell(dev, name):
    with open(os.path.join(dev, "cells", name), "rb") as f:
        return f.read()


def show(state_cell, fifos, show_all):
    count, entries = parse(state_cell, fifos)
    print("PMIC power-on log: %d block(s) in use, %d entries, oldest first"
          % (count, len(entries)))
    shown = 0
    for raw in entries:
        important, text = decode(*raw)
        if important or show_all:
            print("  %s%s" % ("" if important else "  (routine) ", text))
            shown += 1
    if not shown:
        print("  no entry of note; --all prints the routine ones")
    print("Entries printed: %d of %d" % (shown, len(entries)))


def selftest():
    def e(state, event, data):
        return bytes((state, event, data >> 8, data & 0xFF))
    log = [e(3, 0x06, 0x0084), e(4, 0x07, 0x0001), e(7, 0x08, 0x0003),
           e(1, 0x01, 0x0087), e(1, 0x0D, 0), e(1, 0x0E, 0),
           e(3, 0x06, 0x21D0), e(4, 0x07, 0x0007), e(0, 0x09, 0x4040),
           e(0, 0x11, 0x0020), e(1, 0x20, 0x0001), e(1, 0x7F, 0x1234)]
    ring = bytearray(2 * FIFO_SIZE)
    # Write the log so that it ends 6 bytes into block 0: it then starts near
    # the end of block 1 and one entry straddles each block boundary.
    end = 6
    pos = (end - len(log) * ENTRY) % len(ring)
    for raw in log:
        for b in raw:
            ring[pos] = b
            pos = (pos + 1) % len(ring)
    state_cell = bytes((1, REG_FIFO_START + end, 0))
    count, entries = parse(state_cell, [bytes(ring[:FIFO_SIZE]),
                                        bytes(ring[FIFO_SIZE:])])
    assert count == 2, count
    assert entries == log, (entries, log)
    texts = [decode(*raw) for raw in entries]
    want = [(True, "State=ON; Reset Trigger: PS_HOLD"),
            (True, "State=RESET; Reset Type: WARM_RESET"),
            (False, "State=WARM_RESET; Warm Reset Count: 3"),
            (True, "State=PON; PON Trigger: KPDPWR_N"),
            (False, "State=PON; Begin PON Sequence"),
            (False, "State=PON; PON Successful"),
            (True, "State=ON; Reset Trigger: PMIC_SID2_OCP"),
            (True, "State=RESET; Reset Type: HARD_RESET"),
            (True, "State=FAULT; FAULT_REASON1=UVLO; FAULT_REASON2=RESTART_PON"),
            (True, "State=FAULT; PMIC SID2 FAULT_REASON1=OVLO; FAULT_REASON2=None"),
            (True, "State=PON; VREG Check: VREG_FAULT detected"),
            (False, "State=PON; Unknown Event (0x7F): data=0x1234")]
    assert texts == want, texts
    # One block only, not wrapped: unused space reads as zeros and is skipped.
    one = bytearray(FIFO_SIZE)
    one[0:4] = log[0]
    one[4:8] = log[1]
    count, entries = parse(bytes((0, REG_FIFO_START + 8, 0)), [bytes(one)])
    assert count == 1 and entries == log[:2], entries
    for bad in (bytes((1, 0x4A, 0)), bytes((1, 0x4B, 2)), bytes((2, 0x4B, 0))):
        try:
            parse(bad, [bytes(FIFO_SIZE)] * 2)
        except ValueError:
            continue
        raise AssertionError("accepted %r" % (bad,))
    print("selftest passed: %d entries decoded, wrap and limits checked"
          % len(log))


def main(argv):
    show_all = "--all" in argv
    if "--selftest" in argv:
        selftest()
        return 0
    if "--from" in argv:
        d = argv[argv.index("--from") + 1]
        with open(os.path.join(d, "pon-log-state.bin"), "rb") as f:
            state_cell = f.read()
        fifos = []
        for i in range(len(BLOCKS)):
            p = os.path.join(d, "pon-log-fifo%d.bin" % i)
            if os.path.exists(p):
                with open(p, "rb") as f:
                    fifos.append(f.read())
        show(state_cell, fifos, show_all)
        return 0
    cells = find_cells()
    if BLOCKS[0] not in cells:
        print("No memory cell device for PMK8550 block 0x%04x found under "
              "/sys/bus/nvmem/devices. This needs kernel K16 (the device "
              "tree's two nvram nodes) and the nvmem_qcom_spmi_sdam module."
              % BLOCKS[0])
        return 1
    try:
        state_cell = read_cell(cells[BLOCKS[0]], STATE_CELL)
        fifos = [read_cell(cells[b], FIFO_CELL) for b in BLOCKS if b in cells]
    except OSError as err:
        print("Could not read a cell: %s" % err)
        return 1
    if "--save" in argv:
        d = argv[argv.index("--save") + 1]
        os.makedirs(d, mode=0o700, exist_ok=True)
        with open(os.path.join(d, "pon-log-state.bin"), "wb") as f:
            f.write(state_cell)
        for i, fifo in enumerate(fifos):
            with open(os.path.join(d, "pon-log-fifo%d.bin" % i), "wb") as f:
                f.write(fifo)
        print("Raw cells saved in %s" % d)
    try:
        show(state_cell, fifos, show_all)
    except ValueError as err:
        print("Could not decode: %s" % err)
        print("state cell: %s" % state_cell.hex())
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
