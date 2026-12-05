# Kernel K15 and its image: rundown (Roadmap 34), draft

Authors of this note: Störm (spoorun) assisted by Claude, 5 December 2026,
overnight. A rundown for Störm to read before any step; nothing here has
been built into a kernel, flashed or run on the phone. The draft patches
are in `patches/k15-drafts/` (README there).

## 1. What K15 would be

Linux 7.3.5 with the current series (0001-01 to 0048), the 13 drafts
0049 to 0061, and kernel settings with a release name of its own,
`7.3.5-sm8650-k15`, so its modules live in their own folder and K14d's
stay untouched. Built and packed without Nura.

Already in the series and waiting for this kernel: 0046 and 0047 (modem
data endpoints and statistics sizes; tested on 2 December 2026 as a lone
ipa.ko) and 0048 (Wi-Fi scan priority; not yet tested).

## 2. The items

### 34a Modem restart fix (draft 0049)

- What happens: stopping the modem resets the phone. Trace of 1 December
  2026 (status log): the modem accepts the shutdown, the first secure
  shutdown call returns -EINVAL after 100 ms, the polled retries get
  -EINVAL seven more times, and the phone resets about 0.1 s after the last
  one.
- Mainline 7.3.5: qcom_scm votes the crypto engine's path to memory
  (aggre2_noc MASTER_CRYPTO to EBI1) at peak bandwidth only, and only inside
  each call; between the polled calls there is no vote.
- Sony's kernel (sonyxperiadev/kernel, aosp/K.P.4.0.r1, e0751db,
  qcom_q6v5_pas.c adsp_stop): sets its crypto_ddr path to full average and
  peak bandwidth before the first shutdown call and drops it only after the
  last; if the shutdown still fails, it panics.
- Draft: qcom_scm gains a hold (full average and peak) that lasts across
  calls; the remote-processor stop takes it from the first shutdown call to
  the last. No device tree change: the SCM node already names the same
  path. Compiles; untested.
- Online check: no upstream discussion of this vote at shutdown found;
  the 2022 decrypt-shutdown thread (Sibi Sankar, read whole) does not
  mention it.
- Test: start the modem, `echo stop` to its remoteproc state, watch whether
  the phone stays up and what the stop returns. If it still resets: an
  unclean restart (sync first); nothing on internal storage is written.
- Decision needed: on 1 December 2026 Störm decided a separate modem test
  kernel with this change only. K15 now carries it with everything else.

### 34b USB link drops: repeater tuning (drafts 0050 to 0052, 0059)

- Sony's Xperia 1 VI build sets no repeater tuning of its own; it takes
  Qualcomm's SM8650 QRD list (pineapple-qrd.dtsi): amplitude 0xd, squelch
  0x2, pre-emphasis 0x7, disconnect threshold 0x6, eUSB slew 0x00. Ours
  (from the Xperia 1 V) is amplitude 0xf, squelch 0x3 (driver default),
  pre-emphasis 0x7, disconnect 0x6, slew untouched.
- Mainline has no slew property: 0050 and 0051 add one. 0052 (test only)
  prints the five values in use and offers a switch back to the old values
  at run time or on the boot line, as Tasks 17 asks.
- Not known: whether the repeater is set up again at each cable plug; the
  log line will show it.
- Test: several days, charging from below 70 %, one host-mode session;
  note drop times; then the same with the switch set.

### 34c Headphone codec PX supply (draft 0058)

Sony's PX supply is L15B at 1.8 V (pineapple-audio-qrd.dtsi), already on;
the line only names it. With it, the 75 mV headphone threshold agreed on
24 November 2026 (Tasks 44).

### 34d Vibration fix (draft 0053)

The playback call took a lock that may sleep while the input layer holds a
spinlock (36 "scheduling while atomic" reports on 24 November 2026). The
draft hands the effect to the worker without a lock, as mainline's
cs40l50 driver does (checked in 7.3.5). After K15 the driver can load
again: the block file /etc/modprobe.d/pdx245-no-vibration.conf goes. The
strength and timing changes for short taps (S77) were put after K15 on 21
and 22 November 2026.

