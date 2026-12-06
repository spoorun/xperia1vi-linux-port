#!/usr/bin/env python3
"""pdx245-dt-compare.py - Sony's device tree against ours, for the Xperia 1 VI:
(a) the pull on every pin (none, pull-up, strong pull-up, pull-down, keeper),
(b) every supply rail's voltage limits.

Sony's side is read from the source files of sonyxperiadev/kernel-copyleft-dts
(branch 69.2.A.2.xxx, folder qcom); ours from compiled device trees, decoded
with dtc. Nothing is read from a phone.

usage: pdx245-dt-compare.py --sony DIR --ours K15.dtb [--next K15a.dtb] > out.md

Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.
"""
import argparse
import glob
import os
import re
import subprocess
import sys


class Node:
    def __init__(self, name, labels=()):
        self.name, self.labels = name, list(labels)
        self.props, self.children, self.parent = {}, [], None

    def walk(self):
        yield self
        for c in self.children:
            yield from c.walk()

    def path(self):
        p, n = [], self
        while n is not None and n.name != "/":
            p.append(n.name)
            n = n.parent
        return "/" + "/".join(reversed(p))


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    text = re.sub(r"//[^\n]*", " ", text)
    return "\n".join(l for l in text.split("\n") if not l.lstrip().startswith("#"))


