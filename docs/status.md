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

### 2026-11-21, afternoon: microphones, K14d prepared

- **verified** By-hand recording test on Arch (K14c) through the TX macro (`TX DMIC MUX0` = DMIC1, DMIC3, DMIC5 in turn; `TX DEC0 MUX` = MSM_DMIC; PCM device 2): arecord ran without error, the kernel log showed no sound error, and the recordings were silent (Störm).
- **verified** (source, Linux 7.3.5) `sound/soc/codecs/lpass-tx-macro.c`: the `TX DMICn` widgets are plain inputs and nothing starts the digital microphones' clock. `sound/soc/codecs/lpass-va-macro.c`: `va_macro_enable_dmic` / `va_dmic_clk_enable` start it. So patch 0033's TX route cannot record in mainline.
- **verified** (source) Upstream sound profiles (alsa-ucm-conf, commit cdec3c0): every board with built-in digital microphones uses the VA macro sequences; `codecs/qcom-lpass/tx-macro/DMIC0EnableSeq.conf` is used by none. Mainline boards with a VA link on newer chips (sm8750-mtp, sm8750-qrd, sm8650-ayaneo-pocket-s2) use the back end `VA_CODEC_DMA_TX_0`.
- **verified** (Sony's files) Sony records the built-in microphones through the TX macro: back end `CODEC_DMA-LPAIF_RXTX-TX-3` for the handset and speaker microphones (resourcemanager_pineapple_qrd.xml), paths dmic2, dmic4, dmic6 = DMIC1, DMIC3, DMIC5 on `TX DMIC MUX2` (mixer_paths_pineapple_qrd.xml), decimator volume 84. Microphone clock: 2.4 MHz for the TX macro, 600 kHz for the VA macro (pineapple-audio-overlay.dtsi). Sony's kernel differs from mainline in that its TX macro asks for the clock itself.
- **reasoned** Another port's experience (Samsung Tab S8, SM8450; github.com/aaronsb/sm-x800-linux issue 7): with the VA route in place recordings stayed silent until the microphones' supply was on, and `TX_CODEC_DMA_TX_3` for the VA link failed. On this phone Sony's routing powers the microphones from the codec's MIC BIAS1, MIC BIAS3 and MIC BIAS4, which patch 0043 keeps.
- K14d = 0042 (PMK8550 GPIO 3: 32.768 kHz sleep clock output switched on, as Sony's tree does; a lead for the vibration chip's heartbeat fault, not a proven fix) + 0043 (VA DMIC1, VA DMIC3, VA DMIC5 routing; "VA Capture" link on `VA_CODEC_DMA_TX_0`; the six pins moved to the VA macro; 2.4 MHz microphone clock) + 0044 (L2G described at 1.704 V with nothing using it, plus an unbound `regulator-virtual-consumer` device on it, as a handle for a by-hand test). Device tree only. Compiles here; **not yet built on the laptop, flashed or tested**.
- **verified** (source, Linux 7.3.5) Why 0044 should change nothing at start: `qcom-rpmh-regulator.c` caches a voltage request while the LDO's state is unknown and sends it only with the first switch-on or switch-off; without an initial mode nothing else is sent at registration; `regulator_late_cleanup` skips a regulator whose state reads as unknown. **reasoned**, not yet shown on the phone.
- **verified** (settings) `pdx245_defconfig` builds no by-hand regulator switch (REGULATOR_VIRTUAL_CONSUMER, REGULATOR_USERSPACE_CONSUMER and LEDS_REGULATOR are off), and IKCONFIG is on, so any settings change gives a different kernel image. So the by-hand L2G test cannot run on K14c, and needs either that driver loaded as a loose module or a later build with the setting on.
- **verified** (source, qbootctl 0.2.2, commit 39a6e6d) `qbootctl -m` sets the "successful" flag in the partition-table entries of the slot's partitions and writes those tables back; when the slot is already marked it prints "already marked successful", writes nothing, and still prints "Marked boot successful". Only `-s` uses the UFS management device (boot unit).
- Sound topology version 4 (`sound/topology/SM8650-PDX245-v4.m4`): adds the `VA_CODEC_DMA_TX_0` back end and a MultiMedia4 capture stream (PCM device 3). Built with audioreach-topology d6bb205; SHA-256 of the built file bd791e19c59973bd770cd6dd3e3d60ab957f55e34d19e5d9d1c91011c46646d3 (the built .bin is not kept in git). The version 3 source (`SM8650-PDX245-v3.m4`) rebuilds byte for byte to the version 3 file of 15 November (SHA-256 bdc037c7c20fec2ad9a1bfcade2885fd04e289c91954a4308bde93c6fb590e3b). **Not yet installed or tested.**
- `scripts/pdx245-mic-test.sh`: by-hand test of the three inputs through the VA macro (records each input while one microphone hole at a time is rubbed, prints a level table). Dry-run only so far.
- Arch: alsa-utils 1.2.16-1 installed (Störm), for amixer and arecord.
