# The data-path driver, file by file, against Sony and linux-perpetua

Written 8 December 2026, 20:03, after Störm asked (19:57) whether this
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
| Register bit layouts; each endpoint's settings; bandwidth and power handling; sleep; Sony's stop functions line by line | compared (section 4, added 20:29): no field we write sits wrongly; the stop quiets fewer of the modem's endpoints than Sony's and waits without limit | not changed by them |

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
it, it halts all nine channels (correction, 20:29: for version 4.0
and later it returns before the emptiness check; the check is for
older chips; 4.4 below). Mainline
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
   Written 9 December as 0087, with the Fixes tag for 1bfeafabcd5e
   (the commit that added the IPA v5.5 register file, 2023).
2. The three fields of 2.3, carried over from linux-perpetua (GPL-2.0,
   credited), as its own draft (0088). About 170 lines in six files.
   Written 9 December as 0088, behind a module option that is off
   (`options ipa init_stats_info=1`). One difference from
   linux-perpetua, following Sony: the filter and route statistics
   start is sent without the shared-memory base offset; the base is
   printed so the two can be compared. Authors credited: Doctor Logix's
   three commits of 19 October 2026.
   Devil's advocate: it changes what a working modem is told at
   start; Sony's value by default, but one change at a time, so after
   0086 is tested.
3. The halt list for the halt switch (Roadmap 36 i): channels 0 to 8.
4. To report upstream with the above: the overlapping filter regions
   of 2.1.
5. Added 20:29 (from 4.4): a switch-controlled step for the modem
   stop that quiets all nine of the modem's endpoints as Sony's
   driver does (drop-when-blocked on endpoints 18 to 22; flow control
   on channels 0, 1, 2 and 8; status off on endpoints 12, 13, 15 and
   5, and on our endpoint 2), and a time limit on the wait that
   follows. Rundown first; to sit with the halt switch (Roadmap 36 h
   and i). Only if the K16 stop test with 0086 still hangs.
   Checked: Sony's source (read), linux-perpetua (its stop adds the
   halt only), the netdev list from 2023 on (nothing on this).
6. Added 20:29 (from 4.2, low priority): status suppression on our
   endpoint 2 as Sony sets it; mainline's comment that the field does
   not exist from version 4.0 on is contradicted by mainline's own
   register files for 4.5 to 5.5.

## 4. Compared at 20:29 (Störm, 20:07: "Yes continued with 3082")

### 4.1 The bit layout inside each register

Done by script (`/home/claude/work/ipa/fields.py` and `gfields.py`,
not in git): each field mask in mainline's `reg/ipa_reg-v5.5.c` and
`reg/gsi_reg-v5.0.c` set beside the masks Sony's construct and parse
functions use at version 5.5 (following each helper they call), then
every pair checked by name, and the misses by hand.

1. Data path, 46 registers, 37 with fields: 196 fields. All sit where
   Sony's do, with these exceptions, none of which we write:
   a) `IPA_TX_CFG`: mainline has bit 10 "second outstanding prediction
      enable" and bit 11 "max beats 256 disable"; Sony has the two the
      other way round. Mainline writes this register only for versions
      above 4.0 and below 4.5, so never on our chip.
   b) `ROUTE`: Sony's mask for the default header offset is 0x3ff00
      with a shift of 16, which cannot hold; mainline's 0x3ff0000 is
      the consistent one. Both drivers write 0 there.
   c) `CLKON_CFG` bit 31 and `ENDP_INIT_MODE` bit 30: names in mainline
      only. Mainline does not write `CLKON_CFG` from version 4.5 on,
      and leaves bit 30 at 0.
   d) Four registers Sony writes as whole values rather than by field
      (`ENDP_INIT_SEQ`, `FILT_ROUT_CACHE_FLUSH`, `IPA_IRQ_UC`, the
      local packet-processing base), and the timer-granularity
      register, which Sony builds with a macro: checked by hand; same
      layout (mainline's 8-bit sequencer field spans Sony's two 4-bit
      ones).
2. Transport, 53 registers, 15 with fields: 56 fields, all where
   Sony's are, the error-log, scratch and interrupt-type registers
   checked against Sony's bit structures (`gsi.h`, `gsi_log_err`,
   `gsi_ee_scratch`) and the interrupt-type value (`GSI_INTR_IRQ` 1).
   The generic command's opcodes and result codes match too.
