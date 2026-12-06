#!/bin/sh
# pdx245-mm-crash.sh - one crash of a program (ModemManager unless another
# is named): signal, time, the version that crashed and the crashing
# thread's stack, with function names where an unstripped copy of the same
# build is at hand.
#
# It prints no process number, boot or machine ID, host name or dump file
# name. Run it with sudo, since the dumps of system services belong to root.
#
# usage: sudo sh pdx245-mm-crash.sh [PROGRAM] [SEARCH_DIR] [UNTIL]
#   PROGRAM     default /usr/bin/ModemManager
#   SEARCH_DIR  where build trees are kept, default /home/alarm/Dev
#   UNTIL       take the latest crash recorded before this time, e.g.
#               "2026-12-05 22:45:00"; default: the latest of all
#
# The crash record is read from the journal itself, not through
# "coredumpctl info -1 --until": on the phone's systemd that pair ignores
# the time and always gives the latest crash (found 6 December 2026).
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

set -u
exe=${1:-/usr/bin/ModemManager}
dir=${2:-/home/alarm/Dev}
until=${3:-}
name=$(basename "$exe")

for t in readelf addr2line awk python3 journalctl; do
    command -v "$t" >/dev/null 2>&1 || { echo "missing tool: $t"; exit 1; }
done

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# The crash record. Test hook: MMCRASH_JSON names a file holding one
# journal record in JSON, as "journalctl -a -o json" prints it.
fields=MESSAGE,COREDUMP_SIGNAL_NAME,COREDUMP_SIGNAL,COREDUMP_TIMESTAMP,COREDUMP_PID,COREDUMP_PACKAGE_JSON
if [ -n "${MMCRASH_JSON:-}" ]; then
    cat "$MMCRASH_JSON" > "$tmp/rec"
elif [ -n "$until" ]; then
    journalctl MESSAGE_ID=fc2e22bc6ee647b6b90729ab34a250b1 COREDUMP_EXE="$exe" --until "$until" -r -n 1 -a -o json --output-fields="$fields" --no-pager > "$tmp/rec" 2>/dev/null
else
    journalctl MESSAGE_ID=fc2e22bc6ee647b6b90729ab34a250b1 COREDUMP_EXE="$exe" -r -n 1 -a -o json --output-fields="$fields" --no-pager > "$tmp/rec" 2>/dev/null
fi

# Split the record into small files: signal, time, pid, build, stack.
python3 - "$tmp" "$name" <<'EOF'
import json, os, sys, time
tmp, name = sys.argv[1], sys.argv[2]

def text(v):
    if isinstance(v, list):          # journalctl gives odd bytes as numbers
        return bytes(v).decode("utf-8", "replace")
    return v or ""

try:
    with open(os.path.join(tmp, "rec")) as f:
        rec = json.loads(f.readline() or "{}")
except Exception:
    rec = {}

def put(fn, s):
    with open(os.path.join(tmp, fn), "w") as f:
        f.write(s)

