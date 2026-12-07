# K15a: rundown (5 December 2026)

Status, 7 December 2026: the seven patches are compiled off the phone and
sit in the build set, `patches/linux-7.3.7/` (0066 to 0072, moved there
from `patches/k15a-drafts/`); the kernel package is 7.3.7.k15-2 with
K15a's device tree checksum. Nothing is built on the laptop, installed or
flashed yet. See "Compiled off the phone" and "Build, install, flash"
below. The paragraph that follows is the earlier status, kept as written.

Changed the same night (01:30, Störm's question "Can't we just rename
it?"): K15a has a release name of its own, `7.3.7-sm8650-k15a` (patch
0073; 84 patches), and the kernel package is 7.3.7.k15.a-1. See "A release
name of its own" below; it replaces "7.3.7.k15-2" and "the release name
stays" wherever this note says so.

Status: draft. Nothing is built. The changes are in
`patches/k15a-drafts/0066-arm64-dts-qcom-pdx245-keep-three-shared-rails-in-hig.patch`
and, added at 23:00 on 5 December 2026,
`patches/k15a-drafts/0067-arm64-dts-qcom-pdx245-strong-pull-up-on-the-camera-p.patch`
(section "Second change" below) and, added on 6 December 2026 and waiting
for Störm's word,
`patches/k15a-drafts/0068-arm64-dts-qcom-pdx245-no-SoC-pull-on-the-touch-hapti.patch`
(section "Third change").

## What it is

K15's kernel (Linux 7.3.7 with the 76 patches of `patches/linux-7.3.7`)
with one more patch, a device tree change. No driver and no setting
changes; the release name stays `7.3.7-sm8650-k15`.

## Why

The phone's USB link drops in bursts (System Config S54). On
5 December 2026 two supply rails were read on the phone in low-power mode
under consumers that state no load:

- `vreg_l1i_0p88` (0.88 V): feeds the display's DSI PHY, the USB 2 PHY
  and the Wi-Fi link's PCIe PHY. Only the DSI PHY states a load (98 mA).
  Read "normal" with the screen on, "idle" with 0 requested once the
  screen is off.
- `vreg_l3g_0p91` (0.91 V): feeds the USB 3 PHY alone, which states
  21.8 mA, under the 30 mA at which the regulator driver picks high-power
  mode. Read "idle" throughout. Sony's kernel states 47 mA for this PHY,
  with the same threshold.
- `vreg_l3i_1p2` (1.2 V): feeds the DSI host and the USB 2, USB 3, UFS
  and PCIe PHYs. The USB 2 and PCIe PHY drivers state no load. It read
  "normal" in both readings, because the USB 3 PHY's 36 mA was counted;
  it drops by the same rule once the consumers that state loads are off.

The other rails in the reading of 5 December are in order: every other
rail with a stated load has one consumer only (the card's two supplies,
and the internal storage's own supply, which its driver holds at a
sleeping load), and the rest have never had their mode recomputed.

