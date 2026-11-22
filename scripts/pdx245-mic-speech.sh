#!/bin/bash
# pdx245-mic-speech.sh (version 2) - speech test of the built-in microphones
# through PipeWire (Sony Xperia 1 VI, pdx245).
#
# Needs: sound profile version 6 or later, PipeWire running, pw-record and
# wpctl (packages pipewire and wireplumber), amixer (alsa-utils) for the
# settings lines. Run as the ordinary user (alarm), not as root.
#
# What it does: waits 3 seconds, then records 17 seconds from PipeWire's
# default microphone, in four parts, on the prompts:
#   QUIET   hold the phone still at arm's length and say nothing (5 s),
#   SPEAK   count aloud in a normal voice, phone still at arm's length (6 s),
#   RUB A   rub a fingertip across the first microphone hole (3 s),
#   RUB B   rub a fingertip across the second microphone hole (3 s).
# Which holes A and B are depends on the microphone device in use, and the
# prompts name them:
#   Mic1 (top and bottom)   A = top,    B = bottom
#   Mic2 (bottom alone)     A = bottom, B = top (expect little in B)
#   Mic3 (back and bottom)  A = back, beside the rear cameras, B = bottom
# It then prints, for each part and each channel:
#   peak  the loudest sample,
#   avg   the average level, with any constant offset taken out first,
#   hf    how much of that level changes fast, from one sample to the next:
#         about +3 is pure hiss, -15 or lower is voice or low-pitched sound,
# all in dB (peak and avg below full scale: 0 is the loudest a recording can
# hold, -90 is near silence), and
#   ch1-ch2  the level of the difference between the two channels (-99.9
#         means the two channels are the same, sample for sample).
# START is the first half second, measured apart, to show any switch-on
# thump. The first microphone of the device should be on channel 1 and the
# second on channel 2, so RUB A should be louder on channel 1 and RUB B on
# channel 2 (for Mic2 both channels should be the same throughout).
# It also prints the format PipeWire opened the sound card with and the
# microphone settings in force.
#
# Changes since version 1 (which measured the quiet part in the first second
# and so caught the start of the recording): a 3-second wait before
# recording, a longer quiet part measured from 2.5 s, the constant offset
# taken out of the averages, the hf and ch1-ch2 columns, the settings lines,
# and prompts that follow the microphone device.
#
# What it changes: nothing. No mixer setting is touched.
# Files written: /tmp/mic-speech.wav (the recording) and /tmp/mic-speech.txt
# (the table). Each run replaces them; to keep a run, pass a name:
#   pdx245-mic-speech.sh --keep mic2
# writes /tmp/mic-speech-mic2.wav and /tmp/mic-speech-mic2.txt instead.
#
# To analyse an existing recording instead of making one:
#   pdx245-mic-speech.sh /path/to/file.wav
# (16-bit, 2 channels, 48 kHz, laid out as above).

set -u

TAG=
if [ "${1:-}" = "--keep" ]; then
	TAG=-${2:?--keep needs a name}
	case "$TAG" in *[!A-Za-z0-9_-]*) echo "Use letters, digits, - and _ in the name"; exit 1;; esac
	shift 2
fi

WAV=/tmp/mic-speech$TAG.wav
OUT=${MIC_SPEECH_OUT:-/tmp/mic-speech$TAG.txt}
ERR=/tmp/mic-speech$TAG.err
CARD=0
HWP=/proc/asound/card$CARD/pcm3c/sub0/hw_params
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
		function rel(x, y) { return (x > 0 && y > 0) ? 20 * log(x / y) / log(10) : -99.9 }
		function nz(x) { return (x > -0.05 && x < 0.05) ? 0 : x }
		function part(t) {
			if (t >= 0.05 && t < 0.5) return 1
			if (t >= 2.5 && t < 4.8) return 2
			if (t >= 5.7 && t < 10.7) return 3
			if (t >= 11.7 && t < 13.7) return 4
			if (t >= 14.7 && t < 16.7) return 5
			return 0
		}
		NF == 2 {
			n++
			p = part(n / r)
			if (p) {
				cnt[p]++
				s1[p] += $1; s2[p] += $2
				sq1[p] += $1 * $1; sq2[p] += $2 * $2
				a = absv($1); b = absv($2)
				if (a > pk1[p]) pk1[p] = a
				if (b > pk2[p]) pk2[p] = b
				if (pp == p) {
					d = $1 - x1; dq1[p] += d * d
					d = $2 - x2; dq2[p] += d * d
					dcnt[p]++
				}
				d = $1 - $2; dfs[p] += d; dfq[p] += d * d
			}
			pp = p; x1 = $1; x2 = $2
		}
		END {
			name[1] = "START"; name[2] = "QUIET"; name[3] = "SPEAK"
			name[4] = "RUB-A"; name[5] = "RUB-B"
			printf "%-6s %8s %8s %6s %8s %8s %6s %8s\n", "part",
				"ch1-peak", "ch1-avg", "ch1-hf", "ch2-peak", "ch2-avg", "ch2-hf", "ch1-ch2"
			for (p = 1; p <= 5; p++) {
				if (!cnt[p]) { printf "%-6s %s\n", name[p], "no samples"; continue }
				m1 = s1[p] / cnt[p]; m2 = s2[p] / cnt[p]
				v1 = sq1[p] / cnt[p] - m1 * m1; if (v1 < 0) v1 = 0
				v2 = sq2[p] / cnt[p] - m2 * m2; if (v2 < 0) v2 = 0
				r1 = sqrt(v1); r2 = sqrt(v2)
				h1 = dcnt[p] ? sqrt(dq1[p] / dcnt[p]) : 0
				h2 = dcnt[p] ? sqrt(dq2[p] / dcnt[p]) : 0
				md = dfs[p] / cnt[p]
				vd = dfq[p] / cnt[p] - md * md; if (vd < 0) vd = 0
				printf "%-6s %8.1f %8.1f %6.1f %8.1f %8.1f %6.1f %8.1f\n", name[p],
					db(pk1[p]), db(r1), rel(h1, r1),
					db(pk2[p]), db(r2), rel(h2, r2), db(sqrt(vd))
				avg1[p] = db(r1); avg2[p] = db(r2)
				off1[p] = m1; off2[p] = m2
			}
			if (cnt[2] && cnt[3])
				printf "speech above quiet: ch1 %.1f dB, ch2 %.1f dB\n",
					avg1[3] - avg1[2], avg2[3] - avg2[2]
			if (cnt[2])
				printf "constant offset in the quiet part: ch1 %.1f, ch2 %.1f (full scale is 32768)\n",
					nz(off1[2]), nz(off2[2])
			printf "samples per channel: %d (%.1f s)\n", n, n / r
		}'
}