sig = text(rec.get("COREDUMP_SIGNAL_NAME")) or text(rec.get("COREDUMP_SIGNAL"))
put("signal", sig)
ts = text(rec.get("COREDUMP_TIMESTAMP"))
put("epoch", str(int(ts) // 1000000) if ts.isdigit() else "")
put("when", time.strftime("%a %Y-%m-%d %H:%M:%S %Z", time.localtime(int(ts) // 1000000)) if ts.isdigit() else "")
put("pid", text(rec.get("COREDUMP_PID")))
build = ""
try:
    mods = json.loads(text(rec.get("COREDUMP_PACKAGE_JSON")) or "{}").get("modules", {})
    for k, v in mods.items():
        if os.path.basename(k) == name and v.get("buildId"):
            build = v["buildId"]
            break
except Exception:
    pass
put("build", build)
# Only the first stack in the message: that is the thread that crashed.
out, n = [], 0
for line in text(rec.get("MESSAGE")).split("\n"):
    if "Stack trace of thread" in line:
        n += 1
        continue
    if n == 1:
        s = line.strip()
        if s.startswith("#"):
            out.append(s)
        elif not s:
            break
put("stack", "\n".join(out) + ("\n" if out else ""))
EOF

echo "== crash of $name"
if [ ! -s "$tmp/signal" ] && [ ! -s "$tmp/when" ]; then
    echo "no crash record found${until:+ before $until}"
    exit 1
fi
echo "Signal: $(cat "$tmp/signal")"
echo "Timestamp: $(cat "$tmp/when")"
if [ ! -s "$tmp/stack" ]; then
    echo "no stack in the crash record"
    exit 1
fi

buildid() { readelf -n "$1" 2>/dev/null | awk '/Build ID:/ { print $3; exit }'; }

# Which version crashed. A program replaced on disk keeps running as the
# old one until it is restarted, so the installed file does not say.
# ModemManager states its version when it starts: take that line of the
# crashed process. Otherwise fall back on the record's build ID.
same=unknown
pid=$(cat "$tmp/pid")
ver=
if [ -n "${MMCRASH_STARTLINE:-}" ]; then          # test hook
    ver=$(printf '%s\n' "$MMCRASH_STARTLINE" | sed -n 's/.*(version \([^)]*\)) starting.*/\1/p')
elif [ -n "$pid" ]; then
    # Up to the crash only: a later process may have the same number.
    ep=$(cat "$tmp/epoch")
    ver=$(journalctl _PID="$pid" _EXE="$exe" ${ep:+--until "@$ep"} --no-pager -o cat 2>/dev/null | sed -n 's/.*(version \([^)]*\)) starting.*/\1/p' | tail -n 1)
fi
inst=$(pacman -Q modemmanager 2>/dev/null | awk '{ print $2 }')
[ -n "${MMCRASH_INSTALLED:-}" ] && inst=$MMCRASH_INSTALLED   # test hook
want=$(cat "$tmp/build")
have=$(buildid "$exe")
if [ -n "$ver" ]; then
    if [ "$ver" = "$inst" ]; then
        same=yes
        echo "crashed version: $ver, the installed one"
    else
        same=no
        echo "crashed version: $ver; installed now: ${inst:-unknown}"
    fi
elif [ -n "$want" ]; then
    if [ "$want" = "$have" ]; then
        same=yes
        echo "crashed build: the installed one"
    else
        same=no
        echo "crashed build: not the installed one"
    fi
else
    echo "crashed version: not found in the journal; it may not be the installed one"
fi

sym=
if [ "$same" != no ] && [ -d "$dir" ]; then
    [ -n "$want" ] || want=$have
    for c in $(find "$dir" -type f -name "$name" 2>/dev/null); do
        [ "$(buildid "$c")" = "$want" ] || continue
        readelf -S "$c" 2>/dev/null | grep -q '\.symtab' || continue
        sym=$c
        break
    done
fi
if [ -n "$sym" ]; then
    echo "names from: $sym"
    [ "$same" = unknown ] && echo "WARNING: names are right only if the installed version is the one that crashed"
elif [ "$same" = no ]; then
    echo "names: none added, since a build tree of another version would give wrong ones;"
    echo "       names the record itself holds, and the offsets, are shown as they are"
else
    echo "names: no unstripped copy of this build found under $dir"
fi

echo "== stack of the crashing thread"
while IFS= read -r line; do
    off=$(printf '%s\n' "$line" | sed -n "s/.*($name + \(0x[0-9a-f]*\)).*/\1/p")
    if [ -n "$off" ] && [ -n "$sym" ]; then
        fn=$(addr2line -f -e "$sym" "$off" 2>/dev/null | awk 'NR==1 { f=$0 } NR==2 { n=split($0, p, "/"); print f " [" p[n] "]" }')
        printf '%s  => %s\n' "$line" "$fn"
    else
        printf '%s\n' "$line"
    fi
done < "$tmp/stack"

echo "== packages"
pacman -Q modemmanager libmm-glib libqmi libqrtr-glib glib2 2>/dev/null
exit 0
