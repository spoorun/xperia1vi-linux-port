#!/bin/sh
# pdx245-link-vs-battery.sh - sets the USB link's losses beside the battery's
# level, charging state and charging current, from the journal alone.
#
# Why: Stoerm's observation of 6 December 2026 that the SSH link over USB
# fails at a low battery level and holds at a high one. The journal already
# holds what is needed for every start with Droidloom running: Android's
# battery line (healthd, written to the kernel log: level, voltage,
# temperature, status, current, charger) and the link's "Lost carrier" and
# "Gained carrier" lines.
#
# It only reads. It needs no root (a user who can read the journal).
#
# Limit, found 6 December 2026 by setting it beside the laptop's log: the
# phone writes "Lost carrier" only when the laptop starts the next
# connection, 1 to 47 s after the laptop dropped the link, and writes
# nothing when no connection follows. So the link-up time here is too
# long, and a link that died for good is not counted as a loss. The
# laptop's side is read by scripts/pdx245-laptop-usb.sh.
#
# usage: sh pdx245-link-vs-battery.sh SINCE [UNTIL] [list]
#   e.g. sh pdx245-link-vs-battery.sh "2026-11-21"
#        sh pdx245-link-vs-battery.sh "2026-12-06 15:00:00" "2026-12-06 16:20:00" list
#   UNTIL may be "" to leave it out. With the word list as third argument it
#   also prints every loss with the battery reading just before it.
#   With all as SINCE it reads the whole journal, which also takes in the
#   first seconds of each start, before the clock is set.
#   With - as SINCE it reads journal text (-o short-unix) from standard
#   input (for tests).
#
# How it counts. Time is counted only while the link is up (from a "Gained
# carrier" to the next "Lost carrier"), and is put in the band of the last
# battery line, if that line is at most 20 minutes old; otherwise in
# "not known". A gap of more than 20 minutes between two lines is not
# counted. A loss is put in the band of the last battery line the same way. A loss "did not return" if no "Gained carrier" follows within 60
# seconds in the same start.
#
# It prints numbers and fixed labels only: no address, name, identifier or
# other log text.
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

set -u
since=${1:?usage: pdx245-link-vs-battery.sh SINCE [UNTIL] [list]}
until=${2:-}
list=${3:-}

if [ "$since" = "-" ]; then
    src() { cat; }
elif [ "$since" = "all" ]; then
    src() { journalctl --no-pager -o short-unix; }
elif [ -n "$until" ]; then
    src() { journalctl --since "$since" --until "$until" --no-pager -o short-unix; }
else
    src() { journalctl --since "$since" --no-pager -o short-unix; }
fi

