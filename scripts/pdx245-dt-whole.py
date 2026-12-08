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
  7. rails switched by a pin (fixed regulators): which pin, polarity,
     delays, input, and who uses them
  8. PMIC pins set by devices: function, power source, drive strength
     (as the hardware gets it), output level, pull, drive type
  9. who uses each power-manager rail that both trees describe

Sony's tree is built from sonyxperiadev/kernel-copyleft-dts (folder qcom):
the base pineapple-v2.dts with Sony's chip-level overlays and the pdx245
board overlays applied by fdtoverlay (the list is in
docs/port-against-sony.md), using the header files of
sonyxperiadev/kernel-copyleft. Sony's published tree lacks one file,
pmr735d.dtsi; a stub stands in for it, so nothing about that PMIC is
compared. Nothing is read from a phone.

PMIC drive strength: Sony's header numbers the strengths LOW 1, MEDIUM 2,
HIGH 3, mainline's header HIGH 1, MEDIUM 2, LOW 3; both kernels' pin
drivers (pinctrl-spmi-gpio.c) turn the name into the hardware value
LOW 1, MEDIUM 2, HIGH 3. Section 8 compares the hardware values.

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
    print("Sony's side: the base pineapple-v2 with Sony's chip-level overlays and the pdx245 board overlays applied (list in docs/port-against-sony.md); one missing file (pmr735d.dtsi) replaced by a stub.\n")
    report_rails(rails_sony(sr), rails_ours(orr))
    report_pins(pin_uses(sr, sp, "qcom,pineapple-pinctrl", True), pin_uses(orr, op, "qcom,sm8650-tlmm", False))
    report_buses(buses(sr), buses(orr))
    report_mem(sn, on)
    report_blocks(sn, on)
    report_rprocs(rprocs(sr, sp), rprocs(orr, op))
    report_fixed(fixed_rails(sr, sp, "qcom,pineapple-pinctrl"), fixed_rails(orr, op, "qcom,sm8650-tlmm"))
    report_pmic_pins(pmic_pin_uses(sr, sp, True), pmic_pin_uses(orr, op, False))
    report_rail_users(rail_users(sr, sp, True), rail_users(orr, op, False))


# ------------------------------------------------- 7. rails switched by a pin

NOT_USERS = ("regulator-ocp-notifier",)


def pin_key(byph, spec, tlmm_compat):
    """(controller, pin) for a gpio specifier <phandle pin flags>"""
    if len(spec) < 2:
        return None
    ctl = byph.get(spec[0])
    if ctl is None:
        return None
    if tlmm_compat in strs(ctl, "compatible"):
        return ("SoC", spec[1])
    pm = ctl.parent
    if pm is not None and words(pm, "reg"):
        return ("PMIC bus ID %d" % words(pm, "reg")[0], spec[1])
    return (who(ctl), spec[1])


def users_of(root, phs):
    out = []
    for n in walk(root):
        if not enabled(n) or any(x in n.name for x in NOT_USERS):
            continue
        for pn in n.props:
            if pn.endswith("-supply"):
                w = words(n, pn)
                if w and w[0] in phs:
                    out.append("%s (%s)" % (who(n), pn[:-7]))
    return sorted(set(out))


def fixed_rails(root, byph, tlmm_compat):
    out = {}
    for n in walk(root):
        comp = strs(n, "compatible")
        if not any(c in ("regulator-fixed", "qti-regulator-fixed", "regulator-gpio") for c in comp):
            continue
        if not enabled(n):
            continue
        spec = words(n, "gpio") or words(n, "gpios") or words(n, "enable-gpios")
        key = pin_key(byph, spec, tlmm_compat) if spec else None
        vin = words(n, "vin-supply")
        out[key or ("no pin", who(n))] = dict(
            name=(strs(n, "regulator-name") or [who(n)])[0],
            pol="high" if has(n, "enable-active-high") else "low",
            flags=(spec[2] if len(spec) > 2 else None),
            uv=(words(n, "regulator-min-microvolt") or [None])[0],
            start=(words(n, "startup-delay-us") or [0])[0],
            offon=(words(n, "off-on-delay-us") or [0])[0],
            vin=(strs(byph[vin[0]], "regulator-name") or [who(byph[vin[0]])])[0] if vin and vin[0] in byph else "-",
            always=has(n, "regulator-always-on"),
            users=users_of(root, set(words(n, "phandle"))))
    return out


