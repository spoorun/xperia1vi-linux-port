#!/bin/bash
# pdx245-mic-power.sh - show whether the built-in microphones are powered
# and whether their recording device is open (Sony Xperia 1 VI, pdx245).
#
# Why: the sound profile always lists a microphone device, and the sound
# settings always show one, whether or not anything is recording. That is
# only a route, set and waiting. The kernel powers a microphone (its supply,
# "MIC BIAS", and its clock, switched with "VA DMIC") only while a recording
# is open on the path that leads from it. This script reads that state from
# the kernel, so that it need not be taken on trust.
#
# Needs: root, because the kernel's sound debug files are root only:
#   sudo /home/alarm/Dev/pdx245-mic-power.sh [label]
# The optional label is printed in the heading (for example: idle).
#
# What it reads:
#   /proc/asound/card0/pcm3c/sub0/status   recording device 3: "closed", or
#                                          its state while something records
#   /sys/kernel/debug/asoc/<card>/.../dapm/<part>   first line of each: the
#                                          part's name and On or Off
#   the process list, for the voice-microphone process
# What it changes: nothing. Files written: none.
#
# ASOC and PCMSTATUS can be set for testing; normally they are not.

set -u
shopt -s nullglob

ASOC=${ASOC:-/sys/kernel/debug/asoc}
PCMSTATUS=${PCMSTATUS:-/proc/asound/card0/pcm3c/sub0/status}

echo "== ${1:-reading} at $(date +%T) =="

if pgrep -f 'pipewire -c .*pdx245-voice-mic' >/dev/null 2>&1 ||
   pgrep -f 'pipewire -c .*voice-mic\.conf' >/dev/null 2>&1; then
	echo "voice-microphone process: running"
else
	echo "voice-microphone process: not running"
fi

if [ -r "$PCMSTATUS" ]; then
	echo "recording device 3: $(sed -n '1p' "$PCMSTATUS")"
else
	echo "recording device 3: $PCMSTATUS not readable"
fi

if [ ! -r "$ASOC" ]; then
	echo "Cannot read $ASOC: run this with sudo"
	exit 1
fi

mic=
on=
n=0
for f in "$ASOC"/*/dapm/* "$ASOC"/*/*/dapm/*; do
	name=${f##*/}
	[ "$name" = bias_level ] && continue
	IFS= read -r line < "$f" || continue
	case "$line" in
		"$name: On"*) state=On;;
		"$name: Off"*) state=Off;;
		*) continue;;
	esac
	n=$((n + 1))
	case "$name" in
		"VA DMIC1"|"VA DMIC3"|"VA DMIC5"|"MIC BIAS1"|"MIC BIAS3"|"MIC BIAS4"|"VA_AIF1 CAP")
			mic="$mic   $name: $state
";;
	esac
	[ "$state" = On ] && on="$on, $name"
done

echo "microphone parts (bottom = DMIC1 with BIAS1, top = DMIC3 with BIAS3, back = DMIC5 with BIAS4):"
if [ -n "$mic" ]; then
	printf '%s' "$mic" | sort
else
	echo "   none of the expected parts found"
fi
echo "parts read: $n"
if [ -n "$on" ]; then
	echo "every part that is on: ${on#, }"
else
	echo "every part that is on: none"
fi
