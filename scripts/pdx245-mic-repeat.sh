#!/bin/bash
# SPDX-FileCopyrightText: 2026 Störm
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-mic-repeat.sh - record several times in a row and show where each
# recording has clicks or gaps (Sony Xperia 1 VI, pdx245).
# Written 7 December 2026 by Störm, assisted by Claude Fable 5.2 (claude.ai).
#
# Why: on kernel K15a (7 December 2026) the first recording after a start
# has no click at its beginning (patch 0055), but a second recording made
# straight after it crackled when played back, on two starts (Störm). The
# cause is not known. This script makes the same recordings again, each to
# its own file, and puts numbers on what the ear heard. If the numbers show
# the crackle, it is in the recording; if every recording is clean by the
# numbers and one still crackles in the speaker, it is in the playback.
#
# Needs: PipeWire running, pactl (libpulse), pw-record, pw-play, od, awk.
# Run as the ordinary user (alarm), not as root. Keep quiet while it runs
# (about 40 seconds): speech and knocks count as clicks.
#
# Usage:
#   pdx245-mic-repeat.sh              three recordings of 4 s from the
#                                     default microphone, each played back
#                                     before the next (the test of
#                                     7 December)
#   pdx245-mic-repeat.sh noplay       the same, nothing played
#   pdx245-mic-repeat.sh hw           from the hardware microphone, whatever
#                                     the default is
#   pdx245-mic-repeat.sh hw noplay    both
#   pdx245-mic-repeat.sh cold ...     wait 8 s before every recording, not
#                                     only the first, so that each one starts
#                                     with the microphone switched off
#   pdx245-mic-repeat.sh FILE.wav ... analyse existing recordings
#                                     (16-bit, 2 channels, 48 kHz)
#   MIC_REPEAT_COUNT=5 changes the number of recordings.
#   MIC_REPEAT_SOURCE=name records from that source (names as listed at the
#   start of the run).
#
# "hw" takes the first built-in microphone source of the sound card, not the
# wired headset's (corrected 7 December 2026: the first version took the
# first source of the card, which since sound profile version 8 is the
# headset's).
#
# What it prints for each recording: whether the microphone was still open
# before it; the loudest sample in every 100 ms, per channel, in dB below
# full scale (0 is the loudest a recording can hold, -90 is near silence);
# the average and loudest level of the whole recording; how many pieces of
# 1 ms stand 18 dB or more above the recording's usual level (clicks), with
# the times of the first ones; and stretches of 1 ms or more in which
# neither channel changes at all (gaps, or the 40 ms mute at a start).
#
# What it changes: nothing. Files written, under ~/.cache/k15 unless
# MIC_REPEAT_DIR says otherwise, each run under a name of its own made from
# the date and time it started, and MIC_REPEAT_TAG if given:
#     mic-repeat-MMDD-HHMMSS[-TAG]-1.wav and so on (the recordings)
#     mic-repeat-MMDD-HHMMSS[-TAG].txt (the tables)
# No run overwrites another's files. The recordings stay on the phone.
#
# It stops before recording if two sources carry the name it would record
# from (two copies of the voice microphone running), or if it records
# through the voice microphone while no hardware microphone is listed (the
# sound card is not listed, so the recording would be silent).
#
# Changed 7 December 2026 (evening), Störm, including assistance from
# Claude: every run kept two fixed file names, so a later run overwrote an
# earlier one's recordings and tables (2399 by 2401); and a run went ahead
# with two voice microphones and no hardware microphone (2397, 2398).

set -u
RATE=48000
SECS=4
DIR=${MIC_REPEAT_DIR:-$HOME/.cache/k15}
TAG=${MIC_REPEAT_TAG:-}
case $TAG in *[!A-Za-z0-9_-]*) echo "MIC_REPEAT_TAG may hold only letters, digits, - and _"; exit 1 ;; esac
BASE=mic-repeat-$(date +%m%d-%H%M%S)${TAG:+-$TAG}
OUT=$DIR/$BASE.txt
COUNT=${MIC_REPEAT_COUNT:-3}