### 34e Slow Wi-Fi scan

Only 0048 (already in the series). A public report (WLAN-Pi kernel issue
56, read whole; kernel 7.3.0-rc4) measures a full scan on this chip at
13.6 s against 3.6 s on an Intel BE200, cause not found; our first scan
takes about 14 s. So 0048 may not shorten the scan itself. Measure the
connect time and per-band scan time before and after; dwell-time and 6 GHz
work only if still slow.

### 34f Cameras, NFC and fingerprint: recognition only (drafts 0056, 0060, 0061)

- NFC: the bus at a80000 at 1 MHz and the chip at 0x28 for nxp-nci
  (interrupt 75, enable 34), as Sony's tree; GPIOs 32 to 35 no longer
  reserved, since Sony's own kernel drives them. Unknown: whether nxp-nci
  runs this chip (very likely SN220); the clock-request line (35) has no
  counterpart in the mainline driver. Sony's pin list also names GPIO 155
  NFC_COLD_RST, not in Sony's NFC node; not described.
- Cameras: the camera power chip SLG51000 at 0x75 on hub bus 4, as Sony's
  tree, with its chip select (PM8550VS_D GPIO 4) and input 7 (an external
  buck-boost on PM8550VE GPIO 8); its driver is switched on. The four
  sensors have no mainline drivers, so they cannot be recognised; that
  stays Batch V 9. The camera buses (CCI) are left off: without sensor
  drivers they show nothing.
