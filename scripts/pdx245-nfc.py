#!/usr/bin/env python3
# pdx245-nfc.py - list the kernel's NFC devices and switch one on or off
# (Sony Xperia 1 VI, pdx245), without neard or nfctool.
#
# Why: K15 binds the kernel's nxp-nci driver to the phone's NFC chip, but
# nothing has spoken to the chip yet. Switching the device on makes the
# driver raise the chip's enable line and send it the NFC reset and start-up
# commands; the kernel reports success only if the chip answers them. That
# answers "does the chip answer?" (Roadmap 34v ii). "up" starts no card search;
# "poll" does (added 10 December 2026): it switches the chip's radio field on
# and reports the kind of tag or card held against the phone.
#
# Needs: python3 only. "status" runs as any user; "up", "down" and "poll" need
# root (the kernel's rule for these commands).
#
#   python3 pdx245-nfc.py status        list the devices
#   sudo python3 pdx245-nfc.py up       switch device 0 on (waits up to 30 s)
#   sudo python3 pdx245-nfc.py down     switch device 0 off
#   ... up 1 / down 1                   another device number
#   sudo python3 pdx245-nfc.py poll [N] [SECONDS]
#                                       search for a tag for up to SECONDS
#                                       (default 20) on device N (default 0);
#                                       the device must be on already
#
# What it changes: "up" and "down" change the NFC device's power state
# until the next change or restart. "poll" keeps the radio field on until a
# tag answers or the time is up, then stops the search; it sends nothing to
# the tag beyond the search itself and reads no data from it. Nothing is
# written to storage.
#
# What "poll" prints: the tag's kind (the protocols it answers and its two
# type bytes, SENS_RES and SEL_RES) and the LENGTH of each identifier. The
# identifiers themselves (NFCID1, the type B and F answers, the ISO 15693
# UID, the ATS) are never printed.
#
# It talks to the kernel's NFC family over generic netlink (the interface
# neard uses): linux/nfc.h, NFC_CMD_GET_DEVICE, NFC_CMD_DEV_UP,
# NFC_CMD_DEV_DOWN, NFC_CMD_START_POLL, NFC_CMD_STOP_POLL and
# NFC_CMD_GET_TARGET (numbers read from include/uapi/linux/nfc.h of Linux
# 7.3.7; behaviour from net/nfc/netlink.c and net/nfc/core.c).

import errno
import glob
import os
import socket
import struct
import sys
import time

NETLINK_GENERIC = 16
NLM_F_REQUEST, NLM_F_ACK, NLM_F_DUMP = 0x01, 0x04, 0x300
NLMSG_ERROR, NLMSG_DONE = 2, 3
GENL_ID_CTRL = 16
CTRL_CMD_GETFAMILY = 3
CTRL_ATTR_FAMILY_ID, CTRL_ATTR_FAMILY_NAME = 1, 2

NFC_GENL_VERSION = 1
NFC_CMD_GET_DEVICE, NFC_CMD_DEV_UP, NFC_CMD_DEV_DOWN = 1, 2, 3
NFC_ATTR_DEVICE_INDEX, NFC_ATTR_DEVICE_NAME, NFC_ATTR_PROTOCOLS = 1, 2, 3
NFC_ATTR_DEVICE_POWERED = 12
NFC_CMD_START_POLL, NFC_CMD_STOP_POLL, NFC_CMD_GET_TARGET = 6, 7, 8
NFC_ATTR_TARGET_INDEX, NFC_ATTR_TARGET_SENS_RES, NFC_ATTR_TARGET_SEL_RES = 4, 5, 6
NFC_ATTR_TARGET_NFCID1, NFC_ATTR_TARGET_SENSB_RES, NFC_ATTR_TARGET_SENSF_RES = 7, 8, 9
NFC_ATTR_TARGET_ISO15693_UID, NFC_ATTR_TARGET_ATS = 27, 32
# Protocol numbers (bit positions in a protocol mask), linux/nfc.h.
NFC_PROTOCOLS = {1: "Jewel/Topaz (type 1)", 2: "MIFARE (type 2)",
                 3: "FeliCa (type 3)", 4: "ISO 14443-4 type A (type 4A)",
                 5: "NFC-DEP (phone to phone)", 6: "ISO 14443-4 type B (type 4B)",
                 7: "ISO 15693 (type 5)"}
NFC_PROTO_NFC_DEP = 5

EXTRA_ERRNO = {132: "ERFKILL (the NFC radio switch is off)"}


def attr(kind, payload):
    length = 4 + len(payload)
    return struct.pack("HH", length, kind) + payload + b"\0" * (-length % 4)


def parse_attrs(data):
    out = {}
    while len(data) >= 4:
        length, kind = struct.unpack_from("HH", data)
        if length < 4:
            break
        out[kind & 0x3FFF] = data[4:length]
        data = data[(length + 3) & ~3:]
    return out


