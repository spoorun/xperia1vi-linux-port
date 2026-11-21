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

### 2026-11-21, late afternoon: K14d results

- **verified** K14d built on the laptop: three patches applied, Image.gz unchanged (SHA-256 b2237d63000485e888cb5e9873be96fdbb10ed2c04c0346d6d70655d07eb4736), package linux-sony-pdx245-7.3.5_p20261121155036-r0. boot-k14d.img (SHA-256 2bb77dd7d356c117afd89accefd80ac12bb3a8ca2d9800f2f82214e4aa7c716a) flashed about 16:10, Nura first: the screen comes up as on K14c and the slot is marked successful (16:12:33). Markers `l2g-test` and `sound/va-dai-link` are in the running device tree on both cards.
- **verified** Vibration: with PMK8550 GPIO 3 on (it reads `out … func1`), the cs40l2x heartbeat time-out is gone. The driver starts (CS40L25A revision B1; firmware revision 10.7.13, ID 0x1400D0; 23 waveforms from cs40l20.bin) and the input device `cs40l25_input` appears. `cs40l25a_f0.bin` is not found (-2) and the driver carries on. Wi-Fi and Bluetooth still work. **Not yet tested:** whether the phone vibrates.
- **verified** Microphones, on Arch with topology version 4, `scripts/pdx245-mic-test.sh` (432000 frames each; non-zero samples; peak; mean level while the bottom, top and back hole were rubbed): DMIC1 400823, 14086, 76.9 / 8.0 / 12.8; DMIC3 413492, 8452, 48.3 / 106.3 / 10.5; DMIC5 397620, 32768, 4.1 / 6.6 / 2376.8. So DMIC1 is the bottom microphone, DMIC3 the top one (less clear-cut) and DMIC5 the back one. Not yet in the sound profile.
- **verified** L2G handle (0044): the phone starts normally. Arch's regulator summary shows `vreg_l2g_1p7` with use count 0 at 1704 mV; the log has `vreg_l2g_1p7: Setting 1704000-1704000uV`. **Not yet run:** the by-hand test.
- **verified** Boot image without Nura: Nura's K14d image, unpacked on the laptop with unpack_bootimg, has header version 0, page size 4096, kernel offset 0x8000, ramdisk offset 0x01000000, tags offset 0x100, OS version 16.0.0, patch level 2026-04. Its kernel part equals the laptop's own Image.gz with the device tree appended (SHA-256 dc7e80c145b6213bf163137ba0dce4170abcf5623d07efe90276ef883a70236e for both). Its start-up files carry ten modules: uinput, sw82907, uas, btrfs, xfs, libblake2b, lzo_compress, raid6_pq, xor, zstd_compress.
- **verified** Nura at this visit: the headphone wake service is switched off (files kept); qbootctl is 0.2.2-r1 and qbootctl.service runs `/usr/bin/qbootctl -m`. Clock, on two starts: the first swclock-offset-boot run skips at 4.2 s, rtc0 registers at 5.3 to 5.6 s, two further runs end 0.7 to 0.9 s later; the clock rule was not installed. CFI: no failure lines, but the command read the current start only (`journalctl -k` implies one start); to repeat on Arch with `-b all`.
- **verified** Nura snapshot: `docs/readings/nura-final-2026-11-21.txt` (packages, enabled services, rule names, USB function). Nura's USB notifications come from usb-moded-notify 0.4.2 with usb-signaller 0.4.3; Arch has neither.
- **verified** The TX-route recording of 14:45 had 55084 non-zero bytes of 864000. **reasoned:** a start-up transient; the file went with Arch's restart, so not confirmed.
- **verified** (source) qbootctl 0.2.2: the read-only uses (no option, `-c`, `-a`, `-b`, `-n`) read boot_a and boot_b only, both on one unit, and never reach the write-back routine; `-m` with the slot already marked writes nothing. The AUR recipe qbootctl 0.2.2-1 builds upstream's tag: its checksum (e66b361f86fac413f6a96974b4045a1fbc385f9eb6cee7fa8a26e0ca77c74a51) equals `git archive --prefix=qbootctl-0.2.2/ 0.2.2 | gzip -n` made from the repository.
- Decisions (Störm): `qbootctl -m` on Arch, if it is safe; the boot image is written by fastboot only; slots are never switched; the internal storage waits until after the main kernel development. `configs/arch/pdx245-qbootctl.service` is prepared (Nura's unit text); **not yet installed**.
- **verified** Arch on K14d: qbootctl 0.2.2-1 built from the AUR recipe and installed; it reads slot _a as active, successful and bootable, and slot _b as not active, successful, not bootable; pdx245-qbootctl.service is enabled and its first run printed "already marked successful" (nothing written). Vibration works: fftest on cs40l25_input offers Periodic (Sine, Custom) and Rumble; strong and weak rumble both vibrate, with no difference in strength (patch 0032 does not use strength). CFI: 0 "CFI failure" lines across all 29 recorded starts, 17 to 21 November (journalctl -k -b all). Decided (Störm): Nura stays without the clock rule; the sound profile is next, after checking the Sony repository, our notes and other efforts.

### 2026-11-21, evening: sound profile 6 and feedbackd's rule prepared

- **verified** Arch on K14d, clock at start, with the device rule: the first swclock-offset-boot run skips at 4.57 s, rtc0 registers at 5.60 s, one further run ends at 6.42 s, network time comes at 58 s. **reasoned:** the log does not show what started the further run, so the rule's run cannot be told apart from the unexplained further runs seen without the rule (Nura; Arch on K13).
- **verified** The sound profile installed on Arch (files dated 15 November, 15:20) has Speaker and Headphones only. It is kept here as `sound/ucm/PDX245-previous-v4/`.
- **verified** (sources) Sony's stereo recording paths (mixer_paths_pineapple_qrd.xml, `sony-handset-mic-audiorec-stereo` and its siblings) put DMIC3 (top) on the first channel and DMIC1 (bottom) on the second, at volume 84 (0 dB). Upstream's profiles with built-in digital microphones use the VA macro's DEC0 and DEC1 at volume 100 (+16 dB). The kernel offers this recording device 16-bit and 24-bit formats, 8 to 48 kHz, 2 to 4 channels (q6apm-dai.c).
- **verified** (source) PipeWire 1.6.0, spa/plugins/alsa/acp/alsa-ucm.c: two sound-profile devices that share one recording device cannot be active together, and each such alternative becomes its own card profile, named after the verb with its device list. So further microphone choices can be offered as profiles.
- `sound/ucm/PDX245/` is sound profile version 6. It adds the device "Mic": the top and bottom microphones as a stereo pair through the VA macro, recording device 3, volume 100. It loads in alsa-lib 1.2.11's profile reader off the phone (with `${CardId}` replaced, there being no sound card there), and a deliberately broken copy is refused. **Not yet installed or tested on the phone.**
- **verified** (sources) Plasma Mobile 6.8.3 vibrates only through feedbackd's `org.sigxcpu.Feedback.Haptic.Vibrate` (components/hapticsplugin): one step at full strength, 10 ms by default, 50 or 100 ms selectable. feedbackd's own rules do not list `cs40l25_input`. Arch Linux ARM has feedbackd 0.8.9-2 in extra.
- `configs/arch/72-pdx245-feedbackd.rules` marks `cs40l25_input` as a vibration motor for feedbackd; `udevadm verify` (systemd 255, off the phone) passes it. **Not yet installed or tested.**
- `scripts/pdx245-mic-speech.sh` records a quiet part, speech and two rubs through PipeWire and prints peak and average levels per channel; its table was checked against a made-up recording with known levels. **Not yet run on the phone.**
- Decisions (Störm): Sony's stereo order to start; Nura stays without the clock rule; K15 candidates are the clock driver built in (RTC_DRV_PM8XXX=y) and CFI enforcing; "Nura first after a flash" stays until one flash has shown Arch marking the slot itself.

### 2026-11-21, 19:00: research notes (RCS client, cameras)
- **verified** (sources) GrapheneOS has shown a proof-of-concept RCS app (GrapheneOS/Messaging issue 44, 21 November 2026): MLS encryption that works with Google Messages and iOS; the first version depends on sandboxed Google Play; standalone use is planned for carriers that support it. A member said the proof of concept will not be published and that its code will start to appear in the Messaging repository. That repository (commit 89a88b3, 18 November 2026) is a Kotlin and Jetpack Compose Android app and holds no RCS code yet.
- **reasoned** The app will not port to Linux as it stands; the routes are running it in Droidloom, or a native client built from other parts. Both wait on the modem and on what access Google and the carriers allow. O2 and Vodafone use the Google Jibe service for RCS (press, 2023).
- **verified** Camera files held: the full Sony firmware package and its unpacked vendor image on the laptop, the partition backup of 14 November, and the TheMuppets copies. The four sensor module files (10 to 18 kB each) are Qualcomm-format parameter files; **reasoned:** they carry no register write lists, so the mode tables must come from the Sony libraries or from logging register writes on stock Android.
- **verified** (sources) Other phones: a Nubia Z60 Ultra (same chip, Linux 7.2-rc5) has its main IMX800 camera working at 4096x3072 with autofocus, the other three cameras not; the Fairphone 5 IMX800 work decoded its mode tables from a Qualcomm-format module file. An extended search found no Linux driver for IMX888, IMX563, IMX650 or IMX663.

### 2026-11-21, 18:00: first results of sound profile 6 and feedbackd's rule

- **verified** (Störm) Arch on K14d: all nine mixer controls that profile 6 uses exist. Installed, `alsaucm -c hw:0 list _devices/HiFi` lists Speaker, Headphones and Mic. After a restart PipeWire offers "Built-in Audio Internal microphones" and the Sound settings show the microphone. Versions: pipewire 1:1.6.11-2, wireplumber 0.5.19-1, alsa-lib 1.2.16.1-1, alsa-ucm-conf 1.2.16.1-1.
- **verified** (Störm) A KRecorder recording is much better than the Sound settings' own test recording, which sounds like a robot; KRecorder's is a little quiet even at full volume and has a background hiss. **Not yet measured:** levels (`scripts/pdx245-mic-speech.sh` not yet reported).
- **verified** (source) plasma-pa 6.8.3, src/microphonetest.cpp: the settings test records with a 256-byte fragment and PA_STREAM_ADJUST_LATENCY, a request for a buffer of about 3 ms; our sound card settings use 4096-frame periods, about 85 ms. **reasoned, not tested:** that mismatch causes the robot sound.
- **verified** (Störm) feedbackd 0.8.9-2 was already installed on Arch. With `configs/arch/72-pdx245-feedbackd.rules` and a restart, the device shows ID_INPUT=1, FEEDBACKD_TYPE=vibra and the uaccess tag, and Plasma's Shell Vibrations work. Through feedbackd's Haptic.Vibrate, 100 ms is just about felt, 50 ms a tiny bit, 10 ms not at all.
- **verified** (sources) Differences between what we do and what LineageOS's service for this chip does (android_hardware_sony, lineage-24.0, commit 3607211, aidl/vibrator/cs40l25):
  - Patch 0032 plays wave-table entry 0, the continuous buzz, for the requested time, and times the stop from the request, not from the actual start. The driver puts the chip into hibernation after 3 s idle (CS40L2X_AUTOSUSPEND_DELAY_MS, cirrus,hiber-enable) and wakes it before a vibration.
  - LineageOS plays ready-made entries for taps: click 2, light tick 9, low tick 10, Sony thud 11, Sony pop 12, Sony heavy click 13, Sony double click 19. For timed vibrations it plays entry 0 and adds 6 ms.
  - LineageOS reads the motor's measured resistance and resonance from trim-area units 4732 and 4733 and writes them to the driver's redc_stored and f0_stored. We write neither, so the device tree's defaults apply.
  - **Not established:** how much each difference contributes to the weak short vibrations.
- `scripts/pdx245-haptic-try.c` plays chosen wave-table entries through the input device (a custom periodic effect whose second data word is the entry number). It compiles without warnings off the phone. **Not yet run on the phone.**
- Störm, on Plasma Mobile: vibration has only an on-off switch and three durations, and sound only notification sounds on or off; there are no settings per type of notification.
- Decisions (Störm): the microphone choices for profile version 7 are bottom alone, and back with bottom. Arch's CFI reading is enough; Nura's journal will not be read.