Sources read: kernel 7.3.7 (`drivers/regulator/core.c`,
`drivers/regulator/qcom-rpmh-regulator.c`,
`drivers/gpu/drm/msm/dsi/phy/dsi_phy_7nm.c`,
`drivers/gpu/drm/msm/dsi/dsi_cfg.c`, `drivers/phy/phy-snps-eusb2.c`,
`drivers/phy/qualcomm/phy-qcom-eusb2-repeater.c`,
`drivers/phy/qualcomm/phy-qcom-qmp-pcie.c`, `phy-qcom-qmp-combo.c`,
`phy-qcom-qmp-ufs.c`); Sony's kernel-copyleft f82b117
(`drivers/usb/phy/phy-msm-snps-eusb2.c`, `phy-msm-ssusb-qmp.c`,
`drivers/usb/repeater/repeater-qti-pmic-eusb2.c`) and kernel-copyleft-dts
(`pineapple-usb.dtsi`, `pineapple-pcie.dtsi`, `pineapple-qrd.dtsi`,
`pineapple-regulators.dtsi`, `pineapple-sde.dtsi`); the kernel list thread
"phy: qcom-qusb2: Add regulator_set_load to Qualcomm usb phy" (29 November
and 2 December 2024, read whole from Störm's copies), where the Qualcomm
maintainer gives leaving `regulator-allow-set-load` out of the device tree
as the practice for rails whose consumers do not all state a load.

## The change

`regulator-allow-set-load` and `regulator-allowed-modes` are taken off
the three rails. They keep `regulator-initial-mode` (high-power), which
the regulator core applies at registration whether or not other modes are
allowed. Consumers' load statements on these rails are then ignored.

Checked off the phone: the compiled device tree differs from K15's in
exactly those six properties (three nodes, two each); 145,951 bytes,
SHA-256 f720108c88a1d02b5de0ef023f4ed661ce26fbd0812da97005782ac30b3f1e2d
(K15's: 146,047 bytes, d4c3d0cc...8f4c, reproduced in the same build).
With draft 0067 as well the figures are those of the section below.

## Second change: strong pull-up on the camera power chip's bus (draft 0067)

Why: loaded by hand on K15, the camera power chip's driver got no
acknowledgement at the chip's address, twice (status log, 5 December
2026, 20:54 and 22:36). Sony's tree sets the SoC's strong I2C pull-up on
the bus's two pins, GPIO 72 and 73 (`pineapple-asahi-common.dtsi`,
`sm_gpio_72` and `sm_gpio_73`, "qcom,i2c_pull"); mainline's `sm8650.dtsi`
gives the bus the plain pull-up, and our board file did not override it.

The change: `&hub_i2c4_data_clk { bias-pull-up = <2200>; };` in the board
file, which mainline's pin driver turns into the same register bit
(bit 13) as Sony's setting.

Checked off the phone: with both drafts the compiled device tree differs
from the first draft's in that one property; 145,955 bytes, SHA-256
fb84028c492b82b81396f6e809838497d250a94d76a2171c38624a409e694259.

Not known: whether this is why the chip does not answer.

Corrected 6 December 2026: this section said the haptics and amplifier
buses work with the plain pull-up "although Qualcomm's base file sets the
strong one on them as well". That missed Sony's own override: its audio
file (`somc-asahi-audio-common.dtsi`) sets those buses' pins to no pull at
all, as its phone file does for the touch bus. The camera power chip's
bus is the only one in use here on which Sony's files ask for the strong
pull-up, which makes this change the likelier cure, though still unproven.
 Cost: none while the bus is idle; under 1 mA through each line
while it is held low during a transfer, if the pins run at 1.8 V (not
read).

Check after the flash: `modprobe slg51000-regulator` and the chip's lines
in the kernel log.

## Third change: no SoC pull on the touch, haptics and amplifier buses (draft 0068)

Why: Störm's decision of 6 December 2026 to match Sony's pin settings on
the I2C buses. Read from Sony's tree (branch 69.2.A.2.xxx, 1251ce7):

| Bus | Pins | Sony | Mainline default (K15) |
|---|---|---|---|
| NFC (`i2c0`) | GPIO 32, 33 | plain pull-up (base file) | plain pull-up |
| Touch (`i2c4`) | GPIO 48, 49 | no pull (`sm_gpio_48`, `_49`) | plain pull-up |
| Haptics (`i2c_hub_1`) | GPIO 66, 67 | no pull (`sm_gpio_66`, `_67`) | plain pull-up |
| Amplifiers (`i2c_hub_3`) | GPIO 70, 71 | no pull (`sm_gpio_70`, `_71`) | plain pull-up |
| Camera power chip (`i2c_hub_4`) | GPIO 72, 73 | strong pull-up (`sm_gpio_72`, `_73`) | plain pull-up |

The change: `/delete-property/ bias-pull-up; bias-disable;` on
`qup_i2c4_data_clk`, `hub_i2c1_data_clk` and `hub_i2c3_data_clk`, the form
the board file already uses for the camera control lines.

