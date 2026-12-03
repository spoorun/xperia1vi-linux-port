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

### 2026-11-21, night: test results and the camera tables

- **verified** (Störm) Microphones, three pw-record recordings on Arch: two channels with a 1024-frame buffer, two channels with a 256-frame buffer, and one channel with both microphones mixed. None sounds like a robot, so the robot sound belongs to the Sound settings' tester. The one-channel mix has the clearest voice with some interference; two channels have less interference and a less clear voice. **Not yet reported:** the level table of `scripts/pdx245-mic-speech.sh` (installed 17:49).
- **verified** (Störm) The copy of the replaced sound profile exists on Arch (`/home/alarm/Dev/copies/ucm-installed-2026-11-15/`, both files dated 15 November 15:20).
- **verified** (Störm) Vibration: `pdx245-haptic-try` builds on Arch without messages. Entries 9, 10, 2, 13, 11, 12 and 19 are all too short and quiet to notice. A 200 ms vibration through feedbackd is much better but too short.
- **verified** (Störm) Driver state: num_waves 23; f0_stored 2768896 (169.0 Hz); redc_stored 355821; q_stored 1769472 (27.0); dig_scale 0; cp_dig_scale 0. These are the defaults: no calibration is loaded and nothing is attenuated.
- **verified** (source) LineageOS's service also switches on closed-loop braking (`clab_enable`) at start-up, besides writing the calibration from trim-area units 4732 and 4733. The driver accepts f0_stored only between 159.0 and 179.0 Hz and redc_stored only between the device tree's limits. **reasoned, not measured:** with a quality factor of 27 the motor's response is about 6 Hz wide, so running a few hertz off resonance would cost much of the strength.
- `scripts/pdx245-haptic-cal.py` reads the two trim-area units from the dump on the laptop; `check` reports presence, size, range and a coarse distance from the default without printing the values. Tested on made-up dump lines only; the real dump's line format is assumed from the guide's commands. The values themselves never go in git.
- **verified** Camera: Sony's camera middleware `libcammw.so` (TheMuppets copy, SHA-256 2c02276f2d0f744bb62913bf2e3561546398ac6b97b274005a5247b293942afe) holds the sensors' register tables: 109 tables, about 10,000 register writes, as 12-byte records in its data section. Four groups by output size: one with 8704x6016 and 8000x6016 full-size modes and 4000x3000, 4352x2464, 2000x1504 and 1984x1984 reduced modes (the 52 MP module, so the IMX888); two 12 MP groups; a fourth with a 1,379-write table. Störm's search of the stock vendor image names the same library. **reasoned:** the tables can be taken from the library without running stock Android. **Not yet mapped:** which 12 MP group is which sensor; whether each link is C-PHY or D-PHY.
- **verified** (sources) RCS: Google gave RCS directly to Android users from 2019 (Google Guest) and began ending that in 2025; in Kenya it stopped in August 2025 on all three networks. Encrypted RCS between iPhone and Android arrived with iOS 26.5 (11 May 2026) on carriers that support it. Messages cross between carriers through hubs; the encryption keys are a separate layer run by the client makers, with a GSMA trust list.
- Decisions (Störm): record the RCS and camera research and the microphone and vibration results in the documents (done); a brief check of the motor's calibration, to be put off if it turns into a big task; no research for now on per-notification sound and vibration settings.

### 2026-11-21, midnight: calibration helps; the camera library copies differ

- **verified** (Störm) Calibration check on the laptop: both trim-area units are present, 4 bytes each, little-endian and inside the driver's ranges; the resistance is between 2 and 5 per cent from the default, the resonance within 1 Hz of it. Written by hand to `redc_stored` and `f0_stored` on Arch ("calibration written"): the buzz and the taps are better, the second tap (entry 13, heavy click) best. **reasoned:** with the resonance so near the default, the gain cannot come from the resonance; how the resistance value changes the strength is not established from the sources read; the comparison was by feel.
- **verified** (Störm) `clab_enable` refuses a write with "Operation not permitted". **reasoned** (driver source): the driver returns that error when the loaded firmware has no braking control, so braking is not available with this firmware.
- **verified** (Störm) The stock `libcammw.so` has SHA-256 f4365872a6b470212be0f3acb2b16ff04babc9fde32a84201b7c30e146d10551; the TheMuppets copy read earlier has 2c02276f2d0f744bb62913bf2e3561546398ac6b97b274005a5247b293942afe. **verified** (source) LineageOS's pdx245 device tree (extract-files.py, commit 50382ff of 20 September 2026) edits that library in two places, one 8-byte code change and one renamed dependency, so TheMuppets' copy differs from stock by design; the code change is present in the copy read here. **Not yet verified:** that the register tables are the same in the stock file. `scripts/pdx245-camtables.py` prints a fingerprint of the tables alone; on the TheMuppets copy it gives 109 tables, 10,009 register writes and tables SHA-256 8bea584be016a4ba586770df42e96013d08107f30cd034fefd45a456ff67ec93.
- `configs/arch/pdx245-haptic-cal` (script), `pdx245-haptic-cal.service` and `91-pdx245-haptic-cal.rules` load the calibration at start-up from `/etc/pdx245/haptic-cal` (root only; the values never go in git). The script passes six mock tests off the phone and the rule passes `udevadm verify`. **Not yet installed.**
- **Not yet reported:** the microphone level table (the script itself was attached, not its output).

### 2026-11-22, night: stock camera tables match; microphone levels; sound profile 7 prepared

