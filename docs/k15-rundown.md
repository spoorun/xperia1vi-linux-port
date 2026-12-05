# Kernel K15 and its image: rundown (Roadmap 34), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
5 December 2026. Sections 1 to 5 were written overnight as a rundown for
Störm to read before any step; section 6 holds the checks Störm asked for
the same morning, and four statements in sections 2 and 4 were corrected
then (each is marked "Corrected"). Nothing here has been built into a
kernel, flashed or run on the phone. The draft patches are in
`patches/k15-drafts/` (README there).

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
  reserved, since Sony's own kernel drives them (confirmed 5 December
  2026: Qualcomm's base file in Sony's tree, pineapple.dtsi, reserves
  exactly 36 to 39, 60 to 63 and 74, the list the draft now has). Unknown: whether nxp-nci
  runs this chip (very likely SN220); the clock-request line (35) has no
  counterpart in the mainline driver. Sony's pin list also names GPIO 155
  NFC_COLD_RST, not in Sony's NFC node; not described.
- Cameras: the camera power chip SLG51000 at 0x75 on hub bus 4, as Sony's
  tree, with its chip select (PM8550VS_D GPIO 4) and input 7 (an external
  buck-boost on PM8550VE GPIO 8); its driver is switched on. The four
  sensors have no mainline drivers, so they cannot be recognised; that
  stays Batch V 9. The camera buses (CCI) are left off: without sensor
  drivers they show nothing.
- Fingerprint. Corrected 5 December 2026: the overnight text said nothing
  in the kernel or device tree helps now; that was too strong. Sony's
  stack has a kernel module for the sensor's power, reset and interrupt
  (section 6); K15 needs nothing built in for it. The Qualcomm TEE driver
  is already built (QCOMTEE, module); whether it loads is a reading.

### 34g Voice session

marble-call-audio's generic patches touch one built-in file (GPR, 0001)
and otherwise sound modules only. K15 carries 0001 unchanged (draft 0054);
the rest (0002 to 0005, 0011, our board patch) are ported during the voice
session work and installed as modules built from the K15 tree, as ipa.ko
was, with no new flash. On 7.3.5, 0001 and 0002 apply; 0003 and 0011 do
not (7.3.5 already has a newer form of the code they change).

### 34h eSIM

Sony's pin names put the physical tray on UIM1 (with a level shifter) and
the eSIM on UIM2; both are modem-owned ("Follow QC"), and Sony's tree has
no eSIM power line.

Corrected 5 December 2026: the overnight text named a supply that Linux
turns off as unused as the one Linux-side suspect, with a test start using
`regulator_ignore_unused`. That test would show little: mainline's RPMh
regulator driver (7.3.7, qcom-rpmh-regulator.c) does not know whether a
supply is on until Linux itself has switched it, and the kernel's
switch-off of unused supplies skips every supply in that state. The new
lead is the NFC chip's enable line (section 6).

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
  describe). Corrected 5 December 2026: the overnight text said Linux
  asks 3.008 V for it at start; it does not. The driver keeps a voltage
  until the supply's first switch-on or switch-off, and nothing in our
  tree switches L14B or L2B, so both stay as the bootloader left them.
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
  may change which hardening options are available. Corrected 5 December
  2026: the laptop has clang 23.1.1, and the kernel's version thresholds
  for such options (19.1, 20.1 and 22.1 in init/Kconfig) lie below both,
  so nothing changes.
- Way back: flash boot-k14d-arch.img (on the laptop); Arch starts first;
  K14d's modules are untouched because K15's live elsewhere.

## 5. Tests after the flash

Arch first and the slot mark read; then: modem start and stop (34a); USB
drop log and repeater line (34b); "dummy regulator" message gone (34c);
vibration through feedbackd with no kernel warnings (34d); Wi-Fi connect
time (34e); NFC probe, SLG51000 probe, TEE device (34f); GPR messages
(34g); the eSIM boot (34h); first recording without the click (0055);
clock right from the start; CFI messages.

## 6. Checks of 5 December 2026 (morning)

### Störm's answers (10:51)

The modem fix goes into K15, not a separate test build. K15 is built on
the laptop. It carries only the GPR patch for the voice session; the sound
patches follow as modules (35b). Patch 0001-09 is dropped from K15. L2B and
L14B go to Sony's 3.3 V (draft 0062). The short-tap vibration changes (S77)
stay after K15. The eSIM test is a separate start once K15 is settled. The
release name is -sm8650-k15. Readings: the laptop has clang 23.1.1, Arch
offers 23.1.5, and Arch's kernel journal holds no "CFI failure" line for
the current start (the command asked for read that start only; a reading
of all starts is requested).

