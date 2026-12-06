# K15a: rundown (5 December 2026)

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

As K15: the patch joins `patches/linux-7.3.7` (series, SHA256SUMS), the
kernel package becomes 7.3.7.k15-2 with the new device tree checksum, the
device package rebuilds the boot image, and the image is flashed to
boot_a by fastboot after the checks of the K15 flash rundown. Undo:
flash `boot-k15.img` (SHA-256 c3ca3a35...9093) again.

## Checks after the flash

- The three rails read "normal" with the screen off.
- The link-loss timeline over some hours of use, against 5 December's.
- Everything K15's first readings covered, unchanged.
