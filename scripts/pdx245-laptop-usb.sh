#!/bin/sh
# pdx245-laptop-usb.sh - the laptop's view of the phone's USB link.
#
# Run on the laptop (no sudo if the user may read the journal):
#   sh pdx245-laptop-usb.sh SINCE [UNTIL] [list]
#     SINCE, UNTIL  as journalctl takes them, e.g. "2026-12-06 15:00:00"
#                   UNTIL may be "" for "until now"
#     list          also print every connection, one per line
#   SINCE may be "-" to read journal text from standard input
#   (journalctl _TRANSPORT=kernel -o short-unix), for tests.
#
# Why: the phone logs a lost link only when the laptop starts the next
# connection, which can be up to a minute after the link really broke
# (6 December 2026), and it logs nothing when no connection follows. The
# laptop's kernel log has the break itself.
#
# What it prints, for the ports on which the phone was recognised in the
# window: how many connections were made, how each ended, how long each
# held, how many connection attempts failed, and the port controller's
# own errors.
#
# It prints no line of the log itself: only times, port names (such as
# 3-2) and its own labels. So no address or serial number can come out.
#
# Last, unless reading from standard input, it prints the laptop's power
# saving for the phone's link as it is at that moment (the phone must be
# connected): whether the laptop may put the link to sleep when idle, for
# how long it has done so, and which power-saving services run. Only the
# named settings are read; the device's serial number file is never opened.
# After that, the laptop's USB-C ports: whether something is plugged in, the
# data and power roles, and what each port supplies (volts, amps).
#
# Test hooks: PDX245_SYS (another /sys), PDX245_NOCMD=1 (no systemctl).
#
# Needs an awk with strftime (gawk, as on Manjaro and Arch).

since=$1
until=$2
mode=$3

if [ -z "$since" ]; then
	echo "usage: sh pdx245-laptop-usb.sh SINCE [UNTIL] [list]" >&2
	exit 2
fi

read_journal() {
	if [ "$since" = "-" ]; then
		cat
	elif [ -n "$until" ]; then
		journalctl _TRANSPORT=kernel -o short-unix --no-pager \
			--since "$since" --until "$until"
	else
		journalctl _TRANSPORT=kernel -o short-unix --no-pager \
			--since "$since"
	fi
}

