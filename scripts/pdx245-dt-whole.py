#!/usr/bin/env python3
"""pdx245-dt-whole.py - Sony's compiled device tree against ours, whole.

Where pdx245-dt-compare.py reads Sony's source files for two columns (pin
pulls, rail voltage limits), this one works on two compiled trees and
compares, for everything both trees describe:

  1. supply rails: voltage limits, starting voltage, starting mode,
     allowed modes, load thresholds, always-on
  2. SoC pins our devices set: function, pull, drive strength, output
     level, against every state Sony's devices in use apply to that pin
  3. serial buses (I2C, SPI, UART, I3C): which are on, speed, and the
     devices on each with their addresses
  4. reserved memory: address, size, mapping
  5. hardware blocks under /soc that are switched on, by address
  6. remote processors: firmware names and memory regions

Sony's tree is built from sonyxperiadev/kernel-copyleft-dts (folder qcom):
the base pineapple-v2.dts with the overlay
pineapple-asahi-pdx245_generic-overlay.dts applied by fdtoverlay, using the
header files of sonyxperiadev/kernel-copyleft. Sony's published tree lacks
one file, pmr735d.dtsi; a stub stands in for it, so nothing about that PMIC
is compared. Nothing is read from a phone.

usage: pdx245-dt-whole.py SONY.dtb OURS.dtb > out.md
needs: the Python package "fdt"

Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.
"""
import re
import sys

import fdt


class N:
    __slots__ = ("path", "name", "props", "kids", "parent", "label")

    def __init__(self, path, name, parent):
        self.path, self.name, self.parent = path, name, parent
        self.props, self.kids, self.label = {}, [], ""


def load(fn):
    d = fdt.parse_dtb(open(fn, "rb").read())
    nodes, byph = {}, {}

    def conv(node, path, parent):
        n = N(path or "/", node.name, parent)
        for p in node.props:
            n.props[p.name] = p
        nodes[n.path] = n
        ph = words(n, "phandle")
        if ph:
            byph[ph[0]] = n
        for c in node.nodes:
            n.kids.append(conv(c, path + "/" + c.name, n))
        return n

    root = conv(d.root, "", None)
    sym = nodes.get("/__symbols__")
    if sym:
        for name, p in sym.props.items():
            v = strs_p(p)
            if v and v[0] in nodes and not nodes[v[0]].label:
                nodes[v[0]].label = name
    return root, nodes, byph


def strs_p(p):
    if isinstance(p, fdt.PropStrings):
        return list(p.data)
    return []


def strs(n, name):
    p = n.props.get(name)
    return strs_p(p) if p is not None else []


def words(n, name):
    p = n.props.get(name)
    if p is None:
        return []
    if isinstance(p, fdt.PropWords):
        return list(p.data)
    if isinstance(p, fdt.PropBytes):
        b = bytes(p.data)
        return [int.from_bytes(b[i:i + 4], "big") for i in range(0, len(b) - 3, 4)]
    if isinstance(p, fdt.PropStrings):
        b = b"".join(s.encode() + b"\0" for s in p.data)
        return [int.from_bytes(b[i:i + 4], "big") for i in range(0, len(b) - 3, 4)]
    return []


def has(n, name):
    return name in n.props


def enabled(n):
    while n is not None:
        s = strs(n, "status")
        if s and s[0] not in ("ok", "okay"):
            return False
        n = n.parent
    return True


def walk(n):
    yield n
    for c in n.kids:
        yield from walk(c)


def who(n):
    return n.label or n.name


# ---------------------------------------------------------------- rails

SONY_MODE = {0: "pass", 1: "retention", 2: "low power", 3: "auto", 4: "high power"}
OUR_MODE = {0: "retention", 1: "low power", 2: "auto", 3: "high power"}