# One mixer setting, as "name = value" (for a list setting, the chosen name).
ctl() {
	amixer -c "$CARD" cget "name='$1'" 2>/dev/null | awk -v n="$1" '
		/; Item #/ { i = $3; sub(/^#/, "", i); v = $0; sub(/^[^\047]*\047/, "", v); sub(/\047.*$/, "", v); item[i] = v }
		/: values=/ { x = $0; sub(/^.*: values=/, "", x); val = x; got = 1 }
		END {
			if (!got) { printf "   %s = not read\n", n; exit }
			if (val in item) printf "   %s = %s\n", n, item[val]
			else printf "   %s = %s\n", n, val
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

src=$(wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>&1)
case "$src" in
	*HiFi__Mic2__*) A="BOTTOM"; B="TOP (expect little)";;
	*HiFi__Mic3__*) A="BACK (beside the rear cameras)"; B="BOTTOM";;
	*HiFi__Mic1__*|*HiFi__Mic__*) A="TOP"; B="BOTTOM";;
	*) A="FIRST microphone"; B="SECOND microphone";;
esac

{
	echo "== default microphone, as PipeWire sees it =="
	printf '%s\n' "$src" |
		grep -E 'node\.name|node\.description|api\.alsa\.pcm\.device|device\.profile\.description|audio\.channels|audio\.position' |
		sed 's/^[ *]*/   /'
	echo "== microphone settings in force =="
	if command -v amixer >/dev/null; then
		for c in 'VA DMIC MUX0' 'VA_DEC0 Volume' 'VA_DEC0 MODE' \
			'VA DMIC MUX1' 'VA_DEC1 Volume' 'VA_DEC1 MODE'; do
			ctl "$c"
		done
	else
		echo "   amixer is not installed; not read"
	fi
} | tee "$OUT"

rm -f "$WAV"
echo
echo "Hold the phone at arm's length, screen towards you, and keep still."
echo "Recording starts in 3 seconds and runs for 17. Follow the prompts."
sleep 3
pw-record --rate "$RATE" --channels 2 --format s16 "$WAV" 2>"$ERR" &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null; exit 130' INT TERM

echo "   NOW: QUIET (keep still, say nothing)"
sleep 5
echo "   NOW: SPEAK (count aloud, normal voice, phone still at arm's length)"
sleep 3
hw=$(cat "$HWP" 2>/dev/null | tr '\n' ' ')
sleep 3
echo "   NOW: rub the $A hole"
sleep 3
echo "   NOW: rub the $B hole"
sleep 3
kill -TERM "$pid" 2>/dev/null
wait "$pid" 2>/dev/null
trap - INT TERM
echo "   done"
echo

{
	echo "== format the sound card was opened with (device 3) =="
	echo "   ${hw:-not read}"
	if [ -s "$ERR" ]; then
		echo "== pw-record messages =="
		sed 's/^/   /' "$ERR"
	fi
	echo "== levels, dB (RUB-A: $A; RUB-B: $B) =="
	if [ -s "$WAV" ]; then
		analyse "$WAV"
	else
		echo "   no recording was written"
	fi
} | tee -a "$OUT"

echo
echo "Table saved in $OUT; recording in $WAV"