- **verified** (Störm) Camera table fingerprint on the stock `libcammw.so` (unpacked vendor image, 2,528,592 bytes): 109 tables, 10,009 register writes, largest 2496 1379 280 272 245 245 245 245, tables SHA-256 8bea584be016a4ba586770df42e96013d08107f30cd034fefd45a456ff67ec93. That is the result on the TheMuppets copy too, so the two files differ (LineageOS's two edits) and their register tables are the same.
- **verified** (Claude, on the TheMuppets copy) Undoing LineageOS's two edits in that copy (2 bytes of code at 0x1b7160; 12 bytes at 0x3b1a2, where the dependency name `android.hardware.light-V1-ndk_platform.so` was shortened in place) gives a file whose SHA-256 is the stock one, f4365872a6b470212be0f3acb2b16ff04babc9fde32a84201b7c30e146d10551. So the stock file and the TheMuppets copy are the same byte for byte apart from those 14 bytes, and everything read in the copy holds for the stock file.
- **verified** (Störm) Calibration loader on Arch: `udevadm verify` passes the rule; at the restart the rule started the service (00:08:41) and the script printed "no calibration file at /etc/pdx245/haptic-cal; nothing done". So the script, the service and the rule are in place and work together; the data file is not there yet, and no calibration is loaded.
- **verified** (Störm) Speech table, version 1 of the script, sound profile 6 (top microphone on channel 1, bottom on channel 2, +16 dB), PipeWire's default microphone "Built-in Audio Internal microphones". Card opened 16-bit, 2 channels, 48 kHz, period 1920 frames, buffer 11520. Levels in dB below full scale, peak / average: quiet -20.7 / -36.4 (ch1), -17.4 / -34.4 (ch2); speech at arm's length -24.9 / -47.6, -14.9 / -39.8; top rub 0.0 / -12.4, -38.6 / -54.8; bottom rub -24.5 / -46.5, -16.2 / -36.1.
- **reasoned** from that table: the channel order is right (the top rub is on channel 1, the bottom rub louder on channel 2). The quiet part is louder than the speech part on both channels, so it did not measure the noise floor; it was taken in the first second of the recording (0.2 to 1.0 s), and what was in it (a switch-on thump, handling, a sound in the room) cannot be told from the table. The lowest levels seen are -54.8 (ch2) and -46.5 (ch1), so the floors are at or below those. Speech at arm's length averages about -40 on the bottom microphone and -48 on the top one, with peaks at -15 and -25: quiet, and what an unprocessed microphone gives at that distance with +16 dB. The bottom microphone's peaks leave 15 dB; speech close to the phone would use that up, so the fixed gain cannot be raised much without clipping close speech.
- **verified** (source, Linux 7.3.5 as built for K14d) `q6apm-dai.c` allows this recording device period and buffer sizes in steps of 480 frames only, a smallest period of 6144 bytes and 2 to 4 channels; the sound settings ask for 4096-frame periods, which is not a multiple of 480, and the card was opened with 1920. `lpass-va-macro.c`: the decimator volume runs from -84 dB (0) to +40 dB (124) in 1 dB steps, so 84 is 0 dB and 100 is +16 dB; the decimator mode defaults to ADC_DEFAULT; a 150 Hz high-pass filter is switched on with each decimator. Our device tree gives the VA macro a 2.4 MHz microphone clock.
- **verified** (source) Sony's open mixer file (sonyxperiadev/device-sony-pdx245, commit 06266e2, `mixer_paths_pineapple_qrd.xml`): `sony-speaker-mic-camcorder-stereo` puts DMIC5 (back) on the first channel and DMIC1 (bottom) on the second, at volume 84; the mono recording and call paths use DMIC1 alone, the "mono-2" paths DMIC3 alone; the decimator mode default is ADC_DEFAULT, and only the low-power voice-activation paths change it. Sony's device tree gives 2.4 MHz as the recording microphone clock (600 kHz for low-power voice activation). So our clock rate and decimator mode equal Sony's recording settings; they do not explain the hiss.
- **verified** (source) alsa-ucm-conf (commit cdec3c0): profiles with several microphones name them Mic1, Mic2, Mic3, never Mic beside Mic2; the SM8650 reference profile has two microphone devices on one recording device with no conflict statement. PipeWire 1.6.0 (alsa-ucm.c): devices on the same recording device cannot share a profile, each maximal set of devices becomes a profile named "<verb> (<device names>)", and a profile's priority is the sum of its devices' priorities. PipeWire 1.6.0's WebRTC module (aec-webrtc.cpp) has noise suppression and a high-pass filter (on by default) and automatic gain (off by default); postmarketOS's base package installs that module and ships no setting for it.
- `sound/ucm/PDX245/` is sound profile version 7: the device "Mic" becomes "Mic1" (top and bottom, unchanged otherwise, the default), and two devices are added, "Mic2" (the bottom microphone alone, on both channels, because the recording device cannot be opened with one channel) and "Mic3" (back on channel 1, bottom on channel 2, Sony's camcorder order). All at volume 100, as before: one change at a time. It loads in alsa-lib 1.2.11's profile reader off the phone (with `${CardId}` replaced), which lists the five devices, and a deliberately broken copy is refused. **Not yet installed or tested on the phone.** Not established: whether one microphone can feed both decimators at once (the kernel's routes allow it).
- `scripts/pdx245-mic-speech.sh` is version 2: a 3-second wait, a quiet part measured from 2.5 s, averages with the constant offset removed, a column for the fast-changing (hiss-like) share and one for the difference between the channels, the microphone settings in force, prompts that follow the microphone device, and `--keep NAME` to keep a run. Its table was checked against two made-up recordings with known levels (with gawk and mawk) and the whole run against stand-in tools. `scripts/pdx245-mic-choose.sh` shows the sound card's profiles and switches to the one with Mic1, Mic2 or Mic3 (through pactl); checked against a stand-in for pactl only. **Neither yet run on the phone.**
- Decision (Störm): the vibration driver changes (short requests play the heavy click, the stop timed from the actual start, strength as the chip's gain) are a candidate for later than K15; taps are little used and the vibration is sufficient for now.
- **verified** (Störm) 22 November 2026, 08:33: /etc/pdx245/haptic-cal installed (root only, values recorded nowhere); started by hand, the loader printed "calibration written and read back (input4)". Loading at a start-up is still to confirm.

### 2026-11-22, morning: calibration loads at start-up; sound profile 7 works; microphone levels measured; voice microphone prepared

- **verified** (Störm) Calibration: `/etc/pdx245` had never been made, which is why the loader found no file at 00:08. With `/etc/pdx245/haptic-cal` installed, the loader printed "calibration written and read back (input4)" when started by hand (08:33) and again by itself at the next start (08:41). Störm, with it loaded: "Can't tell much difference, but leave calibrated". The values are recorded nowhere.
- **verified** (Störm) Sound profile version 7 is installed on Arch: `alsaucm` lists Speaker, Headphones, Mic1, Mic2, Mic3; after a restart PipeWire offers the profiles "HiFi (Headphones, Mic1, Speaker)", the same with Mic2 and with Mic3, "off" and "pro-audio", with the Mic1 one active. The Sound settings show that one list under both the output and the input device.
- **verified** (source, PipeWire 1.6.0 `acp.c` and `alsa-ucm.c`) A switch between two of those profiles disables only the devices that are not in the new profile, so the speaker and headphone devices stay enabled; the playback part of the profile file is the same as in version 6. Whether playing sound carries on unbroken across a switch has not been tried on the phone.
- **verified** (Störm) Speech test version 2, one run for each device, +16 dB, card opened 16-bit, 2 channels, 48 kHz, period 1920, buffer 11520. Average / peak in dB below full scale, channel 1 then channel 2:
  - Mic1 (top, bottom): quiet -71.6 / -58.5 and -71.4 / -58.3; speech at arm's length -49.8 / -27.2 and -46.3 / -24.0; top rub 0.0 peak on channel 1, bottom rub -9.7 peak on channel 2; speech 21.8 and 25.1 dB above quiet; no constant offset (-0.6, -0.4 of 32768); first half second -68.9 and -67.7, so no switch-on thump.
  - Mic2 (bottom on both): channels the same to within rounding (difference -126 dB); speech -47.1 / -24.1; the quiet part held other sound (-53.8), so no floor from this run.
  - Mic3 (back, bottom): quiet -73.8 / -60.8 and -72.5 / -59.2; speech -48.5 / -31.8 and -46.9 / -23.8; back rub 0.0 peak on channel 1, bottom rub -4.5 peak on channel 2; speech 25.3 and 25.7 dB above quiet.
- **reasoned** from those tables: every device records on the intended channels, and one microphone can feed both decimators (Mic2). The noise floor is about -72 dB at +16 dB (about -88 dB at 0 dB) and speech at arm's length about -47 dB, some 25 dB above it. That is about what an unprocessed digital phone microphone gives (estimate from typical microphone data, not from Sony's part data). So "quiet and hissy" is not a wrong setting: more fixed gain lifts speech and hiss together and clips close speech. The quiet reading of version 1 (-36 dB) was not the noise floor and not a switch-on thump; what it was is not known.
- **verified** (source) Sony's `usecaseKvManager.xml` (sonyxperiadev/device-sony-pdx245, commit 06266e2) gives the handset and speaker microphones "Fluence" processing blocks for ordinary recording (`DEVICEPP_TX_AUDIO_FLUENCE_SMECNS`), for calls and for internet calls; only the "unprocessed" recording type goes without. Those blocks run in the sound processor under Android; Linux has no access to them.
- **verified** (sources) PipeWire 1.6.0's echo-cancel module with its WebRTC plugin offers noise suppression and a high-pass filter (on by default) and automatic gain (off by default); echo cancelling is always on; `monitor.mode` takes the reference from the default output's monitor without adding an output device. WirePlumber 0.5.12 never links a stream to a node of its own link group. Arch's pipewire-audio 1:1.6.11-2 (x86_64 file list) holds `usr/lib/spa-0.2/aec/libspa-aec-webrtc.so`; whether the phone has it is to be read on the phone. Other efforts: none found that configures microphone processing for a Linux phone (postmarketOS's base package installs the plugin and ships no setting).
- Decision (Störm): prepare a processed microphone as a separate, switchable choice.
- `configs/arch/pdx245-voice-mic.conf` is that: a configuration for a separate small PipeWire process (`pipewire -c <file>`) that adds one microphone, "Voice microphone (processed)", fed from the default hardware microphone, with noise suppression, automatic gain and the high-pass filter. The main sound service's files are not touched. **Not yet run on the phone.**
- **verified** (Claude, off the phone: PipeWire 1.0.5 and WirePlumber 0.4.17 on a computer, a stand-in speaker and microphone, espeak speech at -47 dB over white noise at -72 dB) The process starts without messages; the new microphone appears; its input links to the stand-in microphone and its reference to the stand-in speaker's monitor; the stand-in hardware microphone stays the default; made the default itself, the processed microphone still takes its sound from the hardware one. Levels, raw then processed: quiet -72.0 then -80.7; speech -47.0 then -36.0 (first pass) and -35.1 (second pass). So about 9 dB less hiss and about 11 dB more speech there. Limits: other versions than the phone's, made-up speech, white noise.

### 2026-11-22, mid-morning: voice microphone tried on the phone; playback unbroken across a microphone switch

- **verified** (Störm) With music playing, switching the sound card's profile to the Mic2 one and back to Mic1 (`pdx245-mic-choose.sh 2`, then `1`) left the sound playing the same throughout. That agrees with the reading of PipeWire's source: only the microphone device changes.
- **verified** (Störm) Arch has PipeWire's WebRTC plugin: `/usr/lib/spa-0.2/aec/` holds `libspa-aec-webrtc.so` (and `libspa-aec-null.so`). No package was installed for the voice microphone.
- **verified** (Störm) Voice microphone by hand (`pipewire -c .../pdx245-voice-mic.conf` in the foreground): WirePlumber lists it under Filters as echo-cancel with three nodes (`pdx245_voice_mic.capture`, `pdx245_voice_mic.reference`, `pdx245_voice_mic`), and the hardware microphone stays the default. The same listing shows the stored default output is the headphone device (`alsa_output.platform-sound.HiFi__Headphones__sink`) while a playing stream is linked to the speaker.
- **verified** (Störm) Speech test version 2 through the voice microphone (hardware choice Mic1, +16 dB; average / peak in dB below full scale, channel 1 then 2): quiet -89.8 / -76.3 and -87.4 / -72.2; speech at arm's length -42.7 / -23.0 and -38.2 / -16.0; the two silent parts after the speech -87.5 and -84.1, then -87.1 and -85.1; speech 47.1 and 49.2 dB above quiet. The first half second holds something at -44.9 / -15.6 and -48.1 / -18.9, low-pitched (hf -18.7).
- **reasoned** against the raw Mic1 run of the same morning (quiet -71.6 and -71.4; speech -49.8 and -46.3; 21.8 and 25.1 dB apart): the noise floor is 16 to 18 dB lower, the speech 7 to 8 dB higher (two different takes of speech, so that figure is rough), and the distance between speech and floor 24 to 25 dB greater. The floor stays low in the silence after speech, so the automatic gain does not pump the hiss up within the six seconds measured.
- **not explained** The sound in the first half second of the processed recording. The three raw runs had none (-66 to -71 dB there). Off the phone (PipeWire 1.0.5, stand-in microphone that is always running) the processing made no burst at the start of a recording, in three starts, and a new recording did not begin with leftover sound from the one before. So it is not shown to come from the processing; a real sound at the start, or the microphone switching on under the processing, are both still possible.
- Störm: the processed recording "is much much clearer"; "KRecorder sounds okay"; "The settings sound test is not so good"; and the Sound settings now offer two microphone tests, "one using speaker and mic and one processed mic" (the first is the hardware microphone, whose label is the card profile with the speaker in its name).
- Störm asks whether the microphone is off unless something asks for it. `scripts/pdx245-mic-power.sh` reads that from the kernel (recording device 3 open or closed; the microphones' supply and clock parts on or off). Checked against stand-in files only. **Not yet run on the phone.** Reasoned from the kernel source and our device tree: a microphone's supply (MIC BIAS1, 3, 4) and clock (VA DMIC1, 3, 5) are parts that the kernel powers only while a recording is open on their path; the sound profile only sets the routes.
- Decisions (Störm): add a 22 November line to Overview's Batch III list; the camera line in Overview stays.

### 2026-11-22, late morning: microphones are powered only while recording; the voice microphone woke the speaker amplifiers (version 2 does not)

- **verified** (Störm, `scripts/pdx245-mic-power.sh`, with the voice microphone process running) Idle at 09:40: recording device 3 closed; MIC BIAS1, 3 and 4, VA DMIC1, 3 and 5 and VA_AIF1 CAP all off. While recording through the voice microphone at 09:41: device RUNNING; MIC BIAS1 and 3 and VA DMIC1 and 3 on, the back microphone's parts (MIC BIAS4, VA DMIC5) off. Ten seconds after: closed, all off. So the built-in microphones are powered only while something records, also with the voice microphone process running. 565 parts were read each time.
- **verified** (source, Linux 7.3.5 `soc-dapm.c` and `cs35l45.c`) The sixteen parts that read On when idle (Left and Right AMP_INTP, ERR_VOL, IL_TARGET, IMON_SRC, TEMPMON_SRC, VDD_BATTMON_SRC, VDD_BSTMON_SRC, VMON_SRC) are the amplifiers' signal-source labels, which the kernel always reports as on; the amplifier's enable is GLOBAL_EN, which was not on when idle.
- **verified** (Störm, same readings) During the recording through the voice microphone the playback path was on as well, with nothing playing: Senary MI2S Playback, MultiMedia1 Playback, and Left and Right AMP, AMP Enable, GLOBAL_EN and SPK. Before and after it was off.
- **verified** (Claude, off the phone, PipeWire 1.0.5 and WirePlumber 0.4.17 with a stand-in speaker and microphone) With version 1 of `pdx245-voice-mic.conf` running, the stand-in speaker goes from suspended to running whenever the stand-in microphone is recorded, through the voice microphone or directly, and back to suspended afterwards. Version 1 connects the module's echo-cancelling reference to the default output's monitor (`monitor.mode`); that link is what wakes the output.
- Störm on the first second of the processed recording: "sounds like a click, something switching on or off", not a sound made nearby.
- **reasoned**, not yet confirmed on the phone: the click is the speaker amplifiers switching on at the start of the recording, picked up by the microphones. It fits: the raw recordings, made without the voice microphone process, had no click.
- `configs/arch/pdx245-voice-mic.conf` is now version 2: the reference is left unconnected (`node.autoconnect = false` on it), so the speaker output is not touched and there is no echo cancelling (which matters for calls on the loudspeaker, to be revisited with the call work). **verified** off the phone: the stand-in speaker stays suspended while the microphone is recorded, raw or processed, and the processed levels are the same as with version 1 (quiet -80.7, speech -36.0 and -35.1 on the same made-up recording). Seen off the phone and not measured further: with the process running, the processing nodes also run while the raw microphone is recorded.
- `configs/arch/pdx245-voice-mic.service` is a user service that runs that file as its own process (modelled on PipeWire's filter-chain.service; started with the sound service; `systemctl --user enable --now` and `disable --now` switch it on and off). It passes `systemd-analyze --user verify` (systemd 255), and a deliberately broken copy is flagged. **Neither file is installed on the phone yet.**
- Decisions (Störm): the default microphone was set back after the by-hand test; the voice microphone is to be installed as a service; no more gain; the voice microphone measurements go in the Hardware document.
- Störm asks why the output selector lists the three microphone set-ups: "It's very confusing... Should it actually be like that? Missed something in Alsa/Pipewire?" **verified** (sources): PipeWire makes each combination of the card's devices that can be active together a profile of the whole card (`alsa-ucm.c`); the three microphone set-ups exclude each other because the sound card driver fixes every back end at two channels (`sc8280xp.c`; the VA macro itself allows one to eight); PipeWire 1.6.0 also supports split devices, by which several microphones can each take some channels of one multi-channel recording device and be active together (`alsa-ucm.c`, alsa-ucm-conf `ucm2/common/pcm/split.conf`). So the list is as PipeWire designs it, and there are two ways to remove it: one microphone device in the profile again, with further choices as software microphones; or a kernel change to record all three microphones at once. Störm's choice is pending.

### 2026-11-22, about 10:15: voice microphone installed as a service; version 2 keeps the speaker off; the click is still there

- **verified** (Störm) `/etc/pdx245/voice-mic.conf` (version 2) and `/etc/systemd/user/pdx245-voice-mic.service` are installed; `systemctl --user enable --now` linked it into `pipewire.service.wants` and it is active (running, 8.8 MB). After a restart it is active again by itself, and the idle reading then shows recording device 3 closed and every microphone part off.
- **verified** (Störm, power reading 10:04 during a recording through the voice microphone, version 2) Microphone parts of the top and bottom microphones on; no playback part and no amplifier part on beyond the sixteen signal-source labels. So version 2 no longer wakes the speaker amplifiers.
- **verified** (Störm) Speech test version 2 through the voice microphone, version 2 of its file (average / peak in dB below full scale, channel 1 then 2): quiet -85.3 / -70.3 and -82.2 / -65.7; speech at arm's length -40.2 / -15.9 and -36.8 / -14.6; the two silent parts after the speech -86.6 and -83.4, then -85.9 and -83.2; speech 45.2 and 45.4 dB above quiet. The first half second again holds -45.4 / -14.9 and -49.8 / -19.2, low-pitched (hf -19.6), within 1 dB of the run with version 1 (-44.9 / -15.6 and -48.1 / -18.9). Störm: "Click still there at the start".
- **wrong** (Claude) The click was called "very likely" the speaker amplifiers switching on. With the amplifiers shown to stay off, the click is unchanged, so they were not its cause. Waking them was still a fault of version 1 and is fixed.
- **verified** (sources) Sony's own driver for these microphone paths (sonyxperiadev/vendor-qcom-opensource-audio-kernel-ar, commit 0a96566, `lpass-cdc-va-macro.c` and `lpass-cdc-tx-macro.c`) sets the path's mute bit before a decimator starts and removes it by delayed work 40 ms later for a digital microphone (100 ms for an analogue one; `va_tx_unmute_delay`, `tx_unmute_delay`). Mainline's `lpass-va-macro.c` (Linux 7.3.5) has the comment "Enable TX PGA Mute" at that place with no code, and un-mutes the path through the stream's mute callback with no delay.
- **reasoned**, to be tested: the click is the microphones' own switch-on, which Sony's driver hides and mainline records. If so it is in the raw recordings too, in their first few hundredths of a second: the speech test measured the start from 50 ms on, and a played file's first moment is hard to hear. The processing would only move it later and make it louder. Its near-identical level in two runs fits something electrical rather than a sound in the room. Störm's own guess was "Mic switching?".
- `scripts/pdx245-mic-start.sh` tests that: after 8 seconds of silence each time, it records 2 seconds from the hardware microphone and 2 from the voice microphone and prints the loudest sample of every 10 ms of the first 400 ms. Checked against made-up recordings and stand-in tools only. **Not yet run on the phone.**
- Decisions (Störm): the profile list in the Sound settings stays as it is and is to be reviewed at the next kernel (task added); the microphone power readings go in the Hardware document.

### 2026-11-22, about 10:45: the click is the microphones switching on; microphone rundown against Sony's driver and config

- **process fault** (Claude) Störm's standing rule is to check Sony's open repositories before any kernel, driver or config work. For the microphones Sony's files were read question by question (which input is which microphone, clock rate, supply, pins, gain, processing), but Sony's driver was never read end to end against the mainline one before K14d moved the microphones onto it, and when the click appeared a theory was followed first. New rule (Störm): "a full rundown of what Sony driver or config does before we work on anything in this Xperia 1 VI project".
- **verified** (Störm, `scripts/pdx245-mic-start.sh`, 10:33; loudest sample in each 10 ms, dB below full scale, top then bottom microphone; default microphone at the time: the voice microphone) Raw: -81 and -76 in the first 10 ms; a burst of -22 and -25 between 10 and 20 ms; -44 to -49 from 20 to 50 ms; -54 to -57 from 50 to 70 ms; about -60 from 80 ms; 0.5 to 1.5 s averages -74.1 and -68.3. Through the voice microphone: -99 in the first 10 ms, about -78 to 40 ms, -42 and -46 at 40 to 50 ms, the burst of -21 and -22 at 60 to 70 ms, then down to about -76 and -67 by 150 ms; 0.5 to 1.5 s averages -88.6 and -81.4.
- **reasoned** from that: the click is the microphone path starting up. It is in raw recordings too, in their first 70 ms; the speech test measured from 50 ms on and missed most of it. The processing moves it about 50 ms later and, with its lower floor, makes it stand out. It is not a key press: the tests wait 3 or 8 seconds after the key, and the burst is at the same place each time. Not resolved yet.
- **verified** (sources) Rundown, Sony against ours. Sony: `lpass-cdc-va-macro.c`, `lpass-cdc-tx-macro.c`, `lpass-cdc.c` (vendor-qcom-opensource-audio-kernel-ar, commit 0a96566), `pineapple-audio-overlay.dtsi`, and `mixer_paths_pineapple_qrd.xml`, `resourcemanager_pineapple_qrd.xml`, `usecaseKvManager.xml` (device-sony-pdx245, commit 06266e2). Ours: Linux 7.3.5 `lpass-va-macro.c`, `sc8280xp.c`, `q6apm-dai.c`, `q6dsp-lpass-ports.c`, `q6apm-lpass-dais.c`, our device tree, sound profile 7.
  - Same: recording microphone clock 2.4 MHz; MIC BIAS 1.8 V; pin drive 2 mA (Sony also has sleep states); decimator mode default.
  - Block: Sony records through the TX macro (back end CODEC_DMA-LPAIF_RXTX-TX-3), we through the VA macro.
  - Start: Sony sets the path's mute bit before the decimator starts and removes it by delayed work 40 ms later for a digital microphone (100 ms analogue; an adjustable parameter); mainline has the comment "Enable TX PGA Mute" with no code and un-mutes through the stream's mute callback with no delay.
  - High-pass filter: Sony sets 150 Hz at start and after 300 ms writes back the corner it found (register default 0x10, which is 4 Hz); mainline writes 150 Hz at the first start and has no code to put it back.
  - Gain: Sony 84 (0 dB) on every recording path; ours 100 (+16 dB).
  - Format: Sony 48 kHz, 24-bit for the built-in microphones (16-bit for calls); ours 16-bit, because `sc8280xp.c` fixes every back end at S16_LE, 48 kHz and two channels, while the recording device and the codec back ends themselves allow S24_LE and up to eight channels.
  - Microphones at once: Sony's own paths use one or two (recording DMIC3 then DMIC1; camcorder DMIC5 then DMIC1; calls, "endfire", DMIC1 then DMIC3); the four-channel "unprocessed-hdr-mic" paths use codec microphones (TX SMIC MUX, SWR_MIC), not this phone's three.
  - Processing: Fluence in the sound processor with an echo-reference device; ours PipeWire's WebRTC plugin as the voice microphone, without echo cancelling.
- Decisions (Störm): the rule goes in Overview; the rundown goes in the Hardware document; K15 candidates, both as Sony's driver does: mute for 40 ms after start, and return the filter to 4 Hz after 300 ms; for the modem work later: call echo mitigation.
- 24-bit was also asked for, "unless you recommend against". Claude's recommendation: not against it, but not in K15 with those two: it is blocked by the same function as the three-microphone question (`sc8280xp.c`), has had no rundown yet, and pays off only together with lowering the gain to 0 dB (at +16 dB the microphones' noise, about -72 dB, is some 26 dB above the 16-bit limit). Störm's decision pending.
- **reasoned** from the one measurement: a 40 ms mute removes the burst and may leave a tail of about -45 to -55 dB until about 80 ms; the delay should be adjustable, as Sony's is, so that a longer value can be tried.

### 2026-11-22, about 11:05: Batch III taken stock of; roadmap changed (Radio to a new Batch VII; power and sleep, and the cable start-up item, to Batch V)

- Decisions (Störm, 10:49): 24-bit recording is taken separately, with the three-microphone review and after its own rundown. Rundowns against Sony's drivers and config are to be done for the existing Batch III work before Batch IV. Work is to be referred to by its Batch, not by a kernel number.
- Roadmap changes (Störm; Overview document, revision 336 to 340): "Radio (if present)" moved from Batch III to a new Batch VII; "power and sleep" moved from Batch III to Batch V with its whole text; "S37 restart with cable in/charge without starting up" (Störm's short name: plug/unplug USB start) moved from Batch IV to Batch V. Each moved item carries a note of where it came from and when.
- Batch III as read from the documents on 22 November 2026 (Claude):
  - Done: the kernel runs on both cards (Linux 7.3.5, 44 patches); Igor Belwon's kernel tree was read again on 20 November and was unchanged; the clock timings were read on Nura on two starts, and Nura stays without the clock rule; the Hardware document has the table of the stock sensors; on Arch the accelerometer, gyroscope, light sensor, proximity sensor and compass are offered by iio-sensor-proxy and screen rotation works; vibration works through feedbackd and the motor's factory calibration is loaded at every start; sound profile 7 gives three microphone choices; the voice microphone runs as a user service; the kernel sets pin 166's wake bit, and a headphone plug was noticed after about a minute of silence (Störm, Arch, 21 November, with the old start-up script still installed but changing nothing).
  - Open: the click at the start of a recording and the high-pass filter corner (kernel changes agreed, not yet built); the Settings tester (Workspace S79); the profile list in the Sound settings (Workspace S81); the headset microphone; pedometer and pressure sensors (no libssc class for either yet); rundowns against Sony for the Batch III work other than the microphones; the Arch-only decision; a headphone plug test with the start-up script switched off.
  - Not on Störm's list of 10:49 but in Batch III in the Overview document: Plasma dialogs wider than the screen (Workspace S66, paused 20 November); the by-hand test of regulator L2G.
- **process fault** (Claude) Status lines and task entries of 21 and 22 November label kernel changes "K15 candidates" (microphone start mute, filter corner, clock driver built in, CFI enforcing) and "later than K15" (vibration driver changes). Störm asked for Batch labels. The entries keep their wording until Störm has agreed which Batch each belongs to.
- Found while reading (Claude): in the Hardware document the status cells of the accelerometer, gyroscope, compass, light and proximity rows still say "Untested; needs hexagonrpcd and Sony's sensor files", although those sensors have read on Arch since 21 November. To be corrected once Störm agrees.
- Nura, as the System Config document records it: its table holds none of Batch III's additions on the phone (sensor packages, sound profiles 6 and 7, feedbackd's rule, calibration loader, voice microphone); Arch has qbootctl and its marking service since 21 November, and no flash has yet shown Arch marking a slot that a flash had reset.

### 2026-11-22, about 12:40: headphone wake confirmed; Nura to be dropped; record-keeping rules; the Roadmap's notes moved to their places

- **verified** (Störm, Arch, about 12:20) Headphone wake without the start-up script: `systemctl is-enabled pdx245-swr-wake.service` answers "disabled"; the kernel log of this start has "sm8650-tlmm f100000.pinctrl: pin 166: wake-enable bit set (0x7c2)" (10:09:44); with the phone silent for a minute, the wired headphones appear in the Sound settings when plugged in, are recognised and play. So the kernel change (patches 0028 and 0037) is enough by itself.
- Decisions (Störm, 12:23):
  - Nura is dropped completely. Batch III is finished first, then the move to Arch only.
  - Publishing means the repository and the guide; anything a user needs must be in those two.
  - The port is Störm's own, a clean fork: the device tree and patches are ours and published as ours; Igor Belwon's tree is no longer checked as a base; Igor's work and the other open sources are credited and linked. "Kernel tree update" in Batch III means our device tree.
  - The order of the rundowns against Sony is agreed (headphones and headset; sensors; vibration; kernel settings); the speaker amplifier rundown is in Batch VI.
  - Work is referred to by its Batch, not by a kernel number (now in the Overview's Rules).
- Record-keeping rules (Störm, 12:23): Störm alone edits the Roadmap, which is a short list of titles, not a log. Kernel work goes in the Image document; hardware detail, firmware, specs and notes in the Hardware document; software, shell and management matters in the Workspace document; config, hardware driver config included, in the Config document; future tasks in Overview, Tasks, Todo; decisions in Overview, Decisions; a summary of completed work in Overview, Tasks Done; every completed work step in git. The Central Guide is the step-by-step route for someone with a new phone.
- **process fault** (Claude; raised by Störm)
  - Git: status entries for 13 to 20 November 2026 were never written, although the work of those days is in the documents. To be listed against the repository's log and written.
  - Image document: left behind. Its K14 row was kept up, but its title and State still said "draft, not yet written or built" until today, and its device-tree table still says "To do" for work done between 14 and 21 November (speaker amplifiers, headphone codec, microphones, vibration chip, Bluetooth serial alias).
  - Roadmap: long dated notes were written into it; Störm has removed them.
- Moved today: the notes Störm took out of the Roadmap are kept word for word in `docs/roadmap-notes-2026-11-22.md`, with a table of where each part now lives. In the documents: decisions to Overview, Decisions (11 lines); future tasks to Overview, Tasks, Todo (13 lines); completed work to Overview, Tasks Done (17 rows); the sleep notes on the sensors to the Hardware document (Accelerometer row); the audio-to-haptics note and the list of agreed kernel changes not yet built to the Image document (Unassigned row).
- Also recorded today: Hardware, the status of the accelerometer, compass, light and proximity sensors (read on Arch since 21 November) and of the gyroscope (offered by iio-sensor-proxy; no reading recorded); the Roadmap's Batch beside each entry that had a kernel-number label (System Config, Hardware, Workspace, Image).
- The device tree as it stands (Claude's copy of the K14d tree): 1,321 lines; 369 of them are not in Igor's 966-line file (commit 7386351189), and 14 of Igor's lines are changed or removed; header: Igor's copyright line, licence GPL-2.0 OR BSD-3-Clause.

### 2026-11-22, about 13:20: patch 1 split back into Igor's commits; tasks moved to their own document; Image document brought up to date

- Decisions (Störm, 12:56): the Image document is to be brought up to date; patch 1 is to be split back into Igor's commits; the patches written here name Störm as author, with a co-author line; vibration driver changes and the stock sensors beyond pedometer and pressure are Batch VII; the microphone start mute is Batch IV only; kernel settings belong in the Image document; a rundown against Sony stays whole in one document; Hardware's status cells are to show the current state only; all tasks, to do and done, move to a separate Tasks document; Claude may update "Where things stand".
- **verified** (Claude, in a copy of the kernel tree) The patch series rebuilt on plain Linux 7.3.5 (tag v7.3.5): Igor Belwon's eight commits applied from the kernel package's own patch files of 13 November 2026, under Igor's name and dates; our five of 14 November 2026 as five commits; then the other 43 commits. The tree after the first thirteen equals the old combined first commit, and the final tree equals the K14d tree (`git diff` empty both times). The 56 patch files, applied in name order with `git am`, give that same tree.
- Changed in `patches/linux-7.3.5/`: `0001-pdx245-patches-0001-to-0013.patch` removed; `0001-01-…` to `0001-13-…` added; 0028 to 0044 now name Störm as author with a co-author line for Claude (0042 to 0044 had no such line before); 0017's title loses its stray "]". 0002 to 0016 and 0018 to 0027 are untouched. The README has a section on this.
- New script, not yet run on the phone: `scripts/pdx245-gyro-read.sh` with `pdx245-gyro-read.c`, which claims the gyroscope through iio-sensor-proxy (our patch 0006), prints its three values twice a second for 12 seconds and releases it. Checked off the phone against a stand-in service on a private bus.
- Documents (Claude, 22 November 2026):
  - New Tasks document (Todo, Dropped, Done). Moved into it whole: the Overview's task list, dropped item, issues to file and table of finished work; System Config's 28 system tasks (17 open, 11 finished); the Workspace document's 7 workspace tasks (5 open, 2 finished) and its list of bug reports, merged with the Overview's copy. Each moved system and workspace task was compared with its source, word for word, before the source list was removed; the sources now point to the Tasks document.
  - Image document: the device-tree table's State and Done on columns brought up to date and six rows added; a table of the patch series (file, what it does, author, date, basis, first build); a note on the kernel settings as they stand; a new section, Rundowns against Sony, with the microphone rundown moved there whole from the Hardware document.
  - Overview: Rules corrected in three places (slots are never switched; qbootctl -m on Arch too; Nura first after a flash only until Arch's marking is shown) and five rules added or moved in (Sony first; rundown first; the Roadmap is Störm's; where records go; the Central Guide's purpose); seven decisions added; "Where things stand" has a paragraph for 22 November 2026.
- Not done yet: Hardware's status cells trimmed to the current state; the status entries for 13 to 20 November 2026; the rundowns against Sony other than the microphones.

### 2026-11-23, about 21:00: gyroscope reads; co-author lines on patches 0002 to 0027; the device tree as a file and as a document; first part of the Tasks sweep

- Batch changes (Störm, 20:37): pedometer and pressure sensors moved to Batch VI; "Rundown of current items vs Sony" added to Batch III (the rundown of prior work stays in Batch VI).
- **tested** (Störm, on Arch, `scripts/pdx245-gyro-read.sh`): the gyroscope reads through iio-sensor-proxy. `HasGyroscope: true`; with the phone still for 4 s the three values stayed within about 0.01 (first sample -0.001, -0.029, -0.048); while the phone was turned they moved up to about 2.9 in either direction; released at the end. The unit was not checked. The Sensors item of Batch III is complete.
- **verified** (Claude, in a copy of the kernel tree) Patches 0002 to 0027 given a co-author line for Claude (Störm, 23 November 2026). The 26 files were written again from the commits; each file's change part is byte for byte as before; all 56 files applied with `git am` to plain Linux 7.3.5 give the K14d tree. The README has a section on this.
- Added: `device-tree/sm8650-sony-xperia-asahi-pdx245.dts`, the device tree as it stands (1,321 lines; SHA-256 84d8656726a46dcbea3ac41327725735247a8a6a1a1425adac3b9cf79b13da95), with a README titled "Störm Xperia 1 VI Device Tree for Arch Linux" (Störm's title). The file is the one the patches produce, unchanged.
- Documents (Claude, 23 November 2026):
  - New document "X1VI Device Tree": the file written out in 38 parts with a note on the patches behind each, a table of the 28 patches that touch it, and a table of what was tried and taken out. Its code, joined, was compared with the file: identical, 30,141 bytes.
  - Tasks: a section of 25 lines found missing from the list (Batch III open items; the parked Sound settings microphone test, Workspace S79; the git gap of 13 to 20 November; repository and document work; open questions from the Overview), and four rows under Done.
  - Hardware: the status cells of Gyroscope (now green), Accelerometer, Compass direction, Auto-brightness, Screen off at the ear, Vibration, Microphones and Headphone wired show the current state; the earlier entries were moved, whole, to the last column of each row.
  - Overview: four decisions of 23 November 2026 added (the Batch changes; the device tree in the repository under Störm's title; co-author lines on 0002 to 0027; the Sound settings microphone test stays parked) and one rule (everything that needs doing is in the tasks list). Image: a paragraph on the co-author lines and the device tree file.
- Not done yet: the rest of the Tasks sweep (Hardware table, Workspace issues, Image, Central Guide, Manual; finished History items into Done); the status cells of seven more Hardware rows (Processor firmware, Flash and torch, Screen, Wi-Fi, Bluetooth, USB data speed, Main Speakers); the status entries and uncommitted files for 13 to 20 November 2026; the rundowns against Sony other than the microphones.

### 2026-11-23, about 21:45: Hardware Notes column; Tasks sweep; the device tree's title and copyright line (patch 0045); files and status for 13 to 20 November

- Störm, 21:15: the series3 commit is pushed (`a26dd57..80fb0a6`). Answers: Input tuning and Headsets wake are marked done in the Roadmap; the device tree's header gets the title and Störm's name; a Notes column in the Hardware document; the Tasks list refers to the other documents' rows; the files missing from the repository are to be added; order from here: wrap up, then the headphones and headset rundown, the headset microphone, the L2G test, dropping Nura.
- The gyroscope result of 20:37, stated in full: the test passed. Unit: radians per second (iio-sensor-proxy patch 0006's interface text). At rest the values held steady within about 0.01, with offsets of about 0.03 and 0.05 on two axes (first sample -0.001, -0.029, -0.048); turned by hand they reached about 2.9, which is about 166 degrees a second.
- **verified** (Claude, in a copy of the kernel tree) Patch 0045 adds the title "Störm Xperia 1 VI Device Tree for Arch Linux" and "Copyright (c) 2026, Störm" to the device tree's header. Comments only: compiled with cpp and dtc, the device tree is byte for byte the same with and without it (142,711 bytes). `device-tree/` now holds the file with the new header (1,324 lines; SHA-256 97e20850a33c2db9a1336a4202e14f00122026364c03b765ecb54de04ee1cb6c). K14d was built without 0045.
- Added, never committed at the time: `packages/arch/` (the three sensor package recipes; 13 of their patches are third-party and are credited in its README); `scripts/pdx245-ssc-make-set.sh`; `configs/arch/files/` and `configs/nura/files/` (35 system files written from System Config's record, with `configs/README.md` listing each and the ten left out); `kernel-config/pdx245_defconfig` (the kernel settings as one file).
- Added: `docs/status-2026-11-13-to-20.md`, a summary of 13 to 20 November written afterwards from the documents and the patch dates. It replaces the entries this file said were to be added.
- Documents (Claude, 23 November 2026):
  - Hardware: a Notes column added as the last column (Störm). The earlier status entries of eleven rows are in it (the eight of the earlier pass, moved again from "Other work still needed", and Flash and torch, Screen and USB data speed); Processor firmware's sentence on switching slots now gives the rule of 21 November. Wi-Fi, Bluetooth and Main Speakers hold one state each and were left as they are.
  - Tasks: four sections of lines by reference (Hardware table, Workspace issues, System Config and Image, the Overview's History list) and a list of finished History items under Done.
  - X1VI Device Tree: brought to the file with patch 0045 (header, line numbers, the patch table).
  - Overview: three decisions of 23 November 2026 added (the header; the Notes column and tasks by reference; the order of work). Image: a paragraph on patch 0045 and the kernel settings file.
- Not done: the Central Guide and the Manual are not yet gone through for open work; the superseded sound profile versions are not in the repository; a top-level README and a licence file; the third-party patches' licences are not checked.

### 2026-11-23, about 22:15: the address in the device tree's copyright line; earlier sound profile versions

- Störm, 21:52: the wrap1 commit is pushed (`80fb0a6..2d2805f`). Answers: the copyright line includes the email; the Central Guide and Manual sweep stays a Tasks line; the superseded sound profile versions go in; the repository's own files get a usual open-source licence (which one is still to settle). Störm adds removing the headphone wake service from Arch to Batch III.
- **verified** (Claude, in a copy of the kernel tree) Patch 0045 written again with "Copyright (c) 2026, Störm <627140+spoorun@users.noreply.github.com>". The 57 patches applied with `git am` give the tree with that header; the compiled device tree is still byte for byte the same as without 0045. `device-tree/` holds the file as it now is (1,324 lines, 30,265 bytes; SHA-256 5d07c143ea804c71a28e4c7e105b23a094bf1fa06e2e920e030c13d02a2a58f0).
- Added as history: sound profile versions 1 to 6 (`sound/ucm/history/`) and topology sources 1 and 2 (`sound/topology/history/`), from the archives sent on 14, 15 and 21 November 2026; `sound/README-history.md` lists them.
- Documents (Claude): X1VI Device Tree and Image brought to the new line and checksum; Tasks: the sound history line done, the wake-service line marked Batch III, a line on the licence. Hardware: the gyroscope's unit corrected to radians per second, with the resting offsets. Overview: one decision line. The X1VI document's code was compared with the file again: identical.
- Next: the rundown of headphones and headset against Sony.

### 2026-11-23, about 22:20: rundown of headphones and headset against Sony

- Störm, 22:09: the wrap2 commit is pushed (`2d2805f..2c1b979`).
- Rundown (Claude; whole in the Image document, "Rundowns against Sony"; no step taken on it yet). Read: Sony's sound modules at commit 0a96566 (the card's detection settings in `asoc/pineapple.c`; `wcd-mbhc-v2.c` and `wcd-mbhc-adc.c` by their start-up settings, thresholds, waits, retry limits and features; `wcd939x.c` by its controls and waits; of `wcd939x-mbhc.c` only the list of hooks), Sony's device tree, mixer and resource files, against Linux 7.3.5, alsa-ucm-conf and our files.
- Found the same on both sides: the detection sequence with its thresholds and waits, the switch type, the microphone supplies, button voltages and key codes, the codec driver's waits, the playback settings, the stream formats.
- Found different: the sound profile has had no headset microphone device since version 6 (version 5 had one, never tested by recording); Sony chooses the bus channel for that microphone by control where mainline fixes it; Sony's headphone threshold is 75 mV and ours 50 mV; mainline lacks Sony's extension-cable handling, its switching-off of the amplifier while measuring, and three hooks; Sony switches two codec supplies on demand.
- Not explained by any difference: the hiss on the right channel. Not measured: the delay before headphones come on.
- Proposed to Störm, not agreed: a Headset device back in the sound profile (version 8) with a recording and a button test; 75 mV in the device tree with the next kernel.
- Documents (Claude): Image (the rundown and one source entry); Tasks (the rundown line marked done for headphones and headset; six lines added); Hardware (one paragraph in the Headphone wired row's Notes).

### 2026-11-24, about 00:45: sound profile version 8 (headset microphone); licence and README; follow-up to the headphones rundown

- Störm, 00:21: the rundown2 commit is pushed (`2c1b979..bb013ae`). Decisions: the headset microphone device goes back into the sound profile; 75 mV as the headphone threshold with the next kernel; the repository's own files are GPL-3. Batches (Störm): the hiss on the right channel to Batch V; extension cables, the codec supplies and the gain and reset points to Batch VI; the amplifier at unplug to Batch IV.
- From the wrap2 script's summary lines (Störm): `PDX245-previous-v4` is the same as history version 4; the commits 80fb0a6 and 2d2805f hold 31 and 74 files, as expected.
- Asked by Störm, answered from the documents: no reason is recorded for the headset device's absence. System Config (Arch table, 21 November 2026) records that the profile installed before version 6 was version 4; version 5, the only one with a headset device, is mentioned in no document, and versions 6 and 7 say in their header that the headset microphone is not set up. So it was not taken out of a working profile; version 5 was never carried on.
- Asked by Störm, answered: our 50 mV came with the codec node from mainline, where every SM8650 board and the driver's own default use it; no document records a reason. Mainline's binding (10 May 2021) gives 50000 as its example without a reason; Qualcomm's older tree for SDM845 sets 50 mV in its device tree; Sony's tree for this phone sets nothing, so Sony's code uses its built-in 75 mV.
- Corrections to the rundown of 23 November (Claude, from the code): Sony switches the headphone amplifier off when a plug is pulled out and on again once the next plug is identified, not while it measures; the three hooks only Sony's code has do nothing on this phone (two are called only for USB-C analogue audio, the third needs a calibration file Sony's settings do not read).
- **verified** (Claude, with alsaucm 1.2.9 and a stand-in card number) Sound profile version 8 parses and lists the devices of version 7 plus "Headset" (capture device 2, jack control "Mic Jack"). It is version 7 with the headset microphone added: the upstream SM8650 sequence for this codec with Sony's two volumes (ADC2 12, decimator 84). Not yet installed or tested on the phone.
- Added: `scripts/pdx245-headset-mic.sh` (a check and a recording test); `README.md` and `LICENSE` (GPL-3.0-or-later) at the top of the repository; version 7 kept as `sound/ucm/history/v7/`.
- Documents (Claude, 24 November 2026): Image (the rundown corrected in three places; the decisions; the two answers; one source entry); Tasks (six lines updated, two added); Overview (one decision line).

### 2026-11-24, about 17:20: wake service removed from Arch; sound profile version 8 installed; USB-C analogue audio checked

- Störm, 17:05: the ucm8 commit is pushed (`bb013ae..84dc940`).
- Arch (Störm): the headphone wake service's two files were copied to `/home/alarm/Dev/copies/` and removed; systemctl answers that the unit could not be found. On K13's image (a fallback kernel) a headphone plug no longer wakes the sound bus until they are put back.
- Arch (Störm): sound profile version 8 installed. Check with the headset in: all 13 controls present, both jack switches on, alsaucm lists six devices including Headset; PipeWire offers no recording source on capture device 2. Cause being looked into.
- Batches (Störm): the vdd-px device tree line to Batch IV (next kernel); buck supply switching, the amplifier at unplug, extension cables and a second look at the gain and reset points in Batch VI.
- Checked (Claude; Sony's kernel-copyleft-dts and audio kernel 0a96566): Sony's tree for this phone switches USB-C analogue audio off. Correction to the entry of 00:45: of the three hooks only the surge reset depends on it. The leakage-resistance hook depends on the codec's USB-C switch chip being named in the sound node, as it is in Sony's tree, so it runs on Sony's phone if Sony's kernel builds that driver (not confirmed): a 1 MOhm pull-up in the codec is off at start-up and with nothing plugged, on while a plug is in; mainline leaves it on. Effect not established. Surge protection: the same on both sides.
- Documents (Claude): System Config (two Arch rows); Tasks (five lines, two Done rows); Image (one Batch note); Overview (one decision line).

### 2026-11-24, about 18:45: sound profile version 9 (the headset microphone without its one-channel setting); USB-C analogue audio checked in Sony's kernel tree

- Störm, 18:11: the status commit is pushed (`84dc940..0422e14`). The Roadmap's amplifier item now says "at unplug"; the codec's 1 MOhm pull-up is added to Batch VI; the wake service's files stay removed (on K13's image, a fallback kernel, a headphone plug then does not wake the sound bus).
- Reading on Arch (Störm) with version 8 installed: PipeWire offers only the profiles "Off" and "Pro Audio" for the sound card, and "Off" is active. So no speaker, headphone or microphone path was offered while version 8 was in place.
- Cause, from the code (Claude): PipeWire builds one card profile per largest set of devices that can run together, and marks a profile unsupported when any of its devices' streams fails to open during the probe (PipeWire 1.6.0, `spa/plugins/alsa/acp/alsa-ucm.c`, `ucm_probe_profile_set`). Version 8's Headset device asked for exactly one capture channel (`CaptureChannels 1`), but the mainline driver's capture streams take 2 to 4 channels (Linux 7.3.5, `sound/soc/qcom/qdsp6/q6apm-dai.c`, `channels_min = 2`). The Headset device is in every profile, so every profile failed. To be confirmed by a direct test with `arecord` on capture device 2, one channel against two.
- Version 9 is version 8 without that line, as in the upstream SM8750 MTP and X1E80100 profiles, which leave the count to PipeWire (two channels). Parse-checked with alsaucm 1.2.9 and a stand-in card number. Not yet installed.
- `scripts/pdx245-headset-mic.sh` version 2: records two channels and reports each separately; the check also lists PipeWire's profiles for the card.
- Checked (Claude) in Sony's open-device kernel tree (sonyxperiadev/kernel, branch aosp/K.P.4.0.r1, commit 59bc62d of 13 November 2026): `somc-asahi-audio-common.dtsi` line 115 sets USB-C analogue audio off, as in Sony's kernel-copyleft-dts; `aosp_asahi_defconfig` line 739 builds the codec's USB-C switch driver into the kernel (`CONFIG_QCOM_WCD_USBSS_I2C=y`; Qualcomm's `pineapple_perf.config` line 174 builds it as a module). So the 1 MOhm pull-up hook runs in Sony's open-device kernel. Sony's shipped firmware is to be checked next.
- A kernel warning (a "Modules linked in" line) was seen in the filtered kernel log at 2794 s after that day's start; to be read in full.
- Documents (Claude): Overview (three standing rules); Image (rundown point 7 rewritten in full; one source); Tasks (lines updated and added); System Config (version 8 row: the reading and the cause; wake row: Störm's acceptance).

### 2026-11-24, about 19:00: direct test of recording device 2; kernel warnings from the vibration driver

- Störm, 18:42: direct test on Arch with version 8 installed and the card off in PipeWire. Recording device 2 refuses one channel ("Channels count non available") and opens with two, which confirms why version 8 left PipeWire with no card profile. With two channels the read then stopped with an input/output error; the test had switched on only the link to the device, not the microphone path.
- Störm: the filtered kernel log of 24 November 2026 (3332 lines). It holds 36 "scheduling while atomic" reports from feedbackd between 175 s and 2794 s after start, and one RCU warning at 349 s. Cause (Claude): the CS40L2x vibration driver as Sony publishes it (patch "Input: add Sony's CS40L2x haptics driver") takes a mutex in its force-feedback playback function, which the kernel's input layer calls with a spinlock held and interrupts off. Proposed fix: playback stops taking the mutex and only queues the work; after the vibration rundown, for the next kernel.
- Documents (Claude): Tasks (two lines updated).

### 2026-11-24, about 19:30: version 9 installed; headset microphone records silence; vibration fault explained

- Störm, 19:08: the version 9 commit is pushed (`0422e14..2f25d7f`). Version 9 installed on Arch: PipeWire offers three HiFi profiles (Headphones, Headset and Speaker with Mic1, Mic2 or Mic3) besides Off and Pro Audio, and the source `alsa_input.platform-sound.HiFi__Headset__source`. Speakers (stereo), headphones and the built-in microphones work.
- Recording test from the Headset source (19:02): a short burst in the first half second on channel 1, then exact zeros on both channels. Under investigation.
- Kernel line from the earlier hand test: "qcom-soundwire 6ad0000.soundwire: qcom_swrm_irq_handler: SWR bus clsh detected" (the RX SoundWire bus); first seen that day.
- Vibration fault (Claude): our device tree node for the CS40L25A matches Sony's property for property. Sony builds the CS40L2x driver with its LED-class interface (`/sys/class/leds/vibrator`), not with the input force-feedback part where the fault is. Mainline's cs40l50-vibra takes no lock in playback and only queues the work: the model for the fix. Störm: no freezes or hangs from vibration are acceptable. Proposed: stop the driver loading until the fixed kernel.
- Documents (Claude): System Config (version 9 row); Tasks (two lines).

### 2026-11-24, about 20:30: vibration driver kept from loading; headset microphone still silent

- Störm, 20:00: the push of 510349c failed with "Internal Server Error" at GitHub; it goes with this push.
- Arch (Störm): `/etc/modprobe.d/pdx245-no-vibration.conf` keeps the vibration driver (cs40l2x_haptics) from loading until a kernel with the fixed driver; after a restart lsmod lists none. Copy: `configs/arch/pdx245-no-vibration.conf`.
- Hand recording (Störm) with the Headset device switched on by alsaucm, 4 s on two channels, tapping the headset's microphone throughout: no read error (768,044 bytes), but channel 1 shows the same short burst in the first half second as the 19:02 test (-19.3 dB peak, -34.0 dB average) and then exact zeros; channel 2 is zeros throughout. The identical burst points to a fixed start-up pattern of the digital filter, not sound. Kernel and PipeWire logs show no sound errors.
- Sony's firmware package (Störm): `vendor_dlkm_a.img` is an ext4 image; no dtbo or vendor_boot image under pkg or BackupFirmware within four levels.
- Documents (Claude): Image (vibration driver fault, in full); Hardware (Vibration row: status, notes, progress); System Config (the modprobe file); Tasks (two lines).

### 2026-11-24, about 21:00: headset microphone traced to the recording bus; vdd-px correction; Sony's shipped modules

- Sweep (Störm, 20:39): with the Headset device switched on and a second decimator holding input 1, all twelve TX macro bus inputs (SWR_MIC0 to SWR_MIC11) read exact zeros on both channels while the headset's microphone was tapped.
- Power states during a recording (Störm, read with pdx245-mic-power.sh): AMIC2, MIC BIAS2, ADC2 (with its mixer, mux, output and request parts), TX SWR_INPUT1, both decimator muxes, both SMIC muxes, TX_SWR_CLK, TX_MCLK, the TX_AIF1 capture parts and the DSP graph of MultiMedia3 are on. So the path is powered and no samples arrive over the codec's TX SoundWire bus. Next: a rundown of Sony's TX bus port set-up for the headset microphone against mainline's.
- Correction (Claude): Sony's tree for this phone gives the codec's vdd-px supply from L15B at 1.8 V, not L3C at 1.2 V: the reference-phone file (pineapple-audio-qrd.dtsi, lines 35 to 38), included after Qualcomm's base file, replaces L3C. Our device tree already powers L15B for the codec's buck, rxtx and io supplies, so the "vdd-px … dummy regulator" line is cosmetic.
- Sony's shipped vendor modules (vendor_dlkm_a.img in ~/xperia/pkg, ext4; read with debugfs, Störm) include wcd_usbss_i2c.ko, cirrus_cs40l2x.ko and cirrus_cs40l2x_codec.ko.
- Documents (Claude): Tasks (two lines).

### 2026-11-25, about 02:00: Batch moves; vdd-px correction; Sony's shipped modules read

- Störm, 01:48: push `82d0b41..d0540b3` done. Roadmap: "vibration driver fix" added to Batch IV; "Remove legacy headset service and script" struck as done; the sensors and vibration rundowns and Headsets (mic) moved to Batch VI.
- Sony's shipped vendor modules (read only with debugfs from `~/xperia/pkg/super-parts/vendor_dlkm_a.img`, Störm): modules.load lists wcd_usbss_i2c.ko (line 57) and cirrus_cs40l2x.ko with cirrus_cs40l2x_codec.ko; cirrus_cs40l2x.ko calls led_classdev_register_ext and has no input_ff_create. So the shipped phone loads the codec's USB-C switch driver (the 1 MOhm pull-up hook runs there), and Sony's vibration driver uses the LED-class interface, not force feedback.
- The EE UK firmware download (69.2.A.4.110) holds FILE_21016056, FILE_21029300 and FILE_21037148; the shipped device tree is inside them, not unpacked.
- Correction (Claude, agreed by Störm): on this phone Sony's vdd-px comes from L15B at 1.8 V, not L3C at 1.2 V; our device tree already powers L15B, so the "vdd-px … dummy regulator" line is cosmetic.
- Documents (Claude): System Config (the full headset microphone notes, linked to its Tasks line); Image (rundown points 7 and 8, the vibration section); Tasks (six lines); Overview (one decision line corrected, one added).

### 2026-11-25, about 02:15: Sony's shipped modules written into Hardware and System Config; USB-C switch chip

- Hardware: the Vibration, Headphone wired and USB data speed rows now record Sony's shipped modules (vendor_dlkm_a.img, read only with debugfs by Störm): cirrus_cs40l2x.ko and cirrus_cs40l2x_codec.ko load at start and use the LED-class interface; wcd_usbss_i2c.ko loads at start, so Sony switches the codec's 1 MOhm pull-up.
- Found while checking (Claude): the codec chip's USB-C switch part (WCD9395 USB-SS) is named by Sony's USB node (qcom,wcd_usbss) and DisplayPort node (qcom,dp-aux-switch), and mainline's sm8650-qrd.dts describes it as typec-mux@e (orientation switch, SBU mux); our device tree does not describe it. Tasks line added: test SuperSpeed both ways round and video out over USB-C (suggested Batch V).
- The shipped device tree check stays for later (Störm); suggested Batch VI.
- Documents (Claude): Hardware (three rows), System Config (one row), Tasks (two lines).

### 2026-11-25, about 21:45: L2G rundown against Sony

- Rundown written (Claude; Image doc, Rundowns against Sony, L2G). Sony: L2G (PMIC g LDO2) at 1.7 V, high-power mode at start and by load (600 mA on, 100 µA off, switch-over 30 mA), the panel's vddr, switched on third after vddio and vci with 20 ms waits; continuous splash, so no power cycle at the hand-over. Ours (K14d): L2G at 1.704 V, unused, so it stays as the bootloader leaves it.
- K14b's reset (1.704 V, high-power mode at start, given to the panel): Linux sent mode, voltage, enable and disable; the disable came from patch 0001-09's power cycle at the panel's probe, while the bootloader's picture was on. Likeliest suspect, not proven.
- A hand test with regulator-virtual-consumer can show only whether "1.704 V and on" is safe. Waiting for Störm: hand test now (the test driver built from the K14d build folder) or test in the next kernel (without 0001-09, vddr given to the panel with Sony's values).
- Documents (Claude): Image (the rundown), Hardware (Screen row, one line), Tasks (L2G line).

### 2026-11-25, about 22:00: L2G moved to Batch IV; rundown for dropping Nura

- Störm: the L2G test moves to Batch IV, with the next kernel.
- Rundown for dropping Nura written (Claude; Image doc, Rundowns against Sony, Dropping Nura). Today boot_a holds boot-k14d.img (our kernel with the device tree, postmarketOS's initramfs with ten modules, a boot line naming Nura's two partition UUIDs, which the Arch card shares). Boot images are written on Nura after a pmbootstrap sideload and copied to the laptop. Nura is the proven slot marker after a flash; Arch's pdx245-qbootctl.service has not yet had to write.
- Needed: proof of Arch's slot marking after a flash, with Nura at hand; a laptop route for boot images (pmbootstrap's own copy of the phone's system, the current initramfs reused, or Arch's mkinitcpio); the "Nura starts first" rule replaced; the Manual and Central Guide for Arch only; a decision on the Nura card.
- Documents (Claude): Image (the rundown), Tasks (two lines).

### 2026-11-25, about 22:15: decisions on dropping Nura

- Störm: the proof of Arch's slot marking is done now, by flashing the same boot-k14d.img again and starting Arch first, with Nura's card at hand (the one agreed exception to "Nura starts first"). Boot images for the Batch IV kernel are made by pmbootstrap on the laptop in its own copy of the phone's system, with no card; Arch's mkinitcpio comes later as its own task. Nura's card is kept as a rescue card. The Manual and the Central Guide are rewritten for Arch only after the proof.
- Documents (Claude): Overview (one decision line), Tasks (one line).

### 2026-11-28, about 11:15: Arch proven as the slot marker after a flash

- Störm: boot-k14d.img (SHA-256 2bb77dd7…7c716a, checked) flashed again to boot_a; Arch started first, with Nura's card at hand. Before: slot _a successful (qbootctl and fastboot), retry count 6. After Arch's start: pdx245-qbootctl.service logged "SLOT _a: Marked boot successful" with no "already marked" line, so the flash had cleared the mark and Arch wrote it; fastboot then read slot-successful:a yes, retry count 6 (one retry used at that start, before the mark). Same kernel (uname -v: Sat Nov 21 11:08:35 UTC 2026).
- Overview rule replaced: after every flash, Arch starts first, and the slot mark is read before anything else; Nura's card is the rescue card.
- Next: the Manual and the Central Guide for Arch only.
- Documents (Claude): Overview (rule), System Config (two entries), Image (result), Tasks (line and Done row).

## 2026-11-28: Post-flash readings recorded; Manual made Arch-first with a Nura rescue section; SmechMobile step added

- Verified: straight after boot-k14d.img was flashed again, fastboot read slot-successful:a no, slot-retry-count:a 7, slot-unbootable:a no (Störm, laptop).
- Changed (docs, agreed by Störm 28 Nov 2026): Manual "A new kernel" Steps D to F written for Arch first; Nura-only recipes moved unchanged into a new last section "Nura (rescue card)" with when-to-use, start and return steps. Central Guide: Section AJ table row and item 8 for SmechMobile Coalition's smaports; dated note at the top of Section AA. Tasks: SmechMobile line; Move-to-Arch line updated. Overview: Decisions entry.
- Source: smaports README, read 28 Nov 2026, https://github.com/SmechMobile-Coalition/smaports (CONTRIBUTING.md and org-policy not yet read).
- Next: Central Guide Sections E, I, R and AB to AK for Arch.
- Authors: Störm (decisions, readings), assisted by Claude.
- Decided later the same day (Störm): Assisted-by: lines replace Co-Authored-By everywhere in our own repo, from this commit on ("Assisted-by: Claude Opus 5.5 (claude.ai)"); the patch files' co-author lines and the kernel tree's commits follow (Tasks). Also added: licence table in Central Guide Section AJ; Tasks lines for the Batch IV boot image and fallback, and for the Assisted-by switch; Overview decision; Image doc note.

## 2026-11-28: Sign-off on commits from now; patch-header rewrite to be prepared

- Decided (Störm): commits carry Störm's sign-off (git commit -s) from now on, as smaports requires; the patch headers' Co-Authored-By lines are to be rewritten to Assisted-by (preparation agreed).
- Changed (docs): Tasks, Assisted-by line; Overview, Decisions entry.
- Authors: Störm (decisions), assisted by Claude.

## 2026-11-28: Our kernel patches' co-author lines switched to Assisted-by; mkinitcpio before K15

- Changed: in our 49 kernel patches (patches/linux-7.3.5, 0001-09 onward, author spoorun), the "Co-Authored-By: Claude ..." lines became "Assisted-by:" lines: 29 "Claude (model not recorded)", 7 "Claude Fable 5.2 (claude.ai)", 13 "Claude Opus 5.5 (claude.ai)". Only those header lines changed (checked with git diff -U0).
- Kept as found: imported patches keep their authors' trailers. iio-sensor-proxy patch 0005, imported from yzddmr6's onepluspad-2pro-mainline project, keeps its own "Assisted-by: LLM" and "Co-Authored-By: Claude Fable 5.1" lines. Igor Belwon's patches and the other imports (hexagonrpcd 0001 to 0007, iio-sensor-proxy 0001 to 0004) carry no such lines.
- Decided (Störm): Arch's own start-up files (mkinitcpio and mkbootimg) come in Batch III with the K14d kernel unchanged, before K15, replacing the plan of 25 November to build K15's image with pmbootstrap on the laptop; a rundown comes first. Störm asked SmechMobile whether an Arch port is accepted: https://github.com/SmechMobile-Coalition/org-policy/issues/1
- Open: the laptop's kernel tree commits still carry 14 Co-Authored-By lines; the K15 tree is to be made from the new series. Credit checks for kernel patch 0001-10 and iio-sensor-proxy patches 0005 and 0006 (Tasks).
- Authors: Störm (decisions, commands), assisted by Claude.

## 2026-11-28: Credit fixed for kernel patch 0001-10 and the iio-sensor-proxy patches

- Changed: kernel patch 0001-10 ("PCI: qcom: Honor IOMMU provider's #iommu-cells in qcom_pcie_config_sid_1_9_0()") now names its author, Manivannan Sadhasivam (mainline commit 5121d76cb9dde74662962cd5678a64abeaf3b3e4), with the mainline trailers (Fixes, Reported-by, Signed-off-by, two Tested-by, Link) and our backport note; it named spoorun before. Checked: git mailinfo reads the new author, and everything from the --- line down is unchanged.
- Changed: packages/arch/iio-sensor-proxy-pdx245/PKGBUILD records the provenance of patches 0001 to 0006: yzddmr6's onepluspad-2pro-mainline, commit 7b862f9; 0001 to 0004 first from his xiaomipad-6pro-mainline, commit e08c148; 0005 and 0006 that project's own work. The patch files stay exactly as found.
- Open: the laptop's kernel tree commit for 0001-10 still names spoorun; the K15 tree is to be made from the series.
- Sources: https://github.com/torvalds/linux/commit/5121d76cb9dd and https://ratatoskr.run/linux-pci/2026/09/17525884/t (read 28 Nov 2026); onepluspad-2pro-mainline's packaging/sensors/sources.json and NOTICE.
- Authors: Störm (decisions, commands), assisted by Claude.

## 2026-11-28: Credit fixed for kernel patch 0001-10 and the iio-sensor-proxy patches

- Changed: kernel patch 0001-10 ("PCI: qcom: Honor IOMMU provider's #iommu-cells in qcom_pcie_config_sid_1_9_0()") now names its author, Manivannan Sadhasivam (mainline commit 5121d76cb9dde74662962cd5678a64abeaf3b3e4), with the mainline trailers (Fixes, Reported-by, Signed-off-by, two Tested-by, Link) and our backport note; it named spoorun before. Checked: git mailinfo reads the new author, and everything from the --- line down is unchanged.
- Changed: packages/arch/iio-sensor-proxy-pdx245/PKGBUILD records the provenance of patches 0001 to 0006: yzddmr6's onepluspad-2pro-mainline, commit 7b862f9; 0001 to 0004 first from his xiaomipad-6pro-mainline, commit e08c148; 0005 and 0006 that project's own work. The patch files stay exactly as found.
- Open: the laptop's kernel tree commit for 0001-10 still names spoorun; the K15 tree is to be made from the series.
- Sources: https://github.com/torvalds/linux/commit/5121d76cb9dd and https://ratatoskr.run/linux-pci/2026/09/17525884/t (read 28 Nov 2026); onepluspad-2pro-mainline's packaging/sensors/sources.json and NOTICE.
- Authors: Störm (decisions, commands), assisted by Claude.

## 2026-11-28: Rundown for Arch's own start-up files (Drop Nura Part II) completed

- Verified (Störm, readings): boot-k14d.img is header v0, page 4096, kernel 0x8000, ramdisk 0x01000000, tags 0x100; the bootloader adds rootwait, ro and init=/init among its own words; Nura's start-up files are merged (init jumps to init_2nd.sh) and make the USB gadget g1 (0x18d1:0xd001, Sony, Sony Xperia 1 VI, ncm.usb0) that Arch's SSH depends on; arch_boot holds only lost+found; Arch's fstab mounts / with defaults; the firmware search path set by Nura's files points to no folder on Arch; mkinitcpio 42.2-1 and android-tools 37.0.0.p1-1 are in Arch's repositories; systemd 262.2.
- Confirmed from sources fetched by Störm (ArchWiki mkinitcpio; systemd main.c and systemctl-switch-root.c, main branch): the systemd-based initramfs is Arch's default; systemd takes init= from the boot line and falls back to /sbin/init when that init is missing; the systemd hook locks root in the initramfs (SYSTEMD_SULOGIN_FORCE=1 opens the emergency shell).
- Found: Nura's start-up files open a rescue shell (screen, USB serial, telnet 172.16.42.1:23) on failure or Volume Down; mkinitcpio's systemd start-up files have none by default; meanwhile rescue is by fastboot with boot-k14d.img. USB host mode still does not work (14 November 2026), so no USB keyboard. mkinitcpio's pacman hook also fires on firmware, systemd and udev changes.
- Decided (Störm): mkinitcpio's systemd hook set; an Arch service makes the USB gadget, serial string pdx245; a link /init to /usr/lib/systemd/systemd on Arch's root.
- Open: device package or hand-placed files; boot-deploy or own packing script; rescue in the start-up stage (mkinitcpio-systemd-tool) to weigh later.
- Authors: Störm (decisions, readings, fetched sources), assisted by Claude.

## 2026-11-28: Arch boot images: device package and boot-deploy chosen; rescue and encryption tasks

- Decided (Störm, 16:00): our own Arch device package (PKGBUILD) for the boot-image files; packing by boot-deploy after a short rundown; Kupfer's pieces where usable; rescue for now by fastboot with boot-k14d.img; SSH in the start-up stage to weigh later; encrypting the card needed soon.
- Found: USB host mode works since 18 November 2026 (Nura, K13; thumb drive), but the port's role is switched by the ADSP, which starts only from the root system. boot-deploy can write the boot partition itself (deviceinfo_flash_kernel_on_update), which our rules forbid. Kupfer has no boot-deploy; it has its own boot-android-bootimg-updater.
- Sources: boot-deploy README and functions (GitHub mirror, read in part); Kupfer package list (27 September 2026) and GitLab pages fetched by Störm; mkinitcpio-systemd-tool (Arch extra 40-1); mkinitcpio's pacman hook (master).
- Next: rundown of packing (boot-deploy against Kupfer's updater) and the device package; then step i inside it.
- Authors: Störm (decisions, fetched pages), assisted by Claude.

## 2026-11-28: Rundown: packing the boot image on Arch with boot-deploy

- Read: boot-deploy 0.25.0 (laptop copy of Nura's system, identical to pmbootstrap's cached package), its APKBUILD and os-customization; three deviceinfo copies; generate-kernel-cmdline; Kupfer's pkgbuilds (dev) and porting page (fetched by Störm).
- Found: boot-deploy made boot-k14d.img (same header values; boot line = deviceinfo line + pmos_ words from fstab); it writes boot_a itself only when deviceinfo_flash_kernel_on_update is "true" (unset); the pmaports deviceinfo copy lacks the boot line the installed copy has; boot-deploy's files say GPL-3.0-or-later, its package metadata GPL-2.0-or-later; Kupfer's update-bootimg writes the boot partition from Linux and Kupfer's base rewrites mkinitcpio.conf and deletes Arch's mkinitcpio hook, so neither is used.
- Decided (Störm, 16:26): package name device-sm8650-sony-pdx245 (Kupfer's pattern).
- Proposed: boot-deploy 0.25.0 in our PKGBUILD, run from a mkinitcpio post hook with a flash guard; device package with deviceinfo, guard, mkinitcpio drop-in, post hook, gadget service, /init link.
- Next: four readings, then the steps.
- Authors: Störm (decisions, fetched files), assisted by Claude.

## 2026-11-30: Arch full upgrade; gestures and task switcher lost (S82)
- Verified: sudo pacman -Syu, 93 packages; Qt 6.12.0 to 6.12.1; kwin rebuilt (6.8.3-3); plasma-mobile not in it (stays 6.8.3-1); two tpm2-tss .pacnew files left unmerged; restarted 14:21.
- Found: after the restart, gestures do nothing and the task switcher does not open; button navigation works (Störm). geoclue active again; its timeouts at 11:26 and 11:39 were from the morning's starts, before the upgrade.
- Decided: none.
- Sources: Plasma Mobile, "Plasma 6 and Beyond!" (1 March 2024) and dev log (18 June 2025): the task switcher and gestures are a KWin effect shipped in plasma-mobile.
- Next: readings of what pacman changed, the KWin journal, plasma-mobile's KWin plugins, KWin's loaded effects and kwinrc (S82).
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: S82 narrowed; S83 closed; S84 raised
- Verified: KWin reads ~/.config/plasma-mobile/kwinrc (mobiletaskswitcherEnabled=true) and tries to load the task-switcher effect; the load fails with "main.qml:16:15: Type TaskSwitcher unavailable" (14:44:08, and again at 14:48:44 after loadEffect over D-Bus, which answered false).
- Found: the earlier "never asked to load" was wrong; tail -n 25 had cut the failure line off. "feedbackd vibration failed" is expected: the vibration driver has been blacklisted since 24 November (pdx245-no-vibration.conf).
- Found: the Claude app (claude-desktop-extra 6.28899.6-4) works again (Störm, 14:51); cause unknown; S83 closed unless it recurs.
- Raised: apps slow to open (S84); on hold at Störm's request.
- Sources: KWin 6.8.3 (src/effect/effectloader.cpp) and Plasma Mobile 6.8.3 (kwin/mobiletaskswitcher, envmanager/config.h, bin/startplasmamobile.in).
- Next: read why TaskSwitcher.qml cannot be created, and KWin's QML cache state (S82).
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: S82 cause found (Qt 6.12.1 change)
- Verified: TaskList.qml:129:33 "Type annotations on default parameters are not supported" stops the task-switcher effect (main.qml:16 → TaskSwitcher.qml:792 → TaskList.qml:129); gestures are part of the same effect.
- Found: Qt 6.12.1 commit fe1c92c5 (QTBUG-108362) sends a parameter that another parameter's default reads through the default-parameter step, which refuses type annotations; value: int is read in taskEasing's default. Only such function in Plasma Mobile 6.8.3; unchanged on Plasma/6.8; master has the same pattern in logic/TaskDrawerOffset.qml:92. Qt's 6.12 and dev branches unchanged on 30 November.
- Found: "Atomic commit failed: EBUSY" means a dropped frame (S84; not examined further).
- Decided: Shell Vibrations switched off (Störm). Fix for S82 to be chosen by Störm.
- Added: scripts/qml-tdz-scan.py (read-only scan for the pattern).
- Sources: qtdeclarative v6.12.0, v6.12.1, 6.12 and dev; plasma-mobile Plasma/6.8 and master; KWin src/backends/drm/drm_commit_thread.cpp; https://docs.kernel.org/gpu/drm-kms.html
- Next: the QML check on the phone; scan the phone's QML; Störm chooses the fix; reports to KDE and Qt.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: S82 fixed locally
- Verified: installed TaskList.qml matches plasma-mobile 6.8.3 (SHA-256 d64c29d4…45b5); user copy in /home/alarm/.local/share/kwin/effects/mobiletaskswitcher with ": int" removed from line 129 (SHA-256 a94fdb82…bbd2; scan finds nothing); loadEffect over D-Bus answered true and the task switcher works (Störm, 15:17).
- Decided: option (a), a user copy of the effect; the package stays untouched (Störm).
- Added: configs/arch/mobiletaskswitcher-qt6121.patch (e18a88a).
- Next: confirm it loads by itself at the next start, and the gestures; reports to KDE and Qt (Störm); remove the copy once Qt or Plasma Mobile is fixed.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: S82 gestures confirmed; reports listed; S85 raised
- Verified: gestures work again with the user copy of the task-switcher effect (Störm, 15:31).
- Added: Tasks, "To file with third parties": KDE (Plasma Mobile task switcher with Qt 6.12.1) and Qt (QML default-parameter regression in 6.12.1).
- Found: Spotifast 0.17.3's sign-in panel is wider than the screen (S85); most likely drawn inside its own window (egui), so not the dialog-window case of S66; to try sideways.
- Next: Störm reports only if the switcher stops working after a restart; Spotifast report if Störm wants one.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step i revised; Spotifast report listed
- Added: packages/arch/device-sm8650-sony-pdx245/ (PKGBUILD, pdx245-usb-gadget, pdx245-usb-gadget.service), package 0.1: gadget named pdx245 (Störm, 30 November); nothing done when a gadget is bound already; "down" removes only pdx245. Replaces the morning's 0.1 files, never built.
- Verified: checksums of the three files on the laptop; makepkg on Arch finished (16:07); the script's skip, bind-only and usage paths in a mock-up; the make path waits for step vii.
- Added: Tasks, "To file with third parties": Spotifast's sign-in panel wider than the screen upright (S85); it fits sideways (Störm).
- Next: install and enable on Arch; the service should report g1 bound and do nothing.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step i done
- Verified: device-sm8650-sony-pdx245 0.1-1 built with makepkg (package file .pkg.tar.xz on Arch Linux ARM), installed with pacman -U, service enabled; at 16:11:27 it logged "gadget g1 is bound already; nothing done"; SSH stayed up; systemd-analyze verify silent.
- Found: mkinitcpio's install hook builds only for kernels with /usr/lib/modules/*/pkgbase and presets in /etc/mkinitcpio.d (mkinitcpio libalpm/scripts/mkinitcpio, upstream d613b21, 21 November 2026).
- Next: step ii, install mkinitcpio and bc, read the shipped settings.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step ii done
- Verified: no /usr/lib/modules/*/pkgbase or vmlinuz and no presets, so mkinitcpio's install hook built nothing; mkinitcpio 42.2-1 and bc 1.08.2-1 installed (pacman -S --needed).
- Found: shipped HOOKS=(base systemd autodetect microcode modconf kms keyboard sd-vconsole block filesystems fsck); MODULES, BINARIES and FILES empty; no COMPRESSION line; /etc/mkinitcpio.conf.d and /etc/mkinitcpio.d empty. Module folders 7.3.4-sm8650, 7.3.4-sm8650.k12 and 7.3.5-sm8650; the preset must name 7.3.5-sm8650.
- Next: Störm chooses boot-deploy's distro_prefix (proposed: arch, matching arch_boot and arch_root); then the step iii rundown (device package 0.2) in the Image doc.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step iii rundown
- Decided: boot-deploy's distro_prefix is arch (Störm, 16:20).
- Added: step iii rundown in the Image doc (device package 0.2 and boot-deploy package; hook line hook by hook).
- Found: "rw rootwait" are not needed on the boot line (the bootloader's later ro wins; it adds rootwait itself); a preset pinning /boot/vmlinuz-pdx245 (7.3.5-sm8650) is needed; installing 0.2 starts a build by itself, so step iv comes first; microcode is dropped from the hook line (Intel and AMD only).
- Sources: mkinitcpio commit d613b21 (mkinitcpio script, libalpm hook and script, install/ hooks).
- Next: four readings (boot-deploy's options; a test build in /tmp; /init, vconsole.conf, /boot, free space; boot_a's size); then Störm's go on the rundown.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: step iii readings, first round
- Verified: test build with the shipped settings ran every hook; microcode skips itself on aarch64; kms warns harmlessly (no privacy-screen module); no firmware warnings; /init absent; /etc/vconsole.conf present; /boot a plain folder; root 165 GB free; boot_a 96 MiB (boot-k14d.img's parts 30.6 MB).
- Found: the test image is gzip, not zstd: mkinitcpio 42's own default is zstd from Linux 5.9, so Arch Linux ARM's package appears to change it; the drop-in will set COMPRESSION="zstd". boot-deploy's options live in boot-deploy-functions.sh (boot-deploy SHA-256 5457efb1…59e59).
- Next: boot-deploy's option lines and os-customization; Arch Linux ARM's compression default; the test image's summary with sudo.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: step iii readings, second round
- Verified: boot-deploy reads -k, -i, -d, -o and -c (boot-deploy-functions.sh lines 92 to 105); Nura's os-customization is distro_name, distro_prefix and crypttab_entry; Arch Linux ARM's mkinitcpio falls back to gzip (lines 420 and 429), upstream to zstd.
- Verified: test start-up image 15,267,126 bytes (gzip), 47.01 MiB unpacked, eight modules (none needing firmware), 17 programs including sulogin; Nura's are 14,347,240 bytes.
- Next: boot-deploy's usage, -k and main steps; Störm's choice of compression; Störm's go on the step iii rundown.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: step iii, compression decided; boot-deploy usage read
- Decided: the start-up files keep Arch Linux ARM's gzip; no COMPRESSION line in the drop-in (Störm, 16:38).
- Verified: boot-deploy-functions.sh SHA-256 016eb727…fbb923; usage boot-deploy -i <file> -d <path> [-o <path>] [files...] (-k deprecated and ignored; -c local deviceinfo); main steps read (boot-deploy lines 26 to 67), ending with flash_updated_boot_parts and flash_updated_depthcharge_kernel.
- Next: Störm attaches both boot-deploy files to read get_kernel, the config and hooks, create_bootimg and both flash functions; then the step iii files after Störm's go.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: step iii addendum, boot-deploy read whole
- Found: boot-deploy's get_cmdline returns an empty boot line when /etc/crypttab holds only comments and /bin/sh keeps set -e inside $( ) (dash; bash as sh), because parse_crypttab_entry's grep fails; reproduced with bash --posix and dash; busybox (Nura) unaffected. Fix: "|| true" after the grep in parse_crypttab_entry and parse_fstab_entry (tested); the post hook re-reads every boot.img; report to postmarketOS (Tasks, To file).
- Found: get_kernel takes the kernel from the output folder, so the K14d kernel goes to /boot/pdx245/vmlinuz; flash_updated_boot_parts needs deviceinfo_flash_method, so our deviceinfo leaves it out (third lock); the depthcharge writer stays idle without generate_depthcharge_image.
- Sources: boot-deploy 0.25.0 (boot-deploy SHA-256 5457efb1…59e59; boot-deploy-functions.sh 016eb727…fbb923), read whole.
- Next: the full deviceinfo file; /etc/crypttab, /bin/sh and systemd-boot's folder on Arch; Störm's go on the rundown with the addendum.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step iii files
- Decided: Störm's go on the step iii rundown with its addendum (16:46).
- Added: packages/arch/boot-deploy/ (boot-deploy 0.25.0-1: the two program files that made boot-k14d.img, os-customization for Arch, patch 0001 keeping the boot line when crypttab holds only comments); packages/arch/device-sm8650-sony-pdx245/ 0.2 (deviceinfo with the boot line and no flash method, /etc/deviceinfo flash guard, mkinitcpio drop-in and preset, post hook pdx245-boot-deploy, /init link).
- Found: the laptop's Nura deviceinfo has no boot line (correcting the packing rundown); /etc/crypttab exists on Arch; /bin/sh is bash; systemd-boot's EFI files are present. Correction: under bash, boot.img keeps its line even without the patch (create_bootimg's "|| exit 1"); the empty line shows in the systemd-boot loader entry, and in boot.img under dash.
- Verified: in a test folder with boot-deploy itself and AOSP mkbootimg 34.0.4: image read back right (agreeing with unpack_bootimg); refusals for flash "true", missing guard, flash method set, two device trees, empty line under dash.
- Next: step iv (kernel and device tree, byte check), boot-deploy installed, 0.2 built; then step v.
- Authors: Störm, assisted by Claude Opus 5.5.

## 2026-11-30: Drop Nura Part II, step iv done, boot-deploy installed, device 0.2 built
- Verified: K14d's Image.gz from linux-sony-pdx245-7.3.5_p20261121155036-r0.apk (b2237d63…) followed by sm8650-sony-xperia-asahi-pdx245.dtb hashes to dc7e80c1…, boot-k14d.img's kernel part; the same on the phone at /boot/pdx245/vmlinuz and /boot/dtbs/qcom/; mkinitcpio reads 7.3.5-sm8650 from the file.
- Added: boot-deploy 0.25.0-1 built and installed on Arch from packages/arch/boot-deploy; device-sm8650-sony-pdx245 0.2 built, not yet installed; scripts/bootimg-v0-compare.py (compares two v0 boot images, reads only).
- Found: mkinitcpio's pacman hook runs mkinitcpio -P when a package adds a file under usr/lib/initcpio/ outside its hook map, so installing 0.2 builds every preset; the systemd hook writes a locked root line (root:*) to the start-up files' /etc/shadow; images are made with umask 077.
- Sources: mkinitcpio tag v42.2 (github.com/archlinux/mkinitcpio): libalpm/scripts/mkinitcpio, libalpm/hooks/90-mkinitcpio-install.hook, install/systemd lines 191-192, mkinitcpio lines 1219-1220; mkbootimg 1:34.0.4-1build3 (Ubuntu package of AOSP system/tools/mkbootimg), write_header().
- Next: step v (install 0.2), step vi (compare with boot-k14d.img), step vii (flash, Arch first, slot readings).
- Authors: Störm (steps run, readings); Claude Opus 5.5 (files, checks).

## 2026-11-30: Drop Nura Part II, steps v and vi done
- Verified: device-sm8650-sony-pdx245 0.2-1 installed on Arch; pacman's hook ran mkinitcpio -P, preset pdx245 only, one kms warning; the post hook packed and checked /boot/pdx245/boot.img (31,498,240 bytes, SHA-256 0f15c8da…). On the laptop as build/boot-k14d-arch.img (same SHA-256); scripts/bootimg-v0-compare.py against boot-k14d.img: header values and kernel part (dc7e80c1…) the same; ramdisk and boot line different, as planned.
- Found: c8ce15e had missed the 0.2 PKGBUILD (fixed in d29e929); mkbootimg writes the second address as 0 when there is no second part.
- Decided: Störm agreed the Image doc note on the start-up file's name (initramfs-pdx245.img).
- Sources: mkbootimg 1:34.0.4-1build3 (Ubuntu package of AOSP system/tools/mkbootimg), write_header() lines 199-202.
- Next: step vii rundown (Image doc) awaiting Störm; then the flash.
- Authors: Störm (steps run, readings); Claude Opus 5.5 (checks, rundown).

## 2026-11-30: Drop Nura Part II, step vii done: Arch starts with its own start-up files
- Verified: boot-k14d-arch.img (0f15c8da…) flashed to boot_a with fastboot (slot-successful:a yes then no, slot-retry-count:a 6 then 7, slot-unbootable:a no); Arch started first; pdx245-qbootctl marked slot _a; same kernel; systemd-analyze 757 ms kernel + 1.566 s initrd + 13.828 s userspace; root fsck in the start-up stage clean; no failed units.
- Found: with root= in the image's line, Qualcomm's bootloader adds neither androidboot.slot_suffix nor rootwait, ro, init=/init; qbootctl logs "Couldn't find cmdline arg: 'slot_suffix'" and falls back to the partition table; the start-up stage's clock reads Nov 10 (cause not read).
- Sources: Qualcomm QcomModulePkg, public copy github.com/David112x/edk2-android (commit dd8e1fd): BootLinux.c lines 1132-1134, UpdateCmdLine.c lines 469-499.
- Next: Störm's answers on the doc corrections and the follow-ups (slot_suffix, start-up clock).
- Authors: Störm (flash, readings); Claude Opus 5.5 (rundown, checks).

## 2026-11-30: Batch IV item 1, pattern unlock: decisions and stage 1
- Decided (Störm, 18:42): the pattern is the PIN (digits 1 to 9 handed to the lock screen as a typed PIN; PAM, pam_faillock and /etc/shadow untouched); a patch to Plasma Mobile's lock screen re-applied by a pacman hook; our own pad (GPL-2.0-or-later); at least 6 dots, trail shown, pattern pad first.
- Added: packages/arch/pdx245-lockscreen-pattern/PatternPad.qml (92edde3b…) and PatternPadTest.qml (62d4b0ff…); load-tested offscreen with Qt 6.12.0, no warnings; paths 1-3-9-7-4-5, 1-9-3-7, 1-2, 1-2-1-3-6-9-8 gave 123698745, 159637, too short, 123698.
- Sources: Plasma Mobile v6.8.3 shell/contents/lockscreen (Keypad.qml, PasswordBar.qml, LockScreenState.qml); kscreenlocker v6.8.3 greeter; vitovt/KDEPlasmaPatternLock 4633ff7 (read, not copied).
- Next: the test window on the phone; stage 2, the lock screen patch and the pacman hook; stage 3, Störm's password change.
- Authors: Störm (decisions); Claude Opus 5.5 (files, tests).

## 2026-11-30: Batch IV item 1, pattern unlock: stage 2 package, first lock screen test, pattern pad version 2
- Verified (Störm, 18:54 and 19:15): plasma-mobile 6.8.3-1, its lock screen files identical to KDE's v6.8.3; the patched test copy matched (Keypad.qml 9b5ae36a…); kscreenlocker_greet --testing with the copy works; two drawn patterns failed because pattern pad version 1 counted each dot once; the PIN pad then succeeded.
- Added (a3e66fb): packages/arch/pdx245-lockscreen-pattern 0.1: PKGBUILD, Keypad.qml.patch, the script pdx245-lockscreen-pattern (apply, revert, status; patches only the exact 6.8.3 file), a pacman hook after plasma-mobile installs and upgrades, the install file.
- Decided (Störm, 19:15): dots may repeat; a swipe across dots takes them all in.
- Changed: PatternPad.qml version 2 (b04a886e…): repeats allowed, the finger's path between touch readings followed, no digit twice in a row; package 0.2. Störm changed his account password to a PIN of 6 or more digits (the password is not recorded).
- Found: the log's layout warnings come from the stock Keypad.qml's lines 35 and 80 (lines 60 and 105 after the patch), not from the patch.
- Next: test version 2; install the package.
- Authors: Störm (tests, decisions); Claude Opus 5.5 (files, tests).

## 2026-11-30 19:40 - Batch IV item 1, pattern unlock (Störm; Claude)
- PatternPad version 2 passed the test window (Störm). Lock screen test with version 2 still to run.
- pdx245-lockscreen-pattern 0.2-1 built on the phone; not installed.
- Account locked by pam_faillock after a new PIN was not accepted; password set again as root by Störm; KDE Wallet password changed to match (neither recorded).
- New Workspace issue S86: KDE Wallet prompt when apps open, and its lost focus. Readings asked.

## 2026-11-30 20:35 - Plasma Login Manager trial, stages 1 and 2 (Störm; Claude)
- Stage 1: system matches the package list; plasma-login-manager 6.8.3-1 read from the cache: no install script, pam_kwallet5 in its PAM files, user plasmalogin (/var/lib/plasmalogin), nothing touching drives.
- Stage 2: package installed; configs/arch/10-pdx245-plasmalogin.conf as /etc/plasmalogin.conf.d/10-pdx245.conf (Plasma Mobile preselected, no autologin); plasma-mobile.service disabled, plasmalogin.service enabled.
- Later task: a pattern pad at the login screen (plasma-keyboard layout).

## 2026-11-30 20:51 - Plasma Login Manager trial, stage 3 (Störm; Claude)
- Works: the PIN is asked at start (S87). Wallet at login still to confirm (S86).
- New: S89 (six steps at the login screen), S90 (date wider than the screen); rundown in Workspace.

## 2026-11-30 22:12 - Login screen: patched Plasma Login Manager (Störm; Claude)
- S86 done: the wallet is opened by PAM at login.
- packages/arch/plasma-login-manager-pdx245 6.8.3-2: patches 0001-0003 meant for upstream (PasswordInput text/pin/pattern; HideLoginFormWhenIdle; settings page). Built on the phone; same files, text and built-in paths as Arch's 6.8.3-1. Not installed yet (Arch's PKGBUILD to check first).
- configs/arch/10-pdx245-plasmalogin.conf version 2: ShowClock=false, PasswordInput=pattern, HideLoginFormWhenIdle=false.

## 2026-11-30 22:46 - Login screen: plasma-login-manager-pdx245 pkgrel 3 (Störm; Claude)
- Layout A2 chosen: pad outside the capped form box, power buttons hidden while it shows, small Restart/Shut Down row under it; keyboard closed while a pad shows.
- Built from KDE's release tarball exactly as Arch builds plasma-login-manager 6.8.3-1, plus patches 0001 (version 2), 0002, 0003. pkgrel 2 not installed (layout overlapped on the phone).

## 2026-11-30 — Patched Plasma Login Manager installed (Arch)

- plasma-login-manager-pdx245 6.8.3-3 installed in place of Arch's plasma-login-manager 6.8.3-1 (built on the phone from packages/arch/plasma-login-manager-pdx245).
- Login with the pattern pad works, clock hidden (S89, S90); PIN asked at every start (S87); wallet opened by PAM at login, apps start without a prompt (S86).
- KWalletManager lists the wallet as closed but opens it without asking: kwalletd6 lists only wallets opened through it, and ksecretd was already unlocked by PAM (kwallet 6.32.0: kwalletd.cpp isOpen 451-459; secretserviceclient.cpp unlockCollection 458-488). Nothing to fix.
- Next: phone readings after login; S88 (keypad open on the lock screen, pdx245-lockscreen-pattern 0.3).

## 2026-11-30 — Readings after login; lock screen package 0.3 written (Arch)

- Phone readings after login: plasmalogin.service without warnings; one ksecretd started by PAM (--pam-login). The login screen showed twice after start (23:18:25, 23:19:53), so the session ended at least once; being checked.
- pdx245-lockscreen-pattern 0.3 (S88): LockScreen.qml patched so the keypad opens when the lock screen loads and again at each screen-off, instead of after a swipe up; the script handles Keypad.qml and LockScreen.qml separately, each only from its exact Plasma Mobile 6.8.3 file. Not yet built or installed.

## 2026-12-01 — Lock screen package 0.3 tested; session question (Arch)

- pdx245-lockscreen-pattern 0.3-1 built on the phone; test window from a copy: the pattern pad shows at once, swipe down and back works, the real pattern logs in. Install and wake tests next.
- logind: the session logged out once at 23:19:52 and the login screen returned; no crash dump from plasmashell or KWin. Whether that was a manual logout is being checked.
- New: S91, clock and notifications shown together with the PIN/pattern pad; readings first.

## 2026-12-01 — Modem and GNSS rundown, version 2 (Arch)

- Rewritten from Sony's Open Devices software (device-sony-common's modem services) and other ports (phonewave, Omamobile, Nura/10 VI).
- Decisions: partition guards (kernel and unit level), own PKGBUILDs, SIM-manager log counted only, persist copy only if needed, assisted GPS from the start, 81voltd ordering fix.
- Phase 0: modem offline (firmware not installed); kernel complete for the modem chain; backup holds modemst1, modemst2, fsg, fsc, persist and TA.

## 2026-12-01 01:54 - Batch IV modem/GNSS: IMS and location sources read
- Read in full: phonewave dmail ims.rs and location.rs; 81voltd 1.2.0 server, modem and connection sources.
- 81voltd and dmail serve the same QRTR service (770 = 0x302, v1). dmail adds the link-local session, UDP handshake, IMSA registration and voice/data-centric switching. Modem starts IMS only while voice-centric with VoLTE preferred (dmail, nx809j).
- persist /rfs/msm/mpss holds only server_check.txt (the modem's own TFTP test write): no persist copy needed.
- Own GNSS daemon agreed; it writes NMEA itself (dmail: the 12R engine makes none).
- qmicli 1.38 has no usage/voice-domain option; libqmi header checks pending.
- UK: 3G gone on all networks; Three has no 2G; calls without VoLTE need 2G.

## 2026-12-01 02:35 - Batch IV modem: networks, libqmi, phase 1 sources
- SIMs: Lebara (network to confirm from Lebara's own page); A&A SIP2SIM eSIM on EE (VoLTE best, 2G fallback).
- libqmi 1.38 has usage and voice-domain fields; ModemManager sets data-centric with mmcli --3gpp-set-eps-ue-mode-operation=csps-2.
- AUR lpac 2.3.0 is x86_64 only without the QRTR driver; lpac-git has it but is unpinned: own build file later.
- Phase 1 package sources sent: qrtr 29e36ae, rmtfs v1.3, tqftpserv eb4b9a0, sony-modem-qmi fa578ab with MLog count patch.
- Linux 7.3.5 does not start the modem by itself (auto_boot false); rmtfs -s choice open.

## 2026-12-01 03:05 - Batch IV modem: phase 1 built
- qrtr 1.2.r18.g29e36ae-1 built and installed; rmtfs 1.3-1, tqftpserv 1.3.r4.geb4b9a0-1, sony-modem-qmi 0.1-1 built, not installed; nothing started.
- Package sources added under packages/arch/ (qrtr, rmtfs, tqftpserv, sony-modem-qmi).
- Partition device numbers: TA 8:1, fsg 8:7, fsc 259:22, modemst1 259:23, modemst2 259:24 (block-blkext needed).
- Stock Android worked fully on both SIMs; Lebara on Vodafone; A&A SIP2SIM on EE.
- Decided: VoLTE and calls in the modem work, step by step; call audio sized by a check.

## 2026-12-01 03:20 - Batch IV modem: kernel checks, rmtfs -s
- Kernel side complete as modules: qcom_q6v5_pas (modem remoteproc0, offline), qrtr, qrtr-smd, qcom_pd_mapper, qcom_sysmon, ipa, rmnet.
- IPA loads after switch root (5.45 s vs 2.15 s): firmware needed on the card only, no boot-image change. Its probe fails for the missing ipa_fws.mbn, which keeps interconnect sync_state pending.
- rmtfs 1.3-2: runs with -s (Storm's choice 03:17); ProtectKernelTunables removed.

## 2026-12-01 03:35 - Batch IV modem: firmware names, phase 2 start
- Device tree asks for modem.mbn, modem_dtb.mbn and ipa_fws.mbn, as for adsp/cdsp: Sony's split pieces with each header copied as .mbn; no device-tree change, no pil-squasher.
- Modem ID qcom,sm8650-mpss-pas (found by rmtfs -s); rmtfs_mem built into the kernel.
- rmtfs 1.3-2 built on the phone.
- Interconnect sync_state pending at every boot while the IPA fails to start (power; Hardware doc, Suspend and resume row).

## 2026-12-01 03:45 - Batch IV modem: phase 2, firmware out of the backup
- Backup modem_a image: image/ with ipa_fws (mdt + b00-b04), modem (mdt + b00-b37), modem_dtb (mdt + b00-b02), folders kiwi, lanai, modem_oem, modem_pr, nvconfig; verinfo/.
- Sony mounts the modem partition read-only at /vendor/firmware_mnt (fstab.asahi line 23); tqftpserv maps those paths to the modem firmware folder.
- Work folder outside git: /home/storm/xperia/modem-fw-2026-12-01 (firmware never committed).

## 2026-12-01 03:55 - Batch IV modem: phase 2, firmware set chosen
- To the phone: modem, modem_dtb, ipa_fws (mdt + pieces + .mbn header copies) and modem_pr, modem_oem, nvconfig, lanai: 197 files, about 190 MB.
- Left out: kiwi (Wi-Fi uses public ath12k files), .jsn maps (kernel pd-mapper used), TrustZone/HDCP/other subsystems' files, fw_ipa_gsi elf, verinfo.
- Then: IPA module reload to load ipa_fws.

## 2026-12-01 03:55 - Batch IV modem: firmware on the card, IPA up
- 197 modem/IPA firmware files in /lib/firmware/qcom/sm8650/sony/asahi (root, 644/755); from the backup copy of modem_a.
- IPA module reloaded: "IPA driver setup completed successfully" (03:44:45); no kernel or boot-image change.

## 2026-12-01 04:00 - Batch IV modem: phase 2 helpers up
- modemst1, modemst2, fsc, fsg, persist, TA (all on sda) marked read-only with blockdev --setro until restart.
- rmtfs 1.3-2, tqftpserv, sony-modem-qmi installed, not enabled; ModemManager stopped for the test.
- sony-modem-qmi: 135 TA units, serving TA 0xe3, MiscTA 0xe4, MLog 0xe6; tqftpserv running.
- Interconnects: 1600000 and 24100000 synced after the IPA came up; 1700000 not yet.

## 2026-12-01 05:25 - Batch IV modem: phase 2 runs and three resets
- Run A, 03:54:44: rmtfs (-r -P -s) started the modem; up 14 min 35 s, no 120-second crash; services listed on QRTR node 0 (location service 16 missing); clean stop at about 04:09. A second start at 04:13:50 reset the phone at once; slot _a still marked successful.
- Run B, next boot: start at 880.22 s normal; the stop at 970.16 s (after 90 s) reset the phone between "received modem stopping event" and "received modem offline event".
- Run C, next boot, remoteproc debug messages on: start 05:00:07 (1764.7 s), up at 1768.3 s; the stop at 2731.1 s (after 16 min) reset the phone after sysmon's "shutdown request completed", so after the modem had accepted the shutdown; no error printed.
- Run length is not the cause (A clean after 14.5 min, C reset after 16 min). Droidloom ran in all three.
- At the modem start in run C the QRTR name server logged "failed to announce new service" while handling the modem's hello: it stops at the first failure, so some Linux services may not have been announced to the modem.
- Linux records no reset reason (kernel log, pstore, command line; the PMIC drivers read none).
- Working rule until found: one modem start per boot; rmtfs not stopped by hand.
- Details: Hardware doc, phase 2 notes; Tasks, Modem item; System Config, packages row.

## 2026-12-01 05:45 - Batch IV modem: QRTR announce failure explained, tracing ready
- Run C's "failed to announce new service" at modem start is the race where the modem's HELLO arrives before ours goes out; 7.3.5's net/qrtr/af_qrtr.c already has the fix that announces local services again once our HELLO is sent (mainline 743b5c86276b, in v7.4-rc2).
- Mainline v7.4-rc5 adds d5b89d55a322 (qrtr ns: keep notifying local servers after a failed send, for BYE and DEL_CLIENT); not in 7.3.6 or 7.3.7.
- kprobe events work in the running kernel; qcom_pas_stop, qcom_q6v5_request_stop, sysmon_shutdown_interrupt, qcom_glink_smem_unregister, qcom_smd_unregister_edge, qcom_pas_shutdown, qcom_pas_handover and qcom_smem_bust_hwspin_lock_by_host can be traced (qcom_pas_unmap_carveout cannot).
- Next: a run with Droidloom stopped, and trace points on the stop steps.

## 2026-12-01 06:30 - Batch IV modem: run D traced; secure firmware refuses the modem shutdown
- Run D (Droidloom stopped; remoteproc debug messages and 10 kprobes on): start 06:10:57 (3262.4 s), modem up at 3266.8 s; the stop at 3382.37 s reset the phone. Droidloom is not the cause.
- Trace: shutdown-ack 3382.867; GLINK teardown done 3382.870; qcom_pas_stop; stop request returns 0; PAS shutdown (pas_id 4) returns -EINVAL after 100 ms; the decrypt-shutdown polling (every 100 ms, up to 50 tries) gets -EINVAL seven more times; the phone reset about 0.1 s after the last return (3383.708).
- Sony's kernel (sonyxperiadev/kernel, aosp/K.P.4.0.r1, pineapple_mpss_resource) holds a maximum bandwidth vote on a crypto_ddr path (aggre2_noc MASTER_CRYPTO to EBI1) across the whole PAS shutdown and its polling. Upstream 7.3.5 votes the same path only inside each SCM call (peak only) and drops it between polls. Leading suspect; a test needs a kernel change (qcom_scm is built in).

## 2026-12-01 11:45 - Batch IV modem: interim design packaged (start once, never stop)
- Agreed by Storm 11:31 (Hardware doc, modem rundown, point 29): the modem is started once and never stopped, until a kernel fix makes its shutdown work.
- packages/arch/rmtfs 1.3-3: rmtfs -r -P without -s (it no longer starts or stops the modem); ProtectKernelTunables back in the unit.
- packages/arch/pdx245-modem 0.1 (new, GPL-3.0-or-later): modem-start turns the kernel's crash restart and coredumps off, waits up to 5 s for QRTR services 14, 4096, 227, 228 and 230, then writes "start" if the modem is offline; it never writes "stop". pdx245-modem.service runs it once; pdx245-modem-guards.service marks modemst1, modemst2, fsc, fsg, persist and TA read-only first. Script tested against a fake remoteproc folder (offline, missing service, running, crashed).
- Next: build and install on the phone, nothing enabled; then start by hand, power off with the cable out, boot normally.

## 2026-12-01 12:15 - Batch IV modem: run 5, first test of the interim design
- Installed on the phone from 8ec27f7: rmtfs 1.3-3 and pdx245-modem 0.1-1; nothing enabled at boot.
- Start passed: with ModemManager stopped, starting pdx245-modem.service pulled in the guards unit, tqftpserv, sony-modem-qmi and rmtfs, found QRTR services 14, 4096, 227, 228 and 230, and started the modem at 11:51:30 (up in about 3.4 s). Modem running with crash restart disabled; modemst1, modemst2, fsc, fsg, persist and TA read-only. Only kernel complaint: the known QRTR announce failure at modem start. The modem then ran about 6.5 minutes with no errors (Droidloom running).
- Power-off at 11:58:14 with the modem running was done with the USB cable in: the phone shut down and started again, which it always does with the cable in. So the main question (does a power-off with the modem running switch the phone off?) is still open; to be repeated with the cable pulled once shutdown has started.
- After the restart: modem offline, rmtfs and pdx245-modem inactive, slot _a active, successful and bootable.
- Decided by Storm 12:04: the modem test kernel carries one change only (holding the crypto-path bandwidth vote through the modem's shutdown), flashed to boot_a; the camera, fingerprint and NFC kernel and device-tree parts go into K15 after their rundowns.

## 2026-12-01 12:30 - Batch IV modem: run 6, power-off with the modem running switches the phone off
- Same start as run 5, at 12:13:30: all five units active; modem running with crash restart disabled.
- Power-off with the modem still running and the USB cable pulled once shutdown had started: the phone switched off and stayed off. After a normal start: modem offline, rmtfs and pdx245-modem inactive.
- So the interim design's power-off test is passed (run 5's restart was only the cable). Next: a restart test with the modem running, then enabling pdx245-modem at boot.

## 2026-12-01 12:45 - Batch IV modem: restart with the modem running is normal
- Start at 12:30:27 as in runs 5 and 6 (five units active; modem running, crash restart disabled), then a restart (systemctl reboot) with the modem running: shut down and came back the usual way (Sony logo, start-up lines, Plasma login, normal screen); modem offline afterwards, rmtfs and pdx245-modem inactive; slot _a active, successful and bootable.
- ModemManager was enabled at boot. Decided by Storm 12:40: ModemManager stays off at boot until phase 3's first step, so enabling the modem and bringing in ModemManager are two separate changes.
- Next: disable ModemManager at boot, enable pdx245-modem.service, and check that the modem comes up by itself at the next boot.

## 2026-12-01 13:00 - Batch IV modem: interim design enabled at boot; the modem comes up by itself
- ModemManager disabled at boot (systemctl disable removed its multi-user.target.wants link and the dbus-org.freedesktop.ModemManager1.service alias, which its D-Bus activation file names, so it is not started on demand either). pdx245-modem.service enabled; rmtfs, tqftpserv and sony-modem-qmi stay disabled and are pulled in by its dependencies; the guards unit is static.
- Next boot (times from start-up): guards 5.72 s, tqftpserv and sony-modem-qmi 5.77-5.80 s, rmtfs 5.86 s; the modem powered up at 6.01 s and was up at 9.98 s ("pdx245-modem: modem started"). All five units active, ModemManager inactive, modem running with crash restart disabled, modemst1, modemst2, fsc, fsg, persist and TA read-only.
- tqftpserv's turned-down requests are the same as in the runs by hand. The QRTR "failed to announce new service" came this time from node 7 (6.86 s, while the modem was starting), not node 0; to be checked with qrtr-lookup.
- Undo: sudo systemctl disable pdx245-modem.service, then sudo systemctl enable ModemManager.service.

## 2026-12-01 13:15 - Batch IV modem: node 7 is the Wi-Fi chip; phase 3 next
- MiscTA at the boot start: the modem read units 2010 (627 bytes), 2209 (1 byte) and 2003 (2254 bytes); 2015 absent; the same as run A.
- qrtr-lookup after boot: node 0 52 services, node 1 7, node 5 13, node 7 1, node 10 5. Node 7's one service is 69, version 1, instance 1: the WLAN firmware service (QMI_SERVICE_ID_WLFW 0x45 in Linux 7.3.5 include/linux/soc/qcom/qmi.h; ath12k looks it up with instance 1 for WCN7850). So the hello at 6.86 s that Linux failed to answer came from the Wi-Fi chip, not the modem. The DSPs were up earlier (CDSP 5.27 s, ADSP 5.82 s). Whether this happens on boots without the modem: to check.
- Decided by Storm 12:54: phase 3 (ModemManager and the network) first; the modem test kernel after the camera, NFC and fingerprint kernel and device-tree rundowns, unless the modem keeps crashing.

## 2026-12-01 13:40 - Batch IV modem: phase 3 starts; SIM selection packaged
- Earlier boots: Linux's QRTR name service failed to answer hellos from nodes 5, 7 and 10 at 5.6-7.1 s after start-up in some boots, before any modem start, and from node 0 at each modem start; not in every boot. Not the modem's.
- Read-only, with the modem running: slot 1 has the SIM (present, USIM application detected, no PIN); slot 2 answers "no-atr-received"; no primary session selected yet. Stored preferences: modes gsm, umts, lte, 5gnr (acquisition order 5G first), automatic network selection, CS and PS, voice-centric with voice over PS preferred. So no setting for 4G and 5G is needed; voice-centric is the case the rundown (point 9) sets to data-centric until VoLTE works.
- packages/arch/msm-modem-uim-selection 13 (new): Nura's SIM application selection (msm-modem 13, GPL-3.0-or-later), built as Alpine builds it, same tarball; our drop-in orders it after pdx245-modem.service and lets it wait up to 30 s for the SIM. Build layout and the script's choice (slot 1, its USIM application) checked here against a stand-in qmicli shaped like the phone's output.
- Störm's choices 13:14: the Lebara SIM first (slot 1, what the script picks); the 30 s wait to be shortened once boots show how long the SIM takes.

## 2026-12-01 13:55 - Batch IV modem: SIM selected by hand
- msm-modem-uim-selection 13-1 built on the phone from d3fec42 (msm-modem-13.tar.gz from gitlab.nura.eco, checksum passed) and installed; not enabled.
- Run once by hand: Result=success; "Using qrtr://0", modem answered within 1 s, card present at once, USIM application selected on slot 1. Card status after: primary session on slot 1, application 1; USIM application ready; PIN1 disabled. Slot 2 (the eSIM on this XQ-EC54, which takes one nano SIM, one eSIM and one microSD) still answers "no-atr-received".
- The modem's band preference lists allow every band its firmware knows (LTE to 255, NR to n261, millimetre wave included), more than the Hardware doc lists for the phone's radio (no LTE 71, no millimetre wave), so they are a preference mask, not what the phone can use.

## 2026-12-01 14:20 - Batch IV modem: before ModemManager's first start
- Störm's software choices for now (13:53): ModemManager, msm-modem's SIM selection, Spacebar for SMS, a calls app (to confirm which), Luca Weiss's eSIM Manager, 81voltd for VoLTE, our own GNSS daemon with GeoClue; a comparison table of these and similar software to come.
- Installed on Arch: modemmanager 1.24.2-2, libqmi 1.38.0-2, networkmanager 1.58.1-3, plasma-mobile 6.8.3-1; no Plasma Dialer or Spacebar (AUR: plasma-dialer 6.8.0, spacebar 6.3.4). NetworkManager radio switches: WWAN enabled, no WWAN killswitch (WWAN-HW missing).
- Read in source: ModemManager 1.24.2 enables a modem only when a client asks (Modem.Enable or Simple.Connect). NetworkManager 1.58.1 is such a client: when a modem appears it sets it to the WWAN switch's state, so with WWAN on it enables the modem at once. With WWAN off it leaves it disabled; the switch is kept across restarts. ModemManager's data-centric setting has no modem-state check, so it can be tried with the modem disabled.
- Plan for the first start: WWAN off, ModemManager started by hand, read-only mmcli checks, data-centric set and read back; registration only after that.

## 2026-12-01 14:45 - Batch IV modem: ModemManager's first start, modem still disabled
- Radio bands the modem reports it can use (DMS band capabilities): LTE 1, 2, 3, 4, 5, 7, 8, 12, 13, 17, 19, 20, 25, 26, 28, 29, 32, 34, 38, 39, 40, 41, 46, 66; NR 1, 3, 5, 7, 8, 20, 28, 38, 40, 41, 75, 77, 78; no LTE 71, no millimetre wave. This matches the Hardware doc's US list for the phone (LTE 2, 4, 5, 12, 13, 17, 25, 26, 66; n5, n41, n77).
- Before ModemManager: DMS operating mode "shutting-down" (libqmi: "in the process of shutting down"; cause not known); registration "not-registered-searching", CS and PS detached.
- WWAN switch off; ModemManager started by hand: one modem (plugin qcom-soc, port qrtr0), state disabled, power state unknown (ModemManager 1.24.2 has no mapping for "shutting-down"), unlock-required sim-pin2 (ModemManager treats PIN2 as not blocking), current modes 2G to 5G with 5G preferred, primary SIM slot 2 although the SIM is in slot 1 (ModemManager takes the last physical slot marked active as primary).
- Data-centric: mmcli reported "EPS UE mode of operation wasn't updated" and still showed csps-1, but the modem then reported usage preference data-centric (voice over PS preferred unchanged).

## 2026-12-01 15:05 - Batch IV modem: registered on 4G, data-centric holds
- Physical SIM slots (UIM slot status): slot 1 card present, slot active, logical slot 1, not an eUICC; slot 2 card absent, slot active, logical slot 2. Both slots are active, which is why ModemManager shows slot 2 as primary. NetworkManager now shows WWAN-HW enabled (a modem device exists), WWAN disabled.
- Data-centric set again: ModemManager now reads back csps-2.
- Enabled by hand at 14:36:35 (mmcli -e, returned within the second). First reading at 14:36:41: registered (home, Lebara), LTE, packet service attached, signal 71 %. Two minutes of readings every 5 s: registered and attached throughout, LTE, signal 60-80 %, csps-2 throughout; no packet-service drop.
- Afterwards: DMS operating mode online; preferences gsm, umts, lte, 5gnr; usage data-centric; voice over PS preferred.

## 2026-12-01 15:20 - Batch IV modem: software comparison recorded
- Comparison of modem software (modem service, SIM session, SMS, calls, VoLTE, eSIM, GNSS) written to the Workspace doc, section "Modem software: comparison (1 December 2026)", with Störm's choices marked: ModemManager, msm-modem, Spacebar, Plasma Dialer, 81voltd, Luca Weiss's eSIM Manager (lpa-gtk, which needs lpac), our own GNSS daemon with GeoClue.
- From it: Spacebar needs ModemManager (KF6 ModemManagerQt), so oFono is out while Spacebar is the SMS app; Spacebar and Plasma Dialer v6.8.3 need Qt 6.11 and KDE Frameworks 6.30; the AUR's spacebar recipe is 6.3.4. Störm, 14:57: Wi-Fi calls through VoIP apps, and Plasma Dialer against GNOME Calls, to try later.
- Still to run: access technologies (5G beside 4G?), the active operator profile, the Qt and Frameworks versions on Arch, and an SMS receive test.

## 2026-12-01 15:30 - Batch IV modem: phase 3 readings (5G alongside 4G, operator profile, SMS received)
- Access technologies: lte and 5gnr together.
- Operator profiles (PDC, read-only): platform HW_PDX-245_A4-LA active (1 loaded); software UK-VoLTE-Vodafone active (25 loaded). The Lebara SIM uses Vodafone's network (Störm).
- SMS: two received messages listed by ModemManager (contents not read here).
- Arch has Qt 6.12.1 and KDE Frameworks 6.32.0 (modemmanager-qt 6.32.0, pulseaudio-qt 1.9.0), above the Qt 6.11 and Frameworks 6.30 that Spacebar and Plasma Dialer v6.8.3 need.
- Störm asked whether lpac alone could replace the GTK eSIM Manager: lpac is the command-line engine underneath (LPAC_APDU=qmi_qrtr, LPAC_APDU_QMI_UIM_SLOT for the slot); by default it does not verify the eSIM server's TLS certificate (LPAC_HTTP_SSL_VERIFY default false), so that would be set.

## 2026-12-01 15:50 - Batch IV modem: phase 3 done (SMS sent and received)
- SMS sent from the phone with mmcli (create, then send) and received on Störm's other phone; reception already worked (two messages: Lebara's roaming notice of 28 November and Störm's test).
- Phase 3 is complete: ModemManager, SIM selection, data-centric, registration (6 s after enabling; 4G with 5G alongside), SMS both ways, operator profile listed. All by hand so far; nothing modem-related starts ModemManager or sets data-centric at boot yet.
- GTK4, Libadwaita and blueprint-compiler are not installed on Arch (python-gobject is), so the GTK eSIM Manager would bring them in; Störm leans to plain lpac.
- Operator profile: a read recipe is in the Workspace doc. Activating a profile by hand is expected to restart the modem (libqmi's note in qmicli-pdc.c), which on this phone resets it or leaves the modem down, so no profile changes before the modem test kernel. Whether the modem picks the profile from the SIM by itself is not known yet (task).
- UK networks (Ofcom, last updated 4 November 2026; pages copied by Störm): 3G is off; 2G goes by 2033 at the latest, EE from May 2029, Vodafone's in spring 2030, O2 from summer 2029; Lebara uses Vodafone's network. Without VoLTE, calls fall back to 2G only where it still exists.
- Next: a rundown for data-centric at every modem start and ModemManager at boot; then phase 4 (mobile data).

## 2026-12-01 16:15 - Batch IV modem: 5G standalone not offered here; eSIM next steps
- System information (read-only, location fields left out): LTE service available; 5G NSA available yes; DCNR restriction no; 5G SA service none (status and true status); GSM and WCDMA none. So the phone uses 5G non-standalone on a 4G link here; nothing on the phone side shown so far blocks standalone (SA bands allowed, no disabled modes).
- Plasma Mobile's mobile network settings show SIM 1 (Lebara) and no SIM 2, offer to set a data APN and to choose a network operator: left untouched until phase 4 sets up mobile data.
- eSIM: Störm has asked Andrews & Arnold for the eSIM's PIN, how to re-activate it under Linux, and how to switch on Wi-Fi calling. The eSIM tool for now: plain lpac (Störm). A new activation code is not asked for yet: the profile installed under Android lives on the eSIM chip, and Linux cannot reach the chip yet (slot 2 shows card absent).
- Rule recorded in the Overview: the phone is a test phone only until Störm says otherwise.

## 2026-12-01 16:25 - Batch IV modem: every-start rundown (data-centric, ModemManager at boot)
- Sony first (device-sony-common 2cb19a6, device-sony-pdx245 06266e2): nothing in Sony's open code sets voice- or data-centric; in Sony's Android that is left to Qualcomm's closed RIL (qcrilNrd from /odm). XQ-EC54 is built dual SIM. Pointer for the operator-profile task: Sony's closed sony-modem-switcher runs at each Android boot "to swap modem fs" and handles MCFG files.
- dmail (DESIGN.md, boot step 4): the carrier profile loads once the SIM opens and sets voice-centric again, so dmail sets data-centric after the SIM opens and whenever the modem changes it, with "until power cycle" duration; here, whether the profile re-applies seconds after the SIM opens is untested (the by-hand set came an hour later and held).
- Tools: ModemManager 1.24.2 sets usage and service domain (no duration, no voice domain) but races NetworkManager once WWAN is on; qmicli has no usage option (libqmi 1.38.0 and main); libqmi 1.38.0 has the message (NAS 0x0033: duration 0x17, usage 0x21, voice domain 0x23) but no definition for the selection-preference indication.
- Once msm-modem-uim-selection is enabled, each ModemManager start runs it again (RequiredBy), and it closes and re-opens the SIM session; the data-centric step has to follow it each time.
- Proposed (awaiting Störm's choices): a small libqmi tool and oneshot unit after SIM selection and before ModemManager, re-run with each ModemManager start; ModemManager and SIM selection enabled at boot; WWAN off until phase 4; boot readings to show whether the setting holds.

## 2026-12-01 16:45 - Batch IV modem: voice-centric to be tried first
- Störm (16:28): try the modem's default, voice-centric, on this network before building anything for data-centric. The data-centric case rested on dmail's finding on a French network (a reject about a minute after each 4G attach while voice-centric without IMS); voice-centric was never tested here. Next boot: SIM selected and ModemManager started by hand, WWAN off, enabled by hand without changing the setting, five minutes of readings.
- If data-centric turns out to be needed here: Störm's choices are a small C tool on libqmi, usage only, its own package, WWAN off at boot until phase 4. If voice-centric holds: no tool; SIM selection and ModemManager enabled at boot.
- Readings: libqmi 1.38.0, libqrtr-glib 1.4.0, gcc, pkgconf, python and python-gobject installed, with libqmi's and libqrtr-glib's headers and introspection files; ModemManager and msm-modem-uim-selection disabled at boot, pdx245-modem enabled, WWAN off.
- SMS acknowledgement: ModemManager 1.24.2 sets class 0 and 1 messages to store-and-notify and acknowledges pass-through messages itself; Sony's mt_sms_ack property belongs to Qualcomm's closed RIL and has no counterpart here.
- eSIM: Andrews & Arnold's support has asked for the PIN; moving the eSIM to another device means removing it from the old one and asking them for a new QR code; they will switch on Wi-Fi calling. The eSIM stays in the same phone here, so no move. 81voltd 1.2.0 serves only the modem's IMS data requests; nothing in it covers Wi-Fi calling.

## 2026-12-01 20:25 - Batch IV modem: voice-centric works on this network
- Test 19:58–20:03, after a restart: SIM selected by hand (msm-modem-uim-selection, result success); stored preferences before ModemManager: gsm, umts, lte, 5gnr; CS and PS; voice-centric; voice over PS preferred. ModemManager started by hand (WWAN off) showed the modem only after more than 15 s; disabled, csps-1, primary slot 2, PIN2 reported as before.
- Enabled by hand without changing the setting: registered (home, Lebara, LTE) 5 s later, 5G alongside from 10 s with brief LTE-only readings, packet service attached for all 5 minutes, csps-1 throughout; no drop of the kind dmail saw on a French network. Afterwards still voice-centric, voice over PS preferred; LTE available, 5G NSA available, 5G SA none.
- So data-centric is not needed on this network so far, and the tool for it is not built. One received message listed after the restart (the two from before the restart are not listed; storage to be read).

## 2026-12-01 20:40 - Batch IV modem: data-centric dropped; texts arrive unstored
- Störm (20:22): data-centric dropped after voice-centric passed on Lebara; nothing built for it. Next: msm-modem-uim-selection and ModemManager enabled at boot, WWAN off until phase 4, then a boot check.
- Still registered at 20:19 (home, LTE with 5G alongside, packet service attached, csps-1), about 20 minutes after enabling.
- Texts: the text received at 20:08 shows storage unknown and no class. ModemManager 1.24.2 sets store-and-notify routes only for class 0 and 1 messages; this one came through the modem unstored ("transfer route"), which ModemManager keeps in memory only, so it is gone once ModemManager stops. That fits the two texts from before the 19:5x restart no longer being listed. An SMS app has to save texts as they arrive (to check when Spacebar is built).

## 2026-12-01 20:50 - Batch IV modem: SIM selection and ModemManager at boot
- Enabled at boot (Störm, about 20:30): msm-modem-uim-selection (links in multi-user.target.wants and ModemManager.service.requires) and ModemManager (multi-user.target.wants and the dbus-org.freedesktop.ModemManager1 alias); pdx245-modem stays enabled; WWAN off.
- Boot check after a restart (times from start-up): pdx245-modem 7.1 to 11.1 s; SIM selection 11.1 to 16.9 s (result success); ModemManager started at 16.9 s and showed the modem, disabled, at 21.4 s; csps-1, PIN2 reported and primary slot 2 as before. Enabled by hand: registered (home, LTE with 5G alongside, attached) within 10 s.
- Messaging storages: SIM and modem memory supported, default modem memory; texts so far arrive unstored all the same.
- The every-start work is done; data-centric is not used. Next: phase 4 (mobile data) rundown.

## 2026-12-01 21:05 - Batch IV modem: SIM wait kept; phase 4 rundown
- SIM selection at boot: modem device found after 3 s, card present after 1 s. SIM wait stays at 30 s (Störm, 20:45): with a usable SIM it costs nothing; only a boot with no usable SIM waits the full 30 s.
- Network links: rmnet_ipa0 present (down until a data session); ModemManager uses it as the modem's data port (drivers qrtr and ipa; ports qrtr0 and rmnet_ipa0).
- Phase 4 rundown (Sony first): Sony's Android runs Qualcomm's closed netmgrd with an open config (netmgr_config.xml), which has no SM8650 section; its SM8550 section shows the same shape as Linux: rmnet_ipa0 as the physical link, a data format agreed with the modem over QMI, multiplexed rmnet links. Sony takes APNs from AOSP's list. On Linux, ModemManager 1.24.2 always multiplexes rmnet links on an IPA port (qmapmux0.N), asks for QMAPv5 first and reads rmnet_ipa0's offload files (MAPv5 from IPA 4.5 in Linux 7.3.5); NetworkManager 1.58.1 holds the APN and gives Wi-Fi (600) priority over mobile (700) for the default route.
- SAR: ModemManager's --sar-enable sets Sony's normal UK state 1 when the modem is at 0. Proposed order: readings, SAR state 1, a data session through mmcli without touching routes, then a NetworkManager connection tested through the mobile link only.

## 2026-12-01 21:30 - Batch IV modem: phase 4 readings; Plasma's APN tools read
- Readings: SAR not enabled, power level 0; rmnet_ipa0 offload MAPv5 both ways; ipa module loaded, rmnet not yet (it loads when the first link is made); IPA driver initialised 5.95 s after start-up, set up 6.02 s, modem starting event 7.30 s, running 11.07 s; no mobile connections in NetworkManager.
- Lebara's Android help page (copied by Störm): APN uk.lebara.mobi, username wap, password wap (lower case), APN type default, supl, mms. Störm has unlimited data; order a) to e) agreed.
- Plasma (6.8.3) read: the cellular settings' "Add APN" creates a mobile connection with autoconnect on, limited to the user, the password kept by the user's secret agent, and activates it at once; "Automatically detect APN" adds and activates every internet APN that the mobile-broadband-provider database lists for the SIM's MCC and MNC (234 15 is shared by Vodafone and its MVNOs); the "Mobile data" switch turns WWAN on and reconnects the last-used connection. Plasma Mobile's login-time autodetect (kded, AOSP's APN list, which has Lebara UK's entry) starts parsing one level too deep, so it finds nothing; its loop also has a `continue` that skips the step to the next entry. Same code on Plasma Mobile's main branch (113c2ca).
- msm-modem-uim-selection recipe: comment only, SIM wait kept at 30 s; checksum updated.

## 2026-12-01 21:25 - Batch IV modem: SAR state 1; first data session refused (acl-failure)
- SAR: mmcli --sar-enable answered "Successfully enabled SAR"; read back enabled, power level 1 (Sony's normal UK state). Whether it survives a modem restart is still open.
- First data session through mmcli only (APN uk.lebara.mobi, user and password wap, IPv4v6): refused with "Call failed: cm error: acl-failure" (libqmi 1.38.0: call-manager end reason 1042, "ACL failure"). ModemManager 1.24.2 sends the APN, authentication and IP family in WDS Start Network, without a profile.
- Leading lead, from source: for IPA ports ModemManager opens a DPM port with the IPA's modem endpoint IDs read from rmnet_ipa0's sysfs (device/modem/rx_endpoint_id, tx_endpoint_id), and skips that step with a warning if it cannot read them; dmail's proven sequence on its phone starts with that DPM step. Next: ModemManager's log for the attempt, the two sysfs values and the modem's stored data profiles (read-only).

## 2026-12-01 21:45 - Batch IV modem: acl-failure traced further
- ModemManager's log for the attempt: link qmapmux0.0 created (mux 1); IPv4 start refused, verbose end reason (3,1042) [cm] acl-failure; IPv6 start refused, (2,231) [internal] ip-version-mismatch. No DPM warning, and the IPA's modem endpoint IDs read rx 23, tx 2, so the DPM step and data format passed (the link is made after them); the DPM lead is unlikely.
- The modem's stored 3GPP profiles (from Android's last run): 1 empty APN (IPv4 or IPv6), 3 emergency, 4 "qdp_profile_ia" with APN globaldata (Andrews & Arnold's data APN, IPv4, types default, mms, supl, hipri, fota, ia), 5 ims. No profile for uk.lebara.mobi.
- Next (read-only, then one runtime test): the LTE attach parameters and attach PDN list, ModemManager's initial bearer, the default profile number, the SIM's enabled-services and APN control list files; then a session through the modem's own profile 1 (empty APN, the network's default).
- Recorded: Plasma's mobile data tools (Workspace), the KDE report task (Tasks), Lebara's credentials in lower case (Hardware doc, point 28).

## 2026-12-01 21:55 - Batch IV modem: attach profile is the eSIM's; ModemManager dropped off mid-request
- ModemManager's initial EPS bearer: APN globaldata, IPv4. The modem's LTE attach list is profile 4 and its default profile is 4 (globaldata, Andrews & Arnold's data APN, IPv4 only): the modem attaches and builds unprofiled sessions on the eSIM's settings from Android's last run. That fits the IPv6 refusal (ip-version-mismatch on an IPv4-only default profile; an inference).
- The SIM: enabled-services file reads 00 00 00 (nothing switched on) and the APN control list file is not provisioned, so a SIM-side APN list is ruled out. LTE attach parameters: information unavailable.
- A session through the modem's profile 1 (empty APN): ModemManager left the bus mid-request ("Remote peer disconnected"); afterwards no bearers and the modem disabled, so ModemManager had restarted. Cause to be read from its log and any crash record before anything else.
- Stock netmgr config: the 14 November backup skipped super, so the vendor image (and its netmgr_config.xml) is not in it.

## 2026-12-01 22:00 - Batch IV modem: ModemManager crashed on a profile-1 connect
- ModemManager 1.24.2-2 (Arch Linux ARM) died with SIGSEGV (SEGV_MAPERR, program counter 0x30, called from ModemManager + 0x1940ac; no symbols) about 1.6 s after creating qmapmux0.0 (mux 1) for `--simple-connect="profile-id=1"` (stored profile 1: empty APN, IPv4 or IPv6). systemd restarted it (restart counter 1); SIM selection ran again (result success); the modem, ADSP and CDSP stayed running; SAR stayed at state 1, so the SAR state lives in the modem and survives a ModemManager restart.
- Seen at ModemManager's start: "couldn't reset QMI port 'qrtr0' with data interface 'rmnet_ipa0': ... /dev/qrtr0 ... No such file or directory" (a warning; QRTR has no device node).
- Not to be repeated; a report to ModemManager needs a symbolised backtrace first. Next (agreed by Störm): set the attach profile to uk.lebara.mobi, IPv4, then retry the APN session.

## 2026-12-01 22:20 - Batch IV modem: attach profile changed; still acl-failure; subscription test prepared
- Initial EPS bearer set by hand to uk.lebara.mobi, IPv4 ("Successfully set initial EPS bearer properties"; read back; profile 4 now uk.lebara.mobi, IPv4; in rmtfs's memory only, so globaldata again at the next boot). Enabled: registered within 10 s (home, LTE with 5G alongside, attached).
- The APN session (IPv4, PAP wap) is refused the same way: (3,1042) [cm] acl-failure. Also logged: "failed checking whether autoconnect is disabled or not: QMI protocol error (70): 'InvalidOperation'".
- New lead (inference, to test): the modem is dual-SIM (two logical slots active). ModemManager 1.24.2 never binds its WDS clients to a subscription, so they stay on the default one; the profile list those clients see holds the eSIM's APN as default and attach profile while Lebara's attach works, which suggests the default subscription is not Lebara's. libqmi 1.37+ has WDS Bind Subscription; dmail binds its IMS client to subscription 1.
- scripts/pdx245-qmi-data-test.py: one IPv4 session through libqmi's Python bindings, as ModemManager asks for it but with the WDS client bound to a chosen subscription; prints the binding before and after, the outcome and the end reasons; stops any session it starts; stores nothing.

## 2026-12-01 22:35 - Batch IV modem: mobile data works when bound to subscription 1
- scripts/pdx245-qmi-data-test.py, Lebara's APN, IPv4, PAP wap: a fresh WDS client reads its binding as "any" (255). Bound to subscription 1 (primary, where msm-modem selects Lebara): Start Network CONNECTED; stopped again at once. Bound to subscription 0 (default): refused with call end reason generic-no-service (3) and verbose (3,1042) [cm] acl-failure, the same as ModemManager's attempts.
- So the refusal comes from the subscription: the modem's default data subscription is not Lebara's (Störm: both SIMs were in use under Android shortly before Linux, the eSIM perhaps last). ModemManager 1.24.2 (and main at 2c0ecd7) never binds its WDS clients, so its sessions land on the default subscription. The profile list and initial bearer that unbound clients read are likely the default subscription's too, so the profile-4 change made earlier is on that side and reverts at the next boot.
- Sony: XQ-EC54 is built dual-SIM (persist.vendor.radio.multisim.config=dsds, a second qcrild) and Android switches the default data subscription through Qualcomm's closed dynamic DDS service; nothing open to copy.

## 2026-12-01 22:55 - Batch IV modem: ModemManager patch for subscription binding
- Störm chose to patch ModemManager. patches/modemmanager-1.24.2/0001-bearer-qmi-bind-connection-clients-to-the-primary-subscription.patch adds one step to the QMI bearer's IPv4 and IPv6 connection sequences: after binding the WDS client to the data port, bind it to the primary subscription (WDS Bind Subscription, libqmi 1.37+; guarded by HAVE_QMI_MESSAGE_WDS_BIND_SUBSCRIPTION; errors are logged and not fatal).
- Checked here: applies to ModemManager 1.24.2; the patched src/mm-bearer-qmi.c compiles without warnings against a local libqmi 1.38.0 build (x86_64, MBIM/QRTR off), and the object references qmi_client_wds_bind_subscription.
- Plan: build the patched 1.24.2 on the phone and run it in place of the system ModemManager for one test (system unit stopped and masked for the run only); if the session connects, our own package from Arch's recipe; then upstream, after the coordination points in pocketfed #58 (copied by Störm, refreshed 28 September 2026: libqmi !434 landed with WDS/QoS subscription binding; libqmi !476 open with NAS dual-standby preferences; ModemManager !1504 with libqmi !478; NLnet's Dual SIM for Mobile Linux).

## 2026-12-01 23:28 - Batch IV modem: stage 1, the patched ModemManager connects
- Built ModemManager 1.24.2 (gitlab.freedesktop.org tag 1.24.2, commit f2b9ab1a, the same signed tag Arch's recipe uses) with patches/modemmanager-1.24.2/0001-bearer-qmi-bind-connection-clients-to-the-primary-subscription.patch on the phone in /home/alarm/Dev/mm-build: plugins built in, polkit permissive as in Arch's build, version string 1.24.2+pdx245test, nothing installed. No warnings in src/mm-bearer-qmi.c; the binary imports qmi_client_wds_bind_subscription and its _finish. Installed for the build: glib2-devel 2.90.2-1 and python-packaging.
- Run in place of the system ModemManager (masked with --runtime and stopped for the run, then unmasked and started again): modem found, enabled, registered on LTE and 5G NR, attached; Simple.Connect with APN uk.lebara.mobi, PAP, IPv4 reached "connected" (simple connect 10/10) and disconnected cleanly. The unpatched 1.24.2-2 was refused with (3,1042) [cm] acl-failure for the same session earlier on 1 December 2026.
- Bearer details were not read: the test command used mmcli --list-bearers, which mmcli 1.24.2 does not have.
- Next: a control connect with the system ModemManager, then the read-only check of the modem's dual standby preference with libqmi !476 (Overview decision 22:58); stage 2 (our own package from Arch's recipe) after that.

## 2026-12-01 23:40 - Batch IV modem: control confirms the patch; libqmi !476 read
- Control with the system ModemManager 1.24.2-2, same session (uk.lebara.mobi, PAP, IPv4): refused, "Call failed: cm error: acl-failure". SIM selection had run again when the system ModemManager restarted (23:25:19, result success, slot 1). So the patch is what made the stage 1 session connect.
- libqmi !476 fetched on the phone (refs/merge-requests/476/head: 6c036300 "nas: add the dual standby preference messages", b34da8c6 "qmicli: add --nas-set/get-dual-standby-preference") and read in full. Get Dual Standby Preference (NAS 0x005C) takes no input and returns the standby preference, the priority, active, default data and default voice subscriptions, and the active subscriptions mask; in NAS's numbering primary is 0, secondary 1, tertiary 2. qmicli prints only those fields.
- Next: build that branch in /home/alarm/Dev (not installed) and read the modem's dual standby preference once (Overview decision 22:58); no Set.

## 2026-12-01 23:54 - Batch IV modem: the modem's data default is the inactive second subscription
- Read once with qmicli from libqmi !476 (branch head b34da8c6, built in /home/alarm/Dev/qmi-mr476-build, not installed; NAS Get Dual Standby Preference, read-only): standby preference single-standby; priority, active and default voice subscription primary; default data subscription secondary; active subscriptions mask primary only.
- So the modem's default data subscription is one that is not active. This is consistent with the 22:25 finding (a WDS client bound to the default subscription is refused, one bound to the primary connects) and with every unbound ModemManager attempt being refused. The setting is most likely Android's last choice, read back at each boot from storage that Linux never writes (rmtfs -r).
- !476's Get answers on SM8650 with values that decode sensibly; the merge request was tested only on MSM8994.
- No Set sent (Overview decision 22:58). Next: Störm's choice on a reversible Set test, then stage 2.

## 2026-12-02 00:08 - Batch IV modem: the modem refuses NAS Set Dual Standby Preference
- Set test (Störm's decision 720 a): qmicli from libqmi !476, --nas-set-dual-standby-preference="active-subs-mask=primary,default-data-subs=primary-subscription" was refused with QMI protocol error 94, NotSupported. A refused request changes nothing, so no undo was needed and the read-back, control and undo steps were skipped.
- Android does switch the data SIM on this phone, and the data default left from Android (secondary) shows it set one. Sony's tree ships Qualcomm's closed dynamic DDS HAL for that (vendor.qti.hardware.data.dynamicdds 1.0 and 1.1, device-sony-common common-odm.mk); which QMI request it sends is not public.
- Next: read which NAS requests the modem lists as supported (read-only), to tell "not implemented" from "refused in this state" (single standby); stage 2 with the patch is unaffected.

## 2026-12-02 00:12 - Batch IV modem: NAS supported-messages list refused too
- qmicli --nas-get-supported-messages was refused with QMI protocol error 94, NotSupported, so the modem's own list cannot show whether NAS Set Dual Standby Preference is unimplemented or only refused in single standby. Read-back: default data subscription still secondary, active mask primary.
- The question is parked as a task (how this modem sets the data default and dual standby; needed before the eSIM can be on standby alongside Lebara). Next: stage 2, our own ModemManager package from Arch's recipe with the patch.

## 2026-12-02 00:27 - Batch IV modem: stage 2 recipe for ModemManager
- packages/arch/modemmanager/: Arch's modemmanager recipe (tag 1.24.2-2, commit 92daa21; its PKGBUILD is 0BSD per the recipe folder's REUSE.toml) with aarch64 added, pkgrel 2.1, and patches/modemmanager-1.24.2/0001-… applied with git apply at the end of prepare(), after Arch's two cherry-picks (docs, Fibocom plugin; neither touches mm-bearer-qmi.c). Docs package kept, as in Arch's recipe (Störm, 741 b i).
- Störm's choices: pkgrel 2.1 with IgnorePkg = modemmanager libmm-glib (741 a i); signed tag checked by makepkg against the two keys Arch pins, imported from Arch's recipe folder keys/pgp (741 c i).
- Next on the phone: import the keys, install the build tools Arch's recipe needs (gtk-doc, vala, gobject-introspection, bash-completion), build with makepkg in /home/alarm/Dev/pkg-modemmanager.

## 2026-12-02 00:37 - Batch IV modem: ModemManager 1.24.2-2.1 built; author credits
- Built on the phone with makepkg in /home/alarm/Dev/pkg-modemmanager (exit 0): the signed tag passed makepkg's check against the two keys Arch's recipe pins (imported from Arch's recipe folder, fingerprints confirmed), both checksums passed, and our patch applied cleanly; packages modemmanager, libmm-glib and modemmanager-docs 1.24.2-2.1 (aarch64). Build tools installed for it: gtk-doc, vala, gobject-introspection and bash-completion (31 packages with dependencies).
- Author credits: "with Claude" changed to "assisted by Claude" in the author lines of README.md, configs/README.md, configs/arch/mobiletaskswitcher-qt6121.patch (header comment), device-tree/README.md, docs/status-2026-11-13-to-20.md, kernel-config/README.md and packages/arch/README.md (Störm's standing rule, 2 December 2026). The other occurrences (packaged files with checksums, patch headers, this log's earlier entries) are left for Störm's decision.
- Next: install modemmanager and libmm-glib 1.24.2-2.1, add IgnorePkg, restart ModemManager and test the Lebara session.

## 2026-12-02 00:52 - Batch IV modem: stage 2 done, the packaged ModemManager connects; credits
- Our modemmanager and libmm-glib 1.24.2-2.1 installed with pacman -U; IgnorePkg = modemmanager libmm-glib set in /etc/pacman.conf (the previous file kept as /etc/pacman.conf.pre-ignorepkg); ModemManager restarted and reports version 1.24.2-2.1. Lebara session (uk.lebara.mobi, PAP, IPv4) through the installed ModemManager: connected, multiplexed, interface qmapmux0.0, IPv4 method static; disconnected and the modem disabled afterwards.
- Author credits (Störm's choice 772 a): every remaining "with Claude" and "Claude … assisting" credit changed to "assisted by Claude" (scripts, sound files, the kernel patch notes, recipes and their packaged files, patch headers, and this log's earlier entries). The checksums of the 12 changed packaged files in boot-deploy, device-sm8650-sony-pdx245 and plasma-login-manager-pdx245 are updated and checked; the changes are comments only, so no pkgrel change, and the installed packages keep the old wording until their next rebuild.
- Next: a NetworkManager connection through Plasma ("Add APN" with Lebara's values).

## 2026-12-02 01:57 - Batch IV modem: first NetworkManager session, no traffic, modem crash; SAR unit; credits
- Plasma's Add APN made the Lebara connection (autoconnect, user-only, password by the secret agent); WAP in capitals was accepted after wap was refused (to check and report: Tasks). NetworkManager showed it connected on qmapmux0.0 (mux 1, deaggregation and MAPv5 checksums on, MTU 1496, IPv4 /30), but no traffic came back: about 3,290 packets sent and 0 received on both rmnet_ipa0 and qmapmux0.0, 75 send drops on rmnet_ipa0; a ping and an HTTPS fetch through the link failed; NetworkManager reported limited connectivity (default route metric 20700). IPv6 was refused as before (CallFailed).
- At 01:28:33 the modem crashed: fatal error "ds3gcommonutil.c:8795: Assertion \"heap memory allocation failed\" failed" (crash recovery is off by design, so it stayed down); ModemManager's requests then timed out and it marked the modem invalid at 01:33:21. WWAN switched off, phone restarted.
- Leading lead, unproven: ModemManager asks the modem for downlink bundles of up to 32 packets and 32,768 bytes (mm-port-qmi.c), while the mainline IPA driver's modem receive buffers on IPA 5.5 are 8192 bytes (ipa_data-v5.5.c) and dmail, on mainline, asks for 16 packets of 8192 bytes; undelivered downlink would pile up in the modem. The DPM port mapping matches dmail's and is not the cause.
- pdx245-modem 0.1-2: adds pdx245-sar.service, which sets the modem's SAR state to 1 once per boot with qmicli, after SIM selection and before ModemManager (decision 783); libqmi added to depends.
- Author credits: the remaining "by Claude … for Störm" and "by Claude … with Störm" lines changed to "by Störm, assisted by Claude" (lock screen pattern package, pdx245-modem, Plasma Login Manager patch and recipe, a config and a script); checksums of the 6 changed packaged files updated and checked.

## 2026-12-02 02:25 - Batch IV modem: data path cause found (mainline IPA 5.5 endpoint numbers)
- Mainline's IPA 5.5 data (Linux 7.3.5, drivers/net/ipa/data/ipa_data-v5.5.c) has the phone listening for modem data on endpoint 23 (GSI channel 1) and the modem's receive endpoint as 21. The downstream IPA driver's 5.5 table (Sony's open copy of Qualcomm's dataipa, kernel-techpack-dataipa, branch aosp/LA.VENDOR.13.2.0.r1, ipa_utils.c) has modem-to-phone data (APPS_WAN_CONS) on endpoint 24, channel 1, with endpoint 23 being the coalescing consumer on channel 4, and the modem's WAN consumer (Q6_WAN_CONS) on endpoint 22; phone-to-modem (APPS_WAN_PROD) is endpoint 2, channel 11 in both, which is why sending works. This matches 795: packets out, none back.
- The same symptom, diagnosis and fix (endpoints 24 and 22) are in the Nubia Z60 Ultra (SM8650) mainline project (github.com/ycrrongos/SM8650-mainline_linux-cerro, commit 27e6ed7, GPL-2.0: patches/cellular-ipa-wan-ep-c1 and kernel/cerro.patch), which reports working data sessions since; its kernel also corrects two size fields in ipa_qmi.c's init request. Its install notes: replace ipa.ko under updates/, never rmmod ipa, power off and on rather than a soft reboot (it saw IPA STOP hang), and check the modem rx_endpoint_id sysfs value reads 24 after boot.
- The cerro notes also report that NAS Set Dual Standby Preference returns NotSupported on their SM8650 as well, and that the data-SIM switch on these modems is the DSD service's Switch DDS and Get Current DDS requests.
- Next: Störm's choice of test route for an ipa.ko with the corrected endpoints (a module built from the current kernel build, or the next kernel).

## 2026-12-02 02:33 - Batch IV modem: kernel patch 0046 for the IPA 5.5 endpoints
- patches/linux-7.3.5/0046: IPA v5.5's modem data endpoints become 24 (AP modem RX, GSI channel 1) and 22 (modem AP RX, channel 7), from the downstream IPA 5.5 table; the cerro project's fix for the same symptom. Applies to Linux 7.3.5 (git apply --check). Not yet tested.
- Störm's choices (834): test it first as a lone ipa.ko built for the running K14d kernel and installed under the module folder's updates/, then power off and on; the endpoint change alone first, and cerro's ipa_qmi.c size-field change only if that works. K14d's settings have module version checks and module signing off and the QMI helpers built in, so only the module's version string has to match the running kernel.

## 2026-12-02 03:18 - Batch IV modem: ipa.ko with patch 0046 installed; endpoints 24 and 2 at boot
- Built (Störm, laptop): in K14d's own build folder (/home/storm/xperia/src/linux-7.3.5/.output; tree at 0044 with no changed files), 0046 committed on a new branch test-0046 and built with envkernel. Only drivers/net/ipa/data/ipa_data-v5.5.o, ipa.o and ipa.ko were rebuilt; the version stayed 7.3.5-sm8650, the settings hash equals that of the running kernel's /proc/config.gz (which is the build's settings file, gzipped), and the module string is "7.3.5-sm8650 SMP preempt mod_unload aarch64". pmbootstrap's chroot still has clang 23.1.5, the compiler K14d names.
- Installed (Störm, Arch, between 03:08 and 03:13): copied with matching hash, then /lib/modules/7.3.5-sm8650/updates/ipa.ko and depmod; Arch's depmod searches updates first (search updates extramodules built-in), modinfo -n ipa names the new file; the start-up files (initramfs-pdx245.img, 503 files, root-only) hold no ipa.ko, and ipa loads after the switch to the card. The installed kernel/.../ipa.ko.zst is unchanged. This is the deliberate exception to "modules from two kernels never mix" chosen in 834.
- After power-off and power-on (about 03:15): rmnet_ipa0's modem endpoints rx 24, tx 2; IPA initialised at 5.49 s, set up, modem starting and running events at 7.74 s and 11.44 s; no IPA error and no CFI failure. pdx245-sar ran at boot (03:15:24) and set and read back SAR state 1; ModemManager shows SAR enabled, power level 1. Data traffic not yet tested.
- Undo: remove updates/ipa.ko, depmod 7.3.5-sm8650, power off and on; on the laptop, switch the kernel tree back to main.

## 2026-12-02 03:23 - Batch IV modem: mobile data works with patch 0046; patch 0047 written
- With the 0046 ipa.ko running (Störm): WWAN turned on at about 03:20; NetworkManager connected Lebara on its own (qrtr0, gsm, connected; interfaces rmnet_ipa0 and qmapmux0.0). Five pings to 9.9.9.9 bound to qmapmux0.0: 5 received, 0% loss, 36 to 42 ms. HTTPS to example.com over qmapmux0.0: status 200, 577 bytes, 0.22 s. Counters: rmnet_ipa0 1,158 received (0 dropped) and 1,834 sent (10 dropped); qmapmux0.0 3,066 received and 1,834 sent (the IPA hands over aggregated buffers, which rmnet splits into packets). No IPA, modem crash or fatal lines in the kernel log. On 1 December the same session had sent about 3,290 packets and received none.
- WWAN left on (Störm, 895), so it stays on across restarts and Lebara autoconnects at boot (his choice of 778, now that SAR state 1 is set at boot).
- patches/linux-7.3.5/0047: the INIT_DRIVER request's quota and drop statistics sizes become mem->size; mainline sends ipa->mem_offset + mem->size, while the downstream driver (Sony's kernel-techpack-dataipa, aosp/LA.VENDOR.13.2.0.r1, ipa_qmi_service.c lines 687-698) sends the bare sizes and adds the restricted shared memory bytes to the base addresses only. The cerro project makes the same change. Applies to Linux 7.3.5 with and without 0046. Not yet tested; whether it changes anything here depends on the IPA's shared memory base, which the driver does not print.
- Seen in the cerro project, not acted on: an IPA GSI STOP timeout on suspend or disconnect with a modem fatal error (their patch forces aggregation closed before STOP; their service keeps the IPA from runtime-suspending), and a whole-device reset traced to an apps-SMMU fault in the IPA context, which they attribute to the modem-tables SRAM region in the device tree. Leads if this phone shows the same.

## 2026-12-02 03:36 - Batch IV modem: 16 minutes of data without a crash; 0047 built; Plasma's mobile data switch
- Stability (Störm, about 03:36, some 16 minutes after the session came up): modem, ADSP and CDSP running; Lebara still connected; rmnet_ipa0 5,444 received and 6,798 sent; no IPA, crash, fatal or watchdog lines since boot. On 1 December the modem crashed about 8 minutes into a session with nothing coming back.
- The phone's only default route is IPv4 through qmapmux0.0 (metric 700), so all its traffic goes over mobile data at present; that accounts for the packets sent beyond the test's own.
- 0047 built (Störm, laptop): committed on test-0046 after 0046; only ipa_qmi.o, ipa.o and ipa.ko rebuilt; version 7.3.5-sm8650, settings hash and module string unchanged; ipa.ko 6,290,648 bytes. Not yet installed.
- Plasma (Störm): after switching mobile data off in Plasma, switching it on again failed for lack of authentication; it came back after opening the APN list, choosing the Lebara APN, then switching mobile data on. Plasma 6.8.3's switch (plasma-nm libs/cellular/cellularmodem.cpp) turns autoconnect off on every mobile connection when switched off, and when switched on activates the connection with the latest use timestamp; choosing an APN in the list activates that connection and turns autoconnect off on the others. NetworkManager keeps stored secrets when a connection is updated without them (nm-settings-connection.c). Cause not yet read from the phone.
- patches/linux-7.3.5/0046: its message now records the test result and carries Störm's sign-off; the change is the same.

## 2026-12-02 10:11 - Batch IV modem: 0047 tested; why Plasma's mobile data switch fails
- 0047 (Störm): ipa-0047.ko (0046 and 0047; hash 9f2140f5...) installed over the 0046 module in updates/, depmod, power-off and power-on. Endpoints rx 24, tx 2; Lebara connected by itself at boot (WWAN on, autoconnect on); the four IPA lines as before, no error and no CFI failure; five pings over qmapmux0.0, 0% loss, 24 to 44 ms; HTTPS 200 in 0.24 s. No difference from 0046 alone was seen.
- Plasma's switch (Störm's readings): there is one mobile connection, Lebara (password stored, flags 0, autoconnect yes). NetworkManager's log for the failed switch-on (03:34:35): activation of Lebara started, went to need-auth, then "modem-secrets: The connection was modified since activation" and failed with reason no-secrets; the activation through the APN list 14 s later passed need-auth and connected.
- Cause, from the sources: NetworkManager refuses secrets to an activation once the saved connection differs from the copy taken when the activation started, comparing everything but secrets and timestamps (NetworkManager 1.58.1, nm-settings-connection.c, nm_settings_connection_has_unmodified_applied_connection and the get_secrets paths). Plasma's switch-on (plasma-nm 6.8.3, libs/cellular/cellularmodem.cpp, setMobileDataEnabled) sends an update turning the connection's autoconnect back on and starts the activation at once, without waiting for the update; switch-off had turned autoconnect off. The APN list's activation (activateProfile) changes autoconnect only on Plasma's local copies and waits for its roaming step before activating, so nothing changes under it. The code is the same on plasma-nm master (6edeadf, 2 December 2026). A bug for KDE, not for this port.
- patches/linux-7.3.5/0047: its message and the README now record the test result.

## 2026-12-02 10:45 - Plasma: draft fix and bug report for the mobile data switch
- patches/plasma-nm-6.8.3/0001: setMobileDataEnabled() waits for the autoconnect update to finish (QDBusPendingCallWatcher) before activating the connection. Applies to plasma-nm v6.8.3 and master 6edeadf. Not yet compiled or tested.
- docs/upstream/2026-12-02-kde-plasma-nm-mobile-data-switch.md: draft bug report for Störm to file on bugs.kde.org (Störm's choice 936 b: Claude drafts, Störm files and submits the merge request).
- Found while reading for Störm's notes of 10:27, sources read, nothing changed: Plasma Mobile 6.8.3's status bar hides its signal icon only when the internet icon is a mobile one, and that test refers to wirelessStatus, which is defined only inside InternetIndicator.qml (SignalStrengthIndicator.qml line 38; same on master 72bccfc0), so the binding most likely fails and the second icon stays; plasma-nm's ConnectionIcon picks the "-lte" or "-5g" icon with a switch on the exact access-technology value (libs/connectionicon.cpp lines 510-545; same on master), so when the modem reports LTE and 5G NR together the icon carries no technology mark; Plasma's APN form's "Network type" is written to a property that NetworkManager 1.58.1's mobile settings no longer have (nm-setting-gsm.c), and NetworkManager has no APN type either.

## 2026-12-02 10:59 - Batch IV modem: overnight run with 0046; status-bar cause confirmed; speed readings; upstream rules
- Overnight (previous boot, 0046 module, about 03:15 to 10:06): Lebara stayed connected from 03:34:50 until the power-off at 10:06:43; the kernel log holds only the start-up IPA lines (no IPA, modem, crash, watchdog, timeout or suspend lines). The Droidloom fatal lines at 24,693 s and later are Droidloom's own, at power-off.
- Plasma's log (Störm, 10:08 boot) shows "SignalStrengthIndicator.qml:38: ReferenceError: wirelessStatus is not defined", confirming why the second signal icon stays.
- Radio and speed (Störm, about 10:50): LTE RSSI -75 dBm, RSRQ -9 dB, RSRP -103 dBm, SNR 12.0 dB; no 5G readings, while ModemManager lists access technologies lte, 5gnr (signal quality 59 %). Upload over qmapmux0.0 with curl: 4.2 Mbit/s. No receive drops or errors on rmnet_ipa0; 15 send drops. Störm's browser tests: 18.9 down and 4.4 up without the "L", 23.5 up and 6.5 down with it. The curl download test is to be repeated (the pasted line ran 945's command).
- Upstream rules read: NetworkManager's CONTRIBUTING.md (main, f1381c9) lets authors use AI coding assistants but requires them to build, test and explain every line, to write their own commit messages and merge request descriptions, to answer reviews themselves and to certify the licence; its AGENTS.md asks agents to refuse writing those texts, forbids tool trailers and Signed-off-by, asks for disclosure in the merge request, and asks for a concrete problem behind any change. NetworkManager 1.58.1 and main explicitly ignore the deprecated gsm properties network-type and allowed-bands sent over D-Bus (nm-setting-gsm.c), which is why Plasma's "Network type" does nothing. KDE's guidelines (plasma-workspace work item 187) not yet read.

## 2026-12-02 11:32 - Upstream work set aside for Batch VI; Batch IV first set begins (Spacebar, SMS and MMS, GNSS)
- Decided (Störm, 11:16): upstream reports and fixes wait for Batch VI, done in one go; they are collected in the new X1VI Upstream changes doc. At 11:32 Störm had the Tasks doc's "Issues to file" list (14 items) moved there and the doc sorted into networking, Plasma Mobile shell, Droidloom, app bugs, app improvements, touch, mobile size and layout, packaging, platform and processor sections.
- Batch IV's first set (Störm, 11:16): Spacebar, SMS and MMS, GNSS with GeoClue and beaconDB; then calls, call audio, VoLTE, call recording and three-way calling; then VoWiFi, dual SIM, SIM changes and eSIM.
- Readings (Störm): Spacebar is not in Arch's repositories (pacman: not found); the AUR has spacebar 6.3.4-1, last updated about 595 days ago, against KDE's 6.8.3 and 6.8.4 (6.8.4 changes only translations). The modem's location service is now listed: QMI service 16, version 2, node 0 (on 1 December it was not). ModemManager's location capabilities: 3gpp-lac-ci only. GeoClue 2.8.2 runs, with no Wi-Fi service address set and no KDE agent in its whitelist. A 100 MB download over qmapmux0.0 reported 0.0 Mbit/s (to repeat with errors shown).
- Spacebar (source v6.8.3 read): its background service saves each received text in its own database and deletes it from the modem, and collects at start any texts ModemManager still holds; MMS is built in (no mmsd-tng), fetched and sent over the data link's interface and name servers or through the MMS proxy. Lebara's MMS settings: MMSC http://mms.lebara.co.uk/servlets/mms and port 8799 on Lebara's page (Störm's copy), which gives no proxy address; Android's APN list gives the proxy as 212.183.137.12, port 8799.

## 2026-12-02 13:14 - Batch IV first set: Spacebar recipe; GeoClue gets cell and Wi-Fi positions from beaconDB
- Spacebar's signature (Störm's readings): 6.8.3 and 6.8.4 are both signed by EDDSA key FCAB0BE4409158D0DA74C07B9F027EB21F7D0A18, which is a subkey in Bhushan Shah's Plasma release key, found in Arch's plasma-mobile recipe keys (58743C0A93487794BC44ECE873C3D7758E7A544A.asc) and in KDE's release keyring (bshah@key2.asc; ed25519, created 5 November 2026). alarm's GnuPG keyring did not hold the four Plasma keys, so gpg could not check the signature. pacman's PKGBUILD(5): with validpgpkeys set, makepkg accepts only the keys listed, ignores the keyring's trust values, and compares a subkey's primary key.
- packages/arch/spacebar: new recipe for Spacebar 6.8.4 (based on the AUR's 6.3.4-1 by Marcos_Chay), signature checked against the four keys Arch's plasma-mobile recipe pins, sha256 02f63aa5... as downloaded on the phone. Not yet built.
- GeoClue (Störm, 12:57 to 13:00; modem-gps turned off by /etc/geoclue/conf.d/90-pdx245.conf since about 12:25): with Wi-Fi off, a GeoIP fix (25 km) at once, then a cell fix ("3GPP", 854 m) after 11 s in one run and 74 s in another; with Wi-Fi on, a Wi-Fi fix (67 m) and a cell plus Wi-Fi fix (74 m). The 60-second run at 12:26 ended before any cell fix came.
- From GeoClue 2.8.2's source: GeoClue switches ModemManager's cell location on when a location request starts and off when the last one stops (src/gclue-3g.c); on being switched on, ModemManager starts with an empty cell record, filled at its next registration update (ModemManager main, src/mm-iface-modem-location.c), hence the delay. GeoClue asks ModemManager to set a GPS refresh rate on any modem with location (src/gclue-modem-manager.c, try_modem_location), whether or not modem-gps is on, and modem-gps asks for GPS only when ModemManager lists it (src/gclue-modem-gps.c); so the drop-in is not what made the cell source work. Whether the GPS warning still appears is being checked again.
- GeoClue's demo agent (/usr/lib/geoclue-2.0/demos/agent, started at login from /etc/xdg/autostart/geoclue-demo-agent.desktop, installed by geoclue 2.8.2-2): programs outside Flatpak get location without a question; Flatpak apps get a notification asking Yes or No; with no agent running, GeoClue refuses every app after 5 s, because Arch's geoclue.conf whitelists agents (src/gclue-service-client.c; demo/gclue-service-agent.c).

## 2026-12-02 13:50 - Batch IV first set: Spacebar's signature checks out; GeoClue warnings explained; contribution rules read
- Spacebar (Störm): the four Plasma release keys pinned by Arch's plasma-mobile recipe imported into alarm's keyring from that recipe's keys/pgp folder (Jonathan Esk-Riddell, Bhushan Shah, David Edmundson, Marco Martin); gpg on spacebar-6.8.4.tar.xz: "Good signature from Bhushan Shah (KDE)", primary key 58743C0A93487794BC44ECE873C3D7758E7A544A, subkey FCAB0BE4409158D0DA74C07B9F027EB21F7D0A18. A dry run (pacman -Sp --needed) for the recipe's dependencies lists four packages to install: c-ares 1.34.9-1, futuresql 0.1.1-4, kpeople 6.32.0-1, libphonenumber 1:9.0.44-1.
- GeoClue's log since the 12:25 restart, read without process numbers (Störm): "Failed to set GPS refresh rate ... GPS not supported" twice, "enable_agps: assertion 'gclue_modem_manager_get_is_gps_available (GCLUE_MODEM (manager))' failed" twice, "WiFi scan failed" twice, "Failed to connect to avahi service" six times, and "Service not used for 60 seconds. Shutting down" twice. So the GPS warning was there after the drop-in too; the earlier check had filtered out GeoClue's lines along with their five-digit process number. In GeoClue 2.8.2 both GPS messages come from its ModemManager code on any modem with location: it sets a GPS refresh rate without checking for GPS (src/gclue-modem-manager.c, try_modem_location), and calls enable_agps, which asserts that GPS is present, from try_modem and on_mm_modem_state_notify. Both are harmless here. GeoClue quits when unused for 60 s, so each request starts it afresh.
- The drop-in /etc/geoclue/conf.d/90-pdx245.conf is kept for our own GNSS daemon (Störm): with modem-gps on, geoclue.conf makes it the only source for submissions.
- GeoClue's demo agent stays for now; to be revisited with the Location KCM work (Störm, 13:36).
- Contribution rules read for the Upstream doc's rules table: Nura forbids contributions created fully or in part with generative AI tools (its AI policy, Störm's copy); the ArchWiki's AUR submission guidelines (Störm's copy) say nothing on AI and set the rules for adopting an unmaintained AUR package; Arch Linux ARM's PKGBUILDs repository (CONTRIBUTING.md and README.md at 8208aed) says nothing on AI; Euro-Office (DocumentServer f7805ac and its organisation's AI_POLICY.md at d62f28b) allows AI help with disclosure and an Assisted-by trailer on each affected commit; Droidloom's repository (Störm's copy of 1 December) has no contribution guide. KDE's proposed LLM guidelines (plasma-workspace work item 187) could not be found by Störm and are still to be read.

## 2026-12-02 14:10 - Batch IV first set: Spacebar built and installed; why the cell fix waits; KDE's closed LLM draft
- Spacebar (Störm): the four dependencies downloaded first (pacman -Sw) and their contents checked: none holds an install script, a pacman hook, a udev rule, a systemd unit or a file under /etc. The modem held no texts (count 0). spacebar 6.8.4-1 built with makepkg -s in /home/alarm/Dev/pkg-spacebar from the repo at abd50fa (finished 13:57:40; signature and checksum checked by makepkg) and installed with pacman -U. Installed: /usr/bin/spacebar, /usr/lib/spacebar-daemon, /etc/xdg/autostart/org.kde.spacebar.daemon.desktop, /usr/share/applications/org.kde.spacebar.desktop, /usr/share/knotifications6/spacebar.notifyrc; no spacebar-fakeserver. Not yet started.
- Why GeoClue's cell fix waits, in ModemManager 1.24.2 (our build): when the 3GPP location source is switched on, the QMI modem code does nothing more ("Nothing else needed in the QMI side for LAC/CI", src/mm-broadband-modem-qmi.c, shared_qmi_enable_location_gathering_ready), so the cell record stays empty until the next registration update; for the CDMA source the same function re-runs the registration checks "so that we get up to date BS location information". The QMI registration checks fill the record (mm_iface_modem_3gpp_update_location from the serving-system and system-info handling). A small ModemManager change doing the same for 3GPP would give GeoClue the cell at once.
- KDE (Störm's copies): Nate Graham's proposed LLM guidelines (plasma-workspace work item 187) were opened on 19 September 2026 and closed on 21 September, and have since been removed; KDE has published no policy since. Störm's decision: KDE contributions follow that draft (no LLM-written commit messages, merge request descriptions or replies; no Assisted-by tags; human in the loop).
- Nura: the two Nura items wait for Batch VI, in case something can be reported by hand (Störm).
- Spacebar on the AUR is a Batch VI task: ask the maintainer of aur/spacebar to update it with our recipe, adopt it through an orphan request if there is no answer, and/or submit a separate spacebar-git recipe (Störm).

## 2026-12-02 14:35 - Batch IV first set: first text messages with Spacebar; daemon lost; ModemManager location patch
- After a power-off and power-on and login (Störm, from about 14:10): Spacebar's background service was running (/usr/lib/spacebar-daemon, started by its autostart file). ModemManager's text storage: supported sm and me, default me.
- Texts (Störm): a text from another phone arrived, with a notification, and showed in Spacebar (which took a couple of seconds to open); a text sent back from Spacebar arrived at once; tapbacks worked both ways. The daemon's log shows "Message sent successfully" and the message state going to 5 (sent). Afterwards ModemManager still listed one message object. Spacebar deletes received texts from the modem once saved (daemon/channellogger.cpp, handleIncomingMessage), but never deletes the message objects it creates to send (sendMessageSMS creates, sends and follows the state only), so the one left is probably the sent text; to be checked.
- Later Spacebar showed "Unable to connect to messaging daemon", which it shows when the daemon's D-Bus name disappears (src/channelhandler.cpp, QDBusServiceWatcher), so the daemon had most likely ended. Being looked into.
- The app's log shows "MessagesPage.qml:311: Error: Invalid argument passed to formatDate()" four times when the text was sent: the date headers call Qt.formatDate on the list's section value, which is a string (6.8.4; the same line on master).
- patches/modemmanager-1.24.2/0002 and packages/arch/modemmanager (pkgrel 2.2): when the 3GPP location source is enabled on a QMI modem, re-run the registration checks, as ModemManager already does for the CDMA source, so that the cell is filled in at once. Checked to apply to 1.24.2; not yet built.

## 2026-12-02 15:05 - Batch IV first set: Spacebar's background service crashed; fix written; ModemManager 1.24.2-2.2 built
- The background service (pid 1634) was aborted at 14:20:27 with SIGABRT; its last log line is glibc's "malloc(): unaligned tcache chunk detected", i.e. the heap had been corrupted; systemd-coredump kept a core (not to be sent). Started again by hand at about 14:37 (systemd-run --user, unit spacebar-daemon-test), and the app reconnected (Störm).
- ModemManager held two message objects, both sent: the text and the tapback Spacebar had sent. Spacebar never deletes the objects it creates to send.
- Likely cause, from the source (6.8.4 and master ae286ed): sendTapbackHandler() calls the coroutine handleTapbackReaction() without co_await, passing its local message by reference and a temporary string. handleTapbackReaction() suspends in saveTapback() on a database query; sendTapbackHandler() then sends the tapback with blocking D-Bus calls and returns, freeing message and the temporary. QCoro 0.13 keeps an unawaited coroutine running until it finishes (impl/taskbase.h, impl/taskfinalsuspend.h), so saveTapback() later reads both and writes message.id into freed memory. To be confirmed with the log and the core's backtrace.
- patches/spacebar-6.8.4/0001 and packages/arch/spacebar (pkgrel 2): await that call. Checked to apply to 6.8.4; not yet built.
- Other findings (Störm): tapbacks sent from Spacebar show on the message at both ends; tapbacks received show as a separate message (Spacebar recognises only the six English "Loved/Liked/Disliked/Laughed at/Emphasized/Questioned “…”" forms, daemon/channellogger.h). Notification sound: "Failed to play sound with canberra: File or data not found"; spacebar.notifyrc asks for Oxygen-Im-Nudge.ogg from the Oxygen sound theme. At its start the service also logs "Could not connect org.freedesktop.DBus.Properties to onPropertiesChanged" and a harmless "No query" error before its first database migration.
- ModemManager 1.24.2-2.2 (with 0002) built on the phone (finished 14:37:34); not yet installed.

## 2026-12-02 15:25 - Batch IV first set: ModemManager 1.24.2-2.2 installed; Spacebar crashed again; second cause found
- ModemManager 1.24.2-2.2 installed and restarted (Störm, about 14:50): modem connected, Lebara back, and Spacebar's service (started by hand) survived the restart; the two sent message objects were gone after it. A 60-second GeoClue run with Wi-Fi off at 14:52 still gave only the GeoIP fix; whether ModemManager now fills the cell at once, and what GeoClue did, are being checked.
- First crash, read from its log and backtrace (Störm): at 14:20:10 the tapback was saved (UPDATE Messages SET tapbacks); at 14:20:27 an incoming message was stored, and glibc then aborted in malloc inside libphonenumber's PhoneNumberUtil::Parse, called from the daemon out of Qt's posted-event loop.
- Spacebar 6.8.4-2 (with 0001) built at 14:57:15 and installed; service started by hand. Incoming tapbacks from Google Messages arrived as separate messages: in notifications, and in the open conversation only after leaving it and coming back. Sending a tapback crashed the service again at 15:01:06 (SIGABRT).
- Second cause: sendTapback(), a D-Bus method, calls the coroutine sendTapbackHandler() without awaiting it, and sendTapbackHandler() takes its arguments by reference, so after its first suspension it reads the D-Bus call's freed strings; a tapback not found in TAPBACK_KEYS then indexes past the end of TAPBACK_ADDED and TAPBACK_REMOVED. patches/spacebar-6.8.4/0002 and packages/arch/spacebar (pkgrel 3): take the arguments by value. Checked to apply after 0001; not yet built.
- Google Messages (Störm): a reaction arrives as the emoji, "to" and the quoted message, and any emoji can be used; Spacebar offers six.
- Also from Störm, not yet looked into: Plasma's "choose application" dialog is too big for the screen (no scrolling, its buttons out of sight); sending several images over Bluetooth from the phone to the laptop sends the first and then fails, while one at a time works.

## 2026-12-02 15:45 - Batch IV first set: the ModemManager patch fills the cell at once; Spacebar 6.8.4-3 survives tapbacks
- ModemManager 1.24.2-2.2 (Störm, about 15:25): three seconds after the 3GPP location source was switched on by hand, the operator code, tracking area code and cell id were all filled in (location area code zero, as usual on LTE); before the patch the record stayed empty until the next registration update. Read with values hidden.
- GeoClue nevertheless gave only the GeoIP fix in a 90-second run with Wi-Fi off, carrying the 14:52 timestamp of the previous run, and logged no failed query. Whether beaconDB knows the cell the phone is on now is the next check: a query built as GeoClue builds it (src/gclue-mozilla.c), printing only the HTTP status, the accuracy and any fallback.
- Spacebar 6.8.4-3 (0001 and 0002) built at 15:22:57; the service was started by hand and tapbacks were sent and received without a crash (Störm). Received messages and tapbacks show in notifications but appear in the open conversation only after leaving it and coming back; possibly because the conversation stays connected to the D-Bus interface of a service instance that has since restarted (src/channelhandler.cpp, src/messagemodel.cpp), to be tested with a freshly started app.
- Google Messages puts the reacted-to message in straight single quotes (Störm).
- Sound sets: ocean-sound-theme 6.8.3-1 is installed, oxygen-sounds is not; Spacebar's notification names an Oxygen sound file. Störm's choice: use Plasma's own sound theme, and report the fixed sound as a Spacebar bug.
- The "Choose Application" window (Störm's screenshots) is wider than the screen: its grid of applications is cut off at the left, with no sideways scrolling and no buttons in sight; it is most likely xdg-desktop-portal-kde's application chooser. Android apps from Droidloom appear twice each in it.

## 2026-12-03 01:15 - USB link outage (S54) after host-mode use; repeater tuning compared with Sony's; charge limit
- 2 December, evening (Störm): no SSH over USB for about four hours after the phone ran flat at 20:49 while powering the OnePlus as USB host. The laptop logged error -71 and "unable to enumerate USB device" on every port and cable tried; at 23:34:50 to 23:34:53 it set the phone up three times, each dropped within a second (cdc_ncm "bind() failure" at the last). Restarts did not help; fastboot mode enumerated normally; the OnePlus enumerates on the same port and cable. The phone's ep0 time-outs came in one failing start-up but not in the next, so they are not the cause. The link came back at 00:31 on 3 December, at 84 % while charging at 1.32 A, and has held since. Cause not pinned; recorded under S54 in the Config doc.
- On 2 December SSH worked all day, including while charging at 1.1 to 1.2 A from 67 % and with the battery full. At 01:00 the laptop's port offered 3 A by Power Delivery, against a 1.5 A input limit on 30 November.
- The eUSB2 repeater tuning in our device tree (HS transmit amplitude 0xf, squelch 0x3, pre-emphasis 0x7, disconnect threshold 0x6) is Sony's Xperia 1 V tuning (sonyxperiadev/kernel-copyleft-dts, branch 67.2.A.3.xxx, kalama-yodo-common.dtsi), carried over from the base device tree. Sony's Xperia 1 VI build uses Qualcomm's SM8650 QRD values instead (pineapple-qrd.dtsi, included by pineapple-asahi-pdx245_generic-overlay.dts; branches 69.0, 69.1 and 69.2): amplitude 0xd, squelch 0x2, pre-emphasis 0x7, disconnect threshold 0x6, eUSB slew 0x00. Sony's driver (kernel-copyleft 69.2.A.2.xxx, repeater-qti-pmic-eusb2.c) and ours (phy-qcom-eusb2-repeater.c) both write these as whole registers. A candidate for S54, not yet tested.
- Charge limit: the charger firmware reported 70 to 80 % but charged to 100 %. 80 was written to charge_control_end_threshold at about 01:05 (before-state saved on the phone); the status then read "Full" at 97 % with 0.81 A still flowing in. Whether charging stops is being checked.

## 2026-12-03 02:15 - Batch IV first set resumed: beaconDB knows the cell; Spacebar holds; the charge limit holds on the laptop only
- beaconDB, queried by hand as GeoClue builds the query (src/gclue-mozilla.c; cell values not printed): HTTP 200, accuracy 854 m, no fallback. So beaconDB knows the cell the phone is on, and GeoClue's GeoIP-only results of 2 December are not explained by beaconDB. GeoClue itself is next.
- Spacebar 6.8.4-3: no crash since 15:20 on 2 December (coredumpctl). With the app closed and started afresh, a text and a reaction from another phone appeared in the open conversation at once (Störm), so the open conversation fails to update only after the background service has restarted under a running app, which fits the suspected cause (src/channelhandler.cpp, src/messagemodel.cpp).
- Notification sound: KNotifications (master a99b23e, src/notifybyaudio.cpp) plays the notifyrc's Sound as a freedesktop sound event from the sound theme set in Plasma (Ocean by default) and falls back to a file in the sounds folders; Spacebar's notifyrc names Oxygen-Im-Nudge.ogg, which the installed Ocean theme does not have. User settings in ~/.config/spacebar.notifyrc are read before the packaged file (src/knotifyconfig.cpp). Ocean has message-new-instant.
- Charge limit (80 % written at about 01:05): on the laptop's port (5 V) the phone stopped charging at 97 % and draws about 0.45 A for itself; on the wall charger (Power Delivery at 9.9 V) it kept charging, 1.6 A into the battery at 98 % with the status reading "Full" (01:30 to 02:05; Störm's in-line meter agrees with both readings).

## 2026-12-03 02:35 - Correction on GeoClue; Spacebar's sound set; duplicate app entries
- Correction to 02:15: GeoClue did give cell fixes on 2 December before ModemManager 1.24.2-2.2 was installed: at 12:26 to 13:00 a "3GPP" fix of 854 m (Workspace, GeoClue entry), the same accuracy beaconDB gave tonight. The GeoIP-only runs came after 2.2 was installed (about 14:50): at 14:52 and 15:25. So our ModemManager patch 0002, or its timing, is the lead; not yet tested. GeoClue reads the cell once when its location setup completes and again on every change of ModemManager's Location property (src/gclue-modem-manager.c, on_modem_location_setup and on_location_changed).
- Spacebar's notification sound: /home/alarm/.config/spacebar.notifyrc written (Störm, about 02:18) with [Event/incomingMessage] Sound=message-new-instant; the background service restarted by hand (systemd-run --user, unit spacebar-daemon-ocean, until the next login); an incoming text played the sound and the service logged no sound errors.
- Android apps installed only in Droidloom appear once in Plasma's launcher but twice in the Choose Application window. Mubi and Netflix each have two desktop files in ~/.local/share/applications: Droidloom's own (droidloom-<id>.desktop, written by droidloom-applications) and one named after the package (com.mubi.desktop, com.netflix.mediaclient.desktop), whose origin is not yet known.

## 2026-12-03 02:50 - Correction: the duplicate app entries are our own hidden launchers
- Correction to 02:35: the second desktop file per Droidloom app (com.mubi.desktop, written 20 November 2026 15:48) carries NoDisplay=true and X-Pdx245-AppIdLink=true. It is one of the hidden launchers our script /home/alarm/.local/bin/droidloom-appid-links writes for each Droidloom app, named after the package, so that Plasma Mobile's task switcher can match Droidloom's windows to an icon (Config doc, Arch table, 19 November 2026; Workspace S62). Plasma's launcher honours NoDisplay; the Choose Application window lists those entries anyway.
- Charge-limit and Spacebar-sound changes recorded in the Config doc's Arch table.

## 2026-12-03 03:15 - Batch IV first set: MMS sends reach the MMSC and are refused; receiving fails at decoding; a second Spacebar crash
- Settings in Spacebar (Störm): MMSC http://mms.lebara.co.uk/servlets/mms, proxy 212.183.137.12, port 8799, automatic download on. Lebara's own page gives the MMSC and port 8799 but no proxy; on Android's APN form the MMS port is the proxy's port.
- Sending (Xperia to OnePlus), with the proxy: Spacebar logged "Message Failed Invalid Address", the MMSC's answer, twice; so the transfer through Lebara's proxy works and the MMSC refuses the message. Spacebar writes the From header as the own number plus "/TYPE=PLMN" (lib/mms/mms.cpp, master ae286ed), so with no own number known it sends "/TYPE=PLMN" alone instead of the insert-address token its encoder would use for an empty sender; whether the modem reports an own number is the next check. Spacebar also logs "Message sent successfully" before an MMS goes out, because the MMS send is not awaited.
- Without the proxy: Spacebar's service aborted ("munmap_chunk(): invalid pointer"; core dumped at 02:50:44; the crashing thread runs Spacebar's c-ares callback inside ares_process). Cause, from the source (daemon/ecurl.cpp, aresResolveCallback): for every address after the first it strcat()s onto the buffer strdup() made for the first, writing past its end; the MMSC name resolved to two addresses. The MMSC name resolves on public DNS to Lebara's website, so the proxy is needed anyway.
- Receiving (OnePlus to Xperia): two notifications arrived as data messages (02:42:50, 02:46:17) and Spacebar logged "Unknown message type", i.e. its decoder (Mms::decodeNotification) gave up; it keeps a copy of each undecoded notification in ~/.local/share/spacebar/notifications for inspection.
- Hardware doc, modem row: mobile data recorded (speedtest.net on a bus, 2 December: 152.30 Mbit/s down, 17.55 up, ping 28 ms); earlier wording moved to the Notes column.

## 2026-12-03 03:35 - Batch IV first set: MMS causes confirmed; Spacebar 6.8.4-4 recipe with three MMS patches
- The modem reports no own number (mmcli: own-numbers "--"), so Spacebar's MMS sender went out as "/TYPE=PLMN" alone.
- The undecoded notifications (kept by Spacebar in ~/.local/share/spacebar/notifications) are well formed WSP pushes: transaction id, 06, a 58-byte header block (content type as text, then Authorization, X-Wap-Application-Id "af 84", and "8d f0 c3 93"), and the MMS headers from byte 61 ("8c 82 98", m-notification-ind, then the transaction id). Spacebar started reading at byte 59 (0xc3) and stopped: an off-by-two in Mms::decodeNotification that works by chance when the push headers end in "af 84".
- Checks: no report of these three bugs found; Alpine's spacebar 6.8.4 recipe (Nura's base) carries no patches; lib/mms/mms.cpp, daemon/channellogger.cpp and lib/telephonySupport/modemcontroller.cpp are the same in 6.8.4 (v6.8.4, fc530b2, KDE's GitHub mirror) and master; daemon/ecurl.cpp in 6.8.4 has two further faults on the no-proxy path that master has fixed.
- patches/spacebar-6.8.4/0003 (decode from the end of the push headers), 0004 (an empty sender for the MMSC to fill in when the own number is unknown) and 0005 (the no-proxy lookup: first address only, plus master's two fixes); checked to apply in order after 0001 and 0002. packages/arch/spacebar pkgrel 4. Not yet built.

## 2026-12-03 04:00 - Spacebar 6.8.4-4 on the phone: MMS sending works, incoming notices are decoded, downloading is blocked
- spacebar 6.8.4-4 built on the phone (makepkg finished 03:32:14) and installed with pacman; the background service restarted on it.
- Sending (Xperia to OnePlus, picture, proxy set): arrived and opened on the OnePlus (Störm), so patch 0004 (empty sender when the own number is unknown) is accepted by Lebara's MMSC. Slow to send and arrive; not yet measured.
- Receiving (OnePlus to Xperia: a GIF, a sticker and a JPEG): all three now appear as MMS download notices with size and expiry (patch 0003 works), but none downloaded by itself, and tapping a notice does nothing (Störm).
- Tapping: in Spacebar's message page (src/contents/ui/MessagesPage.qml, lines 431 to 449 in 6.8.4, same in master) the notice's tap area is a MouseArea inside a RowLayout with its width and height bound to the row; the layout overrides both and sizes it 0 by 0. Checked with Qt 6.12.0 (offscreen) on a reduced copy of the message bubble: taps across the notice reach the bubble's own tap area and never the download; a TapHandler in its place receives them, and with long presses passed on, the bubble's menu still opens.
- Automatic download: a candidate, not yet confirmed. ChannelLogger's m_dataConnected (daemon/channellogger.h, line 111) has no starting value and is only set when the bearer's connected or suspended state changes or the modem's state changes to connected (lib/telephonySupport/modemcontroller.cpp). ModemManagerQt announces bearers that already exist when the service starts (src/modem.cpp, initializeBearers; KDE's GitHub mirror, 4cadf37), so Spacebar learns the interface name, which the send path uses, but not the connected state, which the download path checks. The service was restarted with mobile data already up. Unchanged since MMS support was added (79d4582, November 2021). The service's log is next.
- Saving: Spacebar saves attachments from the message's long-press menu ("Save attachment") into the Downloads folder, without confirmation and ignoring a failed copy (src/messagemodel.cpp, saveAttachments); the full-screen picture view (src/contents/ui/PreviewPage.qml) has only a Back button. Not yet tried on the phone.
- Checks: KDE bug 508137 (MMS download fails; Mobian on AT&T, and spacebar 6.5.5 on Nura; open, no logs). Debian packages spacebar 6.7.4 (salsa.debian.org/qt-kde-team/kde/spacebar); its patches not yet read.

## 2026-12-03 04:45 - Plasma Mobile shell froze; data collected, not yet analysed
- About 04:00 to 04:17 (Störm): the shell slowed, then stopped responding. The home screen, the quick launch bar, notifications, and the search and app-list gestures do nothing, and only the wallpaper shows; the task switcher, the status bar and KWin's virtual-desktop view still work.
- plasmashell (running since boot, 23:30:48 on 2 December), at about 04:28: state running, resident memory about 4.4 GiB. The phone had 10.7 GiB in total, 417 MiB free, 1.7 GiB available and 3.1 GiB of swap in use; kwin_wayland about 265 MiB.
- The shell's log (6310 lines in the 6 hours to 04:29) ends with "Assigning an object to a signal handler is deprecated" for a new QQuickSequentialAnimation object about once a second.
- Kernel log, last 6 hours: no out-of-memory kills, hung tasks or GPU hangs; the only lines the search matched were Droidloom's.
- No shell crash tonight: the latest plasmashell core dump is from 1 December 03:03 (SIGABRT raised inside libc while Qt's QObject::event handled a posted event). A SIGABRT sent to the frozen shell after 04:29 changed nothing visible, and no new core dump was listed straight after.
- Saved on the phone in /home/alarm/Dev/copies: plasmashell-log-2026-12-03.txt, kernel-shell-2026-12-03.txt, and plasmashell-crash-2026-12-03.txt and plasmashell-hang-2026-12-03.txt (both hold the 1 December dump).

## 2026-12-03 11:50 - Shell freeze of 3 December: the runaway was in the notification list
- The SIGABRT sent to the frozen shell (PID 1209) did produce a core dump, written at 04:38:52 (609.9 MB compressed); the shell then came back by itself (Störm). At about 11:30 no plasmashell process was running; why is being checked.
- The warning filling the log ("Assigning an object to a signal handler is deprecated ... QQuickSequentialAnimation") is printed by Qt once for each object created through such an assignment (qtdeclarative, src/qml/qml/qqmlobjectcreator.cpp, setPropertyBinding). In Plasma Mobile 6.8.4 the only such assignment is in the notification list's delegate (components/mobileshell/qml/widgets/notifications/NotificationsWidget.qml, line 326, ListView.onRemove: SequentialAnimation; none found in current plasma-workspace, libplasma, kirigami, plasma-nm or plasma-pa). So each warning is one notification entry being created.
- Count (log saved on the phone): 7 at 00:50:48 (the action drawer opened), 1 at 02:27:16, 3 at 03:31:23 to 24, then 5951 from 04:11: 54 in the minute from 04:11, 1916 from 04:12, then fewer each minute down to 46 from 04:29. The burst began just after "Initialized overlay successfully" at 04:11:59 (the panel raised over the lock screen; components/raiselockscreenplugin). Thousands of entries for a handful of notifications points to the list rebuilding its entries in a loop, slowing as memory filled; not yet proven.
- Precedent on the desktop: KDE bug 460895 (plasmashell uses all RAM; the notification list repeatedly destroyed and relaid out its entries) was fixed for Plasma 6.1, last by giving the notification thumbnail a fixed height (plasma-workspace 1cfa672b, "notifications/ThumbnailStrip.qml: Set thumbnail to fixed size"). Plasma Mobile has its own ThumbnailStrip.qml, which in 6.8.4 and master still sizes the thumbnail from its width and the picture's aspect ratio, and its notification list takes its height from its own contents (NotificationsWidget.qml, listHeight and height). A lead, not yet tested.
- KDE bug 513012 (desktop notification memory runaway) was fixed in Qt 6.10.3; the phone has qt6-declarative 6.12.1.

## 2026-12-03 13:45 - Shell: the frozen shell was building view entries; a second shell crash at 12:43; printing set up; settings-app module filter read
- The frozen shell's dump (PID 1209; SIGABRT sent at 04:34:50, dump written by 04:38:52): its main thread was inside QQuickWindowPrivate::polishItems, creating QML items through a delegate model and QQmlIncubator (libQt6QmlModels), then completing a Repeater and controls (QQuickControl::componentComplete, Kirigami's platform theme). A view laying itself out and building entries, which fits the notification-list loop of 11:50; the frames between polishItems and the delegate model have no names, so the dump alone does not name the view.
- Restarts: the shell restarted at 04:38:53 and was stopped at 04:39:11; the next start, 11:30:27, is under a new user manager (systemd[1098], before [1106]), so the session or the phone was restarted in between. That is why no shell process showed at the check just before 11:30.
- 04:08 to 04:14: no NetworkManager or ModemManager state changes, so mobile data was not switched then. kwin_wayland logged input lag from 04:12:06 and no reply from the shell to its action-drawer query at 04:12:24; ten apps closed between 04:12:40 and 04:13:44.
- At 12:43:23 the shell aborted (SIGABRT, core dumped) and systemd restarted it, after a freeze of about a minute while the desktop System Settings app was open (Störm). Memory peak 770.8 MB, so not the runaway; no MMS activity. Its stack is next.
- Versions on the phone: plasma-mobile 6.8.3, plasma-workspace 6.8.3, kirigami 6.32.0, qt6-declarative 6.12.1. The notification code did not change between plasma-mobile 6.8.3 and 6.8.4. Alpine's plasma-mobile 6.8.4 recipe carries no patches.
- Printing (Störm): cups 2.4.20 with print-manager, system-config-printer, cups-pdf, foomatic-db, ipp-usb and colord; cups.service enabled; alarm added to lp. Recorded in the Workspace doc (new Printing section).
- Plasma Mobile's settings app (plasma-settings master a0fddcf, src/modulesmodel.cpp, src/module.cpp, src/main.cpp): it loads only QML modules (KQuickConfigModuleLoader) from the kcms, plasma/kcms and plasma/kcms/systemsettings plugin folders. Without "Show Modules for All Platforms" a module is listed only if its form factors include all, phone or handset (the session sets PLASMA_PLATFORM=phone:handset, plasma-mobile bin/startplasmamobile.in) and it reports itself relevant. The switch is not saved. The launcher's "-x all" affects only --list.

## 2026-12-03 14:30 - Shell crash of 12:43 is a double free; both shell incidents began as quick settings opened; printing checked; settings docs
- 12:42:57: plasmashell logged glibc's "double free or corruption (out)" and aborted; systemd restarted it at 12:43:23. Its main-thread stack (libc abort, then QObject::event from QCoreApplicationPrivate::sendPostedEvents) has the same frames and offsets as the shell crash of 1 December 03:03, so the same fault: an object freed twice, or a damaged heap, met while Qt handled a queued event. No notification-list warnings in 12:35 to 12:44.
- "Initialized overlay successfully" is printed whenever the action drawer's window gets a new surface role, that is when quick settings is shown (plasma-mobile components/raiselockscreenplugin/raiselockscreen.cpp, setOverlay, 6.8.3). It came at 04:11:59, just before the runaway, and at 12:42:56, one second before the double free.
- Printing checked against the Arch wiki's CUPS page (copied by Störm): install and service as advised; the lp group and cups-browsed are not needed; foomatic-db works only through foomatic-db-engine (not installed); the paper size defaults to Letter (/etc/papersize); network discovery needs avahi-daemon running and .local name resolution (avahi installed but inactive, nss-mdns not installed). No /sys/bus/thunderbolt on the phone.
- Settings: plasma-settings 26.08.3 and systemsettings 6.8.3 on the phone. Sixteen QWidget settings pages are installed; Mobile Settings cannot show them. Date & Time and Task Switching are ported to QML for Plasma 6.9 (KDE blog, 14 November 2026); plasma-nm has a QML connection editor behind BUILD_EDITORQML, off by default. plasma-nm's mobile Wi-Fi page offers networks, hidden and custom connections, security types, IPv4 (automatic or manual, with DNS) and QR sharing; the desktop editor also has IPv6, VPN (WireGuard), wired, bond, bridge, VLAN, team, PPPoE and others (libs/editor/settings).
- Docs: Workspace Printing section and its check result; Config doc Arch table, cups.service and lp group rows; Upstream doc, three settings rows.

## 2026-12-03 15:00 - 1 December crash matches; notification test inconclusive; Wi-Fi switch loop found in the code; settings launcher works; Thunderbolt removed
- 1 December 03:03:09: three notification-list entries were created in the same second, then "double free or corruption (out)". So two of the three shell incidents involve the notification list directly (04:11 runaway, 1 December double free); the 12:42 double free came one second after quick settings opened, with no entries created.
- Test with notifications sent by hand (14:17 onwards): a plain one and one carrying a 5120x2880 PNG; quick settings opened after each. No list-entry warnings in the 3-minute windows read; shell memory 571,740 KB at the start, 571,772 after the plain test and 599,592 after the picture test. The drawer's model keeps expired notifications (showExpired, showDismissed), so the count needs a wider window; to repeat.
- Wi-Fi switch in the mobile Wi-Fi page (plasma-nm 6.8.3 and master, kcms/kcm_wifi_mobile/ui/main.qml): it calls enableWireless(checked) in onCheckedChanged and then rebinds checked to the actual state, so every state change NetworkManager reports calls enableWireless again; a feedback loop that fits Störm's report (the Wi-Fi indicator flashing on and off after switching on in Settings) and KDE bugs 515489 and 515490. The mobile-data switch in kcm_cellularnetwork guards against this. To be confirmed in NetworkManager's log.
- Mobile Settings launcher copy (Exec=env PLASMA_PLATFORM=phone:handset:desktop plasma-settings -x all %u): all pages show from the app grid except Mouse & Touchpad, Game Controller and Drawing Tablet (no such devices); not from the quick-settings shortcut, as expected (Störm).
- plasma-thunderbolt and bolt removed (Störm). /etc/papersize holds only its comment line; LANG and LANGUAGE are already en_GB.
- Automatic brightness: Plasma has it since 6.6 in KWin ("Automatically adapt to environment"), needing a light sensor through qt6-sensors and iio-sensor-proxy (KDE bug 502122). Sony's device tree (pineapple-asahi-common.dtsi) names an ALS/proximity interrupt (GPIO 64) and a sensor I2C bus (GPIO 196 and 197) marked "Don't set here". Whether Linux sees the sensor is next.
- Docs: Workspace, new Settings pages section and the Thunderbolt removal; Upstream, five task rows (Spell Check, KDE Wallet, Recent Files, mobile Wi-Fi features, mobile Energy features).