def rails_sony(root):
    out = {}
    for n in walk(root):
        rn = strs(n, "qcom,resource-name")
        if not rn:
            continue
        kids = [c for c in n.kids if has(c, "regulator-name")]
        if not kids:
            continue
        main = [c for c in kids if not re.search(r"[-_](ao|so)$", strs(c, "regulator-name")[0])]
        c = (main or kids)[0]
        modes = words(n, "qcom,supported-modes")
        out[rn[0]] = dict(
            name=strs(c, "regulator-name")[0],
            min=(words(c, "regulator-min-microvolt") or [None])[0],
            max=(words(c, "regulator-max-microvolt") or [None])[0],
            initv=(words(c, "qcom,init-voltage") or [None])[0],
            initm=SONY_MODE.get((words(c, "qcom,init-mode") or [None])[0]),
            modes=[SONY_MODE.get(m, str(m)) for m in modes],
            thresh=words(n, "qcom,mode-threshold-currents"),
            always=has(c, "regulator-always-on") or has(c, "qcom,init-enable"),
            on=enabled(n))
    return out


def rails_ours(root):
    out = {}
    for n in walk(root):
        pid = strs(n, "qcom,pmic-id")
        if not pid:
            continue
        for c in n.kids:
            m = re.match(r"(ldo|smps|bob)(\d+)$", c.name)
            if not m or not has(c, "regulator-name"):
                continue
            kind = {"ldo": "ldo", "smps": "smp", "bob": "bob"}[m.group(1)]
            res = "%s%s%s" % (kind, pid[0], m.group(2))
            im = words(c, "regulator-initial-mode")
            out[res] = dict(
                name=strs(c, "regulator-name")[0],
                min=(words(c, "regulator-min-microvolt") or [None])[0],
                max=(words(c, "regulator-max-microvolt") or [None])[0],
                initm=OUR_MODE.get(im[0]) if im else None,
                modes=[OUR_MODE.get(x, str(x)) for x in words(c, "regulator-allowed-modes")],
                setload=has(c, "regulator-allow-set-load"),
                always=has(c, "regulator-always-on"),
                booton=has(c, "regulator-boot-on"))
    return out


def v(x):
    return "-" if x is None else ("%.3f" % (x / 1e6)).rstrip("0").rstrip(".")


def report_rails(s, o):
    print("## 1. Supply rails\n")
    both = sorted(set(s) & set(o), key=lambda k: (k[-2] if k[-2].isalpha() else k[-3], k))
    diffs = []
    for k in both:
        a, b = s[k], o[k]
        why = []
        if (a["min"], a["max"]) != (b["min"], b["max"]):
            why.append("limits")
        if a["initv"] is not None and b["min"] is not None and not (b["min"] <= a["initv"] <= (b["max"] or b["min"])):
            why.append("Sony's starting voltage outside our limits")
        if a["initm"] and a["initm"] != b["initm"]:
            why.append("starting mode")
        if a["modes"] and sorted(a["modes"]) != sorted(b["modes"]):
            why.append("allowed modes")
        if a["always"] != b["always"]:
            why.append("always-on")
        if why:
            diffs.append((k, a, b, why))
    print("- Rails in both trees: %d. Rails only in Sony's: %d. Only in ours: %d." % (
        len(both), len(set(s) - set(o)), len(set(o) - set(s))))
    print("- Rails in both where something differs: %d.\n" % len(diffs))
    print("| Rail | Sony's name | Ours | Sony: limits, start (V) | Ours: limits (V) | Sony: start mode; modes; thresholds (uA) | Ours: start mode; modes; set-load | Always on (Sony / ours) | Differs in |")
    print("|---|---|---|---|---|---|---|---|---|")
    for k, a, b, why in diffs:
        print("| %s | %s | %s | %s to %s, %s | %s to %s | %s; %s; %s | %s; %s; %s | %s / %s | %s |" % (
            k, a["name"], b["name"], v(a["min"]), v(a["max"]), v(a["initv"]), v(b["min"]), v(b["max"]),
            a["initm"] or "-", ", ".join(a["modes"]) or "-", ", ".join(map(str, a["thresh"])) or "-",
            b["initm"] or "none", ", ".join(b["modes"]) or "-", "yes" if b["setload"] else "no",
            "yes" if a["always"] else "no", "yes" if b["always"] else "no", "; ".join(why)))
    print("\nRails only in Sony's tree (%d): %s\n" % (
        len(set(s) - set(o)), ", ".join("%s (%s)" % (k, s[k]["name"]) for k in sorted(set(s) - set(o)))))
    print("Rails only in ours (%d): %s\n" % (
        len(set(o) - set(s)), ", ".join("%s (%s)" % (k, o[k]["name"]) for k in sorted(set(o) - set(s))) or "none"))