- Fingerprint: runs from the secure world (Egis's trusted app); nothing in
  the kernel or device tree helps now. The Qualcomm TEE driver is already
  built (QCOMTEE, module); whether it loads is a reading after K15.

### 34g Voice session

marble-call-audio's generic patches touch one built-in file (GPR, 0001)
and otherwise sound modules only. K15 carries 0001 unchanged (draft 0054);
the rest (0002 to 0005, 0011, our board patch) are ported during the voice
session work and installed as modules built from the K15 tree, as ipa.ko
was, with no new flash. On 7.3.5, 0001 and 0002 apply; 0003 and 0011 do
not (7.3.5 already has a newer form of the code they change).

### 34h eSIM

No kernel or device tree change found. Sony's pin names put the physical
tray on UIM1 (with a level shifter) and the eSIM on UIM2; both are
modem-owned ("Follow QC"), and Sony's tree has no eSIM power line. The one
Linux-side suspect is a supply that Linux turns off as unused: one start
with `regulator_ignore_unused` added to the boot line (clocks and power
domains are already exempt there), then the slot status. If slot 2 then
answers, the supply is found from the regulator summary.

### Items gathered from the Roadmap and Tasks

- Microphones (draft 0055): as Sony's VA macro driver (0a96566), a 40 ms
  mute after the decimator starts (adjustable) and the high-pass filter back
  from 150 Hz to its 4 Hz reset value after 300 ms. Mainline's TX macro
  already does both; the VA macro had only the comments.
- Clock driver built in (agreed). RTC_HCTOSYS is already off.
- CFI enforcing: needs a reading of the kernel log for CFI failures first.
- Test regulator driver as a module: for the L2G test (Tasks 4) and camera
  supply tests. The l2g-test node then binds at start; it sends nothing
  until written.
- Patch 0001-09 (panel power cycle that does nothing; Tasks 29): could be
  dropped; not done in the drafts.
- "Batch IV kernel settings": no list under that name was found.
- Regulator check against Sony: L2B and L14B ask 3.008 V where Sony's Asahi
  files ask 3.3 V (pineapple-asahi-common.dtsi). L14B is the touch
  controller's high-voltage supply in Sony's tree (somc-asahi-display.dtsi,
  ts_vddh-supply; its input/output supply is L4B, which our tree does not
  describe); with min and max equal, Linux asks 3.008 V for it at start.
  No user of L2B was found in Sony's Asahi files. Several buck minimums are
  lower in Sony's tree. Left as they are in the drafts; for Störm to
  decide.
- Schema check (`make CHECK_DTBS=y`, dtschema 2026.9): 17 messages, all on
  parts that were already there (the board's compatible not in the binding
  list, the vibration chip without a binding, four pin states in an older
  form, the L2G test node); none on the new nodes.

## 3. Device tree written in our own form (draft 0057)

- Done as decided on 3 December 2026: the whole tree written again in our
  own order and words, each value checked against Sony's tree.
- Proof of no change: both compiled trees decoded and compared node by
  node, with phandles followed to the nodes they name. The only differences
  are four regulator names made to match their labels. The K15 changes then
  follow as their own patches (0058 to 0061), each compared the same way.
- Four checks: online, another pdx245 mainline tree exists (samcday/linux
  pull request 25, open draft of 23 to 29 September 2026, from the LineageOS
  device trees, untested on hardware, same file name and compatible, not
  submitted); Igor Belwon (BotchedRPR) maintains LineageOS for this phone,
  and no sign was found of him sending a mainline tree. Kernel rules for
  assisted patches (coding-assistants.rst and generated-content.rst, read
  whole): no Signed-off-by from the assistant; attribution as
  `Assisted-by: LLM [tools]`; the human submitter must understand and
  defend all of it. Sony's sources: as above.
- Open: the licence line (kept GPL-2.0 OR BSD-3-Clause) and the credit
  wording for Igor.

## 4. The image without Nura

- Today: the K14d kernel and device tree were placed by hand
  (/boot/pdx245/vmlinuz and /boot/dtbs/qcom/...); the device package's
  mkinitcpio preset and post hook pack /boot/pdx245/boot.img and check it;
  boot_a is written with fastboot from the laptop only.
- K15 needs a kernel package. Proposal: an Arch package that installs the
  kernel and device tree in its own module folder (7.3.5-sm8650-k15), and
  device package 0.3, whose preset and post hook follow it and still find
  exactly one device tree.
- Where to build: (a) on the laptop, cross-compiled with clang and packed
  with makepkg for aarch64 (fast; the package is copied to the phone); or
  (b) on the phone with makepkg (slow, and long builds over SSH meet the
  USB drops). K14d was built with Alpine's clang 23.1.5; a different clang
  may change which hardening options are available.
- Way back: flash boot-k14d-arch.img (on the laptop); Arch starts first;
  K14d's modules are untouched because K15's live elsewhere.

## 5. Tests after the flash

Arch first and the slot mark read; then: modem start and stop (34a); USB
drop log and repeater line (34b); "dummy regulator" message gone (34c);
vibration through feedbackd with no kernel warnings (34d); Wi-Fi connect
time (34e); NFC probe, SLG51000 probe, TEE device (34f); GPR messages
(34g); the eSIM boot (34h); first recording without the click (0055);
clock right from the start; CFI messages.

## Sources

- Linux 7.3.5 (github.com/gregkh/linux, tag v7.3.5): qcom_scm.c,
  qcom_q6v5_pas.c, phy-qcom-eusb2-repeater.c and its binding, cs40l50-vibra.c,
  lpass-va-macro.c, lpass-tx-macro.c, nxp-nci i2c.c and binding,
  slg51000 binding, Documentation/process/coding-assistants.rst and
  generated-content.rst.
- sonyxperiadev/kernel, aosp/K.P.4.0.r1, e0751db: drivers/remoteproc.
- sonyxperiadev/kernel-copyleft-dts, 96a3b46: qcom/pineapple*.dtsi,
  pineapple-asahi-*, pineapple-camera-sensor-asahi-common.dtsi,
  pineapple-nfc-*.dtsi, pineapple-qrd.dtsi, pineapple-audio-qrd.dtsi,
  pineapple-regulators.dtsi.
- sonyxperiadev/vendor-qcom-opensource-audio-kernel-ar, 0a96566:
  lpass-cdc-va-macro.c.
- Halhadus/marble-call-audio, 8016413.
- github.com/samcday/linux/pull/25 (read whole).
- github.com/WLAN-Pi/wlanpi-kernel/issues/56 (read whole).
- lkml.iu.edu, 2207.0/03876 (Sibi Sankar, decrypt shutdown; read whole).
