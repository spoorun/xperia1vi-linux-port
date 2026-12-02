#!/bin/bash
# pdx245-headset-mic.sh - checks and a recording test for the wired headset's
# microphone (Sony Xperia 1 VI, pdx245; sound profile version 9 or later).
#
# Authors: Störm (spoorun) assisted by Claude, 24 November 2026.
# Version 2 (24 November 2026, evening): records two channels and reports
# each separately; the check also lists PipeWire's profiles for the card.
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Run as the ordinary user (alarm), not as root.
#
#   pdx245-headset-mic.sh check
#       Prints whether the mixer controls the "Headset" device uses exist,
#       the state of the two jack switches, the devices of the installed
#       sound profile and its version line, PipeWire's profiles for the
#       card (and which is active), and its recording source on capture
#       device 2. Changes nothing.
#
#   pdx245-headset-mic.sh test
#       Records 14 seconds from the headset microphone through PipeWire
#       (the sound card's capture device 2), on three prompts:
#         QUIET  say nothing (4 s)
#         SPEAK  count aloud in a normal voice into the headset's microphone (6 s)
#         TAP    tap the headset's microphone lightly with a fingertip (3 s)
#       in two channels, then prints, for each part and each channel, the
#       loudest sample (peak) and the average
#       level (avg), in dB below full scale (0 is the loudest a recording can
#       hold, -90 is near silence), the format the sound card was opened
#       with, and the mixer settings in force during the recording.
#       Changes no setting itself; PipeWire switches the Headset device on
#       for the recording and off after it.
#       Files written: /tmp/headset-mic.wav and /tmp/headset-mic.txt.
#
#   pdx245-headset-mic.sh /path/to/file.wav
#       Analyses an existing recording (16-bit, 1 or 2 channels, 48 kHz) the same way.
#
# Needs: amixer and alsaucm (alsa-utils), pw-record, pw-dump (pipewire),
# python3 (to pick the recording source out of pw-dump's list).
set -u
CARD=0
PCM=2
RATE=48000
WAV=/tmp/headset-mic.wav
OUT=/tmp/headset-mic.txt
HWP=/proc/asound/card$CARD/pcm${PCM}c/sub0/hw_params
CONTROLS=('ADC2_MIXER Switch' 'ADC2 MUX' 'ADC2 Switch' 'ADC2 Volume' 'TX1 MODE'
	'MBHC Switch' 'TX DEC0 MUX' 'TX SMIC MUX0' 'TX_AIF1_CAP Mixer DEC0'
	'DEC0 MODE' 'TX_DEC0 Volume' 'MultiMedia3 Mixer TX_CODEC_DMA_TX_3'
	'DEC0_BCS Switch')
SHOW=('ADC2 MUX' 'ADC2 Switch' 'ADC2 Volume' 'TX1 MODE' 'MBHC Switch'
	'TX DEC0 MUX' 'TX SMIC MUX0' 'TX_AIF1_CAP Mixer DEC0' 'TX_DEC0 Volume'
	'MultiMedia3 Mixer TX_CODEC_DMA_TX_3' 'DEC0_BCS Switch')

value() {	# value CONTROL [IFACE]: the control's current value, on one line
	amixer -c "$CARD" cget "iface=${2:-MIXER},name=$1" 2>/dev/null |
		sed -n 's/^  : values=//p' | head -n1
}

source_node() {	# the PipeWire recording source on capture device $PCM of card $CARD
	pw-dump 2>/dev/null | python3 -c '
import json, sys
card, pcm = sys.argv[1], sys.argv[2]
try:
    objs = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for o in objs:
    p = (o.get("info") or {}).get("props") or {}
    if p.get("media.class") != "Audio/Source":
        continue
    dev = str(p.get("api.alsa.pcm.device", p.get("alsa.device", "")))
    path = str(p.get("api.alsa.path", ""))
    crd = str(p.get("api.alsa.pcm.card", p.get("alsa.card", card)))
    if crd == card and (dev == pcm or path.endswith("," + pcm)):
        print(p.get("node.name", ""))
        break
' "$CARD" "$PCM"
}

card_profiles() {	# PipeWire's profiles for the ALSA sound card, and the active one
	pw-dump 2>/dev/null | python3 -c '
import json, sys
try:
    objs = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for o in objs:
    i = o.get("info") or {}
    p = i.get("props") or {}
    if p.get("device.api") != "alsa" or p.get("media.class") != "Audio/Device":
        continue
    pr = i.get("params") or {}
    for x in pr.get("Profile", []):
        print("active: " + str(x.get("description")))
    for x in pr.get("EnumProfile", []):
        print("profile: " + str(x.get("description")) + " (available: " + str(x.get("available")) + ")")
'
}

check() {
	echo "== mixer controls the Headset device uses (DEC0_BCS Switch is for a later test)"
	for c in "${CONTROLS[@]}"; do
		if amixer -c "$CARD" cget "name=$c" >/dev/null 2>&1; then
			echo "OK       $c"
		else
			echo "MISSING  $c"
		fi
	done
	echo "== jack switches (on = plugged)"
	for j in 'Headphone Jack' 'Mic Jack'; do
		v=$(value "$j" CARD)
		echo "$j: ${v:-not found}"
	done
	echo "== devices of the installed sound profile"
	alsaucm -c "hw:$CARD" list _devices/HiFi 2>&1 | grep -E '^ +[0-9]+: ' || echo "(alsaucm listed none)"
	echo "== installed profile's version line"
	grep -m1 'Sound profile version' /usr/share/alsa/ucm2/Qualcomm/sm8650/PDX245/SM8650-PDX245.conf 2>/dev/null || echo "(not found)"
	echo "== PipeWire: the sound card's profiles"
	p=$(card_profiles)
	echo "${p:-(none found)}"
	echo "== PipeWire recording source on capture device $PCM"
	n=$(source_node)
	echo "${n:-none}"
}

