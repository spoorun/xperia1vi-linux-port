#!/bin/bash
# pdx245-mic-speech.sh - speech test of the built-in microphones through
# PipeWire (Sony Xperia 1 VI, pdx245).
#
# Needs: sound profile version 6 or later (the "Mic" device), PipeWire
# running, pw-record and wpctl (packages pipewire and wireplumber).
# Run as the ordinary user (alarm), not as root.
#
# What it does: records 13.5 seconds from PipeWire's default microphone, in
# four parts, on the prompts:
#   QUIET   say nothing (the noise floor),
#   SPEAK   count aloud in a normal voice, phone at arm's length,
#   TOP     rub a fingertip across the top microphone hole,
#   BOTTOM  rub a fingertip across the bottom microphone hole.
# It then prints, for each part and each channel, the peak and the average
# level in dB below full scale (0 is the loudest a recording can hold; -90
# is near silence), and the format PipeWire opened the sound card with.
# In profile version 6 channel 1 should be the top microphone and channel 2
# the bottom one, so TOP should be louder on channel 1 and BOTTOM on
# channel 2.
#
# What it changes: nothing. No mixer setting is touched.
# Files written: /tmp/mic-speech.wav (the recording) and /tmp/mic-speech.txt
# (the table).
#
# To analyse an existing recording instead of making one:
#   pdx245-mic-speech.sh /path/to/file.wav
# (16-bit, 2 channels, 48 kHz, laid out as above).

set -u

WAV=/tmp/mic-speech.wav
OUT=${MIC_SPEECH_OUT:-/tmp/mic-speech.txt}
HWP=/proc/asound/card0/pcm3c/sub0/hw_params
RATE=48000

analyse() {
	local f=$1 off
	# Find the start of the samples: the 4 bytes after the "data" tag are
	# the chunk size, the samples follow.
	off=$(LC_ALL=C grep -abo -m1 'data' "$f" | head -n1 | cut -d: -f1)
	if [ -z "$off" ]; then
		echo "No data chunk found in $f"
		return 1
	fi
	tail -c +$((off + 9)) "$f" | od -An -v -t d2 -w4 | awk -v r="$RATE" '
		function absv(x) { return x < 0 ? -x : x }
		function db(x) { return x > 0 ? 20 * log(x / 32768) / log(10) : -99.9 }
		function part(t) {
			if (t >= 0.2 && t < 1.0) return 1
			if (t >= 2.2 && t < 7.0) return 2
			if (t >= 8.2 && t < 10.0) return 3
			if (t >= 11.2 && t < 13.0) return 4
			return 0
		}
		NF == 2 {
			n++
			p = part(n / r)
			if (!p) next
			a = absv($1); b = absv($2)
			cnt[p]++
			sq1[p] += a * a; sq2[p] += b * b
			if (a > pk1[p]) pk1[p] = a
			if (b > pk2[p]) pk2[p] = b
		}
		END {
			name[1] = "QUIET"; name[2] = "SPEAK"; name[3] = "TOP"; name[4] = "BOTTOM"
			printf "%-7s %9s %9s %9s %9s\n", "part", "ch1-peak", "ch1-avg", "ch2-peak", "ch2-avg"
			for (p = 1; p <= 4; p++) {
				if (!cnt[p]) { printf "%-7s %s\n", name[p], "no samples"; continue }
				printf "%-7s %9.1f %9.1f %9.1f %9.1f\n", name[p],
					db(pk1[p]), db(sqrt(sq1[p] / cnt[p])),
					db(pk2[p]), db(sqrt(sq2[p] / cnt[p]))
			}
			printf "samples per channel: %d (%.1f s)\n", n, n / r
		}'
}

if [ $# -ge 1 ]; then
	[ -s "$1" ] || { echo "No such recording: $1"; exit 1; }
	analyse "$1" | tee "$OUT"
	exit
fi

for tool in pw-record wpctl od awk tail grep; do
	command -v "$tool" >/dev/null || { echo "Missing tool: $tool"; exit 1; }
done

{
	echo "== default microphone, as PipeWire sees it =="
	wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>&1 |
		grep -E 'node\.name|node\.description|api\.alsa\.pcm\.device|device\.profile\.description|audio\.channels|audio\.position' |
		sed 's/^[ *]*/   /'
} | tee "$OUT"

rm -f "$WAV"
echo
echo "Recording 13.5 seconds. Follow the prompts."
pw-record --rate "$RATE" --channels 2 --format s16 "$WAV" 2>/tmp/mic-speech.err &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null; exit 130' INT TERM

echo "   NOW: QUIET (say nothing)"
sleep 1.5
echo "   NOW: SPEAK (count aloud, normal voice, phone at arm's length)"
sleep 3
hw=$(cat "$HWP" 2>/dev/null | tr '\n' ' ')
sleep 3
echo "   NOW: rub the TOP hole"
sleep 3
echo "   NOW: rub the BOTTOM hole"
sleep 3
kill -TERM "$pid" 2>/dev/null
wait "$pid" 2>/dev/null
trap - INT TERM
echo "   done"
echo

{
	echo "== format the sound card was opened with (device 3) =="
	echo "   ${hw:-not read}"
	if [ -s /tmp/mic-speech.err ]; then
		echo "== pw-record messages =="
		sed 's/^/   /' /tmp/mic-speech.err
	fi
	echo "== levels, dB below full scale =="
	if [ -s "$WAV" ]; then
		analyse "$WAV"
	else
		echo "   no recording was written"
	fi
} | tee -a "$OUT"

echo
echo "Table saved in $OUT; recording in $WAV"