3. The upstream fixes of spring 2026 for these layouts are in 7.3.7:
   "net: ipa: fix GENERIC_CMD register field masks for IPA v5.0+" and
   "fix event ring index not programmed for IPA v5.0+" (Luca Weiss,
   3 April 2026), "Fix programming of QTIME_TIMESTAMP_CFG" and "Fix
   decoding EV_PER_EE for IPA v5.0+" (9 April 2026). Titles read on
   lore.kernel.org; their presence checked in our code (the generic
   command's fields equal Sony's version 3.0 ones; the event ring index
   is written to the channel's second context word; the timestamp and
   event-count fields as Sony's), so the patch texts were not needed.
   This settles the "fix of April 2026 for one register's fields" that
   section 4 named by title only.
4. Also in 7.3.7, read whole: "net: ipa: fix stalled modem TX queue
   after runtime resume" (Jorijn van der Graaf, 15 August 2026, seen
   on a Fairphone 6 as mobile data going deaf within hours). Our
   `ipa_modem.c` has its change.

### 4.2 Each endpoint's settings beyond its number

Sony's values from `ipa_utils.c` (the IPA 5.5 rows), `ipa_dp.c`
(channel and event-ring set-up, `ipa3_assign_policy`) and `ipa.c`
(`ipa3_setup_apps_pipes`); ours from `data/ipa_data-v5.5.c`,
`ipa_endpoint.c` and `gsi.c`.

| Setting | Ours | Sony's | Effect |
|---|---|---|---|
| Resource groups, the four AP endpoints | UL, UL, UL, DL | the same | none |
| Sequencer, AP to modem (ep 2) | 0x04 | 0x04 | none |
| Sequencer, AP command (ep 14) | DMA (0x00) | DMA only (0x00) | none |
| Transfer limits (TLV) | 20, 9, 25, 9 | the same | none |
| Aggregation, LAN receive (ep 17) | on, 500 µs, byte limit worked out from the 8 KB buffer (6 KB with 4 KB pages) | on, 500 µs, 6 KB | none found |
| Aggregation, modem data receive (ep 24) | on, 500 µs, end-of-frame close | on, 500 µs, end-of-frame close; byte limit may be set at run time by Sony's network manager | none found |
| Header padding, receive | 4-byte alignment (2) | 2 | none |
| Status, AP to modem (ep 2) | on, to endpoint 22 | on, to endpoint 22, with suppression | ours sends a status for every packet; Sony's does not (proposal 6) |
| Status, LAN receive | on | on | none |
| Prefetch mode | escape buffer only on ep 2, 17, 24; prefetch buffers on ep 14 | smart prefetch (empty level 3) on ep 2 and 24; escape buffer only on ep 14 and 17 | speed only |
| Round-robin weight | 15 on the command channel, 0 elsewhere | 15 and 1 | none expected |
| Doorbell engine, max prefetch, doorbell in bytes | off, one segment, on | the same | none |
| Event-ring interrupt moderation | 1 ms, every event | 0.5 ms, every 20 events where Sony uses NAPI | latency and wake-ups only |

Sony's LAN receive also carries an exception header and Sony's own
packet handling; ours uses mainline's status-based handling instead.
That is a different design on the AP's side, not a setting the modem
sees.

### 4.3 Bandwidth, clock, power and sleep