analyse() {
	local f=$1 off ch
	ch=$(od -An -t u2 -j 22 -N 2 "$f" 2>/dev/null | tr -d ' ')
	case "$ch" in 1|2) ;; *) ch=1 ;; esac
	off=$(LC_ALL=C grep -abo -m1 'data' "$f" | head -n1 | cut -d: -f1)
	if [ -z "$off" ]; then
		echo "No data chunk found in $f"
		return 1
	fi
	tail -c +$((off + 9)) "$f" | od -An -v -t d2 -w$((2 * ch)) | awk -v r="$RATE" -v ch="$ch" '
		function absv(x) { return x < 0 ? -x : x }
		function db(x) { return x > 0 ? 20 * log(x / 32768) / log(10) : -99.9 }
		function part(t) {
			if (t < 0.5) return 1			# START
			if (t >= 2.0 && t < 4.8) return 2	# QUIET
			if (t >= 5.5 && t < 10.8) return 3	# SPEAK
			if (t >= 11.3 && t < 13.8) return 4	# TAP
			return 0
		}
		{
			t = (NR - 1) / r; p = part(t); if (!p) next
			for (c = 1; c <= ch && c <= NF; c++) {
				k = p "," c; v = $c; n[k]++; s[k] += v; q[k] += v * v
				if (absv(v) > pk[k]) pk[k] = absv(v)
			}
		}
		END {
			name[1] = "START"; name[2] = "QUIET"; name[3] = "SPEAK"; name[4] = "TAP"
			printf "%-6s", "part"
			for (c = 1; c <= ch; c++) printf "  ch%d peak  ch%d avg", c, c
			printf "   (dB below full scale)\n"
			for (p = 1; p <= 4; p++) {
				printf "%-6s", name[p]
				for (c = 1; c <= ch; c++) {
					k = p "," c
					if (!n[k]) { printf "  %8s %7s", "-", "-"; continue }
					m = s[k] / n[k]; var = q[k] / n[k] - m * m; if (var < 0) var = 0
					printf "  %8.1f %7.1f", db(pk[k]), db(sqrt(var))
				}
				printf "\n"
			}
			printf "channels: %d; length: %.1f s\n", ch, NR / r
		}'
}

case "${1:-}" in
check)
	check
	exit 0
	;;
test)
	;;
"")
	echo "Usage: $0 check | test | /path/to/file.wav"
	exit 1
	;;
*)
	analyse "$1"
	exit $?
	;;
esac

for t in amixer pw-record pw-dump python3; do
	command -v "$t" >/dev/null 2>&1 || { echo "Missing: $t"; exit 1; }
done
[ "$(id -u)" != 0 ] || { echo "Run as alarm, not as root."; exit 1; }
NODE=$(source_node)
if [ -z "$NODE" ]; then
	echo "PipeWire has no recording source on capture device $PCM of the sound card."
	echo "Is sound profile version 9 installed, and was the phone restarted after installing it?"
	echo "Run: $0 check"
	exit 1
fi
MIC=$(value 'Mic Jack' CARD)
{
	echo "pdx245-headset-mic.sh test, $(date '+%Y-%m-%d %H:%M')"
	echo "source: $NODE"
	echo "Mic Jack before recording: ${MIC:-not found}; Headphone Jack: $(value 'Headphone Jack' CARD)"
} | tee "$OUT"
[ "$MIC" = on ] || echo "Note: the Mic Jack switch is not on, so no headset is detected. Recording anyway."
rm -f "$WAV"
echo "Recording starts in 2 seconds. Hold the phone still."
sleep 2
pw-record --target "$NODE" --rate "$RATE" --channels 2 --format s16 "$WAV" 2>/tmp/headset-mic.err &
REC=$!
sleep 1
echo ">>> QUIET: say nothing (4 s)"
sleep 2
{
	echo "sound card device during recording: $(tr '\n' ' ' < "$HWP" 2>/dev/null)"
	for c in "${SHOW[@]}"; do echo "  $c = $(value "$c")"; done
	echo "  Mic Jack = $(value 'Mic Jack' CARD)"
} >> "$OUT"
sleep 2
echo ">>> SPEAK: count aloud into the headset's microphone (6 s)"
sleep 6
echo ">>> TAP: tap the headset's microphone lightly (3 s)"
sleep 3
sleep 0.5
kill -INT "$REC" 2>/dev/null
wait "$REC" 2>/dev/null
echo ">>> Done."
if [ ! -s "$WAV" ]; then
	echo "No recording was written. pw-record said:" | tee -a "$OUT"
	cat /tmp/headset-mic.err | tee -a "$OUT"
	exit 1
fi
analyse "$WAV" | tee -a "$OUT"
echo
echo "The whole result is in $OUT:"
cat "$OUT"