def fx(d):
    return "%s; %s V; on when %s; start %s us, off-on %s us; input %s%s; users: %s" % (
        d["name"], v(d["uv"]), d["pol"], d["start"], d["offon"], d["vin"],
        "; always on" if d["always"] else "", ", ".join(d["users"]) or "none")


def report_fixed(s, o):
    print("## 7. Rails switched by a pin (fixed regulators)\n")
    ps = {k: d for k, d in s.items() if k[0] != "no pin"}
    po = {k: d for k, d in o.items() if k[0] != "no pin"}
    both = sorted(set(ps) & set(po), key=str)
    print("- Switched by the same pin in both trees: %d. Only in Sony's: %d. Only in ours: %d. Fixed rails with no pin: Sony %d, ours %d.\n" % (
        len(both), len(set(ps) - set(po)), len(set(po) - set(ps)),
        len(s) - len(ps), len(o) - len(po)))
    print("| Pin | Sony's | Ours | Differs in |")
    print("|---|---|---|---|")
    for k in both:
        a, b = ps[k], po[k]
        why = [lab for lab, x in (("voltage", "uv"), ("polarity", "pol"), ("start delay", "start"), ("off-on delay", "offon")) if a[x] != b[x]]
        if not a["users"] or not b["users"]:
            why.append("users on one side only")
        print("| %s %s | %s | %s | %s |" % (k[0], k[1], fx(a), fx(b), ", ".join(why) or "-"))
    for lab, side, other in (("Only in Sony's", ps, po), ("Only in ours", po, ps)):
        ks = sorted(set(side) - set(other), key=str)
        print("\n%s (%d):\n" % (lab, len(ks)))
        for k in ks:
            print("- %s %s: %s" % (k[0], k[1], fx(side[k])))
    print()


# ------------------------------------------------- 8. PMIC pins set by devices

SONY_STRENGTH_HW = {0: 0, 1: 1, 2: 2, 3: 3}   # Sony's header: LOW 1, MED 2, HIGH 3
OUR_STRENGTH_HW = {0: 0, 1: 3, 2: 2, 3: 1}    # mainline's header: HIGH 1, MED 2, LOW 3
HW_NAME = {0: "none", 1: "low", 2: "medium", 3: "high"}


def pmic_state(st, sony):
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
            ps = words(n, "power-source")
            if ps:
                d["source"] = ps[0]
            ds = words(n, "qcom,drive-strength")
            if ds:
                d["strength"] = HW_NAME.get((SONY_STRENGTH_HW if sony else OUR_STRENGTH_HW).get(ds[0]), str(ds[0]))
            for prop, lab in (("output-high", "high"), ("output-low", "low")):
                if has(n, prop):
                    d["out"] = lab
            if has(n, "input-enable") and "out" not in d:
                d["out"] = "input"
            for prop, lab in (("bias-disable", "none"), ("bias-pull-down", "pull-down"), ("bias-pull-up", "pull-up"),
                              ("bias-high-impedance", "high impedance")):
                if has(n, prop):
                    d["bias"] = lab
            for prop, lab in (("drive-push-pull", "push-pull"), ("drive-open-drain", "open drain"), ("drive-open-source", "open source")):
                if has(n, prop):
                    d["type"] = lab
    return res


def pmic_pin_uses(root, byph, sony):
    ctls = {}
    for n in walk(root):
        comp = strs(n, "compatible")
        is_pmic_gpio = "qcom,spmi-gpio" in comp or any(re.match(r"qcom,pm[a-z0-9]+-gpio$", c) for c in comp)
        if is_pmic_gpio and n.parent is not None and words(n.parent, "reg"):
            ctls[n.path] = words(n.parent, "reg")[0]
    uses = {}
    for n in walk(root):
        if not enabled(n):
            continue
        names = strs(n, "pinctrl-names")
        i = 0
        while ("pinctrl-%d" % i) in n.props:
            nm = names[i] if i < len(names) else "state%d" % i
            cls = "sleep" if re.search(r"sleep|suspend|off|idle|release|disable", nm) else "active"
            for ph in words(n, "pinctrl-%d" % i):
                st = byph.get(ph)
                if st is None:
                    continue
                sid = None
                for path, x in ctls.items():
                    if st.path.startswith(path + "/"):
                        sid = x
                if sid is None:
                    continue
                for pin, d in pmic_state(st, sony).items():
                    uses.setdefault((sid, pin), []).append(dict(d, dev=who(n), cls=cls))
            i += 1
    return uses


