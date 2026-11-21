#!/bin/bash
# pdx245-mic-test.sh - by-hand test of the three built-in microphones
# (Sony Xperia 1 VI, pdx245), recorded through the VA macro.
#
# Needs: kernel K14d or later, sound topology version 4, alsa-utils.
# Run as the ordinary user (alarm), not as root.
#
# What it does: for each microphone input (DMIC1, DMIC3, DMIC5) it records
# 9 seconds while you rub a fingertip across one microphone hole at a time
# (bottom edge, then top edge, then the back beside the cameras; 3 seconds
# each, on the prompts). It then prints how loud each input was during each
# rub. The loudest of the three tells which input is which hole; all zeros
# means no signal reached that input.
#
# What it changes: five mixer settings, put back as they were when it ends
# (also on Ctrl+C). Nothing is saved. Files written: /tmp/mic-dmic1.wav,
# /tmp/mic-dmic3.wav, /tmp/mic-dmic5.wav, their .err files and
# /tmp/mic-test.txt (the table).
#
# Level: decimator volume 84 = 0 dB, the value in Sony's mixer file.

set -u

CARD=0
PCM="hw:${CARD},3"          # MultiMedia4 Capture
OUT=/tmp/mic-test.txt
CTLS=("MultiMedia4 Mixer VA_CODEC_DMA_TX_0" "VA DEC0 MUX" "VA DMIC MUX0"
      "VA_AIF1_CAP Mixer DEC0" "VA_DEC0 Volume")
declare -A SAVED

for tool in amixer arecord od awk tail; do
	command -v "$tool" >/dev/null || { echo "Missing tool: $tool"; exit 1; }
done

# All five controls must exist, or the kernel or topology is not the new one.
for c in "${CTLS[@]}"; do
	v=$(amixer -c "$CARD" cget "name=$c" 2>/dev/null | sed -n 's/^ *: values=//p')
	if [ -z "$v" ]; then
		echo "Control not found: $c"
		echo "Stopping: kernel K14d or topology version 4 is not in place."
		exit 1
	fi
	SAVED["$c"]=$v
done

cs() {
	amixer -q -c "$CARD" cset "name=$1" "$2" || echo "FAILED to set: $1 = $2"
}

restore() {
	trap - EXIT INT TERM
	# Mixer switch first, so the path is off before the rest changes.
	cs "VA_AIF1_CAP Mixer DEC0" "${SAVED[VA_AIF1_CAP Mixer DEC0]}"
	cs "VA DMIC MUX0" "${SAVED[VA DMIC MUX0]}"
	cs "VA DEC0 MUX" "${SAVED[VA DEC0 MUX]}"
	cs "VA_DEC0 Volume" "${SAVED[VA_DEC0 Volume]}"
	cs "MultiMedia4 Mixer VA_CODEC_DMA_TX_0" "${SAVED[MultiMedia4 Mixer VA_CODEC_DMA_TX_0]}"
	echo "Mixer settings put back."
}
trap '[ -n "${pid:-}" ] && kill "$pid" 2>/dev/null; restore; exit 130' INT TERM
trap restore EXIT

echo "Three recordings of 9 seconds each. On each prompt, rub a fingertip"
echo "across the named microphone hole until the next prompt."
echo

cs "MultiMedia4 Mixer VA_CODEC_DMA_TX_0" 1
cs "VA DEC0 MUX" VA_DMIC
cs "VA_DEC0 Volume" 84
cs "VA_AIF1_CAP Mixer DEC0" 1

for n in 1 3 5; do
	f=/tmp/mic-dmic$n.wav
	rm -f "$f" "$f.err"
	cs "VA DMIC MUX0" "DMIC$n"
	echo "== Input DMIC$n: starting in 3 seconds =="
	sleep 3
	arecord -q -D "$PCM" -f S16_LE -r 48000 -c 2 -d 9 "$f" 2>"$f.err" &
	pid=$!
	echo "   NOW: BOTTOM hole"
	sleep 3
	echo "   NOW: TOP hole"
	sleep 3
	echo "   NOW: BACK hole (beside the cameras)"
	sleep 3
	wait "$pid"
	rc=$?
	echo "   done (arecord exit code $rc)"
	[ -s "$f.err" ] && sed 's/^/   arecord: /' "$f.err"
	echo
done

# Left channel = the input under test (decimator 0). Right channel is unused
# and should be all zeros. Windows skip the first 0.6 s and the last 0.3 s of
# each 3-second rub, to allow for reaction time.
{
	printf '%-6s %8s %8s %6s %9s %9s %9s %14s\n' \
		input frames nonzero peak bottom top back right-nonzero
	for n in 1 3 5; do
		f=/tmp/mic-dmic$n.wav
		if [ ! -s "$f" ]; then
			printf '%-6s %s\n' "DMIC$n" "no recording"
			continue
		fi
		tail -c +45 "$f" | od -An -v -t d2 -w4 | awk -v name="DMIC$n" -v r=48000 '
			{
				l = $1; if (l < 0) l = -l
				if ($1 != 0) nz++
				if ($2 != 0) rnz++
				if (l > peak) peak = l
				t = NR / r
				if (t >= 0.6 && t < 2.7) { s1 += l; n1++ }
				else if (t >= 3.6 && t < 5.7) { s2 += l; n2++ }
				else if (t >= 6.6 && t < 8.7) { s3 += l; n3++ }
			}
			END {
				printf "%-6s %8d %8d %6d %9.1f %9.1f %9.1f %14d\n", name, NR, nz, peak,
					(n1 ? s1 / n1 : 0), (n2 ? s2 / n2 : 0), (n3 ? s3 / n3 : 0), rnz
			}'
	done
} | tee "$OUT"

echo
echo "Table saved in $OUT"
