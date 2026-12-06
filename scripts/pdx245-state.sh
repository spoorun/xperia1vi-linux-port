#!/bin/sh
# pdx245-state.sh - one snapshot of heat, charging, load, three shared rails
# and the USB link (Sony Xperia 1 VI, pdx245), written to a file.
#
# Why: to tell apart "the phone is warm because it charges fast" from "the
# phone is warm because something keeps it busy", and to see what state the
# phone is in when the USB link keeps dropping. It can be run on the phone's
# own terminal when SSH is not usable; the file is fetched later.
#
# It only reads. It needs no root. It writes one file:
#   ~/.cache/k15/state-YYYYmmdd-HHMMSS.txt
# and prints that file's name and a five-line summary.
#
# usage: sh pdx245-state.sh [MINUTES]
#   MINUTES: how far back the journal counts go (default 60).
#
# What it prints: times, fixed labels, numbers, the kernel's own names of
# supplies, zones, rails and network devices, and the names of the busiest
# programs (two readings three seconds apart; a name with a dot in it is printed as "(dotted name)", so that
# no app's package name is shown). No address, identifier, serial number or
# other log text. As a second guard the whole file goes through the port's
# standard mask and loses every line holding "serial".
#
# For tests off the phone: PDX245_SYS and PDX245_PROC (stand-ins for /sys
# and /proc), PDX245_JOURNAL (a file of journal text), PDX245_OUT (the
# folder to write to), PDX245_NOCMD=1 (skip ps, nmcli, mmcli, uname).
#
# Stoerm (spoorun), including assistance from Claude. GPL-3.0-or-later.

set -u
mins=${1:-60}
case $mins in ''|*[!0-9]*) echo "usage: pdx245-state.sh [MINUTES]" >&2; exit 2 ;; esac

SYS=${PDX245_SYS:-/sys}
PROC=${PDX245_PROC:-/proc}
out_dir=${PDX245_OUT:-$HOME/.cache/k15}
nocmd=${PDX245_NOCMD:-0}

mkdir -p "$out_dir" || exit 1
stamp=$(date +%Y%m%d-%H%M%S)
out=$out_dir/state-$stamp.txt
tmp=$out.tmp

rd() { [ -r "$1" ] && head -n 1 "$1" 2>/dev/null; }

{
echo "== when"
echo "taken: $(date '+%Y-%m-%d %H:%M:%S %Z')"
if [ -r "$PROC/uptime" ]; then
    awk '{ s = int($1); printf "running for: %d h %d min\n", s / 3600, (s % 3600) / 60 }' "$PROC/uptime"
fi
[ "$nocmd" = 1 ] || echo "kernel: $(uname -r)"
[ -r "$PROC/loadavg" ] && awk '{ print "load (1, 5, 15 min):", $1, $2, $3 }' "$PROC/loadavg"

echo
echo "== supplies (battery, USB, wireless)"
for d in "$SYS"/class/power_supply/*; do
    [ -d "$d" ] || continue
    echo "-- ${d##*/}"
    pv=""; pc=""
    for k in type status health present online charge_type usb_type capacity \
             temp voltage_now voltage_ocv voltage_max current_now current_max \
             input_current_limit power_now time_to_full_avg \
             charge_control_start_threshold charge_control_end_threshold; do
        v=$(rd "$d/$k") || continue
        [ -n "$v" ] || continue
        # keep the two values as printed, so that the sum below matches them
        [ "$k" = voltage_now ] && pv=$v
        [ "$k" = current_now ] && pc=$v
        case $k in
            temp) echo "$k: $v" | awk '{ printf "%s %s (%.1f C)\n", $1, $2, $2 / 10 }' ;;
            voltage_*) echo "$k: $v" | awk '{ printf "%s %s (%.3f V)\n", $1, $2, $2 / 1000000 }' ;;
            current_*|input_current_limit) echo "$k: $v" | awk '{ printf "%s %s (%.0f mA)\n", $1, $2, $2 / 1000 }' ;;
            # the firmware's own power figure; on 6 December 2026 it read 47 W with
            # no current flowing, so the line below it (volts times amps) is the one to use
            power_now) echo "$k: $v" | awk '{ printf "%s %s (%.2f W by the firmware, not trusted)\n", $1, $2, $2 / 1000000 }' ;;
            *) echo "$k: $v" ;;
        esac
    done
    case "$pv$pc" in
        ''|*[!0-9-]*) ;;
        *) [ -n "$pv" ] && [ -n "$pc" ] &&
           echo "$pv $pc" | awk '{ printf "volts times amps: %.2f W\n", ($1 / 1000000) * ($2 / 1000000) }' ;;
    esac
