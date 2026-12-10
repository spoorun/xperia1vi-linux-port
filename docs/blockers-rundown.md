# Blockers rundown (Roadmap, Batch IV 35, item 1), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026. Nothing here has been built for the phone, installed or
run on it.

It is the fuller rundown, with sources, of the three blockers Störm
ranked high on 8 December: the modem stop, the supply-rail reset (L2G)
and the camera power chip. It builds on `docs/k16-rundown.md` (35i, 35g,
35k) and does not repeat what is settled there; where it differs, this
file is the later one.

Why it matters (Störm, 15:45): if any of these turns out to have no or
little chance, the project is to be reviewed or left, and that has to be
known early. So each part ends with what decides it, what it costs if it
is never fixed, and a judgement, marked as judgement.

"Read" means read whole (cloned code, a document Störm sent, a doc of
ours). What could not be reached is in section 6, and nothing rests on
it.

## 0. Summary

| Blocker | State | Next evidence | If never fixed |
| --- | --- | --- | --- |
| Modem stop | Resets the phone. The same wall is recorded by two other projects on three other phones, one of them on this chip. | A repeat on K15a with the crash store read; then K16's step lines and the PMIC's power-on log. | No change of operator profile and no recovery from a modem crash without a restart of the phone, unless the modem's settings are made to last (no kernel). |
| Supply-rail reset (L2G) | Linux's first request resets the phone. One difference from Sony's first request is now found in the sources: Sony's carries a mode, ours does not. | K16: the PMIC's power-on log; a read-only print of each rail as the power manager reports it at start; the hand test in two steps (mode first). | Panel and touch rails stay as the bootloader leaves them (they work); they cannot be cut in sleep; every rail Linux has not yet asked for is a risk. |
| Camera power chip | Silent. The documents say when the chip answers, and Sony's module is written so that the chip must answer under Android with the select line alone. | Two checks on K15a with no kernel; K16's two tests. | No camera. Nothing else hangs on it. |

Judgement, all three together: none is shown to be without a chance.
The modem stop is the one most likely to stay unfixed, and it is also
the one with a way round. The supply-rail reset has the best lead. The
camera chip is the most open: after K16's tests it is either small work
or it needs a reading taken under Android.

## 1. Modem stop

### 1.1 What is measured

- Writing "stop" to the modem resets the phone (1 and 7 December). On
  1 December the modem acknowledged the shutdown and the secure world's
  shutdown call returned an error eight times before the reset; no data
  connection had been made that day. One stop that day ended cleanly and
  the next start reset the phone. Holding the crypto path's bandwidth as
  Sony's kernel does (patch 0049) changed nothing (7 December).
- The crash store kept the console log of the 7 December reset, and it
  was lost before it was read. So no log of a stop has been read yet.

### 1.2 What the sources say

- Sony's stop and ours are the same up to and through the shutdown
  calls (K16 rundown, 35i, the table). Sony's differs in two things
  that come after: it hands the modem's memory back, and its data-path
  driver halts the modem's own channels. Neither can explain a reset
  during the calls; both can explain a reset at the next start.
- Sony's kernel sets "recovery disabled", and Android does not stop the
  modem short of switching off. So a working stop is not shown under
  Sony's kernel either.
- New today, from the cerro project (the other SM8650 phone on mainline;
  `patches/cellular-ipa-rx-noaggr-c1/README.md`, read): its note says
  not to unload the data-path module or stop the modem on that phone,
  because "GSI STOP hangs the SoC" (observed 16 October 2026). Its
  `cellular-ipa-gsi-stop-c1` note and patch (read) put a name to it: the
  stop of the main processor's receive channel from the modem times out
  (the kernel's time-out line for that channel), and the modem then
  stops with a fatal error in its own data-path code. Their patch closes any
  open aggregation on that channel before the stop and allows 50 tries
  in place of 10. They also keep the data path from suspending.
- Checked against our tree (`drivers/net/ipa/ipa_modem.c`, 7.3.7, read):
  at a commanded stop the data-path driver runs its crash clean-up, and
  inside it stops the two channels to the modem, but only if the data
  interface is up at that moment. So on a stop with mobile data up we
  make the very stop cerro records as hanging; on 1 December, with no
  data connection ever made, we did not, and the phone reset all the
  same. So there are at least two separate things that can go wrong.
- phonewave (two phones with newer chips) records the same reset and is
  designed never to stop the modem; its kernel halts the modem's
  channels after a stop for one chip, not ours (K16 rundown, 35i).
- So three projects on four phones meet this wall, and none read has a
  stop that works. That is the strongest fact here.

- New, 8 December, evening, from the kernel's mailing-list archive
  (lore.kernel.org, read through Störm's browser; each message read
  whole):
  - Alexander Koskovich posted "net: ipa: fix IPA v5.5 configuration
    data" on 16 April 2026 (patch 2 of 4 of a request-for-comments
    series for another chip with our data-path version). It corrects
    four things in mainline's table for that version: the main
    processor's "LAN" receive endpoint (channel 13, endpoint 16, to
    channel 14, endpoint 17), the two modem-data endpoints (23 to 24
    and 21 to 22), and the two bus limits, where reads and writes had
    been swapped. The series drew one reply, on its binding patch; no
    later version was found; Linux 7.3.7 does not have it.
  - Checked against Sony's published source (dataipa, `ipa_utils.c`,
    the IPA 5.5 rows, read): the plain LAN consumer is endpoint 17 on
    channel 14; endpoint 16 on channel 13 is the coalescing LAN
    consumer; the bus limits are 16 reads and 12 writes for memory, 16
    and 8 for PCIe. The posted patch matches Sony's table on all four.
  - Where we stand: we carry the two modem-data endpoints since
    2 December (our own patch, found then from the same Sony table;
    cerro carries the same change). We do not carry the LAN endpoint or
    the bus limits. Neither does cerro.
  - Why it bears on a stop (`drivers/net/ipa/ipa_cmd.c`,
    `ipa_endpoint.c`, 7.3.7, read): at every modem stop the driver's
    clean-up sends a marker packet to its "exception" endpoint, which
    is that LAN receive endpoint, and waits for it to come back with no
    time limit. Ours sits on the coalescing endpoint.
  - What it does not show: that this is the cause. On 1 December the
    clean-up evidently finished, since the modem acknowledged the
    shutdown after it. It is a second place, in code a stop runs, where
    our table differs from Sony's, and nobody read has tried a stop
    with it right.
  - Smaller, posted 7 December 2026 (Murali Krishna, "net: ipa: ignore
    BYE for nodes other than the modem's"; Alex Elder, the driver's
    maintainer, agrees it is a bug): the data-path driver takes the
    going-away of any remote processor for the modem's and clears its
    start-up handshake. It matters for a modem restart and for stopping
    another processor while the modem starts; not for the reset.

