#!/bin/bash
# pdx245-gyro-read.sh - build and run pdx245-gyro-read.c beside this script
# (Sony Xperia 1 VI, pdx245; Arch).
#
# Authors: Störm (spoorun) assisted by Claude, 22 November 2026.
#
# Run it as the ordinary user (alarm), not with sudo. It builds the program
# as that user and then runs the program alone as root, through sudo, which
# asks for the password: iio-sensor-proxy lets only a session at the phone's
# own screen claim a sensor, an SSH session does not count as one, and root
# is always allowed.
#
# Needs: gcc and pkgconf (both come with base-devel, used for the package
# builds on the phone) and glib2. It installs nothing; if something is
# missing it says so and stops.
#
# What to do while it runs (12 seconds): keep the phone still on the table
# for the first 4 seconds, then pick it up and turn it about for the rest.
# Still: all three values should stay near 0. Turning: they should move,
# by 1 or more.
#
# What it changes: nothing that lasts (see the .c file).
# Files written: the program, pdx245-gyro-read, beside this script, and
# the output in /tmp/gyro-read.txt.
set -u
dir=$(dirname "$(readlink -f "$0")")
if [ "$(id -u)" = 0 ]; then
	echo "Run this as the ordinary user, without sudo; it asks for the password itself."
	exit 1
fi
for tool in gcc pkg-config sudo; do
	command -v "$tool" >/dev/null || { echo "Missing tool: $tool (gcc and pkg-config come with base-devel)"; exit 1; }
done
pkg-config --exists gio-2.0 || { echo "Missing: the glib2 development files (gio-2.0)"; exit 1; }
# shellcheck disable=SC2046
gcc -Wall -O1 -o "$dir/pdx245-gyro-read" "$dir/pdx245-gyro-read.c" $(pkg-config --cflags --libs gio-2.0) || { echo "The build failed; nothing was run."; exit 1; }
echo "Keep the phone still for 4 seconds, then turn it about."
sudo "$dir/pdx245-gyro-read" | tee /tmp/gyro-read.txt
echo "Output saved in /tmp/gyro-read.txt"