Checked off the phone: with all three drafts the compiled device tree
differs from the two-draft tree in those six properties (three nodes, two
each); 145,955 bytes, SHA-256
5265219a7b72e377f1b1fe520125e5881a24aa81f9489d41af230f1ee3be7a83.

No fault is known from the plain pull-up on these three, so this change
cures nothing by itself. Risk: it touches the touch screen's bus; if the
board had no resistors there the touch screen would stop, which Sony's
own setting argues against. Undo as for the whole image.

Check after the flash: touch, vibration and both speakers work; no I2C
error lines in the kernel log.

## Fourth change: camera supplies at Sony's voltages (draft 0069)

Why: `docs/dt-compare-sony.md` compares every pin pull and rail limit of
Sony's tree with K15's. Beyond drafts 0067 and 0068 it shows that six
PM8010 camera supplies carry Qualcomm's base values in K15 (patch 0063)
where Sony's phone file (`pineapple-asahi-common.dtsi`) overrides them:

| Supply | Sony (V) | K15 (V) | Draft 0069 (V) |
|---|---|---|---|
| L1M | 0.87 | 1.104 | 0.872 |
| L2M | 1.05 | 1.056 | 1.056 (unchanged) |
| L1N | 0.81 | 1.104 | 0.816 |
| L2N | 0.9 | 1.056 | 0.904 |
| L3N | 2.8 | 1.8 | 2.8 |
| L4N | 2.8 | 1.8 | 2.8 |

Mainline needs a valid chip step (L1 and L2: 528 mV plus steps of 8 mV).
Sony's kernel passes millivolts to the power firmware, which picks the
step where it cannot be read. Störm's decision of 6 December 2026: the
first step at or above Sony's figure (under 1% over).

The change also renames the five outputs after their voltages and drops
the n chip's `vdd-l3-l4-supply`. That input was copied from Qualcomm's
reference boards (the 1.8 V rail, for 1.8 V outputs); with Sony's 2.8 V
outputs it cannot be this board's, Sony's tree does not name the real
one, and the power firmware looks after it.

Checked off the phone: with all four drafts the compiled device tree
differs from the three-draft tree in those five outputs' name and limits
and the dropped property; 145,939 bytes, SHA-256
82aaf29ef1807498820a6bd42c5c4f0e03b7abd89ad22c145da3eaa76f7b1605.
Kernel branch k15a-rails, 6990744b98.

Nothing uses these outputs yet, so this cures nothing today; it removes
a trap for the camera work (1.104 V on a 0.81 V supply would be 36% over).

Check after the flash: the five outputs listed in
`/sys/kernel/debug/regulator/regulator_summary` under their new names
and voltages; no regulator error lines in the kernel log.

## From the full comparison: no start-up pin list (6 December 2026)

Sony's kernel sets 73 pins once at start that our tree does not
describe. The live reading on K15 (pin listing and gpio listing, just
after a start) shows the bootloader leaves most of them as Sony sets
them: of the 158 pins we do not describe, 58 have Sony's pull, 5 are
held low by a pull-down where Sony drives them low (among them NFC cold
reset, GPIO 155, and fingerprint reset, GPIO 89), 45 are held by the
sensor island, 26 have no Sony setting in use, and 24 differ or need a
look. Those 24 are pins of parts we do not drive yet (camera clocks,
fingerprint SPI, haptics I2S, wireless charging interrupt, hardware ID
straps) or pins the firmware drives. Their settings belong with their
drivers, so no start-up list is drafted.

## Sony's values by default: today's departures (6 December 2026; proposal, nothing decided)

Störm's question of 02:25: should our tree use Sony's pin, voltage,
pull and strength for anything we use or might use, unless there is a
reason case by case. This section lists where K15 departs from Sony in
things we use. None of it is drafted.

What "the same as Sony" means, by kind:

- A pin: Sony's pull, drive strength and driven level in the state Sony
  applies while the part is in use.
