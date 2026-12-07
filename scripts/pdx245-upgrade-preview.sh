#!/bin/bash
# SPDX-FileCopyrightText: 2026 Störm
# SPDX-License-Identifier: GPL-3.0-or-later
#
# pdx245-upgrade-preview.sh - show what a full upgrade of Arch on the
# Xperia 1 VI (pdx245) would do, without doing any of it.
# Written 7 December 2026 by Störm (spoorun), including assistance from
# Claude, for Roadmap 34BB2 (software upgrade).
#
# How: like pacman-contrib's checkupdates, it refreshes a private copy of the
# package lists in ~/.cache/k15/upgrade-db (with fakeroot, as the ordinary
# user), next to a link to the installed-package database, and asks pacman
# what an upgrade would do against that copy. The system's own package lists
# in /var/lib/pacman/sync are not touched, so this is not a refresh of the
# system (the rule against refreshing without upgrading is kept).
#
# Run as alarm (not root). Needs fakeroot (base-devel) and the network.
# It changes nothing on the system. It writes the private package lists and
# a report, ~/.cache/k15/upgrade-preview-MMDD-HHMM.txt, and prints a summary.
# Package names and versions only: no addresses, no identifiers, no app
# names from Flatpak (a count only).

set -u
K=$HOME/.cache/k15
DB=$K/upgrade-db
OUT=$K/upgrade-preview-$(date +%m%d-%H%M).txt
mkdir -p "$K" "$DB" || exit 1
[ "$(id -u)" -ne 0 ] || { echo "Run as alarm, not as root."; exit 1; }
for t in pacman fakeroot vercmp awk; do
	command -v $t >/dev/null || { echo "Missing tool: $t"; exit 1; }
done

main() {
echo "== upgrade preview, $(date '+%F %T')"
echo "== last upgrades in pacman's log"
grep -E 'starting full system upgrade|synchronizing package lists' /var/log/pacman.log | tail -n 4 | cut -c1-80

# The private copy: the installed database is linked, the lists are fresh.
# --disable-sandbox-filesystem as in pacman-contrib's checkupdates 1.13.1:
# under fakeroot pacman believes it is root and would set up its download
# sandbox for the DownloadUser (lib/libalpm/sandbox.c, pacman 7.1), which an
# ordinary user cannot do. Added 7 December 2026, after the first run on the
# phone stopped here.
echo "== $(pacman --version 2>/dev/null | grep -o 'Pacman v[0-9.]*' | head -n 1)"
ln -sfn /var/lib/pacman/local "$DB/local"
rm -f "$DB/db.lck"
if ! fakeroot -- pacman -Sy --disable-sandbox-filesystem --dbpath "$DB" --logfile /dev/null >"$DB/refresh.log" 2>&1; then
	if grep -q 'unrecognized option' "$DB/refresh.log"; then
		fakeroot -- pacman -Sy --dbpath "$DB" --logfile /dev/null >"$DB/refresh.log" 2>&1
	fi
fi
if grep -qiE '^error' "$DB/refresh.log" || [ ! -d "$DB/sync" ]; then
	echo "STOP: the private refresh failed. Nothing was changed. pacman said:"
	grep -iE 'error|warning|fail' "$DB/refresh.log" | tail -n 8 | cut -c1-160 | sed 's/^/   /'
	return 1
fi
echo "== repositories (pacman-conf, includes followed)"
for r in $(pacman-conf --repo-list); do
	case $r in
	core|extra|alarm) echo "   $r" ;;
	*) echo "   $r: SigLevel $(pacman-conf --repo="$r" SigLevel 2>/dev/null | tr '\n' ' ')"
	   pacman-conf --repo="$r" Server 2>/dev/null | sed 's/^/      server: /' ;;
	esac
done
grep -E '^\s*IgnorePkg' /etc/pacman.conf

Q=$(pacman -Qu --dbpath "$DB" 2>/dev/null)
n_up=$(printf '%s\n' "$Q" | grep -c . )
n_ign=$(printf '%s\n' "$Q" | grep -c '\[ignored\]')
echo "== upgrades: $n_up (held back by IgnorePkg: $n_ign); full list at the end of $OUT"
printf '%s\n' "$Q" | grep '\[ignored\]' | sed 's/^/   held: /'

echo "== versions that matter (installed -> in the repositories)"
for p in qt6-base qt6-declarative kirigami kcoreaddons plasma-workspace plasma-mobile \
	kwin kscreenlocker plasma-nm plasma-login-manager plasma-login-manager-pdx245 \
	pipewire wireplumber networkmanager libqmi libmbim libqrtr-glib modemmanager \
	libmm-glib geoclue iio-sensor-proxy systemd mkinitcpio linux-firmware mesa \
	glibc openssl flatpak droidloom-runtime droidloom-image; do
	have=$(pacman -Q "$p" 2>/dev/null | awk -v p="$p" '$1 == p {print $2}')
	repo=$(pacman -Si --dbpath "$DB" "$p" 2>/dev/null | awk -F': ' '/^Repository/{r=$2} /^Version/{v=$2} END{if(v) print v" ["r"]"}')
	[ -z "$have" ] && [ -z "$repo" ] && continue
	note=
	if [ -n "$have" ] && [ -n "$repo" ]; then
		c=$(vercmp "${repo%% *}" "$have")
		[ "$c" -gt 0 ] && note="  <- upgrade"
		[ "$c" -lt 0 ] && note="  (installed is newer)"
	fi
	printf '   %-28s %-22s -> %s%s\n' "$p" "${have:--}" "${repo:-not in the repositories}" "$note"
