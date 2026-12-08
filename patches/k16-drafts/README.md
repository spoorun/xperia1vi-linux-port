# K16 drafts

Drafts for kernel K16 (Roadmap, Batch IV 35), written overnight on
8 December 2026 for Störm to read. Authors: Störm (spoorun), including
assistance from Claude. The rundown is `docs/k16-rundown.md`; read it first.

Nothing here is built into a kernel, installed, flashed or tested on the
phone. Each draft still needs Störm's decision before it joins
`patches/linux-7.3.7`.

## Kernel (0074 to 0086)

They apply in order on Linux 7.3.7 with the 84 patches of
`patches/linux-7.3.7` (K15a).

| No. | Subject | Roadmap |
| --- | --- | --- |
| 0074 | arm64: dts: qcom: pdx245: ask 0.912 V of the UFS PHY's core supply | 35a |
| 0075 | arm64: dts: qcom: pdx245: describe the PMIC's power-on log memory | 35i, 35c |
| 0076 | pinctrl: qcom: spmi-gpio: a test switch to read back push-pull outputs | 35k |
| 0077 | arm64: dts: qcom: pdx245: a by-hand user of L1B for the camera power chip test | 35k |
| 0078 | nfc: nxp-nci: let the enable line stay high while the NFC device is down | 35f |
| 0079 | arm64: dts: qcom: pdx245: keep the NFC chip's enable line high for the eSIM | 35f |
| 0080 | ASoC: codecs: lpass-va-macro: make the settled high-pass corner adjustable | 35m |
| 0081 | Input: sw82907: print start-up information at information level | 35n |
| 0082 | drm/msm/dsi: print the raw timeout and FIFO status with a host error | 35n |
| 0083 | remoteproc: qcom: pas: name each step of a stop; a switch to take assigned memory back at stop | 35i |
| 0084 | pdx245_defconfig: K16 gets a release name of its own | all |
| 0085 | soc: qcom: apr: set the GPR callback before the driver's probe | 35h |
| 0086 | net: ipa: IPA v5.5: the plain LAN consumer endpoint and the bus limits | modem stop (blockers rundown, 1.2) |

Checked off the phone (Linux 7.3.7 with the 84 patches, K15's settings,
clang 18.1.3, the kernel's own build): all twelve apply; the seven changed C
files compile with W=1 and no message; the device tree compiles with no
message (146,931 bytes, SHA-256
6552ab50f0789c3d08b964b509610c9bec61e3a17d71976cd7b72dc489ed022c); the
binding check gives K15a's 17 messages plus the usual two for the new test
device. No whole kernel was built.

Notes:

- 0076, 0077 and 0082 are test or diagnostic changes and not for upstream
  as they stand; 0083 holds two changes and is to be split.
- 0076's switch and 0083's switch are off by default and change nothing
  until switched on at run time.
- 0077 is Linux's first request for L1B when its files are written; see
  the rundown (35k) for the risk.
- 0085 is taken from linux-perpetua (perpetua/v7.3 at f1a9549); the commit
  that introduced it there was not in the part of their history read, so
  its author is still to be credited in the patch.
- 0086 (8 December, agreed by Störm): Sony's values for the AP's LAN
  receive endpoint (channel 14, endpoint 17) and the two bus limits. The
  same corrections were posted upstream by Alexander Koskovich on
  16 April 2026 and are carried by linux-perpetua. A table change only;
  not compiled here. Mobile data and texts are checked before any stop
  test (Roadmap 37).

## plasma-nm (not the kernel)

`plasma-nm/0001-handler-remember-across-restarts-which-radios-airpla.patch`,
against KDE/plasma-nm v6.8.4, for Roadmap 35j. Not compiled (no Qt or KDE
build environment where it was written). It would become the third patch
of `packages/arch/plasma-nm` once built and agreed.
