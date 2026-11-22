#!/bin/bash
# port-add.sh - copies the start-up calibration loader (script, unit and
# rule) and the camera table fingerprint tool into the port repository,
# adds the status entry, and stages them. It commits nothing and pushes
# nothing. Safe to run twice. The calibration values themselves are not
# part of this and never go in git.
set -eu
SRC=/home/storm/Downloads/pdx245-cal1
PORT=/home/storm/xperia/port

mkdir -p "$PORT/configs/arch" "$PORT/scripts"
cp "$SRC/arch/pdx245-haptic-cal" "$SRC/arch/pdx245-haptic-cal.service" \
	"$SRC/arch/91-pdx245-haptic-cal.rules" "$PORT/configs/arch/"
cp "$SRC/scripts/pdx245-camtables.py" "$PORT/scripts/"
cp "$SRC/port-add.sh" "$PORT/scripts/port-add-cal1.sh"
if ! grep -q 'midnight: calibration helps' "$PORT/docs/status.md"; then
	cat "$SRC/status-add.md" >> "$PORT/docs/status.md"
fi
git -C "$PORT" add configs scripts docs
echo "Staged:"
git -C "$PORT" diff --cached --name-only