done

qt_have=$(pacman -Q qt6-base 2>/dev/null | awk '{print $2}' | cut -d. -f1-2)
qt_repo=$(pacman -Si --dbpath "$DB" qt6-base 2>/dev/null | awk -F': ' '/^Version/{print $2}' | cut -d. -f1-2)
if [ -n "$qt_have" ] && [ -n "$qt_repo" ] && [ "$qt_have" != "$qt_repo" ]; then
	echo "   NOTE: Qt changes from $qt_have to $qt_repo: every package we built against Qt is to be rebuilt"
fi

echo "== packages built on this phone (installed with pacman -U: \"Validated By: None\") and the repositories"
# Changed 7 December 2026: the first version took every package with the
# same packager field as spacebar, which also caught Droidloom's repository
# packages (their packager field is the same default). A package installed
# from a repository is validated by its signature or checksum; one built
# here and installed with pacman -U is validated by none.
pacman -Qi | awk -F': ' '/^Name/{n=$2} /^Validated By/{if ($2 ~ /^None/) print n}' | sed 's/ *$//' |
while read -r p; do
	have=$(pacman -Q "$p" | awk '{print $2}')
	repo=$(pacman -Si --dbpath "$DB" "$p" 2>/dev/null | awk -F': ' '/^Version/{print $2}')
	if [ -z "$repo" ]; then
		printf '   %-30s %-24s not in the repositories\n' "$p" "$have"
	elif [ "$(vercmp "$repo" "$have")" -gt 0 ]; then
		if grep -Eq "^\s*IgnorePkg\s*=.*(\s|=)$p(\s|$)" /etc/pacman.conf; then
			printf '   %-30s %-24s repositories have %s (held by IgnorePkg)\n' "$p" "$have" "$repo"
		else
			printf '   %-30s %-24s REPLACED by the repositories'"'"' %s\n' "$p" "$have" "$repo"
		fi
	else
		printf '   %-30s %-24s repositories have %s (ours stays)\n' "$p" "$have" "$repo"
	fi
done

P=$(pacman -Sup --noconfirm --dbpath "$DB" --print-format '%n %v %s' 2>&1)
echo "== where the upgrades come from (repository: count; names shown for repositories other than core, extra and alarm)"
pacman -Sup --noconfirm --dbpath "$DB" --print-format '%r %n' 2>/dev/null | awk 'NF==2' |
	awk '{c[$1]++; if ($1!="core" && $1!="extra" && $1!="alarm") n[$1]=n[$1]" "$2} END{for (r in c) print "   "r": "c[r]n[r]}'
echo "== new packages the upgrade would install"
printf '%s\n' "$P" | awk 'NF==3 && $3 ~ /^[0-9]+$/ {print $1}' | while read -r p; do
	pacman -Q "$p" >/dev/null 2>&1 || echo "   new: $p"
done
echo "== pacman's own notes on the upgrade (replacements, conflicts, warnings)"
printf '%s\n' "$P" | awk '!(NF==3 && $3 ~ /^[0-9]+$/)' | sed 's/^/   /' | head -n 20
bytes=$(printf '%s\n' "$P" | awk 'NF==3 && $3 ~ /^[0-9]+$/ {s+=$3} END{print s+0}')
echo "   download: about $((bytes / 1048576)) MiB"
echo "== tools that read or set storage, among the new packages (each to be checked first)"
printf '%s\n' "$P" | awk '{print $1}' | grep -E '^(fwupd|udisks2|smartmontools|nvme-cli|sg3_utils|ufs-utils|hdparm|parted|gptfdisk|gparted|f2fs-tools|mtd-utils|sdparm)$' |
	while read -r p; do pacman -Q "$p" >/dev/null 2>&1 || echo "   CHECK: $p"; done
echo "== start-up file and lock screen: what the upgrade sets off"
for p in mkinitcpio systemd linux-firmware plasma-mobile kwin; do
	printf '%s\n' "$Q" | grep -q "^$p " && echo "   in the upgrade: $p"
done
echo "== waiting .pacnew files"
find /etc -name '*.pacnew' 2>/dev/null | sed 's/^/   /'
echo "== space"
df -h / /boot 2>/dev/null | awk 'NR==1 || /\//{print "   "$0}'
echo "   pacman's cache: $(du -sh /var/cache/pacman/pkg 2>/dev/null | cut -f1)"
echo "== battery"
for b in /sys/class/power_supply/*; do
	[ -f "$b/capacity" ] && echo "   $(basename "$b"): $(cat "$b/capacity") %, $(cat "$b/status" 2>/dev/null)"
done
echo "== tools here"
for t in tmux screen yay flatpak droidloomctl; do
	printf '   %s: %s\n' "$t" "$(command -v $t >/dev/null && echo yes || echo no)"
done
if command -v yay >/dev/null; then
	echo "== AUR packages with newer versions (yay -Qua, read only)"
	yay -Qua 2>/dev/null | sed 's/^/   /'
fi
if command -v flatpak >/dev/null; then
	echo "== Flatpak updates waiting: $(flatpak remote-ls --updates 2>/dev/null | grep -c .)"
fi
echo "== Droidloom running: $(pgrep -c -f droidloom)"
echo
echo "== full list of upgrades"
printf '%s\n' "$Q"
}

main 2>&1 | tee "$OUT"
echo
echo "Report saved in $OUT. Nothing on the system was changed."