analyse() {
	local f=$1 off
	off=$(LC_ALL=C grep -abo -m1 'data' "$f" | head -n1 | cut -d: -f1)
	if [ -z "$off" ]; then
		echo "   no data chunk found in $f"
		return 1
	fi
	tail -c +$((off + 9)) "$f" | od -An -v -t d2 -w4 | awk -v r="$RATE" '
		function absv(x) { return x < 0 ? -x : x }
		function db(x) { return x > 0 ? 20 * log(x / 32768) / log(10) : -99 }
		function flat_end() {
			if (run >= M) {
				nflat++; flatms += run / M
				if (nflat <= 8) flatat = flatat " " int((n - run) / M) " (" int(run / M) " ms)"
			}
			run = 0
		}
		function median(h, total,   d, c) {
			c = 0
			for (d = -99; d <= 0; d++) {
				c += h[d]
				if (c * 2 >= total) return d
			}
			return 0
		}
		BEGIN { S = r / 10; M = r / 1000; nb = -1; nk = -1 }
		NF == 2 {
			a1 = absv($1); a2 = absv($2)
			b = int(n / S); if (b > nb) nb = b
			if (a1 > p1[b]) p1[b] = a1
			if (a2 > p2[b]) p2[b] = a2
			k = int(n / M); if (k > nk) nk = k
			if (a1 > k1[k]) k1[k] = a1
			if (a2 > k2[k]) k2[k] = a2
			s1 += $1; s2 += $2; q1 += $1 * $1; q2 += $2 * $2
			if (a1 > m1) m1 = a1
			if (a2 > m2) m2 = a2
			if (n > 0 && $1 == l1 && $2 == l2) run++; else flat_end()
			l1 = $1; l2 = $2
			n++
		}
		END {
			if (n == 0) { print "   the recording is empty"; exit }
			flat_end()
			for (g = 0; g * 20 <= nb; g++) {
				printf "   100 ms steps "
				for (b = g * 20; b < g * 20 + 20 && b <= nb; b++) printf "%5d", b * 100
				printf "  (ms from the start)\n   ch1 loudest  "
				for (b = g * 20; b < g * 20 + 20 && b <= nb; b++) printf "%5.0f", db(p1[b])
				printf "\n   ch2 loudest  "
				for (b = g * 20; b < g * 20 + 20 && b <= nb; b++) printf "%5.0f", db(p2[b])
				printf "\n"
			}
			v1 = q1 / n - (s1 / n) ^ 2; if (v1 < 0) v1 = 0
			v2 = q2 / n - (s2 / n) ^ 2; if (v2 < 0) v2 = 0
			printf "   whole recording (%.2f s): ch1 average %.1f, loudest %.1f; ch2 average %.1f, loudest %.1f\n",
				n / r, db(sqrt(v1)), db(m1), db(sqrt(v2)), db(m2)
			for (k = 0; k <= nk; k++) {
				d1 = int(db(k1[k]) - 0.5); if (d1 < -99) d1 = -99
				d2 = int(db(k2[k]) - 0.5); if (d2 < -99) d2 = -99
				h1[d1]++; h2[d2]++
			}
			u1 = median(h1, nk + 1); u2 = median(h2, nk + 1)
			for (k = 0; k <= nk; k++) {
				hit = 0
				if (db(k1[k]) >= u1 + 18) { c1++; hit = 1 }
				if (db(k2[k]) >= u2 + 18) { c2++; hit = 1 }
				if (hit) { ch++; if (ch <= 16) at = at " " k }
			}
			printf "   usual level of a 1 ms piece: ch1 %d, ch2 %d; pieces 18 dB or more above it: ch1 %d, ch2 %d\n",
				u1, u2, c1, c2
			if (ch) printf("      the first of them at (ms):%s%s\n", at, (ch > 16 ? " ..." : ""))
			printf "   stretches of 1 ms or more with no change in either channel: %d", nflat
			if (nflat) printf(", %.0f ms in all; at (ms):%s%s", flatms, flatat, (nflat > 8 ? " ..." : ""))
			printf "\n"
		}'
}