class Genl:
    def __init__(self, timeout):
        self.sock = socket.socket(socket.AF_NETLINK, socket.SOCK_RAW,
                                  NETLINK_GENERIC)
        self.sock.bind((0, 0))
        self.sock.settimeout(timeout)
        self.seq = 0

    def request(self, family, cmd, version, attrs, flags):
        """Send one request; return (error number, list of attribute sets)."""
        self.seq += 1
        body = struct.pack("BBH", cmd, version, 0) + attrs
        msg = struct.pack("IHHII", 16 + len(body), family,
                          NLM_F_REQUEST | flags, self.seq, 0) + body
        self.sock.send(msg)
        replies = []
        while True:
            data = self.sock.recv(65536)
            while len(data) >= 16:
                length, kind, mflags, seq, _pid = struct.unpack_from("IHHII", data)
                if length < 16:
                    return -errno.EBADMSG, replies
                payload, data = data[16:length], data[(length + 3) & ~3:]
                if seq != self.seq:
                    continue
                if kind == NLMSG_ERROR:
                    return struct.unpack_from("i", payload)[0], replies
                if kind == NLMSG_DONE:
                    return 0, replies
                replies.append(parse_attrs(payload[4:]))
            if replies and not flags & (NLM_F_DUMP | NLM_F_ACK):
                return 0, replies

    def family_id(self, name):
        err, replies = self.request(
            GENL_ID_CTRL, CTRL_CMD_GETFAMILY, 1,
            attr(CTRL_ATTR_FAMILY_NAME, name.encode() + b"\0"), NLM_F_ACK)
        for reply in replies:
            if CTRL_ATTR_FAMILY_ID in reply:
                return struct.unpack("H", reply[CTRL_ATTR_FAMILY_ID][:2])[0]
        raise OSError(-err if err else errno.ENOENT,
                      "the kernel has no '%s' family (is the nfc module loaded?)" % name)


def errname(err):
    num = -err
    if num in EXTRA_ERRNO:
        return "error %d, %s" % (num, EXTRA_ERRNO[num])
    return "error %d, %s (%s)" % (num, errno.errorcode.get(num, "?"), os.strerror(num))


def rfkill_lines():
    lines = []
    for path in sorted(glob.glob("/sys/class/rfkill/rfkill*")):
        try:
            with open(path + "/type") as f:
                if f.read().strip() != "nfc":
                    continue
            vals = []
            for name in ("name", "soft", "hard"):
                with open("%s/%s" % (path, name)) as f:
                    vals.append("%s=%s" % (name, f.read().strip()))
            lines.append("radio switch %s: %s" % (os.path.basename(path), " ".join(vals)))
        except OSError as exc:
            lines.append("radio switch %s: unreadable (%s)" % (os.path.basename(path), exc))
    return lines or ["radio switch: none of type nfc"]


def show_devices(genl, family):
    err, replies = genl.request(family, NFC_CMD_GET_DEVICE, NFC_GENL_VERSION,
                                b"", NLM_F_DUMP)
    if err:
        print("listing devices failed: " + errname(err))
        return 1
    if not replies:
        print("no NFC device")
    for dev in replies:
        index = struct.unpack("I", dev[NFC_ATTR_DEVICE_INDEX][:4])[0] \
            if NFC_ATTR_DEVICE_INDEX in dev else "?"
        name = dev.get(NFC_ATTR_DEVICE_NAME, b"?").split(b"\0")[0].decode(errors="replace")
        powered = dev[NFC_ATTR_DEVICE_POWERED][0] if NFC_ATTR_DEVICE_POWERED in dev else "?"
        protocols = "0x%x" % struct.unpack("I", dev[NFC_ATTR_PROTOCOLS][:4])[0] \
            if NFC_ATTR_PROTOCOLS in dev else "?"
        print("device %s: name=%s powered=%s protocols=%s" % (index, name, powered, protocols))
    for line in rfkill_lines():
        print(line)
    return 0


def u32(reply, kind):
    return struct.unpack("I", reply[kind][:4])[0] if kind in reply else None


def device(genl, family, index):
    """The attributes of device INDEX, or None."""
    err, replies = genl.request(family, NFC_CMD_GET_DEVICE, NFC_GENL_VERSION,
                                b"", NLM_F_DUMP)
    for dev in replies:
        if u32(dev, NFC_ATTR_DEVICE_INDEX) == index:
            return dev
    return None


def targets(genl, family, index):
    """(error number, list of targets) as the kernel holds them now."""
    return genl.request(family, NFC_CMD_GET_TARGET, NFC_GENL_VERSION,
                        attr(NFC_ATTR_DEVICE_INDEX, struct.pack("I", index)),
                        NLM_F_DUMP)


def protocol_names(mask):
    names = [name for bit, name in sorted(NFC_PROTOCOLS.items()) if mask & (1 << bit)]
    return ", ".join(names) if names else "none"


