#!/bin/sh
# pdx245-timeline.sh - one line per event from the journal, time first:
# USB link lost and gained, display and USB controller errors, the test
# rail's mode, NetworkManager's and ModemManager's modem states, Wi-Fi's
# state in NetworkManager,
# Limit (7 December 2026): the lines of the first seconds of each start carry
# the date the clock had before it was set (10 November 2026 on this phone),
# so a window given by date does not hold them; a host-mode switch during
# start-up, for one, is not seen here.
# the phone's own USB port turning host and back (HOST-ON, HOST-OFF: the
# kernel registers a USB bus only while the phone is the host),
# ModemManager leaving, returning and crashing, each change of the battery's
# state or of the charger Android sees (its battery line: BATT), the system
# being asked to
# sleep and to wake (NetworkManager's lines) and the kernel going into and
# coming out of sleep, and the test commands run
# with sudo (qmicli, pdx245-nfc.py, modprobe, the bind file, systemctl).
#
# It prints times, fixed labels and those command lines only; no address,
# name or number from any other log line.
#
# usage: sh pdx245-timeline.sh "SINCE" ["UNTIL"]
#   e.g. sh pdx245-timeline.sh "2026-12-05 22:30:00"
#   With - as SINCE it reads journal text from standard input (for tests).
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

set -u
since=${1:?usage: pdx245-timeline.sh SINCE [UNTIL]}
until=${2:-}

if [ "$since" = "-" ]; then
    src() { cat; }
elif [ -n "$until" ]; then
    src() { journalctl --since "$since" --until "$until" --no-pager -o short; }
else
    src() { journalctl --since "$since" --no-pager -o short; }
fi

src | awk '
    function state(s) { sub(/ \(reason.*/, "", s); sub(/\).*/, "", s); gsub(/ /, "", s); return s }
    /healthd: battery / {
        st = ""; chg = "none"; lv = "?"
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^st=[0-9]+$/) st = substr($i, 4) + 0
            if ($i ~ /^l=[0-9]+$/)  lv = substr($i, 3)
            if ($i ~ /^chg=/) {
                c = substr($i, 5); chg = ""
                if (c ~ /a/) chg = chg "mains "
                if (c ~ /u/) chg = chg "usb "
                if (c ~ /w/) chg = chg "wireless "
                if (chg == "") chg = "none"
                sub(/ $/, "", chg)
            }
        }
        sn = (st == 2 ? "charging" : st == 3 ? "discharging" : st == 4 ? "not-charging" : st == 5 ? "full" : "unknown")
        key = sn "/" chg
        if (key != lastbatt) { print $3, "BATT", sn ", charger " chg ", " lv " %"; lastbatt = key }
        next
    }
    /kernel: xhci-hcd .*new USB bus registered/      { print $3, "HOST-ON"; next }
    /kernel: xhci-hcd .*USB bus [0-9]+ deregistered/ { print $3, "HOST-OFF"; next }
    /usb0: Lost carrier/   { print $3, "USB-LOST"; next }
    /usb0: Gained carrier/ { print $3, "USB-GAINED"; next }
    /dsi_err_worker: status/ { print $3, "DISPLAY-ERR"; next }
    /dwc3/ && /-110|STALL/ { print $3, "DWC3-ERR"; next }
    /kernel: PM: suspend entry/ { print $3, "SLEEP-IN"; next }
    /kernel: PM: suspend exit/  { print $3, "SLEEP-OUT"; next }
    /kernel: PM: Some devices failed to suspend/ { print $3, "SLEEP-FAILED"; next }
    /NetworkManager\[/ && /sleep: sleep requested/ { print $3, "SLEEP-ASKED"; next }
    /NetworkManager\[/ && /sleep: wake requested/  { print $3, "WAKE-ASKED"; next }
    /RAIL (idle|normal)/   { print $3, "RAIL-" $NF; next }
    / sudo\[[0-9]+\]:/ && /COMMAND=/ {
        if ($0 !~ /qmicli|pdx245-nfc|slg51000|modprobe|systemctl/) next
        t = $3; c = $0; sub(/.*COMMAND=/, "", c)
        if (c ~ /qmicli/) { n = split(c, a, " "); c = "qmicli " a[n] }
        print t, "CMD", substr(c, 1, 80); next
    }
    /NetworkManager\[/ && /device \(qrtr0\): state change: / {
        s = $0; sub(/.*state change: /, "", s); print $3, "NM", state(s); next
    }
    /NetworkManager\[/ && /device \(wlan0\): state change: / {
        s = $0; sub(/.*state change: /, "", s); print $3, "WIFI", state(s); next
    }
    /ModemManager no longer available/ { print $3, "MM-GONE"; next }
    /ModemManager now available/       { print $3, "MM-BACK"; next }
    /\(ModemManager\) of user [0-9]+ dumped core/ { print $3, "MM-CRASH"; next }
    /ModemManager\[/ && /\] state changed \(/ {
        s = $0; sub(/.*\] state changed \(/, "", s); print $3, "MM", state(s); next
    }
    /ModemManager\[/ && /SIM hot swap|will reprobe|sim-missing|couldn.t initialize|Failed to (initialize|load)/ {
        print $3, "MM-NOTE"; next
    }
    /remoteproc/ && /crash|fatal/ { print $3, "MODEM-FATAL"; next }
' | uniq -c
