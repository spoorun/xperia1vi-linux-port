# K16 drafts

Drafts for kernel K16 (Roadmap, Batch IV 35), written overnight on
8 December 2026 for Störm to read. Authors: Störm (spoorun), including
assistance from Claude. The rundown is `docs/k16-rundown.md`; read it first.

Nothing here is built into a kernel, installed, flashed or tested on the
phone. Each draft still needs Störm's decision before it joins
`patches/linux-7.3.7`.

## Kernel (0074 to 0094)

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
| 0087 | net: ipa: IPA v5.5: the router cache register is at 0x1070 | modem stop (data-path comparison, 2.2) |
| 0088 | net: ipa: IPA v5.5: a switch to send the modem its statistics and SMEM item | data path (data-path comparison, 2.3) |
| 0089 | regulator: slg51000: take CS low again when the probe fails | camera power chip (blockers rundown, 3.2b) |
| 0090 | arm64: dts: qcom: pdx245: reserve the hardware-fence buffer at Sony's place too | memory (port against Sony, 2.4) |
| 0091 | net: ipa: a switch to hold power while the modem stops and starts | modem stop (data-path comparison, 4.6) |
| 0092 | arm64: dts: qcom: pdx245: give L2G its two allowed modes for the hand test | supply-rail reset (blockers rundown, 2.4) |
| 0093 | regulator: qcom-rpmh: print each rail's state at start, before Linux votes | supply-rail reset, camera power (blockers rundown, 2.4, 3.5) |
| 0094 | net: ipa: a switch to halt the modem's channels after the modem stops | modem stop (data-path comparison, 3 item 3) |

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
  its author is still to be credited in the patch. (Done 9 December:
  see the section of that date below.)
- 0086 (8 December, agreed by Störm): Sony's values for the AP's LAN
  receive endpoint (channel 14, endpoint 17) and the two bus limits. The
  same corrections were posted upstream by Alexander Koskovich on
  16 April 2026 and are carried by linux-perpetua. A table change only;
  not compiled here. Mobile data and texts are checked before any stop
  test (Roadmap 37).
- 0087 to 0090 (9 December, written as agreed by Störm at 23:34 and
  00:23): the data path, the camera power chip's driver and the
  hardware-fence reservation each compile with W=1 and no message
  (`drivers/net/ipa/` whole, with 0086 to 0088; `slg51000-regulator.c`);
  the device tree with 0074 to 0090 compiles with no message (147,003
  bytes); checkpatch passes all four. 0088's switch is off by default
  (`options ipa init_stats_info=1` and a restart to try it). 0087 carries
  the Fixes tag the kernel's rules ask for; the commit that put 0x1060
  there is 1bfeafabcd5e (Alex Elder, 22 November 2023), found in
  linux-perpetua's full history.
- 0085's author, now found: Doctor Logix, linux-perpetua commit
  e8758b2600fe of 10 November 2026 (the same change, compared). The
  patch's message still says the author is to be credited; to amend
  once Störm agrees. (Agreed 01:56 and done; see below.)
- The kernel's rules on tool-assisted patches
  (`Documentation/process/coding-assistants.rst`, master of
  8 December 2026) say an AI agent must not add Signed-off-by; only the
  human submitter certifies the DCO. The drafts carry spoorun's
  Signed-off-by, added by Claude's commits. For Störm to decide before
  anything goes upstream. (Decided 01:56: removed; see below.)

## plasma-nm (not the kernel)

`plasma-nm/0001-handler-remember-across-restarts-which-radios-airpla.patch`,
against KDE/plasma-nm v6.8.4, for Roadmap 35j. Not compiled (no Qt or KDE
build environment where it was written). It would become the third patch
of `packages/arch/plasma-nm` once built and agreed.

## 9 December, 02:00 to 03:00 (Störm's decisions of 01:56)

- Signed-off-by removed from all of 0074 to 0090 (Störm, 3274 b); the
  drafts from 0091 on are written without it. checkpatch now reports
  "Missing Signed-off-by" for each, as it should until Störm adds his
  own. Nothing else in the patches changed: the tree is the same before
  and after (checked by tree hash).
- 0085 now credits Doctor Logix (linux-perpetua e8758b2600fe, the same
  change). Its author line is still spoorun's; for upstream it is to be
  Doctor Logix's, with their Signed-off-by (Störm, 3275).
- 0091 (Störm, 3277): IPA power held from the modem's "before shutdown"
  event to its "after shutdown" event, and from "before power-up" until
  the QMI handshake completes, as Sony's driver; the start-up half
  follows Reixo's 04ceb136a9ae (credited). Module switch
  `modem_power_hold`, off, changeable at run time.
- 0092 to 0094, from the Roadmap's K16 image list (36): L2G's two
  allowed modes with no initial mode (device tree); a print of every
  rail as the power manager reports it before Linux votes (on by
  default, `qcom_rpmh_regulator.start_print=0` turns it off); the halt
  of the modem's channels 0 to 8 after a stop (module switch
  `modem_channel_halt`, off; Reixo's 7e54e1068561, credited).
- Checked off the phone: 0091, 0093 and 0094 build with W=1 and no
  message (`drivers/net/ipa/` whole; `qcom-rpmh-regulator.c`); the
  device tree with 0074 to 0094 compiles with no message (147,023
  bytes); checkpatch: no message beyond the missing Signed-off-by and,
  for 0085, 0087, 0091 and 0094, commit IDs from other trees that this
  shallow tree does not hold. The binding check was not run for 0092.
  No whole kernel built.

## k16-image/ (proposed K16, for Störm's decision)

The drafts the Roadmap's K16 image list (36) asks for, in one set:
0075, 0076, 0077, 0083, 0084, 0086 to 0094 (14 patches). Not in it:
0074 (K16A, storage), 0078 and 0079 (eSIM, NFC chip's enable line),
0080, 0081 and 0082 (K17), 0085 (K16C, telephony).

They are exported from a branch built for this set on K15a's 84
patches, so their context lines fit without the drafts left out; the
files keep the draft numbers. `series` and `SHA256SUMS` are there as
in `patches/linux-7.3.7`. Checked off the phone: applied with
`patch -Np1 -F0` (the kernel package's own way) to Linux 7.3.7 with
the 84 patches, they give exactly the branch's tree (by tree hash);
the changed C files build with W=1 and no message; the device tree
compiles with no message: 146,990 bytes, SHA-256
634575a06a3ffc3b8190c1f7cdef37c61f52392e85d736474ad40b85d71d5a9a.
Nothing built whole, installed or run. The run instructions are in
`docs/k16-run.md`.

Moved 9 December 2026 (Störm's decision, 11:47): the 14 patch files of
`k16-image/` are now in `patches/linux-7.3.7/` under the same names; the
`series` and `SHA256SUMS` left in `k16-image/` are the record of the set
as proposed. The same day, 0085's author line was changed to Doctor
Logix's (Störm, 3320); their Signed-off-by is still to be asked for.
