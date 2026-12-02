# Störm Xperia 1 VI Device Tree for Arch Linux

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

`sm8650-sony-xperia-asahi-pdx245.dts` is the device tree of this port for
the Sony Xperia 1 VI (XQ-EC54, Sony's code name pdx245, Qualcomm SM8650).

- In the kernel tree its place is
  `arch/arm64/boot/dts/qcom/sm8650-sony-xperia-asahi-pdx245.dts`.
- It is what the 57 patches in `patches/linux-7.3.5/` produce when applied
  in name order to plain Linux 7.3.5; 29 of them touch this file. This copy
  is for reading and comparing. The patches are the source.
- 1,324 lines, 30,265 bytes. SHA-256:
  `5d07c143ea804c71a28e4c7e105b23a094bf1fa06e2e920e030c13d02a2a58f0`
- Kernel K14d (flashed 21 November 2026) was built from patches 0001-01 to
  0044. Patch 0045 (23 November 2026) adds the title and Störm's copyright
  line to the header: comments only. The compiled device tree is the same,
  byte for byte, with and without it (142,711 bytes; checked with cpp and
  dtc on 23 November 2026). Before 0045 the file had 1,321 lines and the
  SHA-256 84d8656726a46dcbea3ac41327725735247a8a6a1a1425adac3b9cf79b13da95.
- Licence: GPL-2.0 OR BSD-3-Clause (the file's first line).
- Authors: Igor Belwon wrote the base (patches 0001-01, 0001-04, 0001-06
  and 0001-07, 4 to 30 May 2026; https://github.com/BotchedRPR/linux,
  branch master, commit 7386351189). Störm (spoorun), assisted by Claude, wrote the
  rest, 14 to 23 November 2026. By `git blame`, 951 lines were last written
  by Igor's patches and 373 by ours.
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