- Correction and more, 8 December, 19:10, after Störm asked how this was
  missed ("Did you actually do it?"):
  - It was not a new find. The Upstream doc's row for the 2 December
    patch has carried the line "Störm to copy Alexander Koskovich's RFC
    thread of 16 April 2026 (same endpoint change)" since then. The
    thread was known by its title, parked as something to copy, never
    chased and never read. It held the other two corrections all along.
  - linux-perpetua's copy of the same table (perpetua/v7.3 at f1a9549)
    has all four corrections. That file was read on 7 December for its
    list of channels to halt, and was not compared with ours.
  - The rundowns against Sony covered the device tree (pins, supplies,
    buses). This table is kernel code. On 2 December only the two rows
    the symptom pointed at were compared with Sony's.
  - Compared whole this evening (mainline 7.3.7 with our patches against
    Sony's IPA 5.5 rows): of the seven endpoints mainline lists, four
    matched, two were corrected on 2 December, one is wrong (the LAN
    receive endpoint). The two bus limits are swapped. The resource
    limits match on all eight rows. Sony's table lists nine endpoints
    for the modem itself (channels 0 to 8); mainline lists three of
    them (channels 0, 2 and 7), and at a stop it quiets only those it
    lists. This bears on the channel halt switch (Roadmap 36 h): its
    list has to be channels 0 to 8, as linux-perpetua has for its
    newer chip.
  - linux-perpetua against plain 7.3.7, the data-path driver only:
    13 files differ. Read this evening: the table; the halt of the
    modem's channels after a stop; power held while a restarting modem
    boots; a marker word written to the data-path microcontroller's
    memory from version 5.5 on (a search of Sony's dataipa for that
    value found nothing; to read); and messages about statistics
    counters. Of these we carry the two modem-data endpoints and the
    statistics sizes. A file-by-file reading is proposed as a rundown
    item before K16 is built.
  - Draft 0086 is written (`patches/k16-drafts`): the LAN endpoint and
    the bus limits to Sony's values. A table change; not compiled here.

### 1.3 Candidate causes, and what each predicts

1. The secure world refuses or mishandles the shutdown and asks for the
   reset itself. Predicts: the PMIC's log names the processor or secure
   world as the trigger, during the calls; no kernel line before it.
2. The data path: a channel stop that times out, then a fatal error in
   the modem. Predicts: the kernel's "timed out" line in the saved
   console log, and only when mobile data is up at the stop.
3. A supply or clock drops when the modem's own votes go. Predicts: the
   PMIC's log names a fault on a PMIC.
4. A memory-protection fault (cerro's kind). Predicts: a line from the
   memory-protection driver in the saved console log.
5. For the reset at the next start only: memory not handed back, or the
   modem's channels left running. Predicts: the stop itself completes.

### 1.4 Tests, in order

1. On K15a, no kernel change: the stop repeated once with mobile data
   off and the crash store saved first thing afterwards (Roadmap, K16
   image list, "Modem stop repeat"). Before it, the reset timeline from
   the journals (what else was starting at each earlier reset). Looked
   for in the saved log: the data path's two event lines, "timed out",
   "failed to shutdown", a memory-protection line.
2. On K16: the same stop with one log line per step, and the PMIC's
   power-on log read after it. This names the step and the trigger.
3. On K16, only if a stop completes: the memory hand-back switch on, and
   a start; then the channel halt switch on, and a start.
4. Only if the saved log shows the channel stop timing out: cerro's
   change (close aggregation first, more tries) as a draft behind a
   switch. Not written; GPL-2.0, credited to that project if used.
   Added 8 December, evening: on K16, a new patch to write (0086,
   Sony's values): the LAN receive endpoint on channel 14, endpoint 17,
   and Sony's bus limits. Mobile data and texts are checked first, as
   the endpoint also carries the driver's own control traffic; then the
   stop. One patch or two is to decide.
5. Each test can reset the phone once. None writes to storage.

Results, 9 December (K15a):

- Reset timeline (15 starts, 7 December 11:41 to 8 December 19:34):
  10 ended cleanly; 4 ended abruptly, each at a deliberate test (the
  modem stop of 7 December 12:50, the two L2G writes, the crash test of
  8 December); 1 not explained, the restart of 7 December at about
  22:58, whose journal stops partway through the shutdown (a reset
  during the shutdown, very probably; inferred). No start ended
  abruptly in ordinary use.
- At a reset the journal loses its last 20 to 30 s: on 7 December its
  last line was 12:49:42 and the stop went in at 12:50:08. The stop
  step now flushes the journal first.
- The stop, 00:43:02: the phone reset at once and came back by itself,
  as on 1 and 7 December. The crash store kept nothing this time
  (only the two copies saved by hand on 7 December were found), where
  the 7 December reset left a console log. Why is still to read (the
  kernel's crash-store lines and the store service at the starts
  either side), with the flushed journal's last minutes.
- The microcontroller exchange compared with Sony's (data-path
  comparison, 4.6): the same; but Sony's driver holds the data path's
  power from before the modem's shutdown until after it, and ours lets
  it go after its own clean-up. A switch for that is proposed, to sit
  with the quiet-all-nine switch.
- Written for K16: 0087 (the router cache register at Sony's address)
  and 0088 (the three start-up fields, behind a switch that is off).
- Later the same night: at the start after the stop, "ramoops: found
  existing invalid buffer", so RAM was not kept over this reset, where
  on 7 December it was (a different kind of reset, inferred). The
  stopped start's last 60 journal lines, read 9 December (K16 run
  instructions, C 1; Störm's 3336): ModemManager masked at 00:41:48 and
  stopped cleanly at 00:41:49 (registered, disabling, disabled,
  shutdown complete, no abort); the last entry is the flush step,
  00:43:01 to 00:43:02. Nothing from the stop itself reached the card,
  so the journal holds nothing of an instant reset even after a flush;
  the live kernel log on the laptop and the PMIC log (0075) are the
  only records K16 can count on.
- The SIM and provider test (Störm, 9 December): with O2's SIM the
  modem chose its own profile at start; data (APN picked once), texts
  and calls worked and held; the Lebara SIM back worked at once
  (with both SIMs the calls connected without sound either way;
  Störm, 9 December). A
  change of operator between these two needs no stop. The stop now
  matters for crash recovery and a profile switch at run time
  (telephony rundown, SIM changes; modem files rundown, 6).
- Written for K16 on 9 December: 0091 (power held through the stop and
  the next start, switch off) and 0094 (the modem's channels 0 to 8
  halted after the stop, switch off). A new lead from another chip
  (an ADSP stop hard-resetting an SM8550 device) and a proposed CDSP
  stop as a diagnostic: `docs/k15a-tests-review.md`, 3 and 4.

- K16, 9 December 2026, 18:48 (Batch IV 37 f, mobile data off): the stop
  completed with no reset, the first on this phone. Step lines (0083): IPA's
  "modem stopping" event; the stop request answered (0); the first secure
  shutdown call and nine retries returned -22 and the tenth 0 after about
  1.15 s (mainline's decrypt-shutdown polling for sm8650's modem, up to 50
  tries 100 ms apart: expected); the dtb shutdown 0; bandwidth released,
  memory unmapped, unprepared; IPA's "modem offline" event; remoteproc0
  stopped. PMIC log unchanged; crash store empty. What changed from K15a:
  0083, 0086, 0087 and 0090 around the stop; 0086 (the exception endpoint
  that IPA's stop clean-up sends its marker to and waits on) is the likely
  cure (inferred, not shown by a sub-image).

- K16, 9 December 2026, 19:00: the modem started again in place after that
  stop (remoteproc "start"): powering up, firmware booted, IPA's "modem
  starting" event, the modem's GLINK edge probed and IPA's "modem running"
  event at 19:00:13.57 ("remote processor modem is now up", 5 s); then the
  phone reset within 20 s and came back by itself. Nothing after 19:00:13
  reached the laptop or the journal. PMIC log: PS_HOLD with a warm reset
  type, the same record as the L2G switch-on reset (2.4). So a stop now
  completes but a start after it resets: crash recovery and a run-time
  profile switch still fail at the start (inferred). Candidates from
  Sony's driver, each a switch already in K16 and off: the data path's
  power held while a restarted modem starts (0091), the memory handed
  back at stop (0083's reclaim), the modem's channels halted after stop
  (0094).

- 9 to 10 December (Roadmap 37 g, h, m, s, t, u): the CDSP restarts
  cleanly through the same driver (37 m). The modem's restart resets the
  phone with the hand-back on at the stop (37 g, most likely at the
  hand-back itself), and after the start with the channel halt (37 h), the
  power hold (37 s), both (37 t), and with ModemManager and gnss-bridged
  stopped and the helpers restarted fresh as at boot (37 u). In every
  restart the modem reaches "now up" after about 5 to 6.5 s but never opens
  its QRTR channel, which the first start of a boot opens at once; the
  reset (PMIC: PS_HOLD, warm reset) follows 5 to 11 s later. User space is
  ruled out; the cause lies in the kernel or the firmware (inferred).
  Parked by Störm, 10 December 2026.

### 1.5 If it is never fixed

- Daily use with the present SIMs loses nothing (flight mode, a SIM
  swapped for another of the same operator, switching off and on all
  work without a stop).
- Lost: activating another operator profile; recovery from a modem
  crash without restarting the phone.
- The way round for the first is settings that last: a writable copy of
  the modem's files on the card (Roadmap, K16 image list, "Modem files
  rundown"), so that a restart of the phone applies a change. And it is
  not yet measured that another operator's SIM needs another profile at
  all (a test with such a SIM on K15a needs no kernel).

Judgement: a real stop has a poor chance; nobody read has one on this
family of chips under mainline. The function that hangs on it (changing
provider) has a fair chance by the way round. Not a reason to leave the
project on present evidence; the SIM test and the modem files rundown
decide.

Added 8 December, evening: the archive gives one concrete, untested
difference from Sony in the code a stop runs (the LAN endpoint, 1.2).
So "poor" above is too firm: the chance of a real stop is not known,
and one small patch in K16 tells more.

## 2. Supply-rail reset (L2G)

### 2.1 What is measured

- L2G is the panel's 1.7 V supply (vddr). Under Linux nothing asks for
  it; it is on because the bootloader left it on.
- On 7 December Linux's first request for it reset the phone, twice.
  The request was made by hand through the test device: the voltage
  (1.704 V) and the switch-on, nothing else. The saved console log of
  the second reset ends with ordinary lines; nothing was logged.
- K14b, which asked for L2G at start, looped at start.
- At start the driver read L2G back from the power manager as switched
  on, and recorded "standby" as its mode (status log, 7 December; what
  that can mean is in 2.2).
- On 8 December (17:07, another start of the same kernel) the same
  rail reads "unknown" in the regulator listing, the only supply rail
  of its kind that does. The driver leaves the mode unknown when the
  power manager reports the rail off, or in a mode outside the three
  it names. So either the power manager's report for L2G differs
  between starts, or the 7 December record is wrong; Störm has been
  asked for that day's lines. The other rails' modes in that listing
  are Linux's own starting votes and say nothing about the power
  manager.
- Settled 17:22: Störm sent the 7 December lines. They read "standby"
  for L2G, in the start of 12:57 that followed a power-off. So the
  record was right, and the power manager's report for L2G differs
  between starts: on with no mode or the retention mode on 7 December;
  off, or in a mode the driver has no name for, on 8 December. The
  first hand test was made in the "standby" start. What the second
  start's reading was, and what kind of start 8 December's is, is not
  on record yet. A second variable beside the missing mode: the state
  the bootloader leaves this rail in is not the same every time.
  Reading proposed, no risk: L2G's line after each kind of start (a
  start from off, a restart, the starts after the crash test).
- 17:43: the start of 8 December (17:00) also followed a power-off, as
  7 December's did, and reads "unknown". So "from off or restart" does
  not explain the difference. The driver logged no failed reading at
  this start. Still to ask and read: how the phone was switched on
  each time (power key, or a cable plugged in while off), and whether
  the bootloader lit the screen.

### 2.2 What the sources say (new today)

- What Linux sends, from the driver (`drivers/regulator/
  qcom-rpmh-regulator.c`, 7.3.7, read): on the first switch-on it sends
  the voltage and then the switch-on. It sends a mode only if the device
  tree allows load-based modes for that rail, or gives it a starting
  mode. Our L2G node has neither. So Linux's first request carried no
  mode.
- At start the driver reads each rail's state back from the power
  manager. It records "standby" in two cases: the rail reads as on in
  its retention mode, or it reads as on with mode 0, where the driver
  assumes the lowest mode and its comment says mode 0 can mean the
  bootloader never asked for a mode. Which of the two L2G showed was
  not printed. Either way no high-power mode stood for it.
- What Sony's kernel sends (`pineapple-regulators.dtsi`, the L2G entry,
  read): a starting voltage and a starting mode, high power, with
  low-power and high-power modes allowed and the change-over at 30 mA.
  Sony's panel entry states 600 mA for this rail when on (status log,
  25 November). So Sony's first request for L2G always carries the
  high-power mode.
- So the two first requests differ in one thing: the mode. The panel
  draws its current from this rail at that moment.
- Added 16:23: of the 43 supply rails of this kind in our device tree,
  42 have a starting mode (high power) and L2G is the one that has none
  (counted in `sm8650-sony-xperia-asahi-pdx245.dts`). The 42 include
  every rail Linux has switched on without trouble. This does not prove
  the mode is the cause; it does mean no other rail has ever made
  L2G's kind of first request on this phone.

- New, 8 December, evening, from the kernel's mailing-list archive
  (each message read whole):
  - The reads at start are new this year: Kamal Wadhwa's patch
    "regulator: qcom-rpmh: readback voltage/bypass/mode set during
    bootup" (version 6, 1 August 2026). They are where "standby" and
    "unknown" come from.
  - In the replies, failures of our kind are reported on other
    Qualcomm chips. On two older ones (SM8150, SC8180X) the power
    manager stops answering when asked to read a rail's voltage or
    mode (Konrad Dybcio, 8 September; Dmitry Baryshkov, 20 September),
    and a follow-up patch turns the reads off for those two (Maulik
    Shah, 11 September 2026). On an SC8180X machine Val Packett
    reports (4 and 15 November 2026) that for some LDOs, one of them a
    camera supply, the switch-on request itself "crashes/stalls" the
    power manager, even with the reads off and the mode and voltage
    requests taken out; that those LDOs work when driven over the PMIC
    bus directly; and that they sit at a different kind of address in
    the command table than the rails the power manager owns.
  - What this gives: a named precedent (a first switch-on request for
    particular LDOs taking the power manager down), and a reading that
    needs no new kernel: L2G's entry in the command table
    (`/sys/kernel/debug/cmd-db`) beside its neighbours'. An address out
    of pattern would put L2G in the class Val Packett describes.
  - What it does not give: a cure. Under Android Sony drives L2G
    through the power manager, so on this phone that route works when
    asked Sony's way.
  - On this chip the three reads (on or off, mode, voltage) are
    already made for the rails at every start (7.3.7 has the patch, and
    the regulator core reads each rail's voltage when it registers),
    and the journal of 8 December has no failed-read line. So the K16
    read-only print repeats reads this phone already answers.
- How the phone was switched on (Störm, 18:23): the start of 8 December
  17:00 (L2G "unknown") by plugging in the cable; the start of
  7 December 12:57 ("standby") probably by the power key. After the
  forced power-off of 18:14 to 18:18, L2G read "unknown" and BOB1
  "fast". Whether the reported state follows the way of switching on
  is to measure: one start by the key with the cable out.

- Results, 8 December, 19:02 (K15a):
  - The command table. L2G's entry is `0x40c00: ldog2 [01 65 00 00]`.
    It is in the same block (VRM) and of the same form as every other
    rail read, and its second field runs on from its neighbours' (64,
    65, 66 for G's three LDOs). So it is not of the kind Val Packett
    describes, by the one sign that report gives. Its number is out of
    PMIC order: it sits with PMIC B's L1, L4, L10, L12 and L15 (0x40700
    to 0x40b00), not with G's other LDOs (0x43100, 0x43200). L12B and
    L15B are rails Linux drives every day, so that group is not a
    problem group. The table shows addresses only, not what depends on
    what.
  - The reported state against how the phone was switched on:

    | Start | Switched on by | L2G | BOB1 |
    | --- | --- | --- | --- |
    | 7 Dec 12:57 | probably the power key | standby | fast |
    | 8 Dec 17:00 | plugging in the cable | unknown | idle |
    | 8 Dec 18:18 | after a forced power-off; cable in | unknown | fast |
    | 8 Dec 18:53 | restart after the crash test; cable in | unknown | idle |
    | 8 Dec 18:56 | power key, cable out | standby | idle |

    Five of five: "standby" with the key and the cable out, "unknown"
    with the cable in. (For 18:18 the laptop saw the phone 9 s after
    the start began, so the cable was in.) Key or cable, or power on
    the USB port at start, are not separated; a start by the key with
    the cable in would do that. BOB1's mode does not follow it.
  - What it means for the tests: the first L2G request that reset the
    phone was made in the 12:57 start, a "standby" one, so there the
    power manager already had the rail switched on for Linux's side.
    The K16 print of the raw values is wanted at both kinds of start,
    and the two-step hand test has to record which kind it ran in.

### 2.3 Candidate causes, and what each predicts

1. The missing mode. Linux becomes a voter on L2G with no mode, and the
   power manager then runs the rail in a mode that cannot carry the
   panel. Predicts: a request for high-power mode first, and then the
   voltage and switch-on, does not reset; and the PMIC's log of the
   earlier kind of reset names a fault on PMIC g or a collapse, not the
   secure world. A hypothesis: what the power manager does with a voter
   that gives no mode is not in any source read.
2. The power manager itself fails on the request (a voltage it will not
   take for this rail, or a dependency). Predicts: the reset comes at
   the first request whatever it is, the mode alone included; the
   PMIC's log names the power manager or the processor.
3. Something specific to this rail and the panel (the rail is re-made
   under load). Predicts: other never-asked rails do not reset on their
   first request.

### 2.4 Tests, in order

0. Added 8 December, evening, on K15a with no kernel change: L2G's
   entry in the command table beside its neighbours'; and the reported
   state after a start by the power key with the cable out.
1. K16: the PMIC's power-on log, read for an ordinary start, then after
   each reset below. It gives the kind of reset and what set it off.
2. K16, new, read-only: one line per described rail at start with what
   the power manager reports for it (on or off, voltage, mode). The
   driver already makes these reads at start; the change prints them.
   It shows L2G's voltage and mode before Linux touches it, and which
   other rails are in the same never-asked state.
3. K16, new, device tree only: L2G is given its two allowed modes, with
   no starting mode, so that nothing is sent at start. The hand test
   then has two steps: (a) the high-power mode alone; (b) the voltage
   and the switch-on. A reset at (a) points to cause 2; no reset at (a)
   or (b) confirms cause 1; a reset at (b) only leaves 2 and 3.
4. Then the touch and panel supplies (Roadmap, K16B), written with
   Sony's modes and loads, which is how they should be written anyway.
5. Each step can reset the phone once; the phone came back by itself
   both times on 7 December.

Note on the camera's 1.8 V rail (L1B), which K16 asks for by hand in the
camera test: its node already has a starting mode (high power), so its
first switch-on is not the same kind of request as L2G's was.

Results on K16 (9 December 2026, Batch IV 37 c, a power-key start at which
the boot chain had left L2G on in the high-power mode):

- (a) the high-power mode alone ("normal" for this regulator type; the
  first try with "fast" was refused by the kernel and sent nothing):
  accepted, no reset.
- (b) the voltage (1.704 V) and the switch-on: the phone reset at once and
  came back by itself. The voltage had very likely been sent already when
  the regulator registered at start (min and max both 1.704 V, so the
  core applies it; inferred from of_regulator.c), so the new request in
  (b) was the switch-on (inferred). Our tree names no input supply for
  L2G, so no parent rail was switched with it.
- PMIC log of the reset (0075, its first record of this reset): PS_HOLD with
  a warm reset type, then PS_HOLD with a shutdown type, then power-on by
  the charger. No over-current or under-voltage trigger: a reset asked
  for from the SoC's side, as firmware does after a fatal error, rather
  than a supply fault (inferred).
- So the missing starting mode was not the whole cause: with the mode set,
  the switch-on still resets. Left (by the table above): the power
  manager's handling of an on-vote for this rail, or this rail and the
  panel. Open: L2G's input supply in Sony's tree, and whether a cable
  start (L2G off) behaves the same (not tested; Störm to decide).

### 2.5 If it is never fixed

- Display and touch keep working as now.
- Lost: switching the panel's and touch controller's supplies off in
  sleep (battery life with the screen off), and confidence in any first
  request for a rail. The camera supplies on the two small camera PMICs
  and on the camera power chip are such first requests.

Judgement: a good chance. There is a concrete difference from Sony's
request, a test that separates the causes, and a tool that names the
reset. Not a reason to leave the project.

- 10 December: a cable-start repeat of part (b) was not possible: at a
  second fastboot-reboot start L2G was on in normal mode at start, as at the
  key start; it was off only at the first K16 start, after the flash. The
  kernel never switches L2G off by itself (its state is unknown to the RPMh
  driver, and the unused-rail cleanup leaves unknown rails alone), so part
  (b) at the key start was Linux's first vote on a rail already on. Open:
  whether switching L2G on from off also resets the phone; L2G's input
  supply in Sony's tree.

## 3. Camera power chip (SLG51000)

### 3.1 What is measured

- Nothing answers on the chip's bus at any address, with the select
  line low, high, and high with the converter for input 7 on (three
  runs, 7 December). The bus reports "no answer" for each address, not
  a bus fault.
- Order tried: select line high first, converter on afterwards. The
  other order has not been tried.
- The select line's setting reads as Sony's; its real level cannot be
  read on K15a (the pin driver reports what it was told to drive).

### 3.2 What the documents say

Störm sent everything on Renesas's documentation tab for this chip
(8 December, 15:45): eight documents and the data sheet again. What
bears on the silence:

- The chip answers on its bus only in its ready state. In its low-power
  reset state the bus interface is off (data sheet, table 4).
- Ready needs two things: the chip's own supply, VDD, inside 2.8 to
  5.0 V and above a lockout set at the factory between 2.2 and 2.7 V;
  and the select line at 0.9 V or more. Ready follows the select line
  within 10 ms (data sheet, tables 2, 5 and 13; evaluation board
  manual, table 1; protection note, section 1).
- Order: "CS should be held low before VDD is powered up" (data sheet,
  2.1.1). The other inputs may be powered with VDD absent.
- VDD is also the input of outputs 1 and 2 (evaluation board manual,
  figure 15, where the pin is drawn as "VDD(1-2)"; the noise note's
  table 2). Sony's main camera takes its 2.8 V analogue supply from
  output 1, so VDD on this phone has to sit comfortably above 2.8 V.
- Renesas's own bench set-up is 3.8 V on VDD and 1.8 V on the select
  line (quick start guide, step 5).
- The bus pins are two of the chip's general pins, switched to the bus
  by the chip's programming, and their levels follow a 1.2 V or 1.8 V
  setting, also programmed (GPIO note, table 1 and 4.3; evaluation
  board manual, table 2). Renesas's tool has a selector for the chip's
  bus address (user guide, serial debugger). Sony's kernel talks to the
  chip at 0x75, so Sony's programming has the bus on.
  Source corrected 9 December, 00:07: the GPIO note says only "1.2 V/1.8 V
  input cell" (table 1) and that the bus is set up on GPIO5 and GPI6
  (4.3); it does not say the level is programmed. That comes from the
  evaluation board manual's table 2 note, the development software
  guide 1.02 (figure 4-1) and the kernel header (see 3.2b).
- Depending on the programming, a fault can hold the chip in reset
  until the select line is taken low again (protection note, 2.2 and
  3). Our runs took it low between tries.
- None of the documents has the register map. The data sheet's own
  register chapters are still missing; the kernel driver's header is
  the only register list at hand.

Not needed, with the reason: the power sequencer note and the user
guide (read whole) describe how a design is drawn and timed in
Renesas's tool, which bears on Sony's programming and not on the
silence; the noise-measurement note (read whole) is a bench method; the
white paper does not mention this chip (abstract read only). Not sent
and not needed: the product family brochure, the motor brochure, the
environmental statement. Gone from Renesas's site, by Störm's report:
the note on identifying a programmed revision (CM-444) and the code
samples. The first would have been useful for reading Sony's pattern
ID once the chip answers; the driver already reads those registers.

### 3.2a The data sheet read again whole, 8 December, 23:10

At Störm's instruction after the select pin's rating had been missed.
Renesas SLG51000 data sheet, revision 3.11 of 10 May 2022, all 25
pages (text of every page; block diagram, ball map and package pages
looked at as pictures). Same file as the copy read on 8 December.

Every line that bears on the chip answering or on what a test may do:

| Item | Data sheet | Where | What it means here |
|---|---|---|---|
| VDD | 2.8 to 5.0 V to operate; -0.3 to 6.0 V absolute | tables 1, 2 | |
| VDD also feeds outputs 1 and 2 | LDO1 and LDO2 input is VDD (2.8 to 5 V) | block diagram, table 7 | VDD must sit above 2.8 V plus dropout for Sony's 2.8 V camera supply |
| Typical VDD | 3.8 V in every test condition; output 5/6 controller supply typical 3.8 V | tables 4, 9 | a battery-level supply is what the maker expects; not proof of Sony's wiring |
| VDD lockout | falls at 2.215 to 2.658 V (set in the chip's OTP), rises 3 % above; deep-discharge lockout 1.9 to 2.2 V | table 13 | |
| Current with the select line low | 0.15 to 0.65 µA, bus off, references off | table 4 | so small that a designer has no reason to switch VDD off; an argument for an always-on supply, not proof |
| Ready state | 14 to 24 µA, bus on | table 4 | the chip answers only here |
| Select line (CS) | high from 0.9 V to VDD; low at most 0.2 V; leakage at most 1 µA below 2 V; ready within 10 ms | table 5 | |
| CS rating | -0.3 V to VDD + 0.3 V absolute; 0 to VDD operating | tables 1, 2 | high with VDD missing is outside the rating |
| Order | CS low before VDD comes up, and low before VDD falls out of range | 2.1.1 | |
| Input supplies 3, 4, 7, 5/6 | may be up with VDD absent; up before their outputs are switched on | 2.1.1 | the converter for input 7 on its own was within the rules |
| Bus pins | SDA and SCL are two of the low-voltage general pins: -0.3 to 1.98 V absolute, 0 to 1.8 V operating, not even briefly above; thresholds follow an I/O level of 1.2 V or 1.8 V | tables 1, 2, 6; 2.1.1 | our 1.8 V pull-up is inside; anything above 1.98 V on the bus is not |
| Bus pins without VDD | pins set as inputs may be held high before VDD | 2.1.1 | the pull-up with VDD absent is allowed |
| Where the I/O level comes from | a cross-reference to the section that says so is broken ("Error! Reference source not found") | 2.6 | not in this document |
| Functional chapters | notes point to a "Section 4.4.1"; section 4 here is ordering information | table 7 note 1 | the register map, states and I/O set-up are left out of this public data sheet |
| Outputs 3, 4, 7 and 5/6 | specified only with VDD above 2.5 V (2.3 V for 5/6) | 2.8, table 9 | |
| Package | 20-ball WLCSP; light-sensitive, to be shielded | 3.4 | not relevant to the silence |

What changes against the rest of this section:

1. Nothing in it says where VDD comes from on this phone; the maker's
   typical figure (3.8 V) and the tiny sleep current point to a
   battery-level supply that is always on (the phone's system rail, or
   BOB1 at 3.416 V, both on under Linux). If so, VDD was present in
   every test, the select line stayed inside its rating, and cause 2
   is less likely than cause 1. That is an inference from typical
   values, not a reading.
2. If VDD is a switched rail that Linux leaves off instead, the
   select-line time outside the rating stands (at least 1 h 40 min on
   5 December), and a low read-back could come from the chip's input.
3. The bus checks of 8 December stayed inside the bus pins' rating
   (1.8 V pull-up against 1.98 V).
4. Not in the data sheet, so still unknown: the I/O level Sony's
   programming sets (1.2 or 1.8 V), the register map, and the chip's
   states beyond "low-IQ reset" and "ready".

### 3.2b Four more Renesas/Dialog documents read, 9 December, 00:07

At Störm's request (8 December, 23:55 and 9 December, 00:05). What was
read, and how:

- GPIO use-case note AN-CM-267 rev 1.1: the same file (same checksum) as
  the copy sent on 8 December at 15:45. Read whole again, text and every
  figure.
- Protection-features note AN-CM-377 rev 1.00 (16 December 2024): the
  same file as the 15:45 copy. Text read whole again; figure pages 3 to
  10 (figures 1 to 10) looked at as pictures.
- SLG51000 Development Software User Guide 1.02 (Dialog, 26 February
  2020, 29 pages). New: not the same file as the "SLG51000/1 Development
  Software User Guide" (34 pages) sent at 15:45. Text read whole; all its
  pictures looked at, the print preview enlarged.
- How2Power "Power Products in 3 Images or Less", June 2019: a 3-page
  trade article on the SLG51000's launch. Text read whole; its four
  pictures looked at.
- Kernel header used to check register addresses:
  `drivers/regulator/slg51000-regulator.h` in our 7.3.7 tree (the parts
  cited read).

Findings. "Read" means read in the document named; "inferred" means
reasoned from it, not stated.

| # | Finding | Source | How known | What it means here |
|---|---|---|---|---|
| 1 | Each general pin, the bus pins included, has a programmed level setting (1.2 or 1.8 V) | evaluation board manual, table 2 note (VDDLV, chosen in Renesas's tool, for SDA and SCL); guide 1.02 figure 4-1 (each pin's "Level", 1.2 V in the example); header, LEVEL bit 0 of 0x1500 to 0x1505 | read; the manual's table 2 and note read again now (manual read whole on 8 December) | which level Sony set is unknown; either one sees our 1.8 V pull-up as high (high threshold at most 0.7 × the level, 1.26 V at the 1.8 V setting), so the setting cannot explain the silence (inferred) |
| 2 | The chip's own bus address is a setting: 0x1109 bits 0 to 6, with a bus-off bit 7 | header; guide 1.02 figure 2-4 reads 0x75 there; protection note figure 6 shows a design set to 0x75 | read | our 8 December scans covered 0x08 to 0x77 and nothing answered, so a different address does not explain the silence. A bus-off bit in Sony's programming would; Sony's kernel driving the chip over the bus argues against it (inferred) |
| 3 | The select line's switch-off is debounced, 0 to 256 µs ("Chip select debounce") | guide 1.02, 1.2.1 and figure 1-4 (64 µs in the example); header, bits 7 to 6 of 0x110C; figure 2-4 reads 0x40 there | read; that 0x40 means 64 µs is inferred | a low shorter than the debounce may not count. Our step D held the line low 0.5 s, step A about 20 ms |
| 4 | Taking the select line low, low supply, over-temperature, a software reset or the interrupt block runs the crash sequence: outputs off in the programmed order, then reset until the select line is taken low | protection note 2.2, 2.3 and the figure 6 text | read | step D's 0.5 s low came before the line went high, so a latched state is not a likely cause (inferred) |
| 5 | After the select line falls, the example design's seven outputs go off one by one over about 50 ms | protection note figure 10 | read (from the trace) | |
| 6 | The sequencer has six slots; each slot's minimum is 0 to 32.64 ms in 128 µs steps, its maximum 0, 10, 30 or 50 ms | guide 1.02, section 6 | read | a whole switch-off sequence should end within 300 ms when maximum timers are used (6 × 50 ms); how the crash sequence uses the timers is not stated (inferred) |
| 7 | Why the chip last reset is kept: 0x1115 bit 5 power-on reset, bit 4 reset, bit 2 sequencer crash, bit 1 over-temperature | header; protection note 2.3 lists power-on reset, reset and over-temperature as event registers read over the bus | read | mainline's driver reads 0x1115 once the chip answers, and prints it only as debug lines (7.3.7 source read) |
| 8 | The settings come from the chip's one-time-programmed memory and can be overwritten over the bus until it resets | guide 1.02, section 2 ("Emulation"); its raw tool writes any register (figure 2-6); article feature list "via I²C and OTP" | read | a write by hand could change the chip until its next reset (bit 7 of 0x1109 turns the bus off). Our scripts only read |
| 9 | The select line goes to the I/O and supply controller, not into the programmable matrix | data sheet block diagram; article figure 1 and 3a; GPIO note table 2 (no select line among the matrix inputs) | read; that programming cannot change its role beyond the debounce is inferred | |
| 10 | General pins can be wired by the programming to the crash path (an "external reset" pin) | protection note figures 6 and 9 | read | a possible fifth cause: an input of the chip wired to the crash path and held at the crash level under Linux. Made unlikely by our whole-tree comparison (pins as Sony's) and by Sony's node naming no pin or interrupt besides the select and input-7 supplies; K16 cannot tell it from cause 2 (inferred) |
| 11 | Renesas's typical use case: VDD 3.8 V, select line tied to a 1.8 V supply, input 5/6 at 1.2 V | protection note figure 5 | read | nothing new for this phone, where the select line is a PMIC pin |
| 12 | The article (2019) gives 73 dB at 1 MHz and 10 µV rms; the product page Störm quoted gives 81 dB and 13 µV rms; its block diagram gives outputs 1 and 2 as 2.1 to 3.3 V, the data sheet and Sony's tree 2.4 to 3.3 V; shutdown current under 1 µA, measured 400 nA | article, figures 1 and 2; Störm's paste; Sony's tree | read | marketing figures that differ by date; none bears on the silence. VDD feeds outputs 1 and 2 in every diagram |

Not in any of these: where VDD comes from on a given board, the full
register map, and the states beyond reset and ready.

What changes: no cause is ruled in; causes 1 and 2 stay, and the K16
read-back still decides between them, with the possibility in row 10
alongside cause 2. Proposed for the K16 test (not agreed): if 0x75
answers, read 0x1109 and 0x1115 as well as the pattern ID; hold the
select line low at least 1 s before raising it again; no writes to the
chip except by its driver. Agreed by Störm, 9 December 00:23 (3225),
and written into the driver as draft 0089: CS requested low and raised
only after any wait, taken low again if the probe fails, and the
pattern ID, own address, bus-off bit and fault log printed once the
chip answers (reads only).

### 3.3 What Sony's code shows

- Sony's module (`slg51000-regulator.c`, probe, read again): it takes a
  "vdd" supply and the select-line supply, switches both on, waits
  10 ms and reads the chip's registers. If that read failed, the module
  would not load and no camera would work under Android.
- Sony's device tree gives the chip no "vdd" supply (the request then
  gets a stand-in that does nothing), and the converter for input 7 is
  asked for only later, with a camera's first rail. Both pins start low
  (`pineapple-asahi-common.dtsi`, the default pin list).
- So under Android the chip answers with the select line alone. Its VDD
  is therefore a rail that is already on at that time, with nothing in
  Sony's tree switching it. No rail in Sony's regulator file or in the
  phone's two common files is marked always on, so the tree does not
  say which.
- Candidates: the battery rail; BOB1, which Sony's phone file raises to
  3.4 V and which Linux also holds on at 3.416 V (status log,
  6 December); or a rail the bootloader leaves on that Linux has
  switched off or lowered. The converter is not excluded by this alone
  if something else has it on under Android, which the tree does not
  show.

### 3.4 Candidate causes, and what each predicts

1. The select line does not reach 0.9 V at the chip (the pin's own
   supply is off, or the pin is not driving). Predicts: the read-back
   shows low while the driver says high.
2. VDD is missing under Linux. Predicts: the select line reads high and
   the chip stays silent in every order; the answer is in which rail
   Android has on and we have not.
3. VDD comes from the converter after all, and our order (select first)
   breaks the data sheet's rule. Predicts: converter first, then select,
   and the chip answers.
4. The bus does not reach the chip (a pull-up rail that is off). The
   chip's bus has no second device to test it with. Predicts: with the
   processor's own pulls off, the two bus lines read low.

### 3.5 Tests, in order

1. On K15a, no kernel: a fourth step in the test script, converter off
   and select line low, then the converter, then the select line, then
   the scan (cause 3). The data sheet allows that order. Written 16:23
   (`scripts/pdx245-campmic-test.py`, step D).
2. On K15a, no kernel: each bus line's level with the processor pulling
   it down in place of up, and with no pull, for about 20 ms each, then
   put back (cause 4). A line that stays high has a pull-up on the
   board from a live rail. Written 16:23 (`scripts/pdx245-i2c-pull.py`,
   "lines"; checked against a made-up memory file only). It assumes the
   pin controller's level bit reads the line while the pin serves the
   bus, as the kernel's own pin listing does.
3. K16: the select line's real level read back (cause 1).
4. K16: the 1.8 V rail (L1B) on by hand, then the scan.
5. K16: the read-only print of 2.4 also lists the camera-side rails as
   the power manager reports them.
6. If 1 to 5 leave it silent with the select line high: the cause is
   VDD (cause 2) and the tree cannot name the rail. The remaining route
   is a reading taken under Android on this phone: the rails that are
   on and the pins' states when Sony's module loads. That needs the way
   back to Android, which is untested and belongs to the internal
   storage rundown (Roadmap, K16 image list, item 2). A board drawing
   would do the same.

Results, 8 December, 17:43 (K15a):

- Test 1: with the converter off and the select line low, then the
  converter on, then the select line high, nothing answers; nor 200 ms
  later. So cause 3 (the supply coming from the converter, with our
  order wrong) is out as far as this test can show.
- Test 2: both bus lines read high as set, low with the processor
  pulling down, and low with no pull. So the board has no pull-ups of
  its own on this bus. That agrees with Sony's tree, which uses the
  processor's strong pull-up for it, and ours does the same since
  K15a. So there is no pull-up rail to be missing, and cause 4 is out
  in the form tested. That the wires reach the chip is not shown by
  it.
- The select line's setting reads as before: output, high after the
  driver's try, power source 1, push-pull.
- Left: cause 1 (the select line's real level) and cause 2 (the chip's
  own supply missing). K16's read-back comes next; if the line reads
  high there, it is cause 2, and 3.5's step 6 applies.

Tree check around the chip, 8 December, 21:42 (Störm asked whether the
comparisons covered rails and anything that might affect this chip).
The whole-tree comparison (36 d) covered the power manager's rails but
not GPIO-switched rails, the chip's own node or the PMIC's pins, so
these were set beside Sony's compiled tree by hand:

- Bus: QUP hub I2C at 0x990000, 400 kHz, chip at 0x75; bus pins 72 and
  73 in the I2C function, strong pull-up, 2 mA. Same. Sony also has a
  sleep state for the two pins (GPIO, pull-up); ours has none, which
  matters only in suspend.
- Select line: PMIC D (bus ID 3) pin 4, active high, power source 1,
  push-pull, starting low. Same. The drive strength is written 1 in
  Sony's tree and 3 in ours, but both mean "low": Sony's header
  numbers the strengths the other way round from mainline's (LOW 1,
  HIGH 3), and both kernels' pin drivers turn the name into the same
  hardware value (Sony's `pinctrl-spmi-gpio.c` and 7.3.7's, read).
  Sony switches the pin through a fixed regulator with no start delay;
  ours through the driver's select-line GPIO. Same pin, same order.
- Converter for input 7: PMIC bus ID 8, pin 8, active high, 5 ms on
  and off delays; pin state as Sony's (same strength note). Same.
- The chip's node: no main supply (VDD) and no interrupt in either;
  the seven outputs' limits equal. Sony's extra `off_time` is read only
  by Sony's module.
- Timing: Sony's module switches the select line on and waits 10 ms;
  mainline's driver sets the line high and waits 10 to 11 ms.
- Rails at start: in 7.3.7 a power-manager rail's on or off state reads
  as unknown until Linux first switches it, and the regulator core
  treats unknown as off, so its clean-up 30 s after start does not
  switch off rails the boot loader left on (`core.c`,
  `regulator_late_cleanup`; `qcom-rpmh-regulator.c`, read). Linux does
  not take away a supply that way.
- Sony's four camera modules take their supplies from the chip's
  outputs (all four from output 7 for their I/O; cameras 0 and 1 from
  outputs 1 and 2 for the analogue supply; outputs 3 and 4 for focus)
  and from the two small camera PMICs (cameras 2 and 3 analogue from
  L3M and L6M; camera 1's focus and stabiliser from L3N to L6N). Ours
  describes all of those rails, with no camera nodes yet. This matters
  after the chip answers, not for the silence.

So nothing in the tree differs that could keep the chip silent. That
leaves the two causes above: the select line's real level (which rail
feeds the PMIC pin's power source 1) and the chip's VDD. Neither rail
is described in either tree.

The select pin's rating, 8 December, 22:53 (Störm quoted it; it was in
the data sheet read on 8 December and missed then): the absolute
maximum on CS is VDD + 0.3 V (data sheet 3.11, table 1), its operating
range 0 to VDD (table 2), and CS is to be low before VDD comes up and
before VDD falls (2.1.1). What follows:

- If VDD is missing under Linux, every time the select line was high
  it was outside the chip's rating: at least 1 h 40 min on 5 December
  (K15, line requested high from 20:54, second bind at 22:36), and
  briefly in each later run. Whether that did harm is not known; the
  pin drives at low strength. The tests were designed here.
- Sony's module (`slg51000-regulator.c`, read again) takes the select
  line low after reading the chip at probe; each camera raises it first
  at power-up and waits 10 ms (`sony,camera_modules`, power_on order:
  the select line, then L1B, then the chip's outputs). Mainline's
  driver leaves it high, also when the chip does not answer, since
  releasing the line does not change its level.
- Raising the pin's voltage (the other power source) is out until VDD
  is known.
- The K16 read-back can no longer tell the two causes apart by a low
  reading: with VDD missing, the chip's own input would probably hold
  the line low (a limit of VDD + 0.3 V suggests a path from CS to VDD;
  the data sheet does not draw it). A high reading with the chip still
  silent would point past both causes, damage included.
- Proposed: no binding of the chip's driver and no raising of the line
  before K16; in K16 the driver takes the line low when the chip does
  not answer; the test raises it only for the read-back and one scan.

Results on K16, 10 December (Roadmap 37 i and 37 j):

- 37 i: the chip's driver loaded once, got no answer (-6) and took the
  select line low (0089). The read-back: driven high, the select line's
  pad reads 1 (20 ms later and after the scan); one scan with it high:
  no address on the bus answers. Driven low, 0. Cause 1 is out.
- 37 j: L1B (off at that start) switched on at 1.8 V, the same read-back
  and scan, L1B off again, about 2 s in all: the same, nothing answers.
  L1B is not what the chip lacks.
- What the high reading means, by this section's own note above (CS's
  limit of VDD + 0.3 V suggests a path from CS to VDD, which would hold
  the line low with VDD missing): it points past causes 1 and 2, damage
  included. But that path is inferred; the data sheet does not draw it.
  So two readings remain, neither shown: VDD missing with no such path
  (cause 2 still), or the chip not answering with VDD present (damaged,
  absent or different on this board; the teardown did not locate it).
- Linux-side tests are used up. The remaining route is 3.5's step 6: a
  reading under Android (rails on, pin states, the chip's answer when
  Sony's module loads). On another unit (the planned 512 GB phone) it
  would show the rails and pins; only Android on this unit could show
  whether this chip answers at all (damage).

Mainline's siblings, 10 December, 01:05 (Störm sent Mark Brown's reply of
18 November 2022 applying Konrad Dybcio's "regulator: slg51000: Wait after
asserting CS pin"):

- The wait is in K16: the driver raises the select line and waits 10 to
  11 ms before its first read (slg51000-regulator.c line 529, read; the
  commit 0b24dfa is in the repository, though git did not confirm it as
  an ancestor of our branch, whose history may be cut). The script waited 20 ms. Not our cause.
- Konrad's message: on the Xperia 1 IV the chip answers under mainline
  once that wait is there, "Without this, I2C transactions with the
  SLG51000 straight up fail".
- Mainline's trees for the Xperia 1 II, 1 III, 1 IV and 1 V (read): none
  gives the chip a VDD supply (the 1 II gives vin5 and vin6 only). On those
  phones VDD seems to be on without Linux's help (inferred). If the 1 VI is
  built the same way, a missing VDD becomes less likely and a chip that
  does not answer with VDD present more likely (inferred from siblings).
- The Xperia 1 V (SM8550, pdx234): the chip at 0x75 on i2c_hub_2; select
  line PM8550VS GPIO 4, power source 1, push-pull, output low, with high
  drive strength (ours and Sony's 1 VI tree: low). Our read-back shows
  the pad high, so the strength is not the cause (inferred). Whether the
  1 V's chip was confirmed answering under mainline is not checked.
- Against: the 1 IV is two generations back with the select line on
  another PMIC (PM8350B GPIO 1); Sony may have changed the supply since.
  It weighs toward the Android reading on this unit, not a decision.

### 3.6 After the chip answers

Not part of this blocker, but part of "any chance of cameras": four
sensors, none with a driver in mainline, then tuning. cerro's main
camera shows the chip side works on SM8650.

Corrected 16:23 against our own status log (21 November), which today's
earlier lines missed: the sensors' register tables are already found.
Sony's camera library holds 109 tables, about 10,000 register writes,
and the one for the 52-megapixel sensor is identified; they can be
taken from the library without running Android
(`scripts/pdx245-camtables.py`). The same entry already recorded that
no Linux driver exists for IMX888, IMX563, IMX650 or IMX663. So the
drivers are still to write, and their tables are in hand.

### 3.7 A reading under Android (Störm, 16:17: why was none taken?)

- What was taken under Android before Linux's boot image went on
  (13 November): Android's data, a tour of screenshots, sample camera
  output, the trim-area dump, and checks of calls, texts, data, Wi-Fi
  and location on both lines. No kernel-side reading: no kernel log,
  no list of supply rails and their states, no pin states. The plan of
  13 November listed none, and Claude did not propose one. A stock
  Android build gives no root, so those readings would have needed a
  rooted start of Android, which an unlocked phone allows. That was
  the time to do it, and it was missed.
- It is not lost. Android's own partitions have not been written since:
  only its start-up images on slot a were replaced or erased, and
  Sony's copies are kept with checksums (`~/xperia/restore/`). Putting
  them back is the documented way to start Android again; it is
  untested.
- What one session under Android could give, for all three blockers:
  for the camera chip, which rails and pins are on when Sony's module
  reads it; for L2G, what Sony's kernel asks of the power manager for
  that rail; for the modem, whether a modem restart works at all under
  Sony's kernel on this phone (Android restarts the modem by itself in
  some cases; to verify which).
- What it needs first: the way to Android and back written out and
  checked (part of the internal storage rundown); a way to read as
  root under Android (to research; not chosen); and Android kept
  offline while it runs, so that it does not update itself.

Judgement: open. If the select line reads low, it is small work. If the
chip is silent with the select line high in every order, the chance
rests on getting a reading under Android or a board drawing, and should
then be called little until one is in hand.

## 4. What this adds to K16 (for Störm's Roadmap; headers only)

- Supply rails as the power manager reports them at start (read-only
  print). A kernel change, so K16's image list; the reading is a K16
  test. On K15a only what Linux recorded can be read (each rail's mode
  as the driver took it at start), not the power manager's own figures.
- L2G: allowed modes in the device tree (nothing sent at start). A
  device tree change, so K16's image list; it cannot be done on K15a.
- L2G hand test in two steps (mode first; then voltage and switch-on).
  A K16 test: it needs the line above.
- The select line's real level: a K16 test (it needs the read-back
  switch). On K15a only its setting can be read, and that is done.
- Camera test script: converter-first order (on K15a).
- Camera bus lines' idle levels (on K15a).
- Modem stop repeat: with mobile data off; what to look for in the log.
- Another operator's SIM on the present profile (on K15a).
- Not for now, named so it is not lost: the data path's channel-stop
  change from cerro, only if the saved log shows that stop timing out.

## 5. Questions for Störm

1. The two camera checks on K15a (3.5, 1 and 2): write them and run
   them before K16?
2. The two K16 additions for L2G (2.4, 2 and 3): into K16's image list?
3. Whether to ask the cerro and phonewave people what a modem stop
   does on their phones today, and cerro what its channel-stop change
   cured.
4. A reading under Android as the last route for the camera chip (3.5,
   6): is the way back to Android something Störm would use for that,
   once its rundown is written?

## 6. To fetch or to ask

- The kernel mailing-list archive: threads on stopping the modem on
  SM8550 and SM8650, on the data path's channel stop timing out, and on
  a first supply request resetting a phone. It refuses plain downloads
  and Störm's browser was not connected (15:00 and 15:50). Nothing here
  rests on it.
- The linux-msm status page, for what it lists as working on SM8650.
- The forum thread Störm linked (a counter and delay question about
  the GreenPAK logic family): not read; by its title it concerns
  another product and is not needed.
- A board drawing or service manual for the Xperia 1 VI, as before.

## Sources

- Renesas, sent by Störm on 8 December 2026, all public: SLG51000 data
  sheet, revision 3.11, 10 May 2022, 25 pages (the same file as before);
  SLG51000C Evaluation Board R1.1 Manual, R16UH0030EU0101, 17 October
  2024, 18 pages (text read; schematics on pages 14 and 15 viewed; the
  parts list not read); its Quick Start Guide, R16UZ0105EU0101, 2 pages;
  AN-CM-267, SLG51000 GPIO Use Cases, revision 1.1, 18 August 2020;
  AN-CM-356, Power Sequencer, R19AN0177EU0100, 4 December 2024;
  AN-CM-377, Introduction to SLG5100x Protection Features,
  R19AN0322EE0100, 16 December 2024; AN-CM-408, How to measure PSRR,
  R19AN0396EE0100, 28 March 2025; SLG51000/1 Development Software 6.38
  User Guide, 14 August 2023, 34 pages; white paper WP-CM-001 (abstract
  only).
- Sony, kernel-copyleft f82b117 (branch 69.2.A.2.xxx):
  `kernel-modules/camera-kernel-module/slg51000_regulator/
  slg51000-regulator.c`. Sony's device tree for the same release:
  `pineapple-camera-sensor-asahi-common.dtsi`,
  `pineapple-asahi-common.dtsi`, `pineapple-regulators.dtsi`,
  `somc-asahi-display.dtsi`.
- Linux 7.3.7 with our patches: `drivers/regulator/
  qcom-rpmh-regulator.c`, `drivers/regulator/of_regulator.c` (allowed
  modes), `drivers/regulator/virtual.c` (the test device's mode file),
  `drivers/net/ipa/ipa_modem.c`, `gsi.c`, `ipa_endpoint.c`; our device
  tree, `sm8650-sony-xperia-asahi-pdx245.dts`.
- ycrrongos/SM8650-mainline_linux-cerro, 27e6ed7 (GPL-2.0; by its own
  README an AI-assisted project, so its results are its own records):
  the notes of `patches/cellular-ipa-rx-noaggr-c1`,
  `cellular-ipa-gsi-stop-c1` (with its patch), `stability-adsp-
  serialize-c1`, `stability-ipa-imem-c1`, `cellular-memshare`,
  `cellular-modempr-nometa-c1`, `camera-identify-c1`,
  `camera-imx800-c1`; `docs/GOTCHAS.md`, `docs/STATUS.md`.
- denialwm/phonewave, 28ad2fd: `FEATURES.md` (call rows).
- The kernel's mailing-list archive, lore.kernel.org, read through
  Störm's browser on 8 December 2026, each message whole:
  Kamal Wadhwa, "[PATCH v6 3/4] regulator: qcom-rpmh: readback
  voltage/bypass/mode set during bootup", 1 August 2026,
  https://lore.kernel.org/all/20260801-b4-read-rpmh-v5-v6-3-9fcb54928523@oss.qualcomm.com/
  with the replies of Konrad Dybcio (1 and 8 September), Dmitry
  Baryshkov (20 September), Kamal Wadhwa (7 and 20 September) and Val
  Packett (4 and 15 November 2026,
  https://lore.kernel.org/all/d8415f6d-3324-4e3a-905b-7ea8c39bd2c4@packett.cool/);
  Maulik Shah, "[PATCH v2 2/2] soc: qcom: rpmh-rsc: Skip read requests
  on unsupported platforms", 11 September 2026,
  https://lore.kernel.org/all/20260911-rsc_read-v2-2-98675c248278@oss.qualcomm.com/;
  Alexander Koskovich, "[PATCH RFC 0/4] net: ipa: add support for Eliza
  SoC (IPA 5.5)" and "[PATCH RFC 2/4] net: ipa: fix IPA v5.5
  configuration data", 16 April 2026,
  https://lore.kernel.org/all/20260416-eliza-ipa-v1-2-f4109a8e43c4@pm.me/;
  Murali Krishna, "[PATCH net] net: ipa: ignore BYE for nodes other
  than the modem's", 7 December 2026, with Alex Elder's replies,
  https://lore.kernel.org/all/20261207034316.310232-1-muralikrishna2444b@gmail.com/;
  Xin Liu, "arm64: dts: qcom: hamoa: Add PSCI SYSTEM_RESET2 types",
  versions 1 to 3, February to September 2026 (the firmware's own reset
  types "bootloader" and "edl" on development boards; nothing on what a
  phone's firmware does with a plain warm reset).
- Sony's dataipa as carried in kernel-copyleft f82b117:
  `kernel-modules/qcom/opensource/dataipa/drivers/platform/msm/ipa/
  ipa_v3/ipa_utils.c` (the IPA 5.5 rows and the bus-limit table).
- This repository: `docs/k16-rundown.md`, `docs/telephony-rundown.md`,
  `docs/status.md` (25 November to 8 December 2026),
  `scripts/pdx245-campmic-test.py`.