# ----------------------------------------------------------------- pins

def bias(n, sony):
    if has(n, "bias-disable"):
        return "none"
    if has(n, "bias-pull-down"):
        return "pull-down"
    if has(n, "bias-bus-hold"):
        return "keeper"
    if has(n, "bias-pull-up"):
        w = words(n, "bias-pull-up")
        if has(n, "qcom,i2c_pull") or (w and w[0] not in (0, 1)):
            return "strong pull-up"
        return "pull-up"
    return None


def state_pins(st, sony):
    """pin -> dict(function, bias, drive, out) for one state node"""
    res = {}
    for n in walk(st):
        pins = strs(n, "pins")
        if not pins:
            continue
        for p in pins:
            d = res.setdefault(p, {})
            f = strs(n, "function")
            if f:
                d["function"] = f[0]
            b = bias(n, sony)
            if b:
                d["bias"] = b
            ds = words(n, "drive-strength")
            if ds:
                d["drive"] = ds[0]
            if has(n, "output-high"):
                d["out"] = "high"
            if has(n, "output-low"):
                d["out"] = "low"
            if has(n, "input-enable"):
                d.setdefault("out", "input")
    return res


def pin_uses(root, byph, tlmm_compat, sony):
    tl = [n for n in walk(root) if tlmm_compat in strs(n, "compatible")]
    if not tl:
        return {}
    tl = tl[0]
    uses = {}
    for n in walk(root):
        names = strs(n, "pinctrl-names")
        if not enabled(n):
            continue
        i = 0
        while ("pinctrl-%d" % i) in n.props:
            nm = names[i] if i < len(names) else "state%d" % i
            cls = "sleep" if re.search(r"sleep|suspend|off|idle|release|disable", nm) else "active"
            for ph in words(n, "pinctrl-%d" % i):
                st = byph.get(ph)
                if st is None or not st.path.startswith(tl.path + "/"):
                    continue
                for pin, d in state_pins(st, sony).items():
                    uses.setdefault(pin, []).append(dict(d, dev=who(n), state=who(st), cls=cls))
            i += 1
    return uses


def fam(f):
    if not f:
        return "?"
    return "gpio" if f == "gpio" else "other"


def tup(d):
    return (fam(d.get("function")), d.get("bias"), d.get("drive"), d.get("out"))


def show(d):
    return "%s, %s, %s mA%s" % (d.get("function", "function not stated"), d.get("bias") or "pull not stated",
                                d.get("drive", "?"), (", output " + d["out"]) if d.get("out") in ("high", "low") else "")


def report_pins(su, ou):
    print("## 2. SoC pins our devices set, against Sony's devices in use\n")
    rows, same, nosony = [], 0, 0
    for pin in sorted(ou, key=lambda p: int(p[4:]) if p[4:].isdigit() else 999):
        for cls in ("active", "sleep"):
            mine = [d for d in ou[pin] if d["cls"] == cls]
            theirs = [d for d in su.get(pin, []) if d["cls"] == cls]
            if not mine:
                continue
            if not theirs:
                if cls == "active":
                    nosony += 1
                    rows.append((pin, cls, mine, [], "no state from a Sony device in use"))
                continue
            tt = {tup(d) for d in theirs}
            bad = [d for d in mine if tup(d) not in tt]
            if bad:
                what = set()
                for d in bad:
                    for i, lab in enumerate(("function kind", "pull", "drive strength", "output level")):
                        if tup(d)[i] not in {t[i] for t in tt}:
                            what.add(lab)
                rows.append((pin, cls, mine, theirs, ", ".join(sorted(what)) or "combination"))
            else:
                same += 1
    print("- Pins our devices set: %d. Pin states matching one of Sony's: %d. Rows below: %d (of which %d have no state from a Sony device in use).\n" % (
        len(ou), same, len(rows), nosony))
    print("| Pin | State | Ours (device: setting) | Sony's (device: setting) | Differs in |")
    print("|---|---|---|---|---|")
    for pin, cls, mine, theirs, what in rows:
        m = "; ".join(sorted({"%s: %s" % (d["dev"], show(d)) for d in mine}))
        t = "; ".join(sorted({"%s: %s" % (d["dev"], show(d)) for d in theirs})) or "-"
        print("| %s | %s | %s | %s | %s |" % (pin[4:], cls, m, t, what))
    only = sorted(set(su) - set(ou), key=lambda p: int(p[4:]) if p[4:].isdigit() else 999)
    print("\nPins set by a Sony device in use and by none of ours: %d.\n" % len(only))