### Base version: 7.3.7 in place of 7.3.5 (proposed)

- 7.3.6 (23 November 2026) and 7.3.7 (30 November 2026) add 3,663 commits.
  The series and the drafts rebase onto v7.3.7 without conflict. 0001-10
  falls away: 7.3.7 carries mainline's own form of it ("PCI: qcom: Honor
  IOMMU provider's #iommu-cells in qcom_pcie_config_sid_1_9_0()"). The
  compiled device tree is the same as on 7.3.5. The settings differ only
  by a new Cortex-A720 erratum workaround (2738461, on by default; this
  chip has five A720 cores). The touched driver files compile.
- Fixes there in parts this phone uses: the USB device side (dwc3 End
  Transfer handling, seven commits); Wi-Fi (ath12k: a regulatory update
  that timed out at start when the country was unchanged, and data-path
  fixes); the USB-C and battery service starting too early for its driver
  (pmic_glink); battery "full" state and charger type; the display clock
  controller no longer re-programming a PLL the bootloader left running
  (clk-alpha-pll, used by dispcc-sm8550); GPU power votes; the headphone
  codec's switch read-back; IPA; the secure-call layer.
- The display clock fix may bear on the dark start, whose cause is open.
  Test, later: one start with `msm.dark_start_cycle=0` on the boot line
  (patch 0030's switch).

### Linux 7.4-rc5

Nothing K15 needs. For the SM8650 device tree, 7.4 moves the PCIe PHY and
the reset and wake pins to the root port node and corrects the wake pin's
polarity (7.3.7 reads a wake pin only from the port node, and ours is on
the controller node, so nothing reads it today), gives the main clock
controller a CX power domain (with driver changes; not a one-line
backport), and adds Valve's Deckard board (started in EL2, unlike this
phone). Drivers: GPU fixes (pre-emption records across suspend, a stale
bandwidth vote, a GMU shutdown check), camera control bus clock-rate work
(for the camera batch), sound fixes (q6apm, a 32-bit container for 24-bit
sound). 7.4 also removes the secure-call wrappers that 0049 extends, so an
upstream form of 0049 would differ.

### eSIM (34h): the NFC chip's enable line

- Sony's NFC driver (kernel-copyleft 69.2.A.2.59, kernel-modules/nxp/nfc)
  takes the firmware-download pin as optional "for sn220" and refuses a
  chip of the SN1xx family without one; Sony's device tree gives none. So
  the chip is an SN220. At probe the driver leaves the enable line
  (GPIO 34) high.
- NXP's security target for the SN220's secure element (JCOP 6.2 on
  SN220, v2.0.7) describes two domains on that element, a
  secure element and an eUICC, the eUICC reached directly over ISO 7816,
  the SIM interface. Another maker's phones use the SN220's eUICC as their
  eSIM (kinginu/oneplus13t-esim, read whole).
- Under K14d nothing drives GPIO 34: it is in the reserved range. If this
  phone's eSIM is the SN220's eUICC, the chip being off would explain
  "no-atr-received" on slot 2. Not known: whether Sony uses the SN220's
  eUICC or a separate chip; whether the eUICC needs the enable line.
- Test on K15, whose NFC node frees GPIO 34 (no kernel change beyond draft
  0060): raise the line by hand, switch slot 2's power off and on through
  the modem, read the slot status.

### Fingerprint

Sony's module (kernel-copyleft, kernel-modules/fingerprint/kernel-module/
egis/et6xx, GPL) switches the sensor's power (BOB1 asked for 3.4 or
3.8 V, and an external regulator enabled by PM8550 GPIO 9), drives reset
(GPIO 89),
delivers the interrupt (GPIO 92) and makes an input device for swipes. It
switches no clocks. The data lines (GPIO 40 to 43) belong to the secure
world. Mainline has the transport to trusted apps (QCOMTEE, already a
module in K14d; no device tree node needed) and no Egis driver. A port of
Sony's module would be a loadable module, so K15 needs nothing built in.

### Video out over USB-C

Sony's tree has the WCD9395 USB switch at 0x0e on the bus mainline calls
i2c3, reset on GPIO 152 (WCD_USBSW_RESET), as on Qualcomm's reference
board, where mainline describes it as the SBU switch for DisplayPort. Our
tree has no node for it. Adding one changes how the USB-C port is managed
(the port's driver waits for the switch's driver), so it is proposed as
its own change after K15, not with K15's USB tests.

