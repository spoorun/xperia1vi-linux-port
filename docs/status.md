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

## 2026-11-21

- **verified** Sensors on Arch (K13): with hexagonrpcd-pdx245, iio-sensor-proxy 3.9 patched (OnePlus Pad 2 Pro port's patches 0001 to 0006) and pdx245-sensors installed, iio-sensor-proxy offers the accelerometer, light, proximity and gyroscope, and screen rotation works in Plasma Mobile. Mount matrix: `-1, 0, 0; 0, -1, 0; 0, 0, 1`. Recipes: System Config doc.
- **verified** K14 written as a patch series on Linux 7.3.5: `patches/linux-7.3.5/` (0001 to 0027 are K13's commits; 0028 to 0038 are K14). Built on the laptop as linux-sony-pdx245-7.3.5.
- **verified** K14's first start failed (stuck on the Sony logo, no USB). Nura's journal: `vreg_l2g_1p7: unsupportable voltage constraints 1704000-1696000uV`; the PMIC g regulator device failed to probe, so L1G and L3G were missing too. PMIC g LDO2 has 8 mV steps; 1.7 V is not one of them.
- **verified** From that start's journal: ramoops registered (2 MiB at 0xaf2850000); `pin 166: wake-enable bit set (0x7c2)`; simpledrm bound to the simple framebuffer while the screen showed only the logo; cs40l2x read the chip but logged `Timed out waiting for basic-mode heartbeat`.
- **verified** K14b (0039, L2G at 1.704 V) reset about 10 seconds after the logo, in a loop (retry count 7 to 3). No journal was written. **Cause not established.**
- **reasoned** Sony drives the panel in DSI command mode (`dsi_cmd_mode` in Sony's panel file), which fits the simple framebuffer showing nothing.
- Decisions: K14c = K14 without L2G (0041) and without the simple framebuffer (0040). CFI stays permissive in K14. 7.4's clock-controller CX power-domain line is left out.
- Device package: the boot line gains `reserve_mem=2M:4096:oops ramoops.mem_name=oops ramoops.console_size=262144 ramoops.record_size=131072`.
- Not yet in this log: the entries for 13 to 20 November (they are in the project documents; to be added here).
- **verified** K14c (0040 and 0041 on top of 0039) starts on Nura and on Arch: the screen lights by itself, Plasma appears and the slot is marked successful. Log: "pin 166: wake-enable bit set (0x7c2)", the panel on a dummy vddr supply, both TEST C lines. So the reset of K14b came from L2G being live or from the simple framebuffer hand-over (not separated). Vibration not working yet: cs40l2x logs "Timed out waiting for basic-mode heartbeat".
- **verified** K14c on Arch: rotation, Wi-Fi, speakers, Bluetooth and touch work; no "CFI failure" lines; ramoops registered at 0xaf2850000. PMK8550 GPIO 3 (PMK_SLEEP_CLK_1P8 in the Sony tree, a 32 kHz clock output on Android) reads as disabled under Linux; a lead for the vibration fault, not an established cause.
- **verified** K14c: the kernel sets the wake bit of pin 166 before the old start-up script runs (script log "0x7c2 -> 0x7c2"), and a headphone plug is noticed; the script is switched off on Arch, files kept for K13. Crash-log memory: /sys/fs/pstore is empty after a restart from the menu, so the reserved memory is not kept over a normal restart.
