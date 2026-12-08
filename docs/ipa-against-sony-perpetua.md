# The data-path driver, file by file, against Sony and linux-perpetua

Written 8 December 2026, 20:15, after Störm asked (19:57) whether this
was "not possible yet". It was possible; it had been left for time.
Störm (spoorun), including assistance from Claude.

Three trees: mainline 7.3.7 with our patches (`drivers/net/ipa`, the
k16-work tree with draft 0086); linux-perpetua (perpetua/v7.3 at
f1a9549, the same 7.3.7 underneath); Sony's driver (dataipa in
kernel-copyleft f82b117: `ipa_v3/ipa_utils.c`, `ipa.c`,
`ipa_qmi_service.c`, `ipa_i.h`, `ipahal/ipahal_reg.c`,
`gsi/gsihal/gsihal_reg.c`). Sony's driver is a different program from
mainline's, so against Sony the comparison is by what each file does,
not line by line.

## 0. Summary

| Part (mainline file) | Against Sony | Against linux-perpetua |
|---|---|---|
| Endpoint table, bus limits, resource limits (`data/ipa_data-v5.5.c`) | compared whole: one endpoint wrong, two limits swapped (draft 0086) | they carry the corrections |
| Memory layout (same file) | compared whole: every region the modem is told of matches; one oddity (2.1) | same as mainline |
| Register addresses, data path (`reg/ipa_reg-v5.5.c`, 46 registers) | compared whole: 45 the same, one wrong (2.2) | same as mainline, the wrong one too |
| Register addresses, transport (`reg/gsi_reg-v5.0.c`, 53 registers) | compared whole: 51 the same, 2 not in Sony's table and consistent with it | not changed by them |
| The message to the modem at start (`ipa_qmi.c`, `ipa_qmi_msg.*`) | compared whole: Sony sends three things we do not (2.3) | they send all three |
| Stop and restart steps (`ipa_modem.c`, `ipa_endpoint.c`, `gsi.c`) | compared by step (K16 rundown 35i; 2.4 here) | they halt the modem's channels after a stop and hold power while it restarts |
| Microcontroller set-up (`ipa_uc.c`, `ipa_mem.c`) | their marker word is not in Sony's source (2.5) | they write a marker word |
| Register bit layouts; each endpoint's settings; bandwidth and power handling; sleep | not compared yet (section 4) | not changed by them |

## 1. linux-perpetua against plain 7.3.7: all 13 changed files read

1. `data/ipa_data-v5.5.c`: the LAN endpoint and bus limits (as draft
   0086); a second table for their newer chip; the modem's statistics
   counters (first 128, count 52); for the newer chip only, the
   modem's channels to halt (0 to 8).
2. `gsi.c`, `gsi.h`: a function that halts a set of the modem's
   channels.
3. `ipa_modem.c`: after the modem has stopped, halt those channels
   (only where the table names any; not for our chip in their tree).
4. `ipa_uc.c`, `ipa_uc.h`: hold the data path's power while a
   restarting modem boots; let go when the start-up exchange is done.
5. `ipa_mem.c`: from version 5.5 on, a marker word at the start of the
   microcontroller's memory; and the shared-memory item's address and
   size are kept for the message below.
6. `ipa_qmi.c`, `ipa_qmi_msg.c`, `ipa_qmi_msg.h`: three more fields in
   the message to the modem at start (2.3).
7. `ipa.h`, `ipa_data.h`, `ipa_main.c`: the fields and the table entry
   the above need.

## 2. Against Sony: what differs

### 2.1 Memory layout

