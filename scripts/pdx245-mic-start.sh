#!/bin/bash
# pdx245-mic-start.sh - look at the first 400 ms of a recording,
# raw and through the voice microphone (Sony Xperia 1 VI, pdx245).
#
# Why: recordings through the voice microphone begin with a click (22
# November 2026). The speaker amplifiers were ruled out. Sony's own driver
# keeps a microphone's path muted for 40 ms after switching it on; the
# mainline driver we use does not. If the click is the microphone switching
# on, the RAW recording has it too, in its first few hundredths of a second,
# where the earlier test did not look and where a played-back file is hard
# to hear. This script looks there.
#
# Needs: PipeWire running, pactl (libpulse), pw-record, od, awk. Run as the
# ordinary user (alarm), not as root. Keep quiet while it runs (about 25
# seconds), with KRecorder and the Settings app closed, so that the
# microphones are switched off before each recording.
#
# What it does: waits 8 seconds, records 2 seconds from the hardware
# microphone; waits 8 seconds, records 2 seconds from the voice microphone
# if it is there. For each recording it prints, for each channel, the
# loudest sample in every 10 ms of the first 400 ms, in dB below full scale
# (0 is the loudest a recording can hold; -90 is near silence), and the
# average and loudest level between 0.5 and 1.5 s for comparison.
#
# What it changes: nothing. Files written: /tmp/mic-start-raw.wav,
# /tmp/mic-start-voice.wav and /tmp/mic-start.txt (the tables).
#
# To analyse an existing recording instead:
#   pdx245-mic-start.sh /path/to/file.wav
# (16-bit, 2 channels, 48 kHz).

set -u
RATE=48000
OUT=${MIC_START_OUT:-/tmp/mic-start.txt}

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
		NF == 2 {
			b = int(n / (r / 100)); n++
			a1 = absv($1); a2 = absv($2)
			if (b < 40) {
				if (a1 > p1[b]) p1[b] = a1
				if (a2 > p2[b]) p2[b] = a2
			}
			t = n / r
			if (t >= 0.5 && t < 1.5) {
				c++; s1 += $1; s2 += $2; q1 += $1 * $1; q2 += $2 * $2
				if (a1 > m1) m1 = a1
				if (a2 > m2) m2 = a2
			}
		}
		END {
			for (g = 0; g < 2; g++) {
				printf "   10 ms steps  "
				for (b = g * 20; b < g * 20 + 20; b++) printf "%4d", b * 10
				printf "  (ms from the start)\n"
				printf "   ch1 loudest  "
				for (b = g * 20; b < g * 20 + 20; b++) printf "%4.0f", db(p1[b])
				printf "\n   ch2 loudest  "
				for (b = g * 20; b < g * 20 + 20; b++) printf "%4.0f", db(p2[b])
				printf "\n"
			}
			if (c) {
				v1 = q1 / c - (s1 / c) ^ 2; if (v1 < 0) v1 = 0
				v2 = q2 / c - (s2 / c) ^ 2; if (v2 < 0) v2 = 0
				printf "   0.5 to 1.5 s: ch1 average %.1f, loudest %.1f; ch2 average %.1f, loudest %.1f\n",
					db(sqrt(v1)), db(m1), db(sqrt(v2)), db(m2)
			}
			printf "   samples per channel: %d (%.2f s)\n", n, n / r
		}'
}

if [ $# -ge 1 ]; then
	[ -s "$1" ] || { echo "No such recording: $1"; exit 1; }
	analyse "$1" | tee "$OUT"
	exit
fi

for tool in pactl pw-record od awk tail grep; do
	command -v "$tool" >/dev/null || { echo "Missing tool: $tool"; exit 1; }
done

hw=$(LC_ALL=C pactl list sources short | awk '$2 ~ /^alsa_input\.platform-sound\./ && $2 !~ /Headset/ { print $2; exit }')
voice=$(LC_ALL=C pactl list sources short | awk '$2 == "pdx245_voice_mic" { print $2; exit }')
if [ -z "$hw" ]; then
	echo "No hardware microphone (alsa_input.platform-sound...) found. Sources:"
	LC_ALL=C pactl list sources short
	exit 1
fi

rec() {	# rec TARGET FILE
	rm -f "$2"
	pw-record --target "$1" --rate "$RATE" --channels 2 --format s16 "$2" 2>/dev/null &
	local pid=$!
	sleep 2
	kill -TERM "$pid" 2>/dev/null
	wait "$pid" 2>/dev/null
}

{
	echo "== start of a recording, $(date '+%F %T') =="
	echo "default microphone: $(pactl get-default-source 2>/dev/null)"
	echo "hardware microphone: $hw"
	echo "voice microphone: ${voice:-not running}"
} | tee "$OUT"

echo "Keep quiet. Waiting 8 seconds so that the microphones switch off..."
sleep 8
echo "Recording 2 seconds from the hardware microphone..."
rec "$hw" /tmp/mic-start-raw.wav
{
	echo "== raw (hardware microphone) =="
	if [ -s /tmp/mic-start-raw.wav ]; then analyse /tmp/mic-start-raw.wav; else echo "   no recording was written"; fi
} | tee -a "$OUT"

if [ -n "$voice" ]; then
	echo "Waiting 8 seconds again..."
	sleep 8
	echo "Recording 2 seconds from the voice microphone..."
	rec "$voice" /tmp/mic-start-voice.wav
	{
		echo "== processed (voice microphone) =="
		if [ -s /tmp/mic-start-voice.wav ]; then analyse /tmp/mic-start-voice.wav; else echo "   no recording was written"; fi
	} | tee -a "$OUT"
fi

echo
echo "Tables saved in $OUT"
