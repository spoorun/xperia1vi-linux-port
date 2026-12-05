# Arch packages of the port

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

Three package recipes made for the sensor work of 20 and 21 November 2026
(Batch III) and installed on Arch on the phone. They were not committed at
the time; these are the files as recorded in the System Config document
(revision 168) and as sent to the phone.

- `hexagonrpcd-pdx245/`: hexagonrpcd 0.5.0 (https://github.com/linux-msm/hexagonrpc,
  GPL-3.0-or-later) with seven patches that are not ours: five sensor-core
  patches from Armada (https://github.com/armada-os/armada, commit 298ad1a)
  and two fixes from hexagonrpc's pull request 27. Each patch file names its
  own author. Ours: the recipe, the service, the two helper scripts, the
  user and device rules. No Sony file is in the package: Sony's sensor files
  are built into a separate private set on the laptop by
  `scripts/pdx245-ssc-make-set.sh` and are never published.
- `iio-sensor-proxy-pdx245/`: iio-sensor-proxy 3.9, from Arch's recipe, with
  six patches that are not ours, from yzddmr6/onepluspad-2pro-mainline
  (commit 7b862f9, packaging/sensors/patches/iio-sensor-proxy): start-up and
  open/close fixes for sensors behind the sensor core, and a gyroscope
  driver (0006). iio-sensor-proxy is GPL-3.0-only.
- `pdx245-sensors/`: ours: a device rule, a wait step and the start order.

Not checked on 23 November 2026: the licence statements of the two
repositories the third-party patches come from. To check before the
repository is published. Checked 4 December 2026, after Störm made the
repository public on 3 December: Armada's LICENSE.md licenses Armada's own
work GPL-2.0-or-later and says modifications to bundled software are under
that software's licence, so its hexagonrpcd patches follow hexagonrpcd
(GPL-3.0-or-later). yzddmr6/onepluspad-2pro-mainline's top-level LICENSE is
the Linux kernel's GPL-2.0 file; of the six iio-sensor-proxy patches from
it, 0006 carries a GPL-3 notice and 0001 to 0005 carry none, while
iio-sensor-proxy is GPL-3.0-only. Asking that author to confirm GPL-3 for
0001 to 0005 would settle it (Störm's decision).

## Later additions

- `modemmanager/` (2 December 2026): Arch Linux's modemmanager recipe (tag
  1.24.2-2, commit 92daa21; 0BSD, Arch Linux contributors) with aarch64
  added, pkgrel 2.1 and our bearer-qmi patch, which binds ModemManager's
  connection WDS clients to the primary subscription. The patch file is a
  copy of `patches/modemmanager-1.24.2/0001-…`, kept next to the recipe for
  makepkg. Installed with `IgnorePkg = modemmanager libmm-glib` in
  /etc/pacman.conf (Störm, 2 December 2026), so a newer Arch release is held
  back, with a warning, until it is rebuilt with the patch. The signed tag is
  checked against the two keys Arch's recipe pins, imported from Arch's
  recipe folder (keys/pgp). pkgrel 2.2 (2 December 2026) adds our second
  patch, 0002 (copy of `patches/modemmanager-1.24.2/0002-…`): when the 3GPP
  location source is enabled on a QMI modem, ModemManager re-runs the
  registration checks, as it already does for the CDMA source, so that
  GeoClue gets the cell at once instead of at the next registration update.
- `spacebar/` (2 December 2026): KDE's Spacebar 6.8.4, the SMS and MMS app
  for Plasma Mobile, which neither Arch Linux nor Arch Linux ARM packages.
  Based on the AUR's recipe (spacebar 6.3.4-1, maintainer Marcos_Chay), with
  the dependencies taken from Spacebar 6.8.4's build files under Arch's
  current names. KDE's signature is checked against the four Plasma release
  keys that Arch's plasma-mobile 6.8.3 recipe pins, imported from that
  recipe's keys/pgp folder; 6.8.4 is signed by a subkey of Bhushan Shah's
  key 58743C0A..., which KDE's release keyring also holds (bshah@key2.asc).
  The test program spacebar-fakeserver is left out of the package.
  pkgrel 4 (3 December 2026) adds our MMS patches 0003 to 0005
  (patches/spacebar-6.8.4): notifications decoded from the end of the push
  headers, the sender left for the MMSC to insert when the modem reports no
  own number, and the MMSC name lookup without a proxy fixed.
  pkgrel 6 (4 December 2026) adds 0008 to 0010: an own-number entry on the
  MMS settings page, used when the SIM does not provide the number; an
  incoming MMS addressed to a single number filed under its sender while the
  own number is unknown; and a "+" added to ModemManager's own number only
  when it lacks one.
- `geoclue/` (3 December 2026): two patches on GeoClue 2.8.2 that stop its
  GPS calls to ModemManager on a modem without GPS, and whenever the
  modem-gps source is disabled; a third (4 December 2026) that keeps the
  cell when ModemManager reports LTE together with 5G. Recipe: Arch's
  2.8.2-2 with aarch64 added and pkgrel 2.1; see geoclue/README.md.
- `gnss-bridged/` (4 December 2026): ours, from
  https://github.com/spoorun/gnss-linux-bridge (formerly qlocationd-linux),
  pinned to a commit (c7e2c9f since 4 December 2026): the daemon that bridges the modem's GNSS engine to
  GeoClue (NMEA socket) and Droidloom (org.dmail.Location1), with its
  service, D-Bus policy, group dmail and GeoClue drop-in
  (/etc/geoclue/conf.d/50-gnss-bridged.conf). Crates are fetched into the
  build folder. Not yet built on the phone.
- `plasma-dialer/` (4 December 2026): KDE's Plasma Dialer, development version
  pinned to commit 87a526b (version 6.8.80), which neither Arch Linux nor Arch
  Linux ARM packages. Based on the AUR's recipe (plasma-dialer 6.8.0-1,
  maintainer User8395), with the dependencies taken from the build files and
  QML imports at that commit under Arch's current names; fetched by the
  commit's full hash in place of a signature check; no callaudiod, because
  this version switches speaker, earpiece and mute itself through
  pulseaudio-qt; the test program plasma-dialer-fakeserver left out.
  pkgrel 2 (5 December 2026) replaces the build folder with
  /usr/src/debug/plasma-dialer in the source-file names kept in the programs.

## Rebuilding

Rebuild any recipe here with `makepkg -sCf`. The -C empties the build folder
first. Without it, makepkg keeps src/ from the last build, and a CMake build
folder keeps the compiler flags of its first configure run: a changed recipe
can then build without effect, as plasma-dialer's pkgrel 2 first did on
5 December 2026.