read_journal | awk -v mode="$mode" '
function stamp(t) { return strftime("%m-%d %H:%M:%S", int(t)) }
function close_conn(p, t, why,    i) {
	i = open[p]
	if (!i) return
	c_end[i] = t; c_why[i] = why
	delete open[p]
}
function median(n,    i, j, tmp) {
	for (i = 1; i <= n; i++) s[i] = held[i]
	for (i = 2; i <= n; i++) {
		tmp = s[i]
		for (j = i - 1; j >= 1 && s[j] > tmp; j--) s[j + 1] = s[j]
		s[j + 1] = tmp
	}
	if (n == 0) return 0
	if (n % 2) return s[(n + 1) / 2]
	return (s[n / 2] + s[n / 2 + 1]) / 2
}
/^-- / { next }
{
	t = $1 + 0
	if (t == 0) next
	if (!first) first = t
	last = t
	lines++
	i = index($0, "kernel: ")
	if (!i) next
	m = substr($0, i + 8)

	# the port controller of the laptop (USB Type-C, Power Delivery)
	if (m ~ /^ucsi/) {
		if (m ~ /GET_PDOS failed/) ucsi_pdos++
		else if (m ~ /unknown error/) ucsi_unknown++
		else ucsi_other++
		ucsi_t[++ucsi_n] = t
		next
	}
	if (m ~ /over-current/) { overcurrent++; next }

	# "usb usb3-port2: ..." lines name the port as bus-port
	if (match(m, /^usb usb[0-9]+-port[0-9]+: /)) {
		p = substr(m, 8, RLENGTH - 9)
		sub(/-port/, "-", p)
		rest = substr(m, RLENGTH + 1)
		if (rest ~ /disabled by hub/) { emi[p] = t; n_emi[p]++ }
		else if (rest ~ /attempt power cycle/) n_cycle[p]++
		else if (rest ~ /unable to enumerate/) n_gaveup[p]++
		else if (rest ~ /[Cc]annot enable/) n_cannot[p]++
		else if (rest ~ /over-current/) overcurrent++
		seen[p] = 1
		next
	}

	# "usb 3-2: ..." lines
	if (match(m, /^usb [0-9]+-[0-9.]+: /)) {
		p = substr(m, 5, RLENGTH - 6)
		rest = substr(m, RLENGTH + 1)
		seen[p] = 1
		if (rest ~ /^new .* USB device number/) {
			n_new[p]++
			t_new[p] = t
			pending[p] = 1
		} else if (rest ~ /^New USB device found/) {
			pending[p] = 0
			if (rest ~ /idVendor=18d1, idProduct=d001/) {
				phone[p] = 1
				close_conn(p, t, "replaced by a new connection (no disconnect line)")
				nc++
				c_port[nc] = p
				c_start[nc] = (t_new[p] ? t_new[p] : t)
				c_end[nc] = 0
				open[p] = nc
				n_found[p]++
			} else {
				n_other[p]++
			}
		} else if (rest ~ /^Product: .*Xperia/) {
			phone[p] = 1
		} else if (rest ~ /^USB disconnect/) {
			if (open[p]) {
				if (emi[p] && t - emi[p] <= 2)
					close_conn(p, t, "port disabled by the laptop (EMI? line)")
				else
					close_conn(p, t, "disconnect (cable pulled, or the phone went away)")
			}
		} else if (rest ~ /error -71/) n_e71[p]++
		else if (rest ~ /error -110/) n_e110[p]++
		else if (rest ~ /error -32/) n_e32[p]++
		else if (rest ~ /not responding to setup address/) n_noresp[p]++
		if (rest ~ /not accepting address/) n_noaddr[p]++
	}
}
END {
	if (!lines) { print "no kernel lines in the window"; exit }
	printf "window: %s to %s; kernel lines read: %d\n", stamp(first), stamp(last), lines
	ports = ""
	for (p in phone) ports = ports " " p
	if (ports == "") {
		print "the phone (18d1:d001) was not recognised on any port in the window"
		for (p in seen) {
			if (n_new[p])
				printf "  port %s: %d connection attempts, none recognised as the phone; -71 errors %d; gave up %d\n", p, n_new[p], n_e71[p], n_gaveup[p]
		}
	} else {
		print "ports on which the phone was recognised:" ports
	}

	for (p in phone) {
		tn += n_new[p]; tf += n_found[p]; te += n_emi[p]; tc += n_cycle[p]
		tg += n_gaveup[p]; t71 += n_e71[p]; t110 += n_e110[p]; t32 += n_e32[p]
		tnr += n_noresp[p]; tna += n_noaddr[p]; tca += n_cannot[p]; to += n_other[p]
	}
	for (i = 1; i <= nc; i++) {
		if (!c_end[i]) { still++; continue }
		why[c_why[i]]++
		held[++nh] = c_end[i] - c_start[i]
		d = held[nh]
		if (d < 10) b1++; else if (d < 60) b2++; else if (d < 600) b3++; else b4++
	}
	print ""
	print "On those ports"
	printf "  connections made (phone recognised)            %5d\n", tf
	for (w in why) printf "    ended: %-52s %5d\n", w, why[w]
	printf "    still up at the end of the window            %5d\n", still + 0
	printf "  connection attempts in all                     %5d\n", tn
	printf "  attempts that did not get as far as the phone  %5d\n", tn - tf - to
	printf "  laptop gave up (\"unable to enumerate\")          %5d\n", tg
	printf "  port switched off and on by the laptop         %5d\n", tc
	printf "  \"disabled by hub (EMI?)\" lines                  %5d\n", te
	printf "  error lines: -71 %d; -110 %d; -32 %d; no answer to the address %d; address refused %d; cannot enable %d\n", t71, t110, t32, tnr, tna, tca
	print ""
	print "The laptop'"'"'s port controller (Type-C, Power Delivery)"
	printf "  \"GET_PDOS failed\" %d; \"unknown error\" %d; other %d; over-current lines %d\n", ucsi_pdos, ucsi_unknown, ucsi_other, overcurrent
	print ""
	print "How long the ended connections held"
	if (nh) {
		mn = held[1]; mx = held[1]
		for (i = 2; i <= nh; i++) { if (held[i] < mn) mn = held[i]; if (held[i] > mx) mx = held[i] }
		printf "  shortest %.0f s; middle %.0f s; longest %.0f s\n", mn, median(nh), mx
		printf "  under 10 s: %d; 10 to 60 s: %d; 1 to 10 min: %d; over 10 min: %d\n", b1, b2, b3, b4
	} else print "  none ended in the window"

	if (mode == "list") {
		print ""
		print "Each connection (start, port, held, how it ended, gap to the next)"
		for (i = 1; i <= nc; i++) {
			if (c_end[i]) {
				gap = (i < nc) ? sprintf("%.0f s", c_start[i + 1] - c_end[i]) : "-"
				printf "  %s  %-5s %6.0f s  %s; gap %s\n", stamp(c_start[i]), c_port[i], c_end[i] - c_start[i], c_why[i], gap
			} else
				printf "  %s  %-5s  still up at the end of the window\n", stamp(c_start[i]), c_port[i]
		}
	}
}'

