#!/bin/bash
# SPDX-FileCopyrightText: 2026 Störm
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-after-upgrade.sh - after a full upgrade of Arch on the Xperia 1 VI
# (pdx245), check everything we built, patched, copied or set by hand, and
# say what the upgrade replaced or undid. It changes nothing.
# Written 8 December 2026 by Störm (spoorun), including assistance from
# Claude, at Störm's request (answers 2604 h and 2634).
#
# Where the list comes from: System Config, Arch table (every change made by
# hand); Workspace S3 (keyboard height), S82 (task switcher copy) and the
# app-scale recipes; the port repository (packages/arch, configs/arch,
# sound/ucm). When a new change is recorded there, add it here too.
#
# Run as alarm after the upgrade and a restart, with Plasma unlocked and the
# screen on. For the checks that need root (boot image, root-only files,
# leftover .pacnew files everywhere in /etc), run "sudo -v" first; without
# it those lines say so and the rest still runs.
# It only reads: no package lists are refreshed (pacman -Si reads the lists
# of the last upgrade), nothing is written but the report
# ~/.cache/k15/after-upgrade-MMDD-HHMM.txt. The last part asks the AUR and
# Flathub what is waiting (network; reading only).
# What it prints: package names and versions, paths of our files, sums,
# service states, counts, and the names of Linux apps whose launchers we
# gave settings (scale, layout) or whose Flatpak settings we changed; other
# launcher copies and failed units with app IDs in their names are counted,
# not named. No addresses or identifiers. Names of the
# form word.word.word are dropped from journal lines, so no Android app name
# from Droidloom is printed; Droidloom's launchers are skipped.