All 25 regions of mainline's table were set beside Sony's IPA 5.5
partition. Every region whose place the modem is told (tables,
headers, processing contexts, quota and drop statistics, the modem's
own block) has Sony's offset and size. One oddity: mainline's table
keeps two regions for the main processor's filter rules at 0x29b8 and
0x2b40, which lie inside the tethering-statistics region as Sony (and
mainline's own table) sizes it, 0x2910 to 0x2cd0; the second runs
0x98 past its end into the next region. Sony gives those two regions
no size. Mainline's driver does not use them; it only writes two
check words in front of the first. No effect seen. A fault in the
upstream table all the same.

### 2.2 Register addresses

- Data path: 45 of 46 the same as Sony's version 5.5 table. Wrong: the
  route-cache configuration register, 0x1060 in mainline's 5.5 file
  against 0x1070 in Sony's 5.0 and 5.5 tables and in mainline's own
  5.0 file. So at set-up mainline writes zero to an unnamed register
  of endpoints 0 to 10 and leaves the real one as it was. A slip in
  the upstream file, very probably; linux-perpetua has it too. The
  effect here is not known; data works with it.
- Transport: 51 of 53 the same. The other two (the masks for another
  processor's channel and event interrupts) are not in Sony's table;
  their addresses fit between the status and clear registers Sony
  lists.
- Only addresses are compared. The bit layout inside each register is
  not (section 4).

### 2.3 The message to the modem at start

Sony's driver always sends, and mainline with our patches does not:

1. The range of statistics counters that belong to the modem: first
   128, last 179 (52 counters of 16 bytes), and where their memory
   starts.
2. The size of the shared-memory item the main processor set up.
3. Where the peripheral statistics are (2 KiB at the start of that
   item).

linux-perpetua sends all three, with Sony's numbers for our chip. The
author of the April patch found that on a sister chip the modem
brings the system down without the first (his cover letter). Here the
modem runs without them. What it does with the counters when it is
not told which are its own is not known.

Everything else in the message matches Sony's, with the statistics
sizes corrected on 2 December.

### 2.4 Stop steps

As in the K16 rundown (35i) and the blockers rundown (1.2), with one
addition from tonight's whole-table comparison: before a shutdown
Sony's driver quiets all nine of the modem's endpoints (flow control
on its four senders, drop-when-blocked on its five receivers); after
it, it halts all nine channels and checks each is empty. Mainline
quiets the three it lists and has no step after the shutdown. A
caution against reading too much into the three: mainline's tables
list the same three for every chip from version 4.5 on, so this is
how the upstream driver is built, not a slip in our chip's table.

### 2.5 The marker word

linux-perpetua writes 0xabcdef01 at the start of the
microcontroller's memory from version 5.5 on. Sony's driver for this
phone has neither that value nor any write at that place for version
5 (searched; `ipa.c` read around the check-word writes). It probably
comes from the newer chip's driver. Not proposed here.

## 3. Proposed

1. A one-line patch: the route-cache configuration register at 0x1070
   (Sony's value, and mainline's own for version 5.0). For K16 as its
   own draft (0087), and for upstream.
2. The three fields of 2.3, carried over from linux-perpetua (GPL-2.0,
   credited), as its own draft (0088). About 170 lines in six files.
   Devil's advocate: it changes what a working modem is told at
   start; Sony's value by default, but one change at a time, so after
   0086 is tested.
3. The halt list for the halt switch (Roadmap 36 i): channels 0 to 8.
4. To report upstream with the above: the overlapping filter regions
   of 2.1.

## 4. Still not compared

In this order:

1. The bit layout inside each of the 99 registers (the addresses
   match; a wrong field would not show in tonight's comparison. An
   upstream fix of April 2026 for one register's fields is known here
   by its title only; it was not read).
2. Each endpoint's settings beyond its number: aggregation, status,
   header and checksum settings, against Sony's.
3. Bandwidth and clock handling, and sleep and wake.
4. Sony's own stop functions line by line (only their call order was
   read tonight).

## Sources

- Linux 7.3.7 with our patches, k16-work at 768be5add:
  `drivers/net/ipa` (data, reg, `ipa_qmi.c`, `ipa_table.c`,
  `ipa_mem.c`, `ipa_modem.c`, `ipa_endpoint.c`).
- denialwm/linux-perpetua, perpetua/v7.3 at f1a9549: the same folder.
- sonyxperiadev/kernel-copyleft, 69.2.A.2.xxx, f82b117:
  `kernel-modules/qcom/opensource/dataipa/drivers/platform/msm/`
  `ipa/ipa_v3/ipa_utils.c`, `ipa.c`, `ipa_qmi_service.c`, `ipa_i.h`,
  `ipa/ipa_v3/ipahal/ipahal_reg.c`, `gsi/gsihal/gsihal_reg.c`.
- Alexander Koskovich, "[PATCH RFC 0/4] net: ipa: add support for
  Eliza SoC (IPA 5.5)", 16 April 2026 (read 8 December 2026):
  https://lore.kernel.org/all/20260416-eliza-ipa-v1-0-f4109a8e43c4@pm.me/