1. Clock: ours is fixed at 120 MHz. Sony's driver has four levels
   (120, 240, 500, 600 MHz; `ipa_utils.c`) chosen from the throughput
   its users declare, against thresholds of 2,000, 4,000 and 8,000
   Mbit/s (Sony's device tree). Our fixed rate is Sony's lowest.
2. Bus bandwidth: ours votes one memory path at 600 MB/s average and
   1.9 GB/s peak, and the configuration path at 76.8 MB/s. Sony's tree
   votes three paths by level; at its lowest level memory peak is
   1.3 GB/s and the configuration path 76.8 MB/s, rising to 5.5 GB/s
   peak at the top levels. Ours sits between Sony's two lowest levels;
   only very high data rates would want more.
3. Sleep: ours lets the data path's power go 500 ms after the last use
   (autosuspend); Sony's power manager waits 100 ms
   (`IPA_PM_DEFERRED_TIMEOUT`). Power, not correctness.
4. The clock vote shared with the modem (two smp2p bits, "clock
   enabled" and "valid"): the same handshake in both.

### 4.4 Sony's stop functions line by line

Read whole: `rmnet_ipa.c` (the modem notifier), `ipa.c`
(`ipa3_q6_pre_shutdown_cleanup`, `ipa3_q6_pipe_flow_control`,
`ipa3_q6_avoid_holb`, `ipa3_q6_clean_q6_tables`,
`ipa3_q6_set_ex_path_to_apps`, `ipa3_q6_post_shutdown_cleanup`,
`ipa3_halt_q6_gsi_channels`, `ipa3_q6_pre_powerup_cleanup`),
`ipa_utils.c` (`ipa3_tag_process`). Sony's device tree sets the flags
that choose the paths below (`qcom,ipa-endp-delay-wa-v2`,
`qcom,modem-cfg-emb-pipe-flt`).

| Step | Sony | Ours (`ipa_modem_crashed`) |
|---|---|---|
| Hold power | proxy clock vote | runtime power held |
| Stop the modem's senders | flow control on all four (channels 0, 1, 2, 8) | flow control on two (0, 2) |
| Drop-when-blocked on the modem's receivers | all five (endpoints 18 to 22), written twice | one (22), written twice |
| Clear the modem's filter and route entries, flush the caches | yes; failure is a deliberate panic | yes; failure logged |
| Status off on modem senders | four (12, 13, 15, 5) and the AP's endpoint 2 | two (12, 15) |
| Pipeline clear with a tagged packet to the LAN receive endpoint | waits up to 1,000 ticks, then a deliberate panic | waits with no limit |
| Restart the modem's senders | flow control off | the same |
| Halt the modem's channels | all nine, up to 10 tries each, 5 to 10 ms apart | none |
| Before the next start | clean QMI state, clock vote, freeze vote reset | memory regions zeroed, power hint to the microcontroller |

The emptiness check through the microcontroller runs only on chips
before 4.0 (corrected in 2.4). Read against the hang: a receiver the
modem has stopped draining, without drop-when-blocked, can hold the
pipeline, so the tagged packet would never arrive. Before 0086 the tag
also went to endpoint 16, which we never set up; that alone explains a
tag that never comes back. So the K16 stop test with 0086 comes first,
and proposal 5 only if it still hangs.

### 4.5 Still not compared

1. The microcontroller's own code and its commands (closed firmware;
   only the AP's side read).
2. Settings Sony's driver takes at run time from its network manager
   (ingress format, aggregation sizes): not knowable from the source.
3. The filter and route table contents the modem writes.

Plan proposed 8 December, 23:39 (Störm asked, 23:34):

1. Microcontroller: its firmware on Linux is the phone's own (the
   ipa_fws pieces copied from the phone's modem partition backup on
   30 November), so the code is the same as under Android. What is
   left is what our side sends it: mainline's `ipa_uc.c` against
   Sony's `ipa_uc.c` line by line (commands, the answers waited for,
   time limits), and linux-perpetua's power hold while a modem
   restarts. Desk work, before the K16 build.
2. Run-time settings from Sony's network manager: the data format
   agreed with the modem (link layer, aggregation in both directions,
   limits). One reading on our phone (what Linux agreed), and Sony's
   values from the data configuration file in the firmware package
   (values only; the file never in git). After K16: mobile data works,
   so this is not a blocker.
3. The modem's own table contents: not planned. The modem writes them
   at run time into the regions whose layout matches Sony's; neither
   driver reads them back, and both clear the modem's entries at a
   stop. Reopened only if a data fault points there.

### 4.6 The microcontroller exchange, compared 9 December

Störm agreed the plan above (9 December, 00:23, item 3166 d). Read
whole: mainline's `ipa_uc.c` (7.3.7; unchanged in master of 8 December,
7.4-rc6), Sony's `ipa_uc.c` and `ipa_uc_offload_i.h` (the shared-memory
layout), Sony's `rmnet_ipa.c` modem notifier, the INIT_DRIVER request
in both, and linux-perpetua's `ipa_uc.c` changes.