- A fixed rail: Sony's voltage, at the chip's step at or above it.
- A ranged rail: mainline asks the lowest value of the range in the tree
  (drivers/regulator/core.c, machine_constraints_voltage, when the
  voltage cannot be read back, which is the RPMh case). Sony's kernel
  asks qcom,init-voltage and then whatever its drivers ask. So our
  minimum has to be Sony's starting voltage or the voltage Sony's driver
  asks, whichever is higher. Copying Sony's limits would do the wrong
  thing: Sony's lower limit of S4I is 0.3 V.
- What Sony leaves alone stays alone: pins of the secure side (36 to 39,
  60 to 63, 74), of the sensor island, of the modem's radio and of the
  SIMs.

Standing reasons for a departure: the chip's steps (L2B and L14B 3.296 V
for 3.3); mainline's BOB table starts at 3.0 V, so Sony's 2.72 V start
of BOB2 cannot be written; pins where Sony has two states and mainline's
driver one; settings Sony makes in a driver and not in the tree; a
setting we make on purpose for a test (draft 0066).

Departures in things we use:

1. Wi-Fi and Bluetooth supplies. Qualcomm's files for this chip, which
   apply to the phone's board numbers (pineapple-kiwi-cnss.dts: boards
   11 0 and 0x1000B 0; the Bluetooth file: every board), ask S4I 0.94 V
   (we ask 0.852), S2C 0.976 (0.852), S1C 1.316 (1.256), S6C 1.864
   (1.856), and L6K 1.8 V for antenna sharing (the rail is not in our
   tree). S3C is asked 0.916; ours is 0.976, Sony's own start, because
   the rail also feeds other regulators: keep. All four values are exact
   steps of the regulators (ftsmps525: 4 mV steps to 1.368 V, 8 mV
   above). Mainline's driver for the chip (pwrseq-qcom-wcn.c) switches
   the supplies on and sets no voltage, so the tree's minimum is the
   only place to say it. cerro's tree (same SoC and chip,
   linux/sm8650-nubia-cerro.dts) has S1C 1.316, S2C 0.976, S4I 0.94 and
   L6K 1.8 V always on, S6C left at 1.856. Against: mainline's own
   boards with this chip (sm8650-qrd, sm8650-hdk, the Ayaneo Pocket S2,
   sm8750-mtp) all carry the lower values, and nothing here was measured
   on our board.
2. Start values of rails nothing uses yet: S4C 1.224 V (ours 1.2), S5C
   0.752 (0.3), L1D 0.912 (0.88; internal storage). cerro has all three
   at Sony's figures.
3. microSD speed. Sony's tree forbids the two fastest modes
   (sdhci-caps-mask, "forbid DDR50/SDR104"); ours runs SDR104. In our
   records since 13 November as undecided (Hardware doc, microSD row;
   Tasks; Roadmap note "Research why Sony forbids...").
4. Touch supplies: Sony's L4B (1.8 V) is not in our tree; L14B is there
   and not wired to the touch screen (Roadmap 34r).
5. Bluetooth and Wi-Fi pins: pulls on GPIO 24 and 27 and on 16 and 18,
   drive strength of the two enable pins (16: ours 8 mA, Qualcomm's 2, 6
   or 16; 17: ours 16 mA, Qualcomm's 2 or 6). Qualcomm's files give
   several states; which one Sony's driver applies when has to be read
   in the driver first.
6. USB controller: Sony sets maximum-speed "super-speed"; ours leaves it
   to the controller (super-speed-plus). Sony's two other extra lines
   (snps,disable-clk-gating, snps,ssp-u3-u0-quirk) are read by nothing in
   Sony's own driver folder (kernel-copyleft 69.2.A.2.xxx,
   drivers/usb/dwc3) nor in Android's common kernel 6.1, and Sony's
   core.c treats clock gating as mainline does: no departure. The two
   low-power lines Sony adds (snps,usb2-lpm-disable,
   snps,usb2-gadget-lpm-disable) are in our tree already.
