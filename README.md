# Linux on the Sony Xperia 1 VI (pdx245): the port's files

Authors: Störm (spoorun) assisted by Claude. The port began on 13 November 2026;
this file was written on 24 November 2026.

These are the files of a port of mainline Linux (7.3.5), Arch Linux ARM and
Plasma Mobile to the Sony Xperia 1 VI (XQ-EC54, Sony's code name pdx245,
Qualcomm SM8650). The system runs from an SD card; the phone's internal
storage is left alone. It is work in progress and is not a finished image.

Working on 24 November 2026: screen, touch, graphics, Wi-Fi, Bluetooth,
speakers, wired headphones, the built-in microphones, vibration, the motion,
light and proximity sensors, charging, the flashlight, the SD card and USB.
Not working yet: the modem (so no calls, SMS or mobile data), the cameras,
the fingerprint reader, NFC and satellite positioning. `docs/status.md` is
the dated record of what was done and tested.

Warnings. Unlocking the bootloader erases the phone and cannot be fully
undone. On this port Linux never writes to the internal storage, and no
storage management tool is ever run on it: a mistake there can leave the
phone unable to start.

## What is where

- `patches/linux-7.3.5/`: the kernel patches, applied in name order to
  plain Linux 7.3.5; its README lists them.
- `device-tree/`: the device tree those patches produce, whole, for reading.
- `kernel-config/`: the kernel settings, whole, for reading.
- `sound/`: the sound profile (ALSA UCM) and the sound topology sources;
  earlier versions under `history/`.
- `configs/`: system files made or changed on the phone; its README lists
  them.
- `packages/arch/`: Arch package recipes for the sensors.
- `scripts/`: test and helper scripts. The `port-add-*.sh` scripts only
  record how each batch of files was put into this repository.
- `docs/`: the status record and saved readings.

Not here, and never to be added: Sony's firmware files and anything copied
from the phone's own partitions. The port needs them, and each user takes
them from their own phone.

## Credits

- Igor Belwon wrote the first Linux support for this phone, which the kernel
  patches 0001-01 to 0001-08 and the base of the device tree are
  (https://github.com/BotchedRPR/linux).
- Sony's Open Devices sources are the first reference for every driver and
  setting (https://github.com/sonyxperiadev).
- The sensor packages use patches from Armada (https://github.com/armada-os/armada)
  and from yzddmr6/onepluspad-2pro-mainline; `packages/arch/README.md` has
  the details.
- The sound files build on alsa-ucm-conf and audioreach-topology, and the
  system on Arch Linux ARM, postmarketOS and KDE's Plasma Mobile.

## Licence

Unless a file says otherwise, the files in this repository are licensed
under the GNU General Public License, version 3 or (at your option) any
later version (GPL-3.0-or-later; the text is in `LICENSE`). Störm chose it
on 24 November 2026.

Files under other terms:

- Each kernel patch is under the licence of the kernel files it changes
  (GPL-2.0; the device tree file is GPL-2.0 OR BSD-3-Clause, as its first
  line says).
- The sound topology sources carry their own BSD-3-Clause line.
- The patches in `packages/arch/` that are not ours keep their authors'
  licences.
- A few files under `configs/` are copies of other projects' files with
  small changes; `configs/README.md` names where each comes from, and they
  stay under those projects' licences.