PKEYS = ("function", "source", "strength", "out", "bias", "type")


def pshow(d):
    return ", ".join("%s %s" % (k, d[k]) for k in PKEYS if k in d) or "nothing stated"


def report_pmic_pins(su, ou):
    print("## 8. PMIC pins set by devices\n")
    rows, same = [], 0
    for key in sorted(ou):
        for cls in ("active", "sleep"):
            mine = [d for d in ou[key] if d["cls"] == cls]
            theirs = [d for d in su.get(key, []) if d["cls"] == cls]
            if not mine:
                continue
            if not theirs:
                rows.append((key, cls, mine, [], "no state from a Sony device in use"))
                continue
            what, unstated = set(), set()
            for d in mine:
                for k in PKEYS:
                    if k not in d:
                        continue
                    stated = {t[k] for t in theirs if k in t}
                    if not stated:
                        unstated.add(k)
                    elif d[k] not in stated:
                        what.add(k)
            if what:
                rows.append((key, cls, mine, theirs, ", ".join(sorted(what))))
            else:
                same += 1
                if unstated:
                    rows.append((key, cls, mine, theirs, "nothing (Sony states no %s)" % ", ".join(sorted(unstated))))
    print("- PMIC pins our devices set: %d. Matching a state of Sony's in everything both state: %d. Rows below: %d (differences, pins Sony sets nowhere, and matches where Sony leaves a setting unstated).\n" % (len(ou), same, len(rows)))
    print("| PMIC bus ID, pin | State | Ours (device: setting) | Sony's (device: setting) | Differs in |")
    print("|---|---|---|---|---|")
    for (sid, pin), cls, mine, theirs, what in rows:
        m = "; ".join(sorted({"%s: %s" % (d["dev"], pshow(d)) for d in mine}))
        t = "; ".join(sorted({"%s: %s" % (d["dev"], pshow(d)) for d in theirs})) or "-"
        print("| %d, %s | %s | %s | %s | %s |" % (sid, pin, cls, m, t, what))
    only = sorted(set(su) - set(ou))
    print("\nPMIC pins set by a Sony device in use and by none of ours (%d):\n" % len(only))
    for key in only:
        ds = su[key]
        print("- %d, %s: %s" % (key[0], key[1], "; ".join(sorted({"%s (%s): %s" % (d["dev"], d["cls"], pshow(d)) for d in ds}))))
    print()


# ------------------------------------------------- 9. who uses each rail in both

def rail_users(root, byph, sony):
    out = {}
    for n in walk(root):
        if sony:
            rn = strs(n, "qcom,resource-name")
            if not rn:
                continue
            kids = [c for c in n.kids if has(c, "regulator-name")]
            if not kids:
                continue
            phs = {words(c, "phandle")[0] for c in kids if words(c, "phandle")}
            out[rn[0]] = users_of(root, phs)
        else:
            pid = strs(n, "qcom,pmic-id")
            if not pid:
                continue
            for c in n.kids:
                m = re.match(r"(ldo|smps|bob)(\d+)$", c.name)
                if not m or not has(c, "regulator-name"):
                    continue
                kind = {"ldo": "ldo", "smps": "smp", "bob": "bob"}[m.group(1)]
                phs = set(words(c, "phandle"))
                out["%s%s%s" % (kind, pid[0], m.group(2))] = users_of(root, phs) if phs else []
    return out


def report_rail_users(s, o):
    print("## 9. Who uses each power-manager rail that both trees describe\n")
    both = sorted(set(s) & set(o))
    none_ours = [k for k in both if s[k] and not o[k]]
    print("- Rails in both: %d. With users in Sony's tree and none in ours: %d. Names of devices differ between the trees, so read the two columns side by side.\n" % (
        len(both), len(none_ours)))
    print("| Rail | Sony's users | Our users |")
    print("|---|---|---|")
    for k in both:
        print("| %s | %s | %s |" % (k, ", ".join(s[k]) or "none", ", ".join(o[k]) or "none"))
    print()


if __name__ == "__main__":
    main()