set -u
K=$HOME/.cache/k15
OUT=$K/after-upgrade-$(date +%m%d-%H%M).txt
[ "$(uname -m)" = aarch64 ] || { echo "Not the phone: nothing done"; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Run as alarm, not as root."; exit 1; }
mkdir -p "$K" || exit 1
for t in pacman pacman-conf vercmp sha256sum awk systemctl journalctl; do
	command -v "$t" >/dev/null || { echo "Missing tool: $t"; exit 1; }
done

ROOT=0
sudo -n true 2>/dev/null && ROOT=1
ANDROID='[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*\.[a-zA-Z][a-zA-Z0-9_]*'

# The SHA-256 of a file, read as alarm, or with sudo if allowed and needed.
sum() {
	if [ -r "$1" ]; then
		sha256sum "$1" | cut -c1-64
	elif [ "$ROOT" = 1 ]; then
		sudo -n sha256sum "$1" 2>/dev/null | cut -c1-64
	fi
}

# The package owning a file, or nothing.
owner() { pacman -Qqo "$1" 2>/dev/null | head -n 1; }

# A file of ours: present, owned by no package, and the same as our copy.
# $1 = path, $2 = expected SHA-256 (or "-" for presence only).
ours() {
	local f=$1 want=$2 got own note
	if ! { [ -e "$f" ] || { [ "$ROOT" = 1 ] && sudo -n test -e "$f"; }; }; then
		printf 'MISSING   %s\n' "$f"
		return
	fi
	own=$(owner "$f")
	note=""
	if [ -n "$own" ]; then
		case $f in
		/etc/*) note="; a config file of package $own, holding ours (pacman keeps it; a new default comes as .pacnew)" ;;
		*) note="; NOW OWNED BY PACKAGE $own" ;;
		esac
	fi
	if [ "$want" = - ]; then
		printf 'present   %s%s\n' "$f" "$note"
		return
	fi
	got=$(sum "$f")
	if [ -z "$got" ]; then
		printf 'present   %s (not readable: run sudo -v first)%s\n' "$f" "$note"
	elif [ "$got" = "$want" ]; then
		printf 'same      %s%s\n' "$f" "$note"
	else
		printf 'DIFFERS   %s (%s…, our copy %s…)%s\n' "$f" "${got:0:12}" "${want:0:12}" "$note"
	fi
}

main() {
echo "== after-upgrade check, $(date '+%F %T'), kernel $(uname -r)"
[ "$ROOT" = 1 ] || echo "(sudo not open: root-only checks are skipped; run sudo -v first for all of them)"
echo "== last transactions in pacman's log"
grep -E 'starting full system upgrade|transaction completed' /var/log/pacman.log | tail -n 4 | cut -c1-80

echo
echo "== our own builds: still ours? repository newer?"
echo "   (ours = installed with pacman -U, so pacman validated it by nothing)"
# name:repository package it stands in for, or - for none
local OURS="linux-pdx245:- device-sm8650-sony-pdx245:- boot-deploy:boot-deploy
plasma-nm:plasma-nm plasma-login-manager-pdx245:plasma-login-manager
pdx245-lockscreen-pattern:- modemmanager:modemmanager libmm-glib:libmm-glib
geoclue:geoclue spacebar:spacebar plasma-dialer:plasma-dialer
iio-sensor-proxy-pdx245:iio-sensor-proxy hexagonrpcd-pdx245:hexagonrpcd
pdx245-sensors:- pdx245-modem:- msm-modem-uim-selection:msm-modem-uim-selection
qrtr:qrtr rmtfs:rmtfs tqftpserv:tqftpserv sony-modem-qmi:- gnss-bridged:-
swipe-keyboard:swipe-keyboard qbootctl:qbootctl"
local IGN e n r v by rv state
IGN=" $(pacman-conf IgnorePkg | tr '\n' ' ') "
for e in $OURS; do
	n=${e%%:*}
	r=${e#*:}
	v=$(pacman -Q "$n" 2>/dev/null | awk '{print $2}')
	if [ -z "$v" ]; then
		rv=""
		[ "$r" != - ] && [ "$r" != "$n" ] && rv=$(pacman -Q "$r" 2>/dev/null | awk '{print $2}')
		if [ -n "$rv" ]; then
			printf '%-28s NOT INSTALLED: the repository'"'"'s %s %s is in its place\n' "$n" "$r" "$rv"
		else
			printf '%-28s not installed\n' "$n"
		fi
		continue
	fi
	by=$(LC_ALL=C pacman -Qi "$n" | awk -F': ' '/^Validated By/{print $2}')
	if [ "$by" = None ]; then
		state="ours $v"
	else
		state="REPLACED: $v from a repository (validated by $by)"
	fi
	rv=""
	[ "$r" != - ] && rv=$(LC_ALL=C pacman -Si "$r" 2>/dev/null | awk -F': ' '/^Version/{print $2; exit}')
	if [ -z "$rv" ]; then
		state="$state; not in the repositories"
	elif [ "$(vercmp "$rv" "$v")" -gt 0 ]; then
		case $IGN in
		*" $r "*) state="$state; repository newer ($rv), held by IgnorePkg: rebuild due" ;;
		*) if [ "$r" = "$n" ]; then
			state="$state; REPOSITORY NEWER ($rv): the next upgrade replaces ours, rebuild first"
		   else
			state="$state; repository's $r newer ($rv): our base is behind"
		   fi ;;
		esac
	else
		state="$state; repository $rv"
	fi
	printf '%-28s %s\n' "$n" "$state"
done
echo "IgnorePkg:${IGN% } (expected: modemmanager libmm-glib geoclue)"
if command -v swipe-keyboard >/dev/null; then
	echo "OpenSwipe's own check (swipe-keyboard check; a new Qt or Plasma Keyboard may need a rebuild):"
	swipe-keyboard check 2>&1 | head -n 6 | sed 's/^/  /'
fi

echo
echo "== files of packages that we edit by hand"
local F l
F=/usr/lib/qt6/qml/QtQuick/VirtualKeyboard/Styles/Breeze/style.qml
echo "-- keyboard height (Workspace S3; System Config): ours 0.18, stock 0.3"
if [ -f "$F" ]; then
	l=$(grep -m 1 'targetKeyboardHeight:' "$F")
	case $l in
	*'* 0.18'*) echo "ours (0.18)" ;;
	*'* 0.3,'* | *'* 0.3)'*) echo "STOCK (0.3): the upgrade undid our edit; to re-apply" ;;
	*) echo "CHANGED: the line is not as expected; read it before editing" ;;
	esac
	echo "  line: ${l:-not found}"
	echo "  owner: $(pacman -Qo "$F" 2>/dev/null | awk '{print $(NF-1), $NF}')"
	echo "  in its folder: $(find "${F%/*}" -maxdepth 1 -name 'style.qml*' -printf '%f ' 2>/dev/null)"
else
	echo "MISSING: $F; plasma-keyboard has moved its layout, so the edit needs a new target"
fi
echo "-- lock screen patches (pdx245-lockscreen-pattern status)"
if command -v pdx245-lockscreen-pattern >/dev/null; then
	pdx245-lockscreen-pattern status 2>&1 | head -n 8 | sed 's/^/  /'
else
	echo "  pdx245-lockscreen-pattern not installed"
fi
echo "-- task switcher copy (Workspace S82; System Config)"
local C S
C=$HOME/.local/share/kwin/effects/mobiletaskswitcher
S=/usr/share/kwin/effects/mobiletaskswitcher/contents/ui/TaskList.qml
if [ -d "$C" ]; then
	if [ "$(sum "$S")" = d64c29d4af10c4aa1f0fdbfcfcc79c04790b2061ad8d8ce14568bd9a3a3f45b5 ]; then
		echo "  copy in place; plasma-mobile's TaskList.qml is still the 6.8.3 file, so the copy is still needed"
	else
		echo "  THE COPY HIDES A NEW VERSION: plasma-mobile's TaskList.qml changed ($(sum "$S" | cut -c1-12)…); check whether the fix is upstream, then remove or redo the copy"
	fi
	echo "  the copy's TaskList.qml: $(sum "$C/contents/ui/TaskList.qml" | cut -c1-12)… (ours a94fdb82dfa5…)"
else
	echo "  no copy"
fi
echo "  plasma-mobile $(pacman -Q plasma-mobile 2>/dev/null | awk '{print $2}'), qt6-declarative $(pacman -Q qt6-declarative 2>/dev/null | awk '{print $2}')"

echo
echo "== our files outside packages (present, owned by no package, same as our copy)"
# Sound profile version 10 (sound/ucm/PDX245) and topology version 4.
ours /usr/share/alsa/ucm2/Qualcomm/sm8650/PDX245/HiFi.conf ad6aa030ab106ca214b0a2b200a21eecb40f835ab87d7ee1656202ca0ab98f5e
ours /usr/share/alsa/ucm2/Qualcomm/sm8650/PDX245/SM8650-PDX245.conf 744cc470df50e3678f7b7d738a4c4bb5d7fbd2afbedbf7bc0ccfc45ce07e585e
ours /usr/lib/firmware/qcom/sm8650/SM8650-PDX245-tplg.bin bd791e19c59973bd770cd6dd3e3d60ab957f55e34d19e5d9d1c91011c46646d3
# Sony's firmware, local only: presence only.
ours /usr/lib/firmware/qcom/sm8650/sony/asahi/vpu33_4v.mbn -
ours /usr/lib/firmware/qcom/sm8650/sony/asahi/modem.mdt -
ours /usr/lib/firmware/cs40l25a_a2h.wmfw -
# configs/arch
ours /etc/pdx245/voice-mic.conf fd25f75033d888e252a5d6ac6c799628f6ae5e24776e553813b45460abde68c3
ours /etc/systemd/user/pdx245-voice-mic.service 8bc90c197f65311f37bbaceee3ad4394308f2b36ffb0aef0c82121e2d16c6c8a
ours /etc/plasmalogin.conf.d/10-pdx245.conf 75e358dd6563a2001154583af477fbecf2af82581462c1d375dc15c973c9af48
ours /etc/udev/rules.d/72-pdx245-feedbackd.rules 57796b647dba6bc224ed3acd5e7b44ff625ffc12315e83d7876fb68a6884c26c
ours /etc/udev/rules.d/91-pdx245-haptic-cal.rules c5d5cdda2fd80f53cdb26626deb82aeb5431da17f521bce2be737d1ce598e865
ours /usr/local/sbin/pdx245-haptic-cal b1a0c8dce4faf0c68f9336649e9b34d029dc56ca674f6cb05ba9a34976edd6e1
ours /etc/systemd/system/pdx245-haptic-cal.service 40e5e62ff595d0f8d2b98c49d6551261fcee94d90bf3eaac36d360c71e264b07
ours /etc/systemd/system/pdx245-qbootctl.service cb6026b3944686bc4481523025e35a446bb7d4becd6c49ee0bcf5c98cb31cf1a
ours /etc/modprobe.d/pdx245-first-load.conf -
ours /etc/geoclue/conf.d/90-pdx245.conf -
ours /etc/pacman.d/droidloom.conf -
ours /etc/systemd/resolved.conf.d/10-avahi-mdns.conf -
ours /usr/bin/swclock-offset-boot -
ours /usr/bin/bootmac -
# configs/arch/files
ours /etc/NetworkManager/conf.d/10-usb0-unmanaged.conf f066c6fc9cb0a0b3ad16e775c742e616156e0e0377e954a7f9f63a4306466f50
ours /etc/NetworkManager/conf.d/50-random-mac.conf ed2baa8ee37e900779276cc367f5f719b8f7b8d45f80ddb76e6cf10769162d4b
ours /etc/UPower/UPower.conf.d/50-soc-qcom.conf 7b4c5333a0ea430da19e3039dea008c2a51e640f9fab66d1ed388137900af22b
ours /etc/environment.d/50-soc-qcom-gstreamer.conf d404004920d14dd1570064955a83f5bd94534ee60b82bbcd4d301d862070057b
ours /etc/modules-load.d/system_heap.conf d2066c39406adeb9a3b37020459e8d4605a362751c17055f37c2f6080c2c7608
ours /etc/nftables.conf 8de3f9a77f5c3126b101f3043ceabe6e691dbbd6d397cb9972e033833d00c10b
ours /etc/ssh/sshd_config.d/50-pdx245-keys-only.conf 74402f02f7a250344183a943774a005b6fe42f95acaf4acbdd5dd07958b66f27
ours /etc/sudoers.d/10-wheel 65ae53cdc6fd4d323e8bab7796c0f743744d181897a349bccdc2e4259cf60cfc
ours /etc/sysctl.d/60-pdx245-hardening.conf 5d58afaeae7a478c365bf844ef5b12bc60793c361ffa34ac86c4ff57e48ca94a
ours /etc/sysctl.d/61-pdx245-zram.conf eba57ebddee66ce211e73170190d9fe4321ef68c7a264e53d8fa80f842825f6f
ours /etc/systemd/logind.conf.d/10-phone-power-key.conf 7f08f82b47f1b1fb76c3ca65510d030993ba033935e1800cf73c989b835438d1
ours /etc/systemd/network/10-usb0.network d8e7e6dcd173398be9c8520690320d7a40c245a8b7b8739b6b5f4be257ee813a
ours /etc/systemd/network/70-wlan-keep-name.link bd7857ea2d0cfb94ae01fa8487437f6b97cc2617c9f623646248d0a1628bdecc
ours /etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf 3624b68fcb312b2ead4747067e010f3c416afddd49a66551237922b67fe3ef42
ours /etc/systemd/system/-.slice.d/10-pdx245-oomd.conf 1533eacaeac3f3494f6315bd10dc6be4a8111b92443a1bd4ee20dae9d0126081
ours /etc/systemd/system/system.slice.d/10-pdx245-oomd.conf 1533eacaeac3f3494f6315bd10dc6be4a8111b92443a1bd4ee20dae9d0126081
ours /etc/systemd/system/user@.service.d/10-pdx245-oomd.conf 2831de533fc94bd42381bcecc5d6b4ddc1f74cf5d88bc55465f1ab5fba839f19
ours /etc/systemd/user/app.slice.d/10-pdx245-oomd.conf 2b7adef82f4b9f3dcc97005887b39ef4909a8026d8188bf88cf2a32422317b2c
ours /etc/systemd/zram-generator.conf 1216d40cf8138bc5da6673458561d7874aeb84e24b4b6f0fb49943cfeed8cdf0
ours /etc/udev/rules.d/90-pdx245-hide-internal.rules 2eab0a3d0ddc495f4bec4b887ae1cd24345347837d2348dea7298757276c56c0
ours /etc/udev/rules.d/91-pdx245-swclock-offset.rules 5ac0f7bba93bceda5a7070d2e6e7ac8d96cdfa21daa690ea8d4333240f2bd2d9
ours /etc/wireplumber/wireplumber.conf.d/51-qcom.conf e5f61cdd4d62a8cccc7352ef76adc7cd2f98e69e2e47f3e2e24a546ecfa753e1
ours "$HOME/.config/kded_device_automounterrc" e096353364c84b5432e4e08c7145f60755629f5a4a9b627cb4b746f30209bdd8
ours "$HOME/.config/systemd/user/droidloom-appid-links.path" 9339a170879c259e40f102399162a65c181da780edcbc0d6e334332add6e41fa
ours "$HOME/.config/systemd/user/droidloom-appid-links.service" baa7500e3934ff4030269c6bd8f377ea64906c68bf50c2dd54b6b3b742b12ad9
ours "$HOME/.local/bin/droidloom-appid-links" 49b566f18b506e8fbde7bd055b4a5b2d51d4865bd6e4c352d64b8ebfb2585b38
# Widevine for Firefox and its web apps (System Config)
ours /var/lib/widevine/manifest.json -
ours /usr/lib/firefox/defaults/pref/gmpwidevine.js -
ours "$HOME/.local/share/firefoxpwa/runtime/defaults/pref/gmpwidevine.js" -
echo "-- files left by pacman beside ours (.pacnew, .pacsave)"
if [ "$ROOT" = 1 ]; then
	sudo -n find /etc \( -name '*.pacnew' -o -name '*.pacsave' \) -printf '  %TF %p\n' 2>/dev/null | sort
else
	find /etc \( -name '*.pacnew' -o -name '*.pacsave' \) -printf '  %TF %p\n' 2>/dev/null | sort
	echo "  (only the folders alarm can read; run sudo -v first for all)"
fi

echo
echo "== screen scale and app sizes (Workspace, scale recipes)"
echo "screen scale: $(grep -o '"scale": *[0-9.]*' "$HOME/.config/kwinoutputconfig.json" 2>/dev/null | head -n 1)"
echo "-- launcher copies with settings of ours (they win over the system's and do not follow its updates)"
local f b s ce se cmd note others=0 older=0
for f in "$HOME"/.local/share/applications/*.desktop; do
	[ -f "$f" ] || continue
	b=${f##*/}
	s=/usr/share/applications/$b
	[ -f "$s" ] || continue
	grep -q '^X-Pdx245-AppIdLink=true' "$f" && continue
	ce=$(grep -m 1 '^Exec=' "$f")
	se=$(grep -m 1 '^Exec=' "$s")
	# Only copies whose command sets variables (scale, layout) are named;
	# the others are counted, so no other app name is printed.
	case $ce in
	Exec=env\ *) ;;
	*) others=$((others + 1)); [ "$s" -nt "$f" ] && older=$((older + 1)); continue ;;
	esac
	cmd=$(printf '%s\n' "${ce#Exec=}" | sed -E 's/^env( [A-Za-z_][A-Za-z0-9_]*=[^ ]*)* //')
	if [ "$cmd" = "${se#Exec=}" ]; then
		note="same command as the system launcher"
	else
		note="the system launcher reads: ${se#Exec=}"
	fi
	[ "$s" -nt "$f" ] && note="$note; SYSTEM LAUNCHER NEWER THAN OUR COPY: compare"
	echo "  $b: ${ce#Exec=} ($note)"