| Part | Sony | Ours | How known |
|---|---|---|---|
| Shared memory, first 40 bytes (command, parameters, response, event, error address, state, warnings, interface version) | the layout below; Sony adds one word at 0x28 for statistics | the same 40 bytes | read |
| Doorbell to the microcontroller | 1 written to 0xc01c (IPA_IRQ_EE_UC, EE 0); a mailbox is used only with `qcom,use-rg10-limitation-mitigation`, which Sony's tree does not set | 1 written to 0xc01c | read |
| Commands sent | error-fatal at a panic (then 100 µs), plus, at load, HOLB monitoring and an event ring (Sony's tree sets `qcom,ipa-uc-holb-monitor`) and offload-feature commands | error-fatal at a panic (then 100 µs), nothing else | read; that HOLB monitoring serves only USB and Wi-Fi offload channels is inferred from its callers |
| Microcontroller ready (INIT_COMPLETED) | proxy power dropped; register retention switched on by the message `{class: bcm, res: ipa_pc, val: 1}` to the always-on processor | the same: power dropped, the same message (spaced differently) through `qcom,qmp` | read |
| Telling the modem the microcontroller is loaded (INIT_DRIVER TLV 0x18) | left out at first start; 1 after a modem restart | 0 at first start, 1 after | read; the same meaning |
| Error event from the microcontroller | deliberate panic | logged | read |
| Power around a modem stop | proxy clock vote from before the shutdown until after it | power held only during our own clean-up (`ipa_modem_crashed`), then released (autosuspend 500 ms); a clock query from the modem holds it on only if it comes while power is on | read |
| Power while a restarted modem starts | proxy clock vote from before power-up | none after the first start (`ipa_uc_power` acts once); linux-perpetua holds it until the modem handshake ends | read |

What it changes:

1. The exchange itself matches Sony's in everything our driver does.
   Nothing to change there.
2. Power around a modem stop differs, and that bears on blocker 1. If
   our clean-up finishes and the modem's own shutdown then touches
   the data path after power is gone, that could reset the phone
   (inferred; not shown). Proposed (not agreed): a switch, off by
   default, that holds power from before the shutdown until after it,
   as Sony's driver does, to sit with the quiet-all-nine switch and be
   tried only if the K16 stop test with 0086 still resets.
3. Power while a restarted modem starts: linux-perpetua's hold (as
   Sony's) matters once a stop succeeds and the modem is started
   again. Proposed with item 2, the same switch.

Items 2 and 3 written 9 December as draft 0091 (Störm, 3277): one
switch, `modem_power_hold`, off, changeable at run time; the start-up
half follows Reixo's 04ceb136a9ae (credited). The halt list of section
3, item 3, written the same night as 0094 (`modem_channel_halt`, off;
channels 0 to 8; Reixo's 7e54e1068561, credited).

## Sources

- Linux 7.3.7 with our patches, k16-work at 768be5add:
  `drivers/net/ipa` (data, reg, `ipa_qmi.c`, `ipa_table.c`,
  `ipa_mem.c`, `ipa_modem.c`, `ipa_endpoint.c`).
- denialwm/linux-perpetua, perpetua/v7.3 at f1a9549: the same folder.
- sonyxperiadev/kernel-copyleft, 69.2.A.2.xxx, f82b117:
  `kernel-modules/qcom/opensource/dataipa/drivers/platform/msm/`
  `ipa/ipa_v3/ipa_utils.c`, `ipa.c`, `ipa_qmi_service.c`, `ipa_i.h`,
  `ipa/ipa_v3/ipahal/ipahal_reg.c`, `gsi/gsihal/gsihal_reg.c`;
  added 9 December: `ipa/ipa_v3/ipa_uc.c`, `ipa_uc_offload_i.h`,
  `ipa_qmi_service_v01.c`, `rmnet_ipa.c`, and
  `include/uapi/linux/ipa_qmi_service_v01.h`.
- Alexander Koskovich, "[PATCH RFC 0/4] net: ipa: add support for
  Eliza SoC (IPA 5.5)", 16 April 2026 (read 8 December 2026):
  https://lore.kernel.org/all/20260416-eliza-ipa-v1-0-f4109a8e43c4@pm.me/
- Added for section 4 (20:29), the same Sony tree: `ipa_v3/ipa_dp.c`,
  `ipa_v3/rmnet_ipa.c`, `ipa_v3/ipa_pm.c` and `ipa_pm.h`,
  `ipa_v3/ipahal/ipahal_reg_i.h` and `ipahal_reg.h`, `gsi/gsi.c`,
  `gsi/gsi.h`, `gsi/gsihal/gsihal_reg_i.h` and `gsihal_reg.h`,
  `include/linux/msm_gsi.h`, `include/uapi/linux/msm_ipa.h`; Sony's
  device tree as compiled on 8 December (node `qcom,ipa@3e00000`).
- lore.kernel.org, netdev, search `s:"net: ipa"` from 1 March to
  1 June 2026 (result list read whole, 8 December 2026):
  https://lore.kernel.org/netdev/?q=s%3A%22net%3A+ipa%22+d%3A20260301..20260601
- Jorijn van der Graaf, "[PATCH net] net: ipa: fix stalled modem TX
  queue after runtime resume", 15 August 2026 (read whole, 8 December
  2026): https://lore.kernel.org/netdev/20260815040302.653650-1-jorijnvdgraaf@catcrafts.net/