7. A start-up pin list. Under the default it follows after all: 73 pins
   Sony sets once at start. On K15 it would change 15 of them (10 that
   differ: 69, 87, 88, 91, 126, 127, 129, 144, 188, 189; 5 that a
   pull-down holds low where Sony drives low) and pin down the rest
   against a bootloader that one day leaves them otherwise. Cost: each
   driver we add later must take its pins out of the list.
8. Crash store: Sony reserves 0xffd00000, size 0xc0000, for ramoops
   (record 0x1000, console 0x40000, pmsg 0x40000). This answers the open
   Tasks item's "find pdx245's region in Sony's open sources".

The comparison file covers pins and rails only. Other settings of
devices we use (items 3 and 6) were found by reading two nodes by hand;
a third part of the comparison for them is not written.

Correction to item 8 (6 and 7 December 2026): K14 and K15 do have a
crash store, set up through the boot line. It registers at every start,
at the same address (0xaf2850000), with console logging on, and holds
nothing after a restart. So in practice there is none.

## Fifth, sixth and seventh changes (7 December 2026; drafts 0070 to 0072)

Störm, 6 December 2026: K15a also carries the crash store at Sony's
address, the microSD card at Sony's speed limit and USB at Sony's top
speed. Read for them: every file of Sony's tree that names the three
settings (branch 69.2.A.2.xxx, 1251ce7: pineapple.dtsi, pineapple-usb.dtsi,
pineapple-qrd.dtsi, pineapple-asahi-common.dtsi; the pdx245 files add
nothing to them), sm8650.dtsi and sm8550-sony-xperia-yodo.dtsi of 7.3.7,
and the three drivers (fs/pstore/ram.c, drivers/mmc/host/sdhci.c,
drivers/usb/dwc3/core.c).

**Crash store (0070).** Sony keeps a block of 2 MB below 0xffe00000:
debug_region 0xffc00000 (0xc0000, no-map), last_log_region 0xffcc0000
(0x40000, no-map), ramoops_mem 0xffd00000 (0xc0000; record 0x1000,
console 0x40000, pmsg 0x40000) and rdtag_store_region 0xffdc0000
(0x40000, no-map), above a 4 MB llcc-lpi region at 0xff800000. Mainline's
sm8650.dtsi describes all 6 MB as one llcc-lpi region (no-map), which
nothing refers to; so Sony's crash store address lies inside a region
mainline already keeps away from Linux. The draft cuts that region back
to Sony's 4 MB and describes the four regions above it as Sony does; the
same 6 MB stay reserved. The store's node has the form mainline uses for
the Xperia 1 V (same address and sizes), without that tree's ECC, as
Sony's has none. The driver takes one store only ("already initialized"
for a second), so the boot line's four words go in the same step: device
package 0.4. Not known: whether this memory survives a restart on this
phone. Sony's kernel relies on it, and the first restart after the flash
shows it (a file console-ramoops-0 in /sys/fs/pstore).