# ---------------------------------------------------------------- buses

BUS = (("i2c", ("qcom,i2c-geni", "qcom,geni-i2c", "qcom,geni-i2c-master-hub")),
       ("spi", ("qcom,spi-geni", "qcom,geni-spi")),
       ("uart", ("qcom,msm-geni-serial-hs", "qcom,geni-uart", "qcom,geni-debug-uart", "qcom,msm-geni-console")),
       ("i3c", ("qcom,geni-i3c", "qcom,i3c-master")))


def addr(n):
    r = words(n, "reg")
    if not r:
        return None
    ac = 2
    if n.parent is not None:
        w = words(n.parent, "#address-cells")
        if w:
            ac = w[0]
    a = 0
    for x in r[:ac]:
        a = (a << 32) | x
    return a


def buses(root):
    out = {}
    for n in walk(root):
        comp = strs(n, "compatible")
        kind = None
        for k, cs in BUS:
            if any(c in comp for c in cs):
                kind = k
        if not kind or not enabled(n):
            continue
        a = addr(n)
        devs = {}
        for c in n.kids:
            if not has(c, "reg") or not enabled(c):
                continue
            devs[words(c, "reg")[0]] = (strs(c, "compatible") or [c.name])[0]
        sp = words(n, "clock-frequency") or words(n, "qcom,clk-freq-out")
        out[a] = dict(kind=kind, who=who(n), speed=sp[0] if sp else None, devs=devs)
    return out


def report_buses(s, o):
    print("## 3. Serial buses\n")
    print("- Buses switched on: Sony %d, ours %d; in both %d.\n" % (len(s), len(o), len(set(s) & set(o))))
    print("| Address | Kind | Sony (name; speed; devices) | Ours (name; speed; devices) | Note |")
    print("|---|---|---|---|---|")
    for a in sorted(set(s) | set(o)):
        x, y = s.get(a), o.get(a)

        def one(b):
            if not b:
                return "off or not described"
            return "%s; %s; %s" % (b["who"], b["speed"] or "speed not stated",
                                   ", ".join("0x%02x %s" % (k, c) for k, c in sorted(b["devs"].items())) or "no device")
        note = []
        if x and y:
            if x["kind"] != y["kind"]:
                note.append("kind differs")
            if x["speed"] and y["speed"] and x["speed"] != y["speed"]:
                note.append("speed differs")
            if set(x["devs"]) != set(y["devs"]):
                note.append("device addresses differ")
        else:
            note.append("only Sony's" if x else "only ours")
        print("| 0x%x | %s | %s | %s | %s |" % (a, (x or y)["kind"], one(x), one(y), "; ".join(note)))
    print()


# --------------------------------------------------------------- memory

def resmem(nodes):
    out, dyn = {}, []
    rm = nodes.get("/reserved-memory")
    if not rm:
        return out, dyn
    for c in rm.kids:
        r = words(c, "reg")
        if len(r) >= 4:
            a, sz = (r[0] << 32) | r[1], (r[2] << 32) | r[3]
            out[a] = (sz, has(c, "no-map"), who(c))
        elif words(c, "size"):
            sw = words(c, "size")
            dyn.append((who(c), (sw[0] << 32 | sw[1]) if len(sw) > 1 else sw[0]))
    return out, dyn


