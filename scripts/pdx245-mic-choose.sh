#!/bin/bash
# pdx245-mic-choose.sh - choose which built-in microphones PipeWire records
# from (Sony Xperia 1 VI, pdx245; sound profile version 7 or later).
#
# Needs: PipeWire running, pactl (package libpulse). Run as the ordinary
# user (alarm), not as root.
#
# Sound profile version 7 has three microphone devices, of which one is
# active at a time; PipeWire offers each as a profile of the sound card:
#   1  Mic1  top and bottom microphones, a stereo pair (the default)
#   2  Mic2  the bottom microphone alone, on both channels
#   3  Mic3  back and bottom microphones
#
# Usage:
#   pdx245-mic-choose.sh        show the card's profiles and the active one
#   pdx245-mic-choose.sh 2      switch to the profile with Mic2 (1, 2 or 3)
#
# What it changes: with a number, the sound card's active profile. The sound
# service remembers a profile chosen this way across restarts; to go back to
# the default, run it with 1. Without a number it changes nothing.
# Files written: none.

set -u

command -v pactl >/dev/null || { echo "Missing tool: pactl (package libpulse)"; exit 1; }

card=$(LC_ALL=C pactl list cards short | awk '$2 ~ /platform-sound/ { print $2; exit }')
if [ -z "$card" ]; then
	echo "No sound card with platform-sound in its name. Cards:"
	LC_ALL=C pactl list cards short
	exit 1
fi

# The card's profile names, one per line (the text before the first ": ").
profiles() {
	LC_ALL=C pactl list cards | awk -v c="$card" '
		/^\tName: / { on = ($2 == c); inprof = 0; next }
		on && /^\tProfiles:/ { inprof = 1; next }
		on && inprof && /^\t\t/ {
			line = $0; sub(/^\t\t/, "", line)
			i = index(line, ": ")
			if (i) print substr(line, 1, i - 1)
			next
		}
		on && inprof { inprof = 0 }'
}

active() {
	LC_ALL=C pactl list cards | awk -v c="$card" '
		/^\tName: / { on = ($2 == c); next }
		on && /^\tActive Profile: / { sub(/^\tActive Profile: /, ""); print; exit }'
}

show() {
	echo "card: $card"
	echo "profiles:"
	profiles | sed 's/^/   /'
	echo "active: $(active)"
}

if [ $# -eq 0 ]; then
	show
	exit 0
fi

case "$1" in
	1|2|3) ;;
	*) echo "Give 1, 2 or 3 (or nothing, to show the profiles)"; exit 1;;
esac

want=$(profiles | grep -E "(\(|, )Mic$1(,|\))" | head -n1)
if [ -z "$want" ]; then
	echo "No profile with Mic$1 found; nothing changed."
	show
	exit 1
fi

if ! pactl set-card-profile "$card" "$want"; then
	echo "The switch was refused; nothing changed."
	show
	exit 1
fi
sleep 1
show
if command -v wpctl >/dev/null; then
	echo "default microphone now:"
	wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>&1 | grep -E 'node\.name|node\.description' | sed 's/^[ *]*/   /'
fi
