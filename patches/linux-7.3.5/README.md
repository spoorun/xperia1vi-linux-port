# Kernel patches for Linux 7.3.5 (Sony Xperia 1 VI, pdx245)

Apply in order on plain Linux 7.3.5 with `git am`.

- 0001 to 0027: K13's commits (Igor Belwon's pdx245 commits and ours), unchanged.
- 0028 to 0038: K14 (21 November 2026).
- 0039: L2G at 1.704 V (K14b). Undone by 0041.
- 0040: drops the simple framebuffer again (K14c).
- 0041: takes the panel's vddr supply (L2G) out again (K14c).
- 0042: switches on the PMK8550 sleep clock output, GPIO 3 (K14d).
- 0043: built-in microphones through the VA macro (K14d). Needs sound
  topology version 4 (sound/topology/SM8650-PDX245-v4.m4).
- 0044: describes L2G, with nothing using it, as a handle for a by-hand
  test (K14d). Test scaffolding, not for upstream.

0001 to 0041 together give K14c; 0001 to 0044 give K14d. The three K14d
patches change the device tree only. See docs/status.md, 2026-11-21.

## 22 November 2026: patch 0001 split; authors

Authors of this note: Störm (spoorun) with Claude, 22 November 2026.

Patch 0001 was one combined commit, "pdx245 patches 0001 to 0013", under
Störm's name. It is now thirteen files, 0001-01 to 0001-13, in the order of
the kernel package they came from:

- 0001-01 to 0001-08: Igor Belwon's eight commits for this phone (the device
  tree, the SW82907 touch driver, the S6E3FAE panel driver, the settings
  fragment and the display clock fix), under Igor's name and dates, as
  carried in the kernel package since 13 November 2026. Source:
  https://github.com/BotchedRPR/linux, branch master, commit 7386351189.
- 0001-09 to 0001-13: ours of 14 November 2026 (panel power cycle; the PCIe
  iommu-cells change, a backport of Manivannan Sadhasivam's mainline change;
  touch reporting all fingers, after Sony's lxs_ts driver; the Bluetooth
  serial alias; the WCN7850 supply minimums).

The numbers 0002 to 0044 are unchanged. Apply every file in name order on
plain Linux 7.3.5:

    git am patches/linux-7.3.5/*.patch

The resulting tree is the same, byte for byte, as before the split (checked
on 22 November 2026 by applying all 56 files to plain 7.3.5 and comparing).

Authors: the patches written in this project name Störm (spoorun) as
author. 0001-09 to 0001-13 and 0028 to 0044 carry a Co-Authored-By line for
Claude; 0028 to 0044 named Claude as author until this date. 0002 to 0027
were written with Claude too and carry no such line. Patch 0017's title has
lost a stray "]". Apart from these header lines, no patch's content has
changed.
