# Software upgrade on K15a (Roadmap 34BB2): rundown

Written 7 December 2026 by Störm (spoorun), including assistance from Claude.
Roadmap 34BB2: i) plasma-nm rebuilt for Plasma 6.8.4; ii) lock-screen patches
and login manager rebuilt for 6.8.4; iii) upgrade to Plasma 6.8.4, latest
Droidloom and other packages (Arch, AUR, Flatpak); iv) tests.

## What is known before starting

- Plasma 6.8.4 is in Arch Linux ARM: plasma-workspace 6.8.4-1 (aarch64,
  extra, built 6 December 2026 12:36 UTC; archlinuxarm.org package page, read
  whole 7 December). The phone runs Plasma 6.8.3.
- Qt: qt6-base 6.12.1-1 (aarch64, built 25 November 2026; page read whole),
  the version the phone has had since the upgrade of 30 November. So this
  upgrade is not expected to change Qt; the preview checks it.
- ModemManager: Arch Linux ARM has 1.24.2-2 (built 18 October 2026; page read
  whole), the base of ours (1.24.2-2.2), so IgnorePkg holds nothing back
  unless the preview shows otherwise.
- The phone's package lists were refreshed at 03:57 on 7 December without an
  upgrade; nothing is installed with pacman -S until the full upgrade.

## Our packages and 6.8.4

Read in KDE's git (GitHub mirror), tags v6.8.3 and v6.8.4:

- plasma-nm (ours 6.8.3-1.1, pkgrel 1.1 so that Arch's next release sorts
  above it): the full upgrade replaces it with Arch's plain 6.8.4-1, so our
  two patches (0001 mobile data switch, 0002 Wi-Fi switch) are missing until
  ours is rebuilt. Both patches apply to v6.8.4 with no offset or fuzz. The
  only build-file change from 6.8.3 to 6.8.4 is the version in CMakeLists.txt,
  so the recipe's dependencies stand. Recipe raised to 6.8.4-1.1.
- plasma-login-manager-pdx245 (6.8.3-3): a package of its own name, so the
  upgrade leaves it alone, built against 6.8.3. Its three patches apply to
  v6.8.4 in order with no offset or fuzz; 6.8.4 changes no build file but the
  version (and XAuth.cpp). Recipe raised to 6.8.4-1, now with KDE's signature
  check.
- pdx245-lockscreen-pattern 0.3: no rebuild needed. Keypad.qml and
  LockScreen.qml are byte for byte the same in Plasma Mobile 6.8.3 and 6.8.4
  (SHA-256 385e7700… and 81036833…, the stock sums in our script), so the
  pacman hook re-applies both patches after plasma-mobile is upgraded.
- Task switcher (S82): TaskList.qml is unchanged in 6.8.4 (SHA-256
  d64c29d4…, with the ": int" that Qt 6.12.1 refuses), so the user copy in
  ~/.local/share/kwin/effects/mobiletaskswitcher stays needed; only the
  effect's metadata.json changed (translations).
- Recipes' tarball sums: Arch's GitLab refuses this workspace, so Arch's
  6.8.4-1 recipes were not read and the release tarballs' SHA-256 are not
  known here. Both recipes have SKIP for the tarball and check KDE's
  signature (the four Plasma release keys already in the phone's keyring for
  the plasma-nm 6.8.3 build). The sums are to be pinned from the downloaded
  files after the first build.

## Order

The builds need the upgraded libraries (and makepkg -s installs build tools
with pacman, not allowed before the full upgrade), so the order is:

1. Preview (scripts/pdx245-upgrade-preview.sh): what the upgrade would do,
   against a private refresh of the package lists, without changing the
   system. Stop conditions are in the steps.
2. Droidloom stopped (droidloomctl stop, as alarm).
3. Full upgrade, `sudo pacman -Syu`, run in the phone's own terminal, not
   over SSH: an SSH drop during a transaction would leave it half done.
4. Checks before any restart: pacman's log, the lock-screen patch state,
   .pacnew files, missing libraries in our packages, the boot image file.
5. Build plasma-login-manager-pdx245 6.8.4-1 and plasma-nm 6.8.4-1.1 with
   `makepkg -sCfr` (the -r removes the build tools again); install both with
   pacman -U in the phone's own terminal.
6. Restart; readings; hand tests (34BB2 iv).
7. Flatpaks through Discover; AUR updates from the preview's list, decided
   then (Droidloom's packages come with step 3 if they are in a configured
   repository; the preview shows where they come from).

## What the upgrade sets off

- If mkinitcpio, systemd or linux-firmware are in it, mkinitcpio runs and our
  post hook packs a new /boot/pdx245/boot.img and checks it. Nothing writes a
  partition: boot_a keeps K15a's image (ee7a4f28…a783). The new file differs
  only in its start-up file and is not flashed.
- The lock-screen hook re-applies the two patches after plasma-mobile.

## Checked

- Records: docs/status.md (30 November upgrade and S82; 3 December plasma-nm
  build and install; 7 December package-list refresh), packages/arch README
  and recipes, configs/arch/mobiletaskswitcher-qt6121.patch.
- Sony's sources: not needed; no Sony part is in these packages.
- Similar ports: not needed for a version bump of our own recipes.
- Online: archlinuxarm.org pages for plasma-workspace, qt6-base and
  modemmanager (aarch64) and archlinux.org's plasma-workspace page, each read
  whole; KDE's git tags read through the GitHub mirror; Arch's GitLab refused
  (bot block), so Arch's 6.8.4 recipes are not read.