# Existing recordings given: analyse them and stop.
if [ $# -ge 1 ] && [ -f "$1" ]; then
	for f in "$@"; do
		echo "== $f =="
		analyse "$f"
	done
	exit
fi

play=1
which=default
cold=0
for a in "$@"; do
	case $a in
	noplay) play=0 ;;
	hw) which=hw ;;
	cold) cold=1 ;;
	*)
		echo "Not understood: $a (use: noplay, hw, cold, or the names of recordings)"
		exit 1
		;;
	esac
done

for tool in pactl pw-record pw-play od awk tail grep; do
	command -v "$tool" >/dev/null || { echo "Missing tool: $tool"; exit 1; }
done
mkdir -p "$DIR" || exit 1

hw=$(LC_ALL=C pactl list sources short | awk '$2 ~ /^alsa_input\.platform-sound\./ && $2 !~ /Headset/ { print $2; exit }')
def=$(pactl get-default-source 2>/dev/null)
if [ -n "${MIC_REPEAT_SOURCE:-}" ]; then src=$MIC_REPEAT_SOURCE
elif [ "$which" = hw ]; then src=$hw; else src=$def; fi
if [ -z "$src" ]; then
	echo "No microphone to record from (default: ${def:-none}; hardware: ${hw:-none}). Sources:"
	LC_ALL=C pactl list sources short
	exit 1
fi
copies=$(LC_ALL=C pactl list sources short | awk -v n="$src" '$2 == n' | wc -l)
if [ "$copies" -gt 1 ]; then
	echo "Stopped: $copies sources are called $src (two copies of it are running). Stop the extra one first."
	exit 1
fi
if [ -z "$hw" ] && [ -z "${MIC_REPEAT_SOURCE:-}" ] && [ "${src#alsa_input.}" = "$src" ]; then
	echo "Stopped: no hardware microphone is listed, so $src would record silence."
	echo "Sources now:"
	LC_ALL=C pactl list sources short | awk '{ print "   " $2, $NF }'
	exit 1
fi

state() {	# is the microphone open (RUNNING or IDLE) or closed (SUSPENDED)?
	LC_ALL=C pactl list sources short | awk -v n="$src" '$2 == n { print $NF }'
}

rec() {	# rec FILE
	rm -f "$1"
	pw-record --target "$src" --rate "$RATE" --channels 2 --format s16 "$1" 2>/dev/null &
	local pid=$!
	sleep "$SECS"
	kill -TERM "$pid" 2>/dev/null
	wait "$pid" 2>/dev/null
}

{
	echo "== $COUNT recordings in a row, $(date '+%F %T') =="
	echo "default microphone: ${def:-none}"
	echo "hardware microphone: ${hw:-none}"
	echo "recording from: $src"
	echo "played back between recordings: $([ $play = 1 ] && echo yes || echo no)"
	echo "microphone switched off before each recording: $([ $cold = 1 ] && echo yes || echo "first only")"
	echo "sources: $(LC_ALL=C pactl list sources short | awk '{ printf "%s ", $2 }')"
} | tee "$OUT"

echo "Keep quiet. Waiting 8 seconds so that the microphone switches off..."
sleep 8
last=
n=1
while [ "$n" -le "$COUNT" ]; do
	f=$DIR/$BASE-$n.wav
	if [ $cold = 1 ] && [ "$n" -gt 1 ]; then
		echo "Keep quiet. Waiting 8 seconds..."
		sleep 8
	fi
	st=$(state)
	now=$(date +%s)
	gap=
	[ -n "$last" ] && gap="; $((now - last)) s after the one before ended"
	echo "Recording $n of $COUNT ($SECS seconds)..."
	rec "$f"
	last=$(date +%s)
	{
		echo "== recording $n of $COUNT, $(date -d "@$now" '+%T'); microphone ${st:-not listed} before it$gap =="
		if [ -s "$f" ]; then analyse "$f"; else echo "   no recording was written"; fi
	} | tee -a "$OUT"
	if [ $play = 1 ] && [ -s "$f" ]; then
		echo "Playing recording $n..."
		pw-play "$f" 2>/dev/null
	else
		sleep 1
	fi
	n=$((n + 1))
done

echo
echo "Tables saved in $OUT"
echo "Recordings: $(ls "$DIR/$BASE"-*.wav 2>/dev/null | tr '\n' ' ')"
echo "To hear one again: pw-play $DIR/$BASE-1.wav"
