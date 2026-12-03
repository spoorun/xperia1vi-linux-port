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

- 0046 (2 December 2026): IPA v5.5's modem data endpoints, 24 and 22 in
  place of v5.0's 23 and 21, from the downstream IPA 5.5 table. Tested
  2 December 2026 as a lone ipa.ko on K14d (Störm's choice of that day):
  the endpoints read 24 and 2 and mobile data works (ping and HTTPS over
  the mobile link, packets received). To go into the next kernel.
- 0047 (2 December 2026): the modem's quota and drop statistics sizes sent
  as the regions' sizes, without the shared memory base added, as the
  downstream IPA driver does (ipa_qmi_service.c). Tested 2 December 2026
  as a lone ipa.ko with 0046 on K14d: mobile data works as with 0046 alone,
  no difference seen. To go into the next kernel with 0046.
- 0048 (3 December 2026): ath12k sends the scan priority it computes to the
  Wi-Fi firmware; without it every host scan goes out at priority 0
  (VERY_LOW). Edouard Durand's patch, carried under his name with his
  message unchanged, from ROCKNIX (https://github.com/ROCKNIX/distribution,
  pull request 3189, commit 8638e1d190de,
  projects/ROCKNIX/devices/SM8550/patches/linux/1020-wifi-ath12k-send-the-computed-scan-priority-to-the-f.patch);
  only the line numbers and index line were regenerated for 7.3.5. Agreed by
  Störm 3 December 2026 (chat point 65 a). Not yet built or tested here. For
  the next kernel (K15), with 0046 and 0047.

## 22 November 2026: patch 0001 split; authors

Authors of this note: Störm (spoorun) assisted by Claude, 22 November 2026.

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
were also written assisted by Claude and carry no such line. Patch 0017's title has
lost a stray "]". Apart from these header lines, no patch's content has
changed.

## 23 November 2026: co-author lines on 0002 to 0027

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

Patches 0002 to 0027 were written assisted by Claude and now say so: each carries
"Co-Authored-By: Claude <noreply@anthropic.com>" and a Claude-Session line,
as 0001-09 to 0001-13 and 0028 to 0044 already did (Störm's decision of
23 November 2026). The line names no model, because which model wrote these
26 patches (14 to 18 November 2026) is not recorded.

The 26 files were written again from the commits, so they now have the same
form as the other 30: a first line of zeros in place of a commit number, and
"[PATCH]" in place of "[PATCH nn/38]". The change part of every file is the
same, byte for byte, as before (compared file by file). All 56 files applied
in name order to plain Linux 7.3.5 still give the K14d tree (checked with
`git am` on 23 November 2026). Igor Belwon's eight, 0001-01 to 0001-08, are
untouched and carry no co-author line.

The device tree these patches produce is also kept whole, for reading, in
`device-tree/` (added the same day).

## 23 November 2026: patch 0045, the device tree's title and copyright line

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

Patch 0045 adds two things to the header comment of the device tree: the
title "Störm Xperia 1 VI Device Tree for Arch Linux" and the line
"Copyright (c) 2026, Störm", under Igor Belwon's (Störm's decision of
23 November 2026). It changes comments only: the device tree compiled with
and without it is the same, byte for byte (cpp and dtc, 23 November 2026).
Kernel K14d was built from 0001-01 to 0044; a kernel built with 0045 too has
the same device tree. The series is now 57 files.

## 23 November 2026, later: the address in patch 0045's copyright line

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

Patch 0045 was written again, an hour after it was first committed: its
copyright line now reads "Copyright (c) 2026, Störm
<627140+spoorun@users.noreply.github.com>", the address the patches of this
series are sent from (Störm's decision). Nothing else in it changed, no
kernel had been built with it, and the compiled device tree is still the
same, byte for byte, with and without it.