### Display and graphics

- The panel driver has one mode, 1080 x 2340 at 120 Hz, with 8-bit
  compressed colour. Sony's panel file has seven modes (Central Guide).
- GPU: 7.3.7 enables pre-emption and power collapse between frames for
  this GPU. Mainline's top GPU speed is 834 MHz; Qualcomm's own table goes
  to 903 MHz for chips with the feature codes AC, Y0 or Y1 and to 834 MHz
  for any other. Which code this phone's chip has is a reading.

### Cameras

Sony's four cameras sit on two control buses (mainline cci0 and cci1) and
take their supplies from the SLG51000 and from eight PM8010 regulators
that our tree lacks. Sensor drivers are kernel modules, but their device
tree nodes need a flash, so camera work cannot be kept wholly out of later
kernels. Proposed for K15 beyond 0061: the two buses switched on and the
PM8010 camera supplies described.

### Video unit (Iris)

Mainline has the driver and the node, off by default because the firmware
is signed per maker. Sony's vendor image has vpu33_4v.mbn. Proposed for
K15: the node on, with that file's name.

### Other sources Störm sent

- linux-firmware, qcom/sm8650: topology files for Qualcomm's and Ayaneo's
  boards and a GPU file signed by Qualcomm; ours are our own topology
  (built from newer sources) and Sony's signed GPU file.
- Oppo's SM8650 tree (Find X7 Ultra, February 2024): the same Qualcomm
  base files as Sony's, older. Its reserved-pin list is 36 to 39 and 74;
  Sony's adds 60 to 63.
- Linaro's 2021 guide: its dtbo point was met on 13 November 2026.
- The Qualcomm crypto engine driver (QCE): marked broken in 7.3.7 and not
  built here; AES runs on the CPU's own instructions.
- L2B: no user named in Sony's files; Valve's board feeds a light and
  proximity sensor from it.

## Sources

- Linux 7.3.5 (github.com/gregkh/linux, tag v7.3.5): qcom_scm.c,
  qcom_q6v5_pas.c, phy-qcom-eusb2-repeater.c and its binding, cs40l50-vibra.c,
  lpass-va-macro.c, lpass-tx-macro.c, nxp-nci i2c.c and binding,
  slg51000 binding, Documentation/process/coding-assistants.rst and
  generated-content.rst.
- sonyxperiadev/kernel, aosp/K.P.4.0.r1, e0751db: drivers/remoteproc.
- sonyxperiadev/kernel-copyleft-dts, branch 69.2.A.2.xxx, 1251ce7
  ("add 69.2.A.2.59 device tree"; corrected 5 December 2026, earlier
  texts named 96a3b46, the head of another branch): qcom/pineapple*.dtsi,
  pineapple-asahi-*, pineapple-camera-sensor-asahi-common.dtsi,
  pineapple-nfc-*.dtsi, pineapple-qrd.dtsi, pineapple-audio-qrd.dtsi,
  pineapple-regulators.dtsi.
- sonyxperiadev/vendor-qcom-opensource-audio-kernel-ar, 0a96566:
  lpass-cdc-va-macro.c.
- Halhadus/marble-call-audio, 8016413.
- github.com/samcday/linux/pull/25 (read whole).
- github.com/WLAN-Pi/wlanpi-kernel/issues/56 (read whole).
- lkml.iu.edu, 2207.0/03876 (Sibi Sankar, decrypt shutdown; read whole).
- Added 5 December 2026 (morning): Linux 7.3.6, 7.3.7 (gregkh/linux) and
  7.4-rc5 (torvalds/linux), git history; sonyxperiadev/kernel-copyleft,
  69.2.A.2.59 (f82b117): kernel-modules/nxp/nfc and
  kernel-modules/fingerprint/kernel-module/egis/et6xx;
  NXP, "JCOP 6.2 on SN220 Secure Element, Security Target Lite" v2.0.7
  (commoncriteriaportal.org; read in three parts to page 128 of 129; it
  says nothing on the chip's power or enable line); NXP newsroom,
  28 February 2018 (SN100U); github.com/kinginu/oneplus13t-esim (3433842);
  oppo-source/android_kernel_modules_and_devicetree_oppo_sm8650 (d3b784c);
  Linaro, "Booting the Mainline Linux Kernel on Qualcomm Devices" (2021),
  the FOSDEM 2026 SM8650 slides, the linux-msm status page, the linux-firmware
  listing, the Iris cover letter, the Reddit and Phoronix threads (all
  copied by Störm).
