# Störm Xperia 1 VI Device Tree for Arch Linux

Authors of this note: Störm (spoorun) with Claude, 23 November 2026.

`sm8650-sony-xperia-asahi-pdx245.dts` is the device tree of this port for
the Sony Xperia 1 VI (XQ-EC54, Sony's code name pdx245, Qualcomm SM8650),
as it stands in kernel K14d (Linux 7.3.5, flashed 21 November 2026).

- In the kernel tree its place is
  `arch/arm64/boot/dts/qcom/sm8650-sony-xperia-asahi-pdx245.dts`.
- It is what the 56 patches in `patches/linux-7.3.5/` produce when applied
  in name order to plain Linux 7.3.5; 28 of them touch this file. This copy
  is for reading and comparing. The patches are the source.
- 1,321 lines, 30,141 bytes. SHA-256:
  `84d8656726a46dcbea3ac41327725735247a8a6a1a1425adac3b9cf79b13da95`
- Licence: GPL-2.0 OR BSD-3-Clause (the file's first line).
- Authors: Igor Belwon wrote the base (patches 0001-01, 0001-04, 0001-06
  and 0001-07, 4 to 30 May 2026; https://github.com/BotchedRPR/linux,
  branch master, commit 7386351189). Störm (spoorun) with Claude wrote the
  rest, 14 to 21 November 2026. By `git blame`, 951 lines were last written
  by Igor's patches and 370 by ours.
- The file's own header names only Igor Belwon; whether to add this title
  and a line for Störm inside the file is undecided (Tasks document).
- Sony's sources used for our parts: https://github.com/sonyxperiadev/kernel-copyleft-dts
  (somc-asahi-audio-common.dtsi, pineapple-asahi-common.dtsi,
  somc-asahi-display.dtsi, pineapple-pmic-overlay.dtsi,
  pineapple-audio-overlay.dtsi), read 14 to 21 November 2026.

The file is written out part by part, with a note on the patches behind
each part, in the document "X1VI Device Tree":
https://claude.ai/artifact/BjTtfRuXt4yDjPSDWRzwFx

To check this copy against the patches:

    git -C linux checkout v7.3.5
    git -C linux am /path/to/port/patches/linux-7.3.5/*.patch
    sha256sum linux/arch/arm64/boot/dts/qcom/sm8650-sony-xperia-asahi-pdx245.dts