done
echo "  other copies of system launchers, not named: $others ($older older than the system launcher)"
echo "-- Flatpak scale settings (survive upgrades)"
local d
for d in /var/lib/flatpak/overrides "$HOME/.local/share/flatpak/overrides"; do
	[ -d "$d" ] || continue
	grep -H -E 'QT_SCALE_FACTOR|GDK_SCALE|GDK_DPI_SCALE|PLASMA_PLATFORM' "$d"/* 2>/dev/null | sed "s|^$d/|  |"
done
echo "-- Firefox scale (user.js)"
l=$(grep -h 'devPixelsPerPx' "$HOME"/.config/mozilla/firefox/*.default-release/user.js 2>/dev/null)
echo "  ${l:-MISSING}"

echo
echo "== services (enabled / active)"
local u
for u in pdx245-usb-gadget pdx245-modem ModemManager msm-modem-uim-selection pdx245-sar pdx245-ssc iio-sensor-proxy gnss-bridged geoclue pdx245-qbootctl pdx245-haptic-cal nftables systemd-pstore swclock-offset-boot NetworkManager bluetooth avahi-daemon cups plasmalogin power-profiles-daemon systemd-oomd upower; do
	printf '  %-26s %s / %s\n' "$u" "$(systemctl is-enabled "$u" 2>/dev/null)" "$(systemctl is-active "$u" 2>/dev/null)"
done
for u in pdx245-voice-mic.service droidloom.service droidloom-appid-links.path; do
	printf '  %-26s %s / %s (user)\n' "$u" "$(systemctl --user is-enabled "$u" 2>/dev/null)" "$(systemctl --user is-active "$u" 2>/dev/null)"
done
local fs fu hidden
fs=$(systemctl --failed --plain --no-legend | awk '{print $1}')
fu=$(systemctl --user --failed --plain --no-legend | awk '{print $1}')
echo "failed units: system $(printf '%s' "$fs" | grep -c .), user $(printf '%s' "$fu" | grep -c .)"
printf '%s\n' "$fs" | grep -v '^$' | grep -avE "$ANDROID" | sed 's/^/  /'
printf '%s\n' "$fu" | grep -v '^$' | grep -avE "$ANDROID" | sed 's/^/  /; s/$/ (user)/'
hidden=$(printf '%s\n%s\n' "$fs" "$fu" | grep -acE "$ANDROID")
[ "$hidden" -gt 0 ] && echo "  ($hidden more, not named: the unit's name holds an app ID)"

echo
echo "== boot image (Image doc: an image is used only once it is flashed)"
echo "running $(uname -r); installed linux-pdx245 $(pacman -Q linux-pdx245 2>/dev/null | awk '{print $2}')"
if [ "$ROOT" = 1 ]; then
	sudo -n ls -l --time-style='+%F %T' /boot/pdx245/boot.img /boot/pdx245/initramfs-pdx245.img 2>/dev/null | awk '{print "  " $6, $7, $5, $8}'
else
	echo "  (run sudo -v first to read /boot/pdx245)"
fi

echo
echo "== this start: error lines by source, and crash dumps"
journalctl -b -p err --no-pager -o short | grep -v -e '^-- ' -e '^ ' | awk '{print $5}' |
	sed -E 's/\[[0-9]+\]:$//; s/:$//' | sort | uniq -c | sort -rn | grep -avE "$ANDROID" | head -n 25
echo "-- crash dumps, last day"
coredumpctl list --no-pager --no-legend --since=-1d 2>/dev/null | grep -avE "$ANDROID" | tail -n 10 | sed 's/^/  /'

echo
echo "== waiting outside pacman (network)"
if command -v yay >/dev/null; then
	echo "-- AUR (yay -Qua)"
	timeout 60 yay -Qua 2>/dev/null | sed 's/^/  /'
fi
if command -v flatpak >/dev/null; then
	echo "Flatpak updates waiting: $(timeout 60 flatpak remote-ls --updates --columns=application 2>/dev/null | wc -l)"
fi

echo
echo "== by hand (System Config, After every upgrade)"
echo "  login and lock screen with the pad; Wi-Fi switch off and on; mobile data with Wi-Fi off;"
echo "  task switcher and gestures; keyboard size and swipe typing; a voice-microphone recording;"
echo "  sound on the speaker; Droidloom starts and its keyboard; Wi-Fi and Bluetooth after a"
echo "  linux-firmware upgrade; Firefox plays a protected video after a Firefox upgrade."
echo "== report: $OUT"
}

main 2>&1 | tee "$OUT"