def describe_target(tgt):
    """Lines for one target: its kind, and only the length of each identifier."""
    lines = []
    index = u32(tgt, NFC_ATTR_TARGET_INDEX)
    mask = u32(tgt, NFC_ATTR_PROTOCOLS) or 0
    lines.append("target %s: protocols 0x%x (%s)" % (index, mask, protocol_names(mask)))
    if NFC_ATTR_TARGET_SENS_RES in tgt:
        lines.append("  SENS_RES 0x%04x" % struct.unpack("H", tgt[NFC_ATTR_TARGET_SENS_RES][:2])[0])
    if NFC_ATTR_TARGET_SEL_RES in tgt:
        lines.append("  SEL_RES 0x%02x" % tgt[NFC_ATTR_TARGET_SEL_RES][0])
    for kind, label in ((NFC_ATTR_TARGET_NFCID1, "NFCID1"),
                        (NFC_ATTR_TARGET_SENSB_RES, "type B answer"),
                        (NFC_ATTR_TARGET_SENSF_RES, "type F answer"),
                        (NFC_ATTR_TARGET_ISO15693_UID, "ISO 15693 UID"),
                        (NFC_ATTR_TARGET_ATS, "ATS")):
        if kind in tgt:
            lines.append("  %s: %d bytes (not shown)" % (label, len(tgt[kind])))
    return lines


def poll(genl, family, index, seconds):
    dev = device(genl, family, index)
    if dev is None:
        print("no NFC device %d" % index)
        return 1
    if not (NFC_ATTR_DEVICE_POWERED in dev and dev[NFC_ATTR_DEVICE_POWERED][0]):
        print("device %d is off: switch it on first (up)" % index)
        return 1
    # Tags and cards only: leave out the phone-to-phone protocol, which makes
    # the kernel set extra parameters first.
    mask = (u32(dev, NFC_ATTR_PROTOCOLS) or 0) & ~(1 << NFC_PROTO_NFC_DEP)
    if not mask:
        print("device %d offers no tag protocol" % index)
        return 1
    err, before = targets(genl, family, index)
    if err:
        print("reading the target list failed: " + errname(err))
        return 1
    known = set(u32(t, NFC_ATTR_TARGET_INDEX) for t in before)
    err, _ = genl.request(family, NFC_CMD_START_POLL, NFC_GENL_VERSION,
                          attr(NFC_ATTR_DEVICE_INDEX, struct.pack("I", index)) +
                          attr(NFC_ATTR_PROTOCOLS, struct.pack("I", mask)),
                          NLM_F_ACK)
    if err:
        print("starting the search failed: " + errname(err))
        return 1
    print("searching for up to %d s with protocols 0x%x (%s)" % (seconds, mask, protocol_names(mask)))
    print("hold a tag or card flat against the back of the phone now ...")
    sys.stdout.flush()
    found, end = [], time.monotonic() + seconds
    try:
        while time.monotonic() < end and not found:
            time.sleep(0.25)
            err, now = targets(genl, family, index)
            if err:
                print("reading the target list failed: " + errname(err))
                break
            found = [t for t in now if u32(t, NFC_ATTR_TARGET_INDEX) not in known]
    except KeyboardInterrupt:
        print("interrupted")
    finally:
        if not found:
            # Still searching (or failed): stop the search. Once a tag is
            # found the kernel has ended the search itself, and a stop would
            # be refused with EINVAL.
            err, _ = genl.request(family, NFC_CMD_STOP_POLL, NFC_GENL_VERSION,
                                  attr(NFC_ATTR_DEVICE_INDEX, struct.pack("I", index)),
                                  NLM_F_ACK)
            print("search stopped" if not err else "stopping the search: " + errname(err))
    if not found:
        print("no tag answered within %d s" % seconds)
        return 1
    print("found %d target(s)" % len(found))
    for tgt in found:
        for line in describe_target(tgt):
            print(line)
    return 0


def main(argv):
    action = argv[1] if len(argv) > 1 else "status"
    usage = "usage: pdx245-nfc.py status | up [N] | down [N] | poll [N] [SECONDS]"
    if action not in ("status", "up", "down", "poll"):
        print(usage)
        return 2
    try:
        index = int(argv[2]) if len(argv) > 2 else 0
        seconds = int(argv[3]) if len(argv) > 3 else 20
    except ValueError:
        print(usage)
        return 2
    if not 1 <= seconds <= 120:
        print("SECONDS must be between 1 and 120")
        return 2
    try:
        genl = Genl(30)
        family = genl.family_id("nfc")
    except OSError as exc:
        print("cannot reach the kernel's NFC interface: %s" % exc)
        return 1
    if action == "status":
        return show_devices(genl, family)
    if action == "poll":
        try:
            return poll(genl, family, index, seconds)
        except socket.timeout:
            print("no answer from the kernel within 30 s")
            return 1
    cmd = NFC_CMD_DEV_UP if action == "up" else NFC_CMD_DEV_DOWN
    print("switching device %d %s ..." % (index, "on" if action == "up" else "off"))
    try:
        err, _ = genl.request(family, cmd, NFC_GENL_VERSION,
                              attr(NFC_ATTR_DEVICE_INDEX, struct.pack("I", index)),
                              NLM_F_ACK)
    except socket.timeout:
        print("no answer from the kernel within 30 s")
        return 1
    if err:
        print("refused or failed: " + errname(err))
    else:
        print("done: the kernel reports success")
    show_devices(genl, family)
    return 1 if err else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