**microSD (0071).** Sony: `sdhci-caps-mask = <0x6 0x0>` ("forbid
DDR50/SDR104"). The upper word masks the second capability register:
0x2 is SDR104, 0x4 is DDR50; SDR50 stays. The mainline driver reads the
same property. Expected: the card comes up as SDR50 where it was SDR104,
so sequential reads fall from 67.9 MB/s (14 November 2026) to at most
about 50 MB/s. Why Sony forbids the two modes: not known (Roadmap,
review later).

**USB (0072).** Sony: `maximum-speed = "super-speed"` in the phone's
file, over Qualcomm's "super-speed-plus". Mainline's driver then forces
the USB 3 port to 5 Gbit/s, as host and as device. Sony's two other
lines in that node (USB 2 link power management off, as host and as
device) are already in sm8650.dtsi. The SSH link runs at USB 2 speed and
is not touched by this. Why Sony lowers the speed: not known (Roadmap,
review later).

**Device package 0.4.** The boot line without its four crash-store
words; and a system default, /etc/xdg/powerdevilrc, that makes Plasma do
nothing at 5 % battery (Störm, 6 December 2026: until sleep works; power
off at 3 % stays).

Not compiled here: the sandbox has no device-tree compiler. The build on
the phone is the first compile.

Superseded 7 December 2026, about 01:00 (and "on the phone" was wrong: the
kernel is built on the laptop). Compiled off the phone, as follows.

### Compiled off the phone (7 December 2026)

A fresh copy of Linux 7.3.7 (github.com/gregkh/linux, tag v7.3.7,
c75c928bb) with the 76 patches of `patches/linux-7.3.7/` applied as the
kernel package applies them, settings from `pdx245_defconfig`, built with
the kernel's own build (`make ARCH=arm64 LLVM=1`, clang 18.1.3, the
kernel's own device tree compiler):

- K15's device tree came out at 146,047 bytes, SHA-256 d4c3d0cc...8f4c,
  the figure of the kernel package and of the laptop's build of
  5 December. So this place builds the same tree as the laptop.
- With drafts 0066 to 0069: 145,939 bytes, 82aaf29e...1605, the figure
  recorded on 6 December.
- With all seven: 146,396 bytes, SHA-256
  1d17a7832117105d86ee91f04c7cd7cfe43fd5ab2279b1607b4f2c6fcdc8b34a. No
  compiler warning.
- Both trees decoded and compared: K15a differs from K15 in the intended
  places only. Crash store: four new nodes under reserved-memory
  (debug-region, last-log-region, ramoops, rdtag-store-region) and the
  llcc-lpi region's size 0x600000 to 0x400000. microSD:
  `sdhci-caps-mask = <0x6 0x0>`. USB: `maximum-speed = "super-speed"`.
  Pins: `bias-disable` in place of `bias-pull-up` on the touch, haptics
  and amplifier buses; `bias-pull-up = <2200>` on the camera power chip's
  bus. Rails: `regulator-allow-set-load` and `regulator-allowed-modes`
  gone from three regulators. Camera supplies: five outputs' names and
  voltages, and the n chip's `vdd-l3-l4-supply` gone.
- Schema check (`make CHECK_DTBS=y`, dtschema 2026.9): 17 messages, the
  same 17 as K15's (the board's compatible, the vibration chip without a
  binding, four pin states in an older form, the L2G test node); none on
  the new nodes.

Not shown by a compile: that the crash store keeps its content over a
restart, how the card behaves at the lower speed, and anything else that
needs the phone.

## What is not known

Whether these rails cause the drops. Against a simple link to the screen:
two short link losses came on 5 December at 20:19 and 20:20 with the
screen kept on, and five minutes with `vreg_l1i_0p88` in low-power mode
passed without one. For it: display error lines and link losses share a
second five times that day. `vreg_l3g_0p91` cannot be tested without this
image, since nothing on the running phone can change its mode.

## Cost

The three regulators stay in high-power mode with the screen off: their
own overhead, for which no figure is at hand. To measure: battery current
with the screen off, before and after.

## Build, install, flash (to write when Störm decides to build)

As K15: the seven patches (0066 to 0072) join `patches/linux-7.3.7`
(series, SHA256SUMS), the kernel package becomes 7.3.7.k15-2 with the new
device tree checksum, device package 0.4 is installed first (its boot
line goes into the image), the boot image is rebuilt, and the image is
flashed to boot_a by fastboot after the checks of the K15 flash rundown. Undo:
flash `boot-k15.img` (SHA-256 c3ca3a35...9093) again.