src | awk -v list="$list" '
    function lband(l) {
        if (l < 0) return "not known"
        if (l < 20) return " 0 to 19 %"
        if (l < 40) return "20 to 39 %"
        if (l < 60) return "40 to 59 %"
        if (l < 80) return "60 to 79 %"
        return "80 to 100 %"
    }
    function cband(c) {
        if (c == "") return "not known"
        if (c < 0) c = -c
        c = c / 1000
        if (c < 300) return "under 0.3 A"
        if (c < 1000) return "0.3 to 1 A"
        if (c < 2000) return "1 to 2 A"
        return "2 A and over"
    }
    function sname(s) {
        if (s == 2) return "charging"
        if (s == 3) return "discharging"
        if (s == 4) return "not charging"
        if (s == 5) return "full"
        return "not known"
    }
    function fresh(t) { return (bt > 0 && t - bt <= 1200) }
    function cur_l(t) { return fresh(t) ? lband(lv) : "not known" }
    function cur_c(t) { return fresh(t) ? cband(cu) : "not known" }
    function cur_s(t) { return fresh(t) ? sname(st) : "not known" }
    # add link-up time from the last mark to t, in the bands in force.
    # A gap of more than 20 minutes between two lines is not counted: the
    # clock was set, or nothing was being logged.
    # While the state of the link is not known yet (the stretch began after the
    # link came up), the time is held back: a "Lost carrier" then shows the
    # link was up and the time is counted; a "Gained carrier" drops it.
    function account(t,    d, k) {
        if (mark > 0 && t > mark && t - mark <= 1200) {
            d = t - mark
            if (up == 1) {
                upl[cur_l(mark)] += d; upc[cur_c(mark)] += d; ups[cur_s(mark)] += d
            } else if (up == -1) {
                hl[cur_l(mark)] += d; hc[cur_c(mark)] += d; hs[cur_s(mark)] += d
            }
        }
        mark = t
    }
    function held(keep,    k) {
        if (keep) {
            for (k in hl) upl[k] += hl[k]
            for (k in hc) upc[k] += hc[k]
            for (k in hs) ups[k] += hs[k]
        }
        split("", hl); split("", hc); split("", hs)
    }
    function settle(t) {   # a loss older than 60 s with no return
        if (pend > 0 && t - pend > 60) { nrl[pl]++; nrc[pc]++; nrs[ps]++; pend = 0 }
    }
    function newboot() {
        if (pend > 0) { nrl[pl]++; nrc[pc]++; nrs[ps]++; pend = 0 }
        held(0)
        up = -1; mark = 0; bt = 0; lv = -1; cu = ""; st = 0
    }
    BEGIN { up = -1 }
    /^-- Boot / { newboot(); next }
    {
        t = $1 + 0
        if (t <= 0) next
        if (last > 0 && t + 5 < last) newboot()     # clock stepped back: a new start
        last = t
        settle(t)
    }
    /healthd: battery / {
        account(t)
        lv = -1; cu = ""; st = 0
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^l=[0-9]+$/)   { lv = substr($i, 3) + 0 }
            if ($i ~ /^c=-?[0-9]+$/) { cu = substr($i, 3) + 0 }
            if ($i ~ /^st=[0-9]+$/)  { st = substr($i, 4) + 0 }
            if ($i ~ /^v=[0-9]+$/)   { vo = substr($i, 3) + 0 }
        }
        bt = t; nb++
        next
    }
    /usb0: Gained carrier/ {
        account(t); if (up == -1) held(0)
        up = 1; mark = t; pend = 0; next
    }
    /usb0: Lost carrier/ {
        account(t); if (up == -1) held(1)
        up = 0
        l = cur_l(t); c = cur_c(t); s = cur_s(t)
        nl[l]++; nc[c]++; ns[s]++; n++
        pend = t; pl = l; pc = c; ps = s
        if (list == "list") {
            if (fresh(t))
                lines[n] = sprintf("%s  %3d %%  %-12s  %5.2f A  %4d mV", strftime("%m-%d %H:%M:%S", t), lv, sname(st), (cu < 0 ? -cu : cu) / 1000000, vo)
            else
                lines[n] = sprintf("%s  battery not known", strftime("%m-%d %H:%M:%S", t))
        }
        next
    }
    END {
        if (pend > 0) { nrl[pl]++; nrc[pc]++; nrs[ps]++ }
        printf "battery lines read: %d; link losses: %d\n", nb, n
        if (nb == 0) print "No battery line (healthd) in this stretch of the journal, so every band reads not known."
        print ""
        print "By battery level"
        printf "  %-13s %10s %7s %9s %14s\n", "band", "link-up h", "losses", "per hour", "did not return"
        split(" 0 to 19 %|20 to 39 %|40 to 59 %|60 to 79 %|80 to 100 %|not known", o, "|")
        for (i = 1; i <= 6; i++) row(o[i], upl[o[i]], nl[o[i]], nrl[o[i]])
        print ""
        print "By battery state"
        printf "  %-13s %10s %7s %9s %14s\n", "state", "link-up h", "losses", "per hour", "did not return"
        split("charging|discharging|not charging|full|not known", o, "|")
        for (i = 1; i <= 5; i++) row(o[i], ups[o[i]], ns[o[i]], nrs[o[i]])
        print ""
        print "By battery current (either direction)"
        printf "  %-13s %10s %7s %9s %14s\n", "band", "link-up h", "losses", "per hour", "did not return"
        split("under 0.3 A|0.3 to 1 A|1 to 2 A|2 A and over|not known", o, "|")
        for (i = 1; i <= 5; i++) row(o[i], upc[o[i]], nc[o[i]], nrc[o[i]])
        if (list == "list" && n > 0) {
            print ""
            print "Each loss (date time, level, state, current, battery voltage)"
            for (i = 1; i <= n; i++) print "  " lines[i]
        }
    }
    function row(name, secs, losses, nr,    h) {
        h = secs / 3600
        if (h > 0)
            printf "  %-13s %10.2f %7d %9.1f %14d\n", name, h, losses, losses / h, nr
        else
            printf "  %-13s %10.2f %7d %9s %14d\n", name, 0, losses, "-", nr
    }
'