done

echo
echo "== temperature zones, hottest first (C)"
for z in "$SYS"/class/thermal/thermal_zone*; do
    [ -d "$z" ] || continue
    t=$(rd "$z/temp") || continue
    n=$(rd "$z/type")
    case $t in ''|*[!0-9-]*) continue ;; esac
    echo "$t ${n:-unnamed}"
done | sort -rn | awk '{ printf "%6.1f  %s\n", $1 / 1000, $2 } END { print "zones read: " NR }'

echo
echo "== cooling devices in use (state above 0)"
found=0
for c in "$SYS"/class/thermal/cooling_device*; do
    [ -d "$c" ] || continue
    s=$(rd "$c/cur_state"); m=$(rd "$c/max_state"); n=$(rd "$c/type")
    case $s in ''|*[!0-9]*) continue ;; esac
    if [ "$s" -gt 0 ]; then echo "${n:-unnamed}: $s of ${m:-?}"; found=1; fi
done
[ "$found" = 1 ] || echo "none"

echo
echo "== processor speed (kHz now, of highest allowed)"
for p in "$SYS"/devices/system/cpu/cpufreq/policy*; do
    [ -d "$p" ] || continue
    echo "${p##*/}: $(rd "$p/scaling_cur_freq") of $(rd "$p/scaling_max_freq") (cores $(rd "$p/related_cpus"))"
done

echo
echo "== busiest programs (% of one core, % of memory, name)"
if [ "$nocmd" = 1 ]; then
    echo "skipped"
else
    # Two readings three seconds apart; the second shows what is busy now.
    top -b -d 3 -n 2 -w 200 2>/dev/null | awk '
        /^%Cpu/   { cpu = $0 }
        /^ *PID / { blk++; next }
        blk == 2 && NF >= 12 && c < 12 {
            n = $12; if (n ~ /\./) n = "(dotted name)"
            line[++c] = sprintf("%5s %5s  %s", $9, $10, n)
        }
        END {
            if (c == 0) exit 1
            sub(/^%Cpu\(s\): */, "", cpu); print "all cores: " cpu
            for (i = 1; i <= c; i++) print line[i]
        }' ||
    ps -eo pcpu=,pmem=,comm= --sort=-pcpu 2>/dev/null | head -n 12 |
        awk 'BEGIN { print "(averages since each program started; top gave nothing)" }
             { n = $3; if (n ~ /\./) n = "(dotted name)"; printf "%5s %5s  %s\n", $1, $2, n }'
fi

echo
echo "== the three shared rails of draft 0066 (normal = strong mode, idle = low-power)"
for r in "$SYS"/class/regulator/regulator.*; do
    [ -d "$r" ] || continue
    n=$(rd "$r/name")
    case $n in
        vreg_l1i_0p88|vreg_l3g_0p91|vreg_l3i_1p2)
            echo "$n: mode $(rd "$r/opmode"), state $(rd "$r/state"), users $(rd "$r/num_users")" ;;
    esac
done

echo
echo "== USB link as the phone sees it"
for u in "$SYS"/class/udc/*; do
    [ -d "$u" ] || continue
    echo "${u##*/}: state $(rd "$u/state"), speed now $(rd "$u/current_speed"), highest $(rd "$u/maximum_speed")"
done

for r in "$SYS"/class/usb_role/*; do
    [ -d "$r" ] || continue
    echo "role switch ${r##*/}: $(rd "$r/role")"
done

