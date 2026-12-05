#!/bin/bash
# pdx245-jack-wake.sh - does a headset plug get noticed while the sound
# buses sleep, and while they are awake? (Sony Xperia 1 VI, pdx245)
#
# Why: on K15 (5 December 2026) a headset plugged in after 90 seconds of
# silence was not noticed: both jack switches read "off" and the Sound
# settings did not offer it, although the kernel had set the wake bit of
# pin 166 at start. On 22 November 2026 (K14c) the same test passed. This
# script repeats the test in five stages and reads, at each stage, what
# tells the cases apart.
#
# Needs: alsa-utils (amixer), journalctl. Run as the ordinary user (alarm),
# not as root, in a terminal you can answer prompts in (SSH is fine).
# Have the headset in your hand and a sound source ready on the phone.
# It takes about three minutes.
#
# What it reads at each stage:
#   - the two jack switches (Headphone Jack, Mic Jack);
#   - how often the wake interrupt of each sound bus and the codec's plug
#     interrupts have fired since the start (/proc/interrupts);
#   - whether each sound bus and the codec are awake ("active") or asleep
#     ("suspended").
# At the end: the kernel's sound-bus and codec lines since the script began.
#
# What it changes: nothing. Files written: /tmp/jack-wake.txt (a copy of
# what is printed).

set -u
OUT=${JACK_WAKE_OUT:-/tmp/jack-wake.txt}
PROC_INT=${JACK_WAKE_INTERRUPTS:-/proc/interrupts}
SYS=${JACK_WAKE_SYS:-/sys}
SILENCE=${JACK_WAKE_SILENCE:-90}
CARD=${JACK_WAKE_CARD:-0}
START=$(date +%s)

jack() {
	local v
	v=$(amixer -c "$CARD" cget "iface=CARD,name=$1" 2>/dev/null |
		sed -n 's/^ *: values=//p' | head -n1)
	echo "${v:-not found}"
}

irqs() {
	# One line per interrupt whose name matches: its number, its name and
	# the total over all processors. After the per-processor counts a line
	# of /proc/interrupts holds the chip, the chip's own number, the
	# trigger type and then the name.
	awk '
		/swr_wake_irq|soundwire|mbhc sw intr|Elect Insert|Elect Remove/ {
			total = 0; i = 2
			while (i <= NF && $i ~ /^[0-9]+$/) { total += $i; i++ }
			name = ""
			for (j = i + 3; j <= NF; j++) name = name (name == "" ? "" : " ") $j
			if (name == "") name = $NF
			sub(/:$/, "", $1)
			printf "     irq %-4s %-22s %d\n", $1, name, total
		}' "$PROC_INT"
}

pm() {
	local d f
	for d in "$SYS"/bus/platform/devices/*soundwire* \
		"$SYS"/bus/platform/devices/*audio-codec* \
		"$SYS"/bus/soundwire/devices/*; do
		f=$d/power/runtime_status
		[ -r "$f" ] || continue
		printf "     %-34s %s\n" "$(basename "$d")" "$(cat "$f")"
	done
}

snap() {
	echo
	echo "== $1 ($(date +%H:%M:%S))"
	echo "   Headphone Jack: $(jack 'Headphone Jack')   Mic Jack: $(jack 'Mic Jack')"
	echo "   interrupts (totals since start-up):"
	irqs
	echo "   awake or asleep:"
	pm
}

TTY=${JACK_WAKE_TTY-/dev/tty}
if [ -n "$TTY" ] && ! ( : < "$TTY" ) 2>/dev/null; then
	TTY=
fi

ask() {
	echo
	echo ">> $1"
	echo "   (press Enter when done)"
	if [ -n "$TTY" ]; then
		read -r _ < "$TTY"
	else
		read -r _
	fi
}

count() {
	local n=$1
	while [ "$n" -gt 0 ]; do
		[ -n "$TTY" ] && printf "\r   waiting %3d s " "$n" > "$TTY"
		sleep "${JACK_WAKE_TICK:-1}"
		n=$((n - 1))
	done
	[ -n "$TTY" ] && printf "\r                    \r" > "$TTY"
	return 0
}

{
	echo "pdx245-jack-wake.sh, $(date '+%Y-%m-%d %H:%M'), kernel $(uname -r)"
	snap "0. as found"

	ask "Stage 1. Stop all sound on the phone. Then unplug the headset."
	count 5
	snap "1. unplugged, 5 s later"

	echo
	echo ">> Stage 2. Keep the phone silent. Waiting $SILENCE seconds."
	count "$SILENCE"
	snap "2. after $SILENCE s of silence"

	ask "Stage 3. Plug the headset in now. Start no sound yet."
	count 15
	snap "3. plugged in while silent, 15 s later"

	ask "Stage 4. Start some sound on the phone now and leave it playing."
	count 10
	snap "4. sound playing, 10 s later"

	ask "Stage 5. With the sound still playing: unplug, count to five, plug in again."
	count 10
	snap "5. replugged with sound playing, 10 s later"

	echo
	echo "== kernel lines since the script began (last 30)"
	journalctl -k --since "@$START" --no-pager 2>/dev/null |
		grep -iE 'soundwire|swr|wcd|mbhc|jack|rx-macro|lpass' |
		grep -viE 'command line|serial' |
		sed -E 's/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g' |
		cut -c1-200 | tail -n 30
	echo "   (end of kernel lines)"
} 2>&1 | tee "$OUT"

echo
echo "Saved in $OUT"
