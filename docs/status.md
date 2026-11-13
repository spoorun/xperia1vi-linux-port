## 2026-11-13: Backups before unlocking

- Verified: Android data backed up; UI screenshot tour and sample camera output saved; trim area dumped (tadump_2.ta, 794,610 bytes); EE UK, EU/UK and O2 UK firmware packages (69.2.A.4.110) downloaded, checksums in notes/backupfirmware-sha256.txt.
- Reasoned: the phone's variant is EE UK (customer ID c000002), so the EE UK package is the restore image.
- Next: partition backups, from Linux once it runs.

## 2026-11-13: Bootloader unlocked

- Verified: "fastboot oem unlock" answered OKAY; service menu shows "Bootloader unlocked: Yes".
- Reasoned: Sony's DRM keys are gone for good; unsigned boot images can now be flashed.
- Next: build the first image.

## 2026-11-13: Stock Android works after the unlock

- Verified: calls and SMS both ways on the SIM and the eSIM; mobile data on both; Wi-Fi; a location fix in Maps.
- Reasoned: the unlock did not disturb the modem, the eSIM or positioning, so later faults under Linux are the port's.
- Next: nothing.

## 2026-11-13: Sony's boot images kept for restoring

- Verified: boot, dtbo, vendor_boot, vbmeta and recovery images unpacked from the EE UK package into ~/xperia/restore/; checksums in notes/restore-sha256.txt match the package listing.
- Reasoned: these put Android's start-up back after Linux's boot image goes on slot a.
- Next: nothing until needed.

## 2026-11-13: Repository and source trees set up

- Verified: this repository created; Igor Belwon's linux, u-boot and uniLoader trees cloned into ~/xperia/src/. Commits: linux 7386351189 (2026-06-30), u-boot 8ddeab19 (2026-06-30), uniLoader 0bd1dd1 (2026-11-12).
- Reasoned: nothing yet.
- Next: confirm the linux branch holds the pdx245 device tree.