def report_mem(sn, on):
    s, sd = resmem(sn)
    o, od = resmem(on)
    print("## 4. Reserved memory\n")
    print("- Fixed regions: Sony %d, ours %d; same address in both %d.\n" % (len(s), len(o), len(set(s) & set(o))))
    print("| Address | Sony (name; size; mapped) | Ours (name; size; mapped) | Note |")
    print("|---|---|---|---|")
    for a in sorted(set(s) | set(o)):
        x, y = s.get(a), o.get(a)

        def one(t):
            return "-" if not t else "%s; 0x%x; %s" % (t[2], t[0], "no-map" if t[1] else "mapped")
        note = ""
        if x and y:
            if x[0] != y[0]:
                note = "size differs"
            elif x[1] != y[1]:
                note = "mapping differs"
            else:
                continue
        else:
            note = "only Sony's" if x else "only ours"
        print("| 0x%x | %s | %s | %s |" % (a, one(x), one(y), note))
    print("\nRegions placed by the kernel (no fixed address): Sony %d (%s); ours %d (%s).\n" % (
        len(sd), ", ".join("%s 0x%x" % t for t in sd), len(od), ", ".join("%s 0x%x" % t for t in od) or "none"))


# ------------------------------------------------------------ soc blocks

def blocks(nodes):
    out = {}
    soc = nodes.get("/soc") or nodes.get("/soc@0")
    if not soc:
        return out
    for c in soc.kids:
        if not enabled(c):
            continue
        a = addr(c)
        if a is None:
            continue
        out[a] = ((strs(c, "compatible") or ["?"])[0], who(c))
    return out


def report_blocks(sn, on):
    s, o = blocks(sn), blocks(on)
    print("## 5. Hardware blocks under /soc that are switched on, by address\n")
    print("- Sony %d, ours %d; same address in both %d; only Sony's %d; only ours %d.\n" % (
        len(s), len(o), len(set(s) & set(o)), len(set(s) - set(o)), len(set(o) - set(s))))
    print("Only ours:\n")
    for a in sorted(set(o) - set(s)):
        print("- 0x%x %s (%s)" % (a, o[a][0], o[a][1]))
    print("\nOnly Sony's:\n")
    for a in sorted(set(s) - set(o)):
        print("- 0x%x %s (%s)" % (a, s[a][0], s[a][1]))
    print()


# -------------------------------------------------------------- rprocs

def rprocs(root, byph):
    out = {}
    for n in walk(root):
        comp = strs(n, "compatible")
        if not any(c.endswith("-pas") for c in comp) or not enabled(n):
            continue
        regs = []
        for ph in words(n, "memory-region"):
            m = byph.get(ph)
            if m is not None:
                r = words(m, "reg")
                regs.append("%s 0x%x+0x%x" % (who(m), (r[0] << 32) | r[1], (r[2] << 32) | r[3]) if len(r) >= 4 else who(m))
        out[addr(n)] = dict(comp=comp[0], fw=strs(n, "firmware-name"), regs=regs,
                            extra=sorted(k for k in n.props if k.startswith("qcom,") and k not in ("qcom,smem-states", "qcom,smem-state-names")))
    return out


def report_rprocs(s, o):
    print("## 6. Remote processors\n")
    for a in sorted(set(s) | set(o)):
        x, y = s.get(a), o.get(a)
        print("- 0x%x" % a)
        for lab, t in (("Sony", x), ("ours", y)):
            if t:
                print("  - %s: %s; firmware %s; memory %s; properties %s" % (
                    lab, t["comp"], ", ".join(t["fw"]) or "not named", "; ".join(t["regs"]) or "-", ", ".join(t["extra"]) or "-"))
            else:
                print("  - %s: off or not described" % lab)
    print()


def main():
    sr, sn, sp = load(sys.argv[1])
    orr, on, op = load(sys.argv[2])
    print("# Sony's compiled device tree against ours, whole\n")
    print("Made by scripts/pdx245-dt-whole.py. Do not edit by hand; run the script again.")
    print("Sony's side: the base pineapple-v2 with the pdx245 generic overlay applied; one missing file (pmr735d.dtsi) replaced by a stub.\n")
    report_rails(rails_sony(sr), rails_ours(orr))
    report_pins(pin_uses(sr, sp, "qcom,pineapple-pinctrl", True), pin_uses(orr, op, "qcom,sm8650-tlmm", False))
    report_buses(buses(sr), buses(orr))
    report_mem(sn, on)
    report_blocks(sn, on)
    report_rprocs(rprocs(sr, sp), rprocs(orr, op))


if __name__ == "__main__":
    main()