Written out on 7 December 2026 (Störm's go of 00:48), with one correction
to the paragraph above: the kernel package is installed first and device
package 0.4 second, as on 5 December. Installing the device package is
what starts mkinitcpio and the packing hook, so with that order the image
is packed once, from the new kernel file, the new device tree and the new
boot line. The other order would pack an image with K15's device tree and
need a second packing by hand.

1. Laptop: pull the repository; build both packages with the commands of
   5 December (`makepkg -C`, with `K14D_CONFIG`, `BUILDDIR`, `SRCDEST` and
   `PKGDEST` under /home/storm/xperia/k15; the source archive is already
   there). Expected check lines: source archive matches v7.3.7; 83 patches
   applied; release name 7.3.7-sm8650-k15; settings against K14d's as on
   5 December (17 differing lines, 3 not on the list) if the laptop's
   compiler is unchanged; device tree matches the checked one.
2. Phone: K15's boot image, start-up file, kernel file and device tree
   copied to /boot/pdx245/k15 (K14d's are in /boot/pdx245/k14d). Check
   that no /etc/xdg/powerdevilrc exists, since device package 0.4 brings
   one.
3. Phone: install linux-pdx245 7.3.7.k15-2, then
   device-sm8650-sony-pdx245 0.4-1. Neither touches the internal storage:
   the first places files and writes module lists, the second runs
   mkinitcpio and the hook, which packs /boot/pdx245/boot.img on the card
   and refuses to run if flashing from Linux were switched on.
4. The hook's lines (size, checksum, boot line without the four
   crash-store words), the image copied to the laptop as
   /home/storm/xperia/build/boot-k15a.img, and
   `scripts/bootimg-v0-compare.py` against boot-k15.img: expected
   differences are the file size, the kernel part, the start-up file and
   the boot line.
5. Stop: the outputs are read before any flash.
6. Flash, as K15's flash rundown (Image doc, "Rundown: flashing K15 to
   boot_a"): Arch shut down from the phone's menu, cable out once shutdown
   starts; fastboot mode; three single reads; checksum check and
   `fastboot flash boot_a`; three reads; `fastboot reboot`. One try. Way
   back: boot-k15.img (c3ca3a35...9093) by fastboot; on the phone,
   `pacman -U` of the two K15 packages kept in /home/alarm/.cache/k15.

A point to know: the release name is unchanged, so the rebuilt modules
replace K15's in the same folder. Between the install and the restart the
running K15 kernel may load a rebuilt module; and after a way back,
boot-k15.img would run with the rebuilt modules until the K15 package is
put back. They come from the same source and settings; with the same
compiler on the laptop as on 5 December they fit.

Withdrawn 7 December 2026, 01:30: "they fit" was too strong, and the
shared name was a mistake. See the next section.

### A release name of its own (7 December 2026, 01:30)

Why the shared name was wrong. K15a is built again in full, so its
modules are new files. K15's settings have module type information on
and MODULE_ALLOW_BTF_MISMATCH off; a kernel then refuses a module whose
type information does not match its own (7.3.7: lib/Kconfig.debug, the
option's help text; kernel/bpf/btf.c, btf_module_notify). Whether a
second build gives the same type information as 5 December's is not
known. With one shared folder, K15's kernel (still in boot_a until the
flash, and in boot-k15.img as the way back) would have met K15a's
modules. The port's own rule is that modules of two kernels never mix,
and patch 0056 gave K15 its own name for exactly that reason. The first
rundown text ("the release name stays") dates from when K15a was one
device tree patch; it should not have been carried over to a full
rebuild. Störm's question of 01:28 put it right.

What changed:

- Patch 0073, `pdx245_defconfig`: LOCALVERSION "-sm8650-k15a". No other
  setting changes. Checked off the phone from a pristine copy of v7.3.7:
  84 patches apply, the release name reads 7.3.7-sm8650-k15a, and the
  device tree is unchanged (1d17a783...b34a; a device tree does not
  depend on the settings).
- Kernel package: version 7.3.7.k15.a-1, module folder
  /usr/lib/modules/7.3.7-sm8650-k15a. The version is written "k15.a"
  because pacman's version rule reads "k15a" as older than "k15"
  (vercmp: 1.0a < 1.0 < 1.0.a).
- The package still replaces the K15 package (one package owns the
  kernel file and the device tree), so pacman takes K15's module folder
  away on upgrade. To keep boot-k15.img a full way back, K15's module
  folder is copied aside before the install and copied back after it, as
  files no package owns, the way K14d's are.
- The build also needs pahole on the laptop (it was there on 5 December
  and had gone by 7 December): makepkg's dependency check asks for it,
  and without it the kernel's build drops the type-information settings
  without an error.

Install order and checks, replacing items 1 to 3 above where they differ:
build (expected: 84 patches, release name 7.3.7-sm8650-k15a); on the
phone, copy K15's image, start-up file, kernel file, device tree and
module folder to /boot/pdx245/k15; install the kernel package; copy K15's
module folder back and check it (module count as before, and one module's
version line); install device package 0.4, which packs the image from
K15a's kernel file, device tree and modules. Ways back: boot-k15.img with
K15's modules in place, or boot-k14d-arch.img with K14d's.

### Build and install result (7 December 2026, 01:38 to 02:10; Störm)

- Laptop: pahole 1:1.32-1 installed again; clang and LLD 23.1.5 as on
  5 December. Check lines: source archive matches v7.3.7; 84 patches
  applied; release name 7.3.7-sm8650-k15a; settings against K14d's, 17
  differing lines, 3 not on the list (as on 5 December); device tree
  matches the checked one; 1178 modules; kernel file 16,085,013 bytes.
- Packages: linux-pdx245-7.3.7.k15.a-1-aarch64.pkg.tar.zst, 38,402,209
  bytes, SHA-256
  44c1721de68ac3ae3b344076548e9fa7e579910f360b335f9c5d85a3ebe237a3;
  device-sm8650-sony-pdx245-0.4-1-any.pkg.tar.zst, 26,395 bytes, SHA-256
  92cd6225dcb7903cd1fb8932d2ef34ea6747f6091936152d25b0e789b7f2c0a2.
- Phone, before: linux-pdx245 7.3.7.k15-1, device package 0.3-1, no
  /etc/xdg/powerdevilrc, 1178 modules in K15's folder. K15's image
  (c3ca3a35...9093), start-up file, kernel file, device tree
  (d4c3d0cc...8f4c) and module folder copied to /boot/pdx245/k15.
- Kernel package installed (pacman took it as an upgrade); K15's module
  folder copied back: both folders hold 1178 modules, each with its own
  version line; the running K15 kernel loaded a module (md4) from its own
  folder and unloaded it.
- Device package 0.4-1 installed: mkinitcpio built the start-up file for
  7.3.7-sm8650-k15a (the same nine modules as K15's); the hook packed and
  checked /boot/pdx245/boot.img: 31,506,432 bytes, SHA-256
  ee7a4f28e7fd2be9f15324ff2ad236e8e3e13383ade3456fc805efeab262a783, boot
  line without the four crash-store words. Installed device tree:
  1d17a783...b34a. The image reads the same on the phone, in the hook's
  line and on the laptop (/home/storm/xperia/build/boot-k15a.img).
- Image comparison with boot-k15.img (scripts/bootimg-v0-compare.py): page
  size, header version, OS version, the four addresses, name and second
  part the same; kernel part 16,231,409 bytes (the kernel file's
  16,085,013 plus the device tree's 146,396), start-up file 15,267,797
  bytes and the boot line different, as intended. The file size is the
  same as K15's: each part is padded to whole 4096-byte pages, and both
  parts still fill the same number of pages (3963 and 3728). Claude had
  expected the size to differ.
- This start's slot mark is in place; no failed units. Not flashed.

## Checks after the flash

- The three rails read "normal" with the screen off.
- The link-loss timeline over some hours of use, against 5 December's.
- Everything K15's first readings covered, unchanged.
- Crash store: "ramoops" lines in the kernel log name 0xffd00000; after
  one ordinary restart /sys/fs/pstore holds console-ramoops-0.
- microSD: the card's speed mode as the kernel reports it, and a read
  test against 14 November's.
- USB: the controller's highest speed reads super-speed.
- Touch, vibration and both speakers (draft 0068).
- K15's remaining tests, moved here (Störm, 6 December 2026): Wi-Fi
  times, the video unit, the microphone click, vibration with
  overlapping requests, the modem's stop.