[ "$since" = "-" ] && exit 0

sysroot=${PDX245_SYS:-/sys}
echo
echo "The laptop's power saving for the phone's link (as it is now)"
if [ -r "$sysroot/module/usbcore/parameters/autosuspend" ]; then
	echo "  idle time before a USB device may be put to sleep (usbcore default): $(cat "$sysroot/module/usbcore/parameters/autosuspend") s"
fi
found=0
for d in "$sysroot"/bus/usb/devices/*; do
	[ -r "$d/product" ] || continue
	grep -q "Xperia" "$d/product" 2>/dev/null || continue
	found=1
	echo "  port ${d##*/}:"
	for f in speed power/control power/autosuspend_delay_ms \
		power/runtime_status power/runtime_active_time \
		power/runtime_suspended_time power/usb2_hardware_lpm \
		power/usb2_lpm_l1_timeout power/usb2_lpm_besl power/wakeup; do
		[ -r "$d/$f" ] && echo "    $f: $(cat "$d/$f")"
	done
done
[ "$found" = 1 ] || echo "  the phone is not connected now (nothing to read)"
echo
echo "The laptop's USB-C ports (as they are now)"
tc=0
for p in "$sysroot"/class/typec/port*; do
	[ -d "$p" ] || continue
	n=${p##*/}
	case $n in *-*) continue ;; esac
	tc=1
	if [ -d "$sysroot/class/typec/$n-partner" ]; then pa="yes"; else pa="no"; fi
	echo "  $n: something plugged in (partner): $pa"
	for k in data_role power_role power_operation_mode port_type; do
		[ -r "$p/$k" ] && echo "    $k: $(head -n 1 "$p/$k")"
	done
done
[ "$tc" = 1 ] || echo "  no USB-C port listed"
for d in "$sysroot"/class/power_supply/ucsi-source-psy-*; do
	[ -d "$d" ] || continue
	line="  supply ${d##*-}:"
	for k in online usb_type voltage_now current_now current_max; do
		[ -r "$d/$k" ] && line="$line $k $(head -n 1 "$d/$k");"
	done
	echo "$line"
done
if [ -z "$PDX245_NOCMD" ]; then
	for s in tlp power-profiles-daemon tuned laptop-mode powertop; do
		st=$(systemctl is-active "$s" 2>/dev/null)
		echo "  service $s: ${st:-not known}"
	done
fi