echo
echo "== USB-C port as the phone sees it"
tc=0
for p in "$SYS"/class/typec/port*; do
    [ -d "$p" ] || continue
    n=${p##*/}
    case $n in *-*) continue ;; esac
    tc=1
    if [ -d "$SYS/class/typec/$n-partner" ]; then pa="yes"; else pa="no"; fi
    echo "$n: something plugged in (partner): $pa"
    for k in data_role power_role power_operation_mode port_type preferred_role vconn_source orientation; do
        v=$(rd "$p/$k")
        [ -n "$v" ] && echo "  $k: $v"
    done
done
[ "$tc" = 1 ] || echo "no USB-C port listed"

echo
echo "== screen"
for b in "$SYS"/class/backlight/*; do
    [ -d "$b" ] || continue
    echo "${b##*/}: brightness $(rd "$b/brightness") of $(rd "$b/max_brightness"), power $(rd "$b/bl_power")"
done

echo
echo "== network devices (NetworkManager)"
if [ "$nocmd" = 1 ]; then
    echo "skipped"
else
    nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null |
        grep -v ':bt:' | grep -E '^(wlan0|usb0|qrtr0|qmapmux[0-9.]*):' || echo "no answer from nmcli"
fi

echo
echo "== modem (ModemManager, by key)"
if [ "$nocmd" = 1 ]; then
    echo "skipped"
else
    mmcli -m any -K 2>&1 |
        grep -E '^modem\.generic\.(state|power-state|access-technologies\.value\[[0-9]+\]|signal-quality\.value) ' ||
        echo "no modem listed"
fi

echo
echo "== journal counts, last $mins minutes"
if [ -n "${PDX245_JOURNAL:-}" ]; then
    src() { cat "$PDX245_JOURNAL"; }
else
    src() { journalctl --since "-${mins}min" --no-pager -o short 2>/dev/null; }
fi
src | awk '
    /usb0: Lost carrier/                 { lost++; t[lost] = $3 }
    /usb0: Gained carrier/               { gained++ }
    /dsi_err_worker: status/             { dsi++ }
    /dwc3/ && /-110|STALL/               { dwc++ }
    /ModemManager\[/ && /\] state changed \(/ { mm++ }
    /ModemManager no longer available/   { gone++ }
    /dumped core/                        { core++ }
    /remoteproc/ && /crash|fatal/        { rproc++ }
    /thermal|temperature/ && /kernel:/   { therm++ }
    /Out of memory|oom-kill/             { oom++ }
    END {
        printf "USB link lost: %d\nUSB link gained: %d\n", lost, gained
        printf "display error lines: %d\nUSB controller error lines: %d\n", dsi, dwc
        printf "modem state changes: %d\nModemManager left the bus: %d\n", mm, gone
        printf "programs that crashed with a dump: %d\nremote processor crash lines: %d\n", core, rproc
        printf "kernel lines naming temperature: %d\nout-of-memory lines: %d\n", therm, oom
        if (lost > 0) {
            printf "last link losses at:"
            s = lost - 11; if (s < 1) s = 1
            for (i = s; i <= lost; i++) printf " %s", t[i]
            printf "\n"
        }
    }'
} > "$tmp" 2>&1

# Second guard: the port's standard mask, and no line holding "serial".
grep -vi 'serial' "$tmp" | sed -E 's/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g' > "$out"
rm -f "$tmp"

echo "written: $out"
echo "summary:"
awk '
    /^-- /                    { sup = $2 }
    /^temp: /                 { sub(/.*\(/, ""); sub(/\)/, ""); print "  " sup " temperature: " $0 }
    /^capacity: /             { print "  " sup " level: " $2 " %" }
    /^status: /               { sub(/^status: /, ""); print "  " sup " status: " $0 }
    /^volts times amps: /     { sub(/^volts times amps: /, ""); print "  " sup " volts times amps: " $0 }
    /^== temperature zones/   { z = 1; next }
    z == 1 && $1 ~ /^-?[0-9.]+$/ && NF >= 2 { print "  hottest zone: " $2 " at " $1 " C"; z = 0 }
    z == 1 && /^zones read/   { z = 0 }
    /^load \(/                { print "  " $0 }
    /^USB link lost: /        { print "  " $0 }
' "$out"