def parse(text):
    """A small parser for device tree source: nodes, labels, properties."""
    text = strip_comments(text)
    root = Node("<file>")
    stack, buf, i, n = [root], [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '"':
            j = text.find('"', i + 1)
            j = n - 1 if j < 0 else j
            buf.append(text[i:j + 1])
            i = j + 1
            continue
        if c == "{":
            head = "".join(buf).strip()
            buf = []
            parts = [p.strip() for p in head.split(":")]
            node = Node(parts[-1], parts[:-1])
            node.parent = stack[-1]
            stack[-1].children.append(node)
            stack.append(node)
        elif c == "}":
            buf = []
            if len(stack) > 1:
                stack.pop()
        elif c == ";":
            stmt = " ".join("".join(buf).split())
            buf = []
            if stmt and not stmt.startswith("/"):
                if "=" in stmt:
                    k, v = stmt.split("=", 1)
                    stack[-1].props[k.strip().split(":")[-1].strip()] = v.strip()
                else:
                    stack[-1].props[stmt.split(":")[-1].strip()] = True
            elif stmt.startswith("/delete-property/"):
                stack[-1].props.pop(stmt.split()[-1], None)
        else:
            buf.append(c)
        i += 1
    return root


def cells(v):
    if not isinstance(v, str):
        return []
    return [int(x, 0) for x in re.findall(r"\b0x[0-9a-fA-F]+\b|\b\d+\b", re.sub(r'"[^"]*"', "", v))]


def strings(v):
    if not isinstance(v, str):
        return []
    out = []
    for x in re.findall(r'"([^"]*)"', v):
        out.extend(x.split("\\0"))  # dtc prints a string list as one string
    return out


def flat(node):
    """A pin state's properties, with those of its sub-nodes folded in."""
    p = dict(node.props)
    for c in node.children:
        for k, v in c.props.items():
            p.setdefault(k, v)
    return p


def pull_of(p):
    if "bias-disable" in p:
        return "none"
    if "bias-pull-up" in p:
        strong = "qcom,i2c_pull" in p or 2200 in cells(p["bias-pull-up"])
        return "strong pull-up" if strong else "pull-up"
    if "bias-pull-down" in p:
        return "pull-down"
    if "bias-bus-hold" in p:
        return "keeper"
    if "bias-high-impedance" in p:
        return "high impedance"
    return "not stated"


def extra_of(p):
    out = []
    f = strings(p.get("function", ""))
    if f:
        out.append(f[0])
    for k in ("drive-strength", "qcom,drive-strength"):
        if k in p:
            c = cells(p[k])
            out.append("%s mA" % c[0] if c and k == "drive-strength" else "strength " + str(p[k]).strip("<> "))
    for k in ("output-high", "output-low", "input-enable"):
        if k in p:
            out.append(k)
    return ", ".join(out)


def pins_of(p, prefix="gpio"):
    return [int(x) for x in re.findall(prefix + r"(\d+)", str(p.get("pins", "")))]


# ---------------------------------------------------------------- Sony

def sony_read(d):
    files = {}
    for f in sorted(glob.glob(os.path.join(d, "*.dtsi"))):
        files[os.path.basename(f)] = open(f, errors="replace").read()
    return files


def block_ranges(raw, label):
    """Character ranges of the top-level '&label { ... };' blocks."""
    out = []
    for m in re.finditer(r"^&%s\s*\{" % re.escape(label), raw, flags=re.M):
        e = raw.find("\n};", m.end())
        out.append((m.start(), len(raw) if e < 0 else e))
    return out


def sony_pins(files, phone_files):
    """TLMM pins from the phone's own files: {pin: {variant: (pull, extra, file)}},
    names from the comments, and the pins the files leave to Qualcomm's base."""
    pins, names, follow = {}, {}, set()
    for fn in phone_files:
        raw = files[fn]
        for a, b in block_ranges(raw, "tlmm"):
            seg = raw[a:b]
            for m in re.finditer(r"/\*\s*GPIO_(\d+)\s*:\s*(.*?)\s*\*/(\s*/\*\s*Follow QC\s*\*/)?", seg):
                pin, nm = int(m.group(1)), m.group(2)
                if "uspend" not in nm:
                    names.setdefault(pin, nm)
                if m.group(3):
                    follow.add(pin)
        for top in parse(raw).children:
            if top.name != "&tlmm":
                continue
            for nd in top.children:
                lab = (nd.labels or [nd.name])[0]
                m = re.match(r"sm_gpio_(\d+)(?:_(\w+))?$", lab)
                if not m:
                    continue
                p = flat(nd)
                for pin in pins_of(p) or [int(m.group(1))]:
                    pins.setdefault(pin, {})[m.group(2) or "active"] = (pull_of(p), extra_of(p), fn, lab)
    return pins, names, follow - set(pins)


def sony_pin_use(files, names):
    """How each sm_gpio node is used: {label: set of "start-up" / device node names}."""
    use = {}
    for fn in names:
        for nd in parse(files[fn]).walk():
            for k, v in nd.props.items():
                if re.match(r"pinctrl-\d+$", k) and isinstance(v, str):
                    who = "start-up" if nd.name.lstrip("&").startswith("somc_pinctrl") else nd.name.lstrip("&")
                    for lab in re.findall(r"&(sm_gpio_\w+)", v):
                        use.setdefault(lab, set()).add(who)
    return use


def sony_base_states(files, bases=("pineapple-pinctrl.dtsi", "pineapple-nfc-pinctrl.dtsi", "pineapple-kiwi-cnss.dtsi", "pineapple-kiwi-bt.dtsi")):
    """Qualcomm's own files in Sony's tree: {pin: [(state label, pull, extra)]}."""
    out = {}
    tops = []
    for base in bases:
        if base in files:
            tops += [t for t in parse(files[base]).children if t.name == "&tlmm"]
    for top in tops:
        for nd in top.walk():
            if "pins" in nd.props and not any("pins" in c.props for c in nd.children):
                owner = nd if nd.labels else nd.parent
                p = flat(owner) if owner is not nd else dict(nd.props)
                p.update(nd.props)
                lab = (owner.labels or [owner.name])[0]
                for pin in pins_of(nd.props):
                    e = (lab, pull_of(p), extra_of(p))
                    if e not in out.setdefault(pin, []):
                        out[pin].append(e)
    return out


def sony_pmic_pins(files, phone_files):
    out = {}
    for fn in phone_files:
        for top in parse(files[fn]).children:
            m = re.match(r"&(pm\w+)_gpios$", top.name)
            if not m:
                continue
            for nd in top.children:
                lab = (nd.labels or [nd.name])[0]
                g = re.match(r"(pm\w+?)_gpio_(\d+)(?:_(\w+))?$", lab)
                if not g:
                    continue
                p = flat(nd)
                desc = [pull_of(p)]
                for k in ("output-high", "output-low", "input-enable", "drive-push-pull", "drive-open-drain"):
                    if k in p:
                        desc.append(k)
                if "power-source" in p:
                    desc.append("power source %s" % (cells(p["power-source"]) or ["?"])[0])
                if strings(p.get("function", "")):
                    desc.append(strings(p["function"])[0])
                out.setdefault((m.group(1), int(g.group(2))), {})[g.group(3) or "active"] = (", ".join(desc), fn)
    return out


def sony_rails(files, phone_files, base="pineapple-regulators.dtsi"):
    rails, bylabel = {}, {}
    for nd in parse(files[base]).walk():
        if not nd.name.startswith("rpmh-regulator-"):
            continue
        res = (strings(nd.props.get("qcom,resource-name", "")) or [nd.name[15:]])[0]
        subs = [c for c in nd.children if "regulator-name" in c.props]
        if not subs:
            continue
        main = ([c for c in subs if not re.search(r"[-_](ao|so)\d*$", c.name)] or subs)[0]
        r = {"res": res, "name": strings(main.props["regulator-name"])[0], "labels": list(main.labels),
             "props": dict(main.props), "over": [], "level": "level" in main.name or "LEVEL" in str(main.props.get("regulator-min-microvolt", ""))}
        rails[res] = r
        for l in main.labels:
            bylabel[l] = r
    for fn in phone_files:
        for top in parse(files[fn]).children:
            if top.name.startswith("&") and top.name[1:] in bylabel:
                r = bylabel[top.name[1:]]
                r["props"].update(top.props)
                r["over"].append(fn)
    return rails


# ---------------------------------------------------------------- ours

def _num_from_dtc_string(m):
    """dtc prints a 4-byte number as text when its bytes look printable
    (3296000 is 00 32 4b 00, shown as "\\02K"). Turn it back into a cell.
    dtc's own escapes: \\0 is NUL, \\xHH a byte, and the usual C letters."""
    esc = {"a": 7, "b": 8, "t": 9, "n": 10, "v": 11, "f": 12, "r": 13, "\\": 92, '"': 34, "0": 0}
    raw, out, i = m.group(3), bytearray(), 0
    while i < len(raw):
        c = raw[i]
        if c == "\\" and i + 1 < len(raw):
            n = raw[i + 1]
            if n == "x":
                out.append(int(raw[i + 2:i + 4], 16))
                i += 4
                continue
            out.append(esc.get(n, ord(n)))
            i += 2
            continue
        out.append(ord(c))
        i += 1
    out.append(0)  # the string's closing NUL is the number's last byte
    if len(out) % 4:
        return m.group(0)
    words = " ".join("0x%x" % int.from_bytes(out[k:k + 4], "big") for k in range(0, len(out), 4))
    return "%s%s = <%s>;" % (m.group(1), m.group(2), words)


def ours_read(dtb):
    src = subprocess.run(["dtc", "-q", "-I", "dtb", "-O", "dts", dtb], capture_output=True, text=True, check=True).stdout
    src = re.sub(r'(?m)^(\s*)([\w,-]+-(?:microvolt|microamp)) = "((?:[^"\\]|\\.)*)";', _num_from_dtc_string, src)
    root = parse(src).children[0]
    root.name = "/"
    ph = {}
    for nd in root.walk():
        c = cells(nd.props.get("phandle", ""))
        if c:
            ph[c[0]] = nd
    return root, ph


def enabled(nd):
    while nd is not None:
        s = strings(nd.props.get("status", ""))
        if s and s[0] not in ("okay", "ok"):
            return False
        nd = nd.parent
    return True


def ours_states(root, ph, ctrl):
    """Pin states of one controller that an enabled device uses: {pin: [(state, role, pull, extra, user)]}."""
    out = {}
    under = set(id(n) for n in ctrl.walk())
    for nd in root.walk():
        if not enabled(nd):
            continue
        names = strings(nd.props.get("pinctrl-names", ""))
        for k, v in nd.props.items():
            m = re.match(r"pinctrl-(\d+)$", k)
            if not m:
                continue
            idx = int(m.group(1))
            role = names[idx] if idx < len(names) else str(idx)
            for h in cells(v):
                st = ph.get(h)
                if st is None or id(st) not in under:
                    continue
                groups = [st] if "pins" in st.props else [c for c in st.children if "pins" in c.props]
                for g in groups:
                    p = dict(st.props)
                    p.update(g.props)
                    for pin in pins_of(g.props):
                        e = (st.name, role, pull_of(p), extra_of(p), nd.name)
                        if e not in out.setdefault(pin, []):
                            out[pin].append(e)
    return out


def find(root, pred):
    return [n for n in root.walk() if pred(n)]


PMIC_BY_COMPAT = {"qcom,pm8550-gpio": "pm8550", "qcom,pm8550b-gpio": "pm8550b", "qcom,pm8550ve-gpio": "pm8550ve",
                  "qcom,pmk8550-gpio": "pmk8550", "qcom,pmr735d-gpio": "pmr735d", "qcom,pm8010-gpio": "pm8010"}
VS_BY_SID = {"2": "pm8550vs_c", "3": "pm8550vs_d", "4": "pm8550vs_e", "6": "pm8550vs_g"}


def ours_pmic_ctrls(root):
    out = {}
    for nd in root.walk():
        comp = strings(nd.props.get("compatible", ""))
        if "qcom,spmi-gpio" not in comp:
            continue
        sid = nd.parent.name.split("@")[-1] if nd.parent else "?"
        name = VS_BY_SID.get(sid) if "qcom,pm8550vs-gpio" in comp else next((PMIC_BY_COMPAT[c] for c in comp if c in PMIC_BY_COMPAT), None)
        out[name or "pmic@" + sid] = nd
    return out


def ours_rails(root, ph):
    rails = {}
    for nd in root.walk():
        pid = strings(nd.props.get("qcom,pmic-id", ""))
        if not pid:
            continue
        for c in nd.children:
            m = re.match(r"(ldo|smps|bob)(\d+)$", c.name)
            if not m or "regulator-name" not in c.props:
                continue
            res = {"ldo": "ldo", "smps": "smp", "bob": "bob"}[m.group(1)] + pid[0] + m.group(2)
            rails[res] = {"name": strings(c.props["regulator-name"])[0], "props": c.props, "node": c, "users": []}
    byid = {id(r["node"]): r for r in rails.values()}
    for nd in root.walk():
        if not enabled(nd):
            continue
        for k, v in nd.props.items():
            if k.endswith("-supply"):
                for h in cells(v):
                    t = ph.get(h)
                    if t is not None and id(t) in byid and nd.name not in byid[id(t)]["users"]:
                        byid[id(t)]["users"].append(nd.name)
    return rails


# ---------------------------------------------------------------- output

def volts(v):
    c = cells(v) if isinstance(v, str) else []
    if not c:
        return None
    return c[0]


def fmt_v(uv):
    return "—" if uv is None else ("%.3f" % (uv / 1e6)).rstrip("0").rstrip(".")


def rng(p):
    a, b = volts(p.get("regulator-min-microvolt")), volts(p.get("regulator-max-microvolt"))
    if a is None and b is None:
        return None, "—"
    return (a, b), (fmt_v(a) if a == b else "%s to %s" % (fmt_v(a), fmt_v(b)))


def res_key(r):
    m = re.match(r"([a-z]+?)([a-z])(\d+)$", r)
    return (m.group(2), m.group(1), int(m.group(3))) if m else ("~", r, 0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sony", required=True)
    ap.add_argument("--ours", required=True)
    ap.add_argument("--next")
    ap.add_argument("--live-pins", help="text of /sys/kernel/debug/pinctrl/f100000.pinctrl/pinconf-groups")
    ap.add_argument("--live-rails", help="text of /sys/kernel/debug/regulator/regulator_summary")
    ap.add_argument("--live-gpio", help="text of /sys/kernel/debug/gpio")
    ap.add_argument("--live-note", default="", help="when and on what the live readings were taken")
    a = ap.parse_args()

    files = sony_read(a.sony)
    order = ["pineapple-qrd.dtsi", "pineapple-pmic-overlay.dtsi", "pineapple-asahi-common.dtsi", "lxs_touchscreen.dtsi",
             "pineapple-asahi-pdx245_common.dtsi", "somc-charger-asahi-common.dtsi", "somc-charger-asahi-pdx245.dtsi",
             "pineapple-asahi-pdx245_generic.dtsi", "pineapple-audio-qrd.dtsi", "somc-asahi-audio-common.dtsi",
             "somc-asahi-audio-pdx245.dtsi", "somc-asahi-display.dtsi", "pineapple-camera-sensor-asahi-common.dtsi",
             "pineapple-nfc-common.dtsi"]
    phone = [f for f in order if f in files]
    spins, snames, sfollow = sony_pins(files, phone)
    suse = sony_pin_use(files, phone)
    live = {}
    if a.live_pins:
        for line in open(a.live_pins, errors="replace"):
            m = re.match(r"\s*(\d+) \(gpio(\d+)\):\s*(.*)", line)
            if not m:
                continue
            t = m.group(3)
            if "bias disabled" in t:
                lp = "none"
            elif "pull up" in t:
                lp = "strong pull-up" if "(2200 ohms)" in t else "pull-up"
            elif "pull down" in t:
                lp = "pull-down"
            elif "bus hold" in t:
                lp = "keeper"
            else:
                lp = "not stated"
            live[int(m.group(2))] = lp
    liveg = {}
    if a.live_gpio:
        inside = False
        for line in open(a.live_gpio, errors="replace"):
            if line.startswith("gpiochip"):
                inside = "f100000.pinctrl" in line
                continue
            if not inside:
                continue
            m = re.match(r"\s*gpio(\d+)\s*:\s*(.*)", line)
            if not m:
                continue
            t = m.group(2).split()
            if t and t[0] == "egpio":
                liveg[int(m.group(1))] = "egpio"
            elif len(t) >= 2:
                liveg[int(m.group(1))] = (t[0], t[1])  # direction, level
    sbase = sony_base_states(files)
    spmic = sony_pmic_pins(files, phone)
    srails = sony_rails(files, phone)

    root, ph = ours_read(a.ours)
    tlmm = find(root, lambda n: n.name.startswith("pinctrl@f100000"))[0]
    opins = ours_states(root, ph, tlmm)
    orails = ours_rails(root, ph)
    reserved = set()
    rc = cells(tlmm.props.get("gpio-reserved-ranges", ""))
    for s, n in zip(rc[0::2], rc[1::2]):
        reserved.update(range(s, s + n))
    npins = None
    nrails = None
    if a.next:
        root2, ph2 = ours_read(a.next)
        tlmm2 = find(root2, lambda n: n.name.startswith("pinctrl@f100000"))[0]
        npins = ours_states(root2, ph2, tlmm2)
        nrails = ours_rails(root2, ph2)

    def ours_default(tab, pin):
        d = [e for e in tab.get(pin, []) if e[1] in ("default", "0")] or tab.get(pin, [])
        return d

    w = sys.stdout.write
    # ---- pins
    rows, ndiff, nsame, nund, diffs, ldiffs = [], 0, 0, 0, [], []
    nisland = nheld = nlsame = nlnone = 0
    allpins = sorted(set(spins) | set(snames) | set(opins) | reserved)
    for pin in allpins:
        s_dev = s_start = s_unused = None
        bits = []
        if pin in spins:
            v = spins[pin]
            act = v.get("active") or next(iter(v.values()))
            who = suse.get(act[3], set())
            devs = sorted(w_ for w_ in who if w_ != "start-up")
            txt = "%s (%s)" % (act[0], act[1]) if act[1] else act[0]
            if devs:
                s_dev = act[0]
                bits.append("%s, used by %s" % (txt, ", ".join(devs)))
            elif "start-up" in who:
                s_start = act[0]
                bits.append("%s, set at start" % txt)
            else:
                s_unused = act[0]
                bits.append("%s, node not used by anything" % txt)
            sus = v.get("suspend")
            if sus and sus[0] != act[0] and (devs or "start-up" in suse.get(sus[3], set())):
                bits.append("asleep: " + sus[0])
        base = [e for e in sbase.get(pin, []) if not re.search(r"sleep|suspend", e[0])]
        if base and s_dev is None:
            bits.append("Qualcomm's files: " + "; ".join("%s (%s)" % (e[1], e[0]) for e in base[:3]) + (" …" if len(base) > 3 else ""))
        s_txt = "; ".join(bits) if bits else "—"
        base_pulls = sorted(set(e[1] for e in base))

        od = ours_default(opins, pin)
        o_pulls = sorted(set(e[2] for e in od) - {"not stated"}) or sorted(set(e[2] for e in od))
        o_txt = "; ".join(sorted(set("%s (%s, %s)" % (e[2], e[0], e[4]) for e in od if e[2] in o_pulls))[:2]) if od else ("reserved: not touched" if pin in reserved else "not described")
        n_txt = ""
        n_pulls = o_pulls
        if npins is not None:
            nd_ = ours_default(npins, pin)
            n_pulls = sorted(set(e[2] for e in nd_) - {"not stated"}) or sorted(set(e[2] for e in nd_))
            n_txt = "; ".join(n_pulls) if n_pulls != o_pulls else "as K15"
        l_txt = live.get(pin, "") if live else ""
        island = liveg.get(pin) == "egpio"
        if island:
            l_txt = "held by the sensor island, not ours to set"
        elif pin in liveg and l_txt:
            l_txt = "%s, %s %s" % (l_txt, {"in": "input", "out": "output"}.get(liveg[pin][0], liveg[pin][0]), liveg[pin][1])

        def judge(mine):
            if s_dev is not None:
                return ("same" if mine == [s_dev] else "DIFFERS"), s_dev
            if base_pulls and len(mine) == 1 and mine[0] in base_pulls:
                return "same as one of Qualcomm's states", mine[0]
            if s_start is not None:
                return ("same as Sony's start-up setting" if mine == [s_start] else "differs from Sony's start-up setting"), s_start
            if base_pulls:
                return "not among the states of Qualcomm's files; check by hand", "; ".join(base_pulls)
            return "no Sony value in use", None

        if od:
            verdict, ref = judge(o_pulls)
            if verdict.startswith("same"):
                nsame += 1
            elif ref is not None:
                ndiff += 1
                if npins is not None and judge(n_pulls)[0].startswith("same"):
                    verdict += "; same with K15a"
                diffs.append((pin, snames.get(pin, ""), s_txt, "; ".join(o_pulls), verdict))
        elif island:
            verdict = "—"
            nund += 1
            nisland += 1
        elif live and pin in live and pin not in reserved:
            verdict, ref = judge([live[pin]])
            verdict = "live: " + verdict
            drives_low = pin in spins and "output-low" in s_txt.split("; Qualcomm")[0]
            if drives_low and live[pin] == "pull-down" and liveg.get(pin, ("", ""))[0] == "in":
                verdict = "live: held low by a pull-down where Sony drives low"
                nheld += 1
            elif ref is not None and not verdict.startswith("live: same"):
                ldiffs.append((pin, snames.get(pin, ""), s_txt, l_txt, verdict))
            elif ref is not None:
                nlsame += 1
            else:
                nlnone += 1
            nund += 1
        else:
            verdict = "—"
            nund += 1
        rows.append((pin, snames.get(pin, ""), s_txt, o_txt, n_txt, l_txt, verdict))

    # ---- rails
    liver = {}
    if a.live_rails:
        for line in open(a.live_rails, errors="replace"):
            m = re.match(r"\s*(\S+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\S+)\s+(\d+)mV\s+(\d+)mA\s+(\d+)mV\s+(\d+)mV\s*$", line)
            if m:
                liver[m.group(1)] = (int(m.group(6)) * 1000, int(m.group(2)), m.group(5))
    rrows, rdiffs = [], []
    for res in sorted(set(srails) | set(orails), key=res_key):
        s, o = srails.get(res), orails.get(res)
        if s and s["level"]:
            s_txt, s_r = "level-controlled", None
        elif s:
            s_r, s_txt = rng(s["props"])
            iv = volts(s["props"].get("qcom,init-voltage"))
            if iv is not None and s_r and iv != s_r[0]:
                s_txt += " (starts at %s)" % fmt_v(iv)
            if strings(s["props"].get("status", "")) == ["disabled"]:
                s_txt += "; switched off in the phone's file"
            if s["over"]:
                s_txt += " [phone's file]"
        else:
            s_r, s_txt = None, "—"
        if o:
            o_r, o_txt = rng(o["props"])
            users = ", ".join(o["users"][:3]) + (" …" if len(o["users"]) > 3 else "") if o["users"] else "no user in our tree"
        else:
            o_r, o_txt, users = None, "not in our tree", ""
        n_txt = ""
        if nrails is not None and res in nrails:
            n_r, n_t = rng(nrails[res]["props"])
            modes = lambda p: ("high-power only" if "regulator-allow-set-load" not in p else "may drop to low-power")
            if o and (n_r != o_r or modes(nrails[res]["props"]) != modes(o["props"])):
                n_txt = n_t + ", " + modes(nrails[res]["props"])
        if s is None or o is None or s_r is None or o_r is None:
            verdict = "—"
        elif s_r == o_r:
            verdict = "same"
        elif o_r[0] <= s_r[0] and s_r[1] <= o_r[1]:
            verdict = "ours wider"
            rdiffs.append((res, s["name"], s_txt, o["name"], o_txt, users, verdict))
        elif s_r[0] <= o_r[0] and o_r[1] <= s_r[1]:
            verdict = "ours narrower, inside Sony's limits"
            rdiffs.append((res, s["name"], s_txt, o["name"], o_txt, users, verdict))
        elif abs(o_r[0] - s_r[0]) <= 8000 and abs(o_r[1] - s_r[1]) <= 8000:
            verdict = "within one 8 mV step of Sony's"
            rdiffs.append((res, s["name"], s_txt, o["name"], o_txt, users, verdict))
        else:
            verdict = "OUTSIDE Sony's limits"
            rdiffs.append((res, s["name"], s_txt, o["name"], o_txt, users, verdict))
        if verdict != "same" and verdict != "—" and n_txt and s_r and nrails is not None and res in nrails:
            n_r = rng(nrails[res]["props"])[0]
            if n_r == s_r:
                verdict += "; same with K15a"
            elif n_r and abs(n_r[0] - s_r[0]) <= 8000 and abs(n_r[1] - s_r[1]) <= 8000:
                verdict += "; within one step with K15a"
        l_txt = ""
        if o and o["name"] in liver:
            uv, use, mode = liver[o["name"]]
            l_txt = "%s, %s" % (fmt_v(uv), ("in use (%d)" % use) if use else "not in use")
        rrows.append((res, s["name"] if s else "—", s_txt, o["name"] if o else "—", o_txt, users, n_txt, l_txt, verdict))

    w("# Sony's device tree against ours: pin pulls and supply voltages\n\n")
    w("Made by scripts/pdx245-dt-compare.py from Sony's sources (the files given with --sony) and our compiled tree. Do not edit by hand; run the script again.\n\n")
    w("## How to read it\n\n")
    w("- Pull: none (bias-disable), pull-up (weak, the chip's ordinary one), strong pull-up (2.2 kOhm, for I2C), pull-down, keeper, or not stated.\n")
    w("- Sony column: 'used by X' is a state a device applies; 'set at start' is Sony's start-up list (somc_pinctrl), which sets every listed pin once; 'node not used by anything' is a node that exists but nothing applies. Where Sony's file says 'Follow QC' the states of Qualcomm's own files are listed; a pin can have several, for uses this phone may not have.\n")
    w("- Ours: the states our devices apply. A pin we do not describe keeps what the bootloader left; only a live reading shows that.\n")
    w("- Rails: the lowest and highest voltage each tree allows. This is not what each device asks for at run time, which the comparison does not cover.\n")
    if a.live_pins or a.live_rails or a.live_gpio:
        w("- Live columns: the phone's own listings (pinconf-groups, gpio, regulator_summary)%s. For a pin: its pull, direction and level. For a rail: the voltage Linux asks for and whether Linux has it switched on; this is Linux's request, not a measurement on the board. Pins 'held by the sensor island' belong to the sensor processor until a driver of ours claims them.\n" % ((", " + a.live_note) if a.live_note else ""))
    w("- Not covered: drive strength, pin function, sleep states of pins we do not describe, and what Sony's drivers set outside the device tree.\n\n")
    w("## Summary\n\n")
    w("- SoC pins: %d listed. Our tree describes %d through a device in use: %d have the same pull as Sony's, %d differ and %d have no Sony setting in use; %d are not described by us at all (they keep whatever the bootloader set).\n" % (len(rows), len(rows) - nund, nsame, ndiff, len(rows) - nund - nsame - ndiff, nund))
    w("- Supply rails: %d listed; %d have voltage limits that are not identical to Sony's, of which %d lie outside Sony's limits.\n\n" % (len(rrows), len(rdiffs), sum(1 for d in rdiffs if d[6].startswith("OUTSIDE"))))
    w("### Pins we describe whose pull differs\n\n| GPIO | Sony's name | Sony | Ours (K15) | Verdict |\n|---|---|---|---|---|\n")
    for d in diffs:
        w("| %d | %s | %s | %s | %s |\n" % d)
    w("\n### Rails whose voltage limits differ\n\n| Rail | Sony's name | Sony (V) | Our name | Ours (V) | Used in our tree by | Verdict |\n|---|---|---|---|---|---|---|\n")
    for d in rdiffs:
        w("| %s | %s | %s | %s | %s | %s | %s |\n" % d)

    if live:
        w("\nLive reading of the pins we do not describe: %d have the pull Sony's files give; %d are held low by a pull-down where Sony drives them low; %d are held by the sensor island; %d have no Sony setting in use to compare with; %d differ or need a look (table below).\n" % (nlsame, nheld, nisland, nlnone, len(ldiffs)))
    if ldiffs:
        w("\n### Pins we do not describe whose live pull differs from Sony's\n\n| GPIO | Sony's name | Sony | Live on the phone | Verdict |\n|---|---|---|---|---|\n")
        for d in ldiffs:
            w("| %d | %s | %s | %s | %s |\n" % d)
    w("\n## (a) Pull on every SoC pin\n\n")
    w("| GPIO | Sony's name | Sony | Ours (K15) | K15a drafts | Live on the phone | Verdict |\n|---|---|---|---|---|---|---|\n")
    for r in rows:
        w("| %d | %s | %s | %s | %s | %s | %s |\n" % r)

    w("\n## (a2) Pins of the power chips that Sony's phone files set\n\n")
    octrl = ours_pmic_ctrls(root)
    w("| Chip | Pin | Sony | Ours (K15) |\n|---|---|---|---|\n")
    for (chip, pin) in sorted(spmic):
        act = spmic[(chip, pin)].get("active") or next(iter(spmic[(chip, pin)].values()))
        o_txt = "chip not in our tree"
        if chip in octrl:
            st = ours_states(root, ph, octrl[chip]).get(pin, [])
            o_txt = "; ".join("%s (%s, %s)" % (e[2], e[0], e[4]) for e in st[:2]) if st else "not described"
        w("| %s | %d | %s | %s |\n" % (chip, pin, act[0], o_txt))

    w("\n## (b) Voltage limits of every supply rail\n\n")
    w("| Rail | Sony's name | Sony (V) | Our name | Ours (V) | Used in our tree by | K15a drafts | Live on the phone (V) | Verdict |\n|---|---|---|---|---|---|---|---|---|\n")
    for r in rrows:
        w("| %s | %s | %s | %s | %s | %s | %s | %s | %s |\n" % r)


if __name__ == "__main__":
    main()
