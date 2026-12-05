#!/bin/sh
# pdx245-mm-crash.sh - the latest crash of a program (ModemManager unless
# another is named): signal, time and the crashing thread's stack, with
# function names where an unstripped copy of the same build is at hand.
#
# It prints no process number, boot or machine ID, host name or dump file
# name. Run it with sudo, since the dumps of system services belong to root.
#
# usage: sudo sh pdx245-mm-crash.sh [PROGRAM] [SEARCH_DIR] [UNTIL]
#   PROGRAM     default /usr/bin/ModemManager
#   SEARCH_DIR  where build trees are kept, default /home/alarm/Dev
#   UNTIL       take the latest crash before this time, e.g.
#               "2026-12-05 22:45:00"; default: the latest of all
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

set -u
exe=${1:-/usr/bin/ModemManager}
dir=${2:-/home/alarm/Dev}
until=${3:-}
name=$(basename "$exe")

for t in readelf addr2line awk; do
    command -v "$t" >/dev/null 2>&1 || { echo "missing tool: $t"; exit 1; }
done

# Test hook: MMCRASH_INFO names a file holding `coredumpctl info` text.
if [ -n "${MMCRASH_INFO:-}" ]; then
    info=$(cat "$MMCRASH_INFO")
elif [ -n "$until" ]; then
    info=$(coredumpctl info -1 --until "$until" "$exe" --no-pager 2>&1)
else
    info=$(coredumpctl info -1 "$exe" --no-pager 2>&1)
fi

echo "== crash of $name"
printf '%s\n' "$info" | awk '
    /^ *Signal:/    { sub(/^ */, ""); print }
    /^ *Timestamp:/ { sub(/^ */, ""); sub(/ \(.*/, ""); print }'
if ! printf '%s\n' "$info" | grep -q 'Stack trace of thread'; then
    echo "no stack in the crash record; what coredumpctl said:"
    printf '%s\n' "$info" | grep -iE 'no coredumps|not found|missing|inaccessible|truncated' | head -n 5
    exit 1
fi

buildid() { readelf -n "$1" 2>/dev/null | awk '/Build ID:/ { print $3; exit }'; }
want=$(buildid "$exe")
sym=
if [ -n "$want" ] && [ -d "$dir" ]; then
    for c in $(find "$dir" -type f -name "$name" 2>/dev/null); do
        [ "$(buildid "$c")" = "$want" ] || continue
        readelf -S "$c" 2>/dev/null | grep -q '\.symtab' || continue
        sym=$c
        break
    done
fi
if [ -n "$sym" ]; then
    echo "names from: $sym"
    readelf -S "$sym" 2>/dev/null | grep -q '\.debug_info' && echo "(with line numbers)"
else
    echo "names: no unstripped copy of this build found under $dir"
    for c in $(find "$dir" -type f -name "$name" 2>/dev/null); do
        if [ "$(buildid "$c")" = "$want" ]; then m="same build, stripped"; else m="another build"; fi
        echo "  seen: $c ($m)"
    done
fi

echo "== stack of the crashing thread"
# Only the first stack in the record: that is the thread that crashed.
printf '%s\n' "$info" | awk '
    /Stack trace of thread/ { n++; next }
    n == 1 && /^ *#[0-9]+ / { sub(/^ */, ""); print }
    n == 1 && /^ *$/ { exit }' |
while IFS= read -r line; do
    off=$(printf '%s\n' "$line" | sed -n "s/.*($name + \(0x[0-9a-f]*\)).*/\1/p")
    if [ -n "$off" ] && [ -n "$sym" ]; then
        fn=$(addr2line -f -e "$sym" "$off" 2>/dev/null | awk 'NR==1 { f=$0 } NR==2 { n=split($0, p, "/"); print f " [" p[n] "]" }')
        printf '%s  => %s\n' "$line" "$fn"
    else
        printf '%s\n' "$line"
    fi
done

echo "== packages"
pacman -Q modemmanager libmm-glib libqmi libqrtr-glib glib2 2>/dev/null
exit 0
