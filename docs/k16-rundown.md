# Kernel K16 and its image: rundown (Roadmap, Batch IV 35 and 36), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026, written overnight for Störm to read before any step.
Nothing here has been built into a kernel, installed, flashed or run on the
phone. The draft patches are in `patches/k16-drafts/` (README there); three
new scripts are in `scripts/`. Every draft is compiled off the phone
(section 4) and none is tested.

What is read and what is inferred is said at each point. Where a point
rests on something not read whole, it is in section 6 (to fetch or to ask).

## 1. What K16 would be

Linux 7.3.7 with the 84 patches of `patches/linux-7.3.7` (K15a), plus
whichever of the twelve drafts 0074 to 0085 Störm takes, with a release
name of its own, `7.3.7-sm8650-k16` (0084), so its modules sit in their own
folder and K15a's stay untouched.

Three of the Roadmap's items turn out to need no new kernel at all and can
be tried on K15a first (35c crash test, 35l microphone mute length, and a
first test of 35f, the eSIM). Two need a second boot image built from the
same kernel (35d dark start, 35e card speed). Section 3 puts the order.

## 2. The items (Roadmap 35 a to n)

### 35a L1D at 0.912 V (draft 0074)

- What it is: L1D feeds the internal storage PHY's core
  (`ufs_mem_phy`, vdda-phy). Our tree gives it 0.88 to 0.92 V.
- Mainline 7.3.7: the PHY driver enables the rail and sets no voltage; the
  regulator core then asks for the range's minimum, because a range in the
  device tree is always applied (`drivers/regulator/of_regulator.c`: both
  limits set means "apply"; `core.c`, `machine_constraints_voltage`: a rail
  whose voltage cannot be read is set to the range). So Linux asks 0.88 V,
  sent with the first enable (`qcom-rpmh-regulator.c`).
- Sony's kernel: range 0.88 to 0.92 V with an initial voltage of 0.912 V
  (`pineapple-regulators.dtsi`, pm_v6d_l1, `qcom,init-voltage`); the QRD
  file names the rail as the storage PHY's (`pineapple-qrd.dtsi`).
- Draft 0074: the minimum becomes 0.912 V (on the regulator's 8 mV grid;
  the maximum stays 0.92 V). One line of device tree.
- Reading first, as the Roadmap says (the storage link's speed setting):
  the four files under `/sys/devices/platform/soc@0/1d84000.ufshc/power_info/`
  (`gear`, `rate`, `lane`, `mode`; names from `drivers/ufs/core/ufs-sysfs.c`).
  If the link runs gear 5 at rate B, Qualcomm's own comment (recorded on
  7 December) says that speed wants the higher voltage, and 0.88 V today is
  then below what the link is specified for. If it runs gear 4 or lower,
  0.912 V is still Sony's value and the change stays right by the "Sony's
  values by default" rule; it is then not urgent.
- Risk: this is Linux's request for a rail the storage depends on. Linux
  already sends a request for it at every start (0.88 V and enable), so
  this changes a value in an existing request and adds no new one. The port
  never writes to internal storage.
- Test after the flash: the regulator summary line for vreg_l1d_0p88 reads
  912 mV; the four `power_info` files read as before; no new UFS line in
  the kernel's error list.

### 35b Outstanding fixes from K15a's tests

What K15a's tests left open, and where each goes:

1. Modem stop resets the phone: 35i.
2. Crash store keeps nothing over an ordinary restart: 35c (explained there
   as likely by design; a test settles it).
3. K15a starts about 5 s slower than K15: 35e.
4. Microphone start tick: 35l. The crackle of 7 December (11:57) was not
   seen again in nine recordings.
5. Camera power chip silent: 35k.
6. The first L2G request resets the phone: the L2G rundown (not K16), but
   draft 0075 (the PMIC's own log, 35i) is wanted for it too, because it
   would name an over-current or fault on that PMIC.
7. Display memory faults at start (arm-smmu, stream 0x1c00, the
   bootloader's picture memory; six of eight starts): no change drafted.
   Read in 7.3.7: the reports are rate-limited to ten; they fall at 0.78 to
   0.92 s, when the display driver attaches its own address space while the
   hardware still shows the bootloader's picture. They are read faults of
   memory that is no longer mapped, for a few frames. Why two starts in
   eight have none is not known. Cosmetic as far as seen.
8. The laptop still cuts the link ("disabled by hub (EMI?)", 43 of 48
   connections on 7 December): not a K16 kernel item; the socket and meter
   test (Roadmap 34bi) stands.
9. Video unit: works; the driver loads at start and rpmhpd's hold is gone
   (8 December). The encoder crash is FFmpeg 9.1's (35n and the mop-up
   list), not the kernel's.
10. Clock right at start: named for K16 on 7 December when K16 was still
    the 7.4 kernel. Not drafted here. Read then: the PMIC clock driver can
    keep an offset in a PMIC memory cell, and no SM8650 board in 7.3.7
    gives it one. Found tonight: mainline's SC8280XP boards keep that
    offset in their PMIC's memory block 6 (PMK8280, four bytes at 0xbc,
    `sc8280xp-crd.dts`); on this phone's PMK8550, block 6 holds the
    power-on log up to 0xbf (35i), so the same place is not free here. To
    decide with the 7.4 work (K17).

### 35c Crash test (rundown; needs no new kernel)

- What is known: the crash store (ramoops at Sony's address, K15a) kept the
  console log over the modem-stop reset and the L2G reset, and kept nothing
  over ordinary restarts and power-offs. systemd-pstore has been on since
  7 December and moves the store's files to `/var/lib/systemd/pstore/` at
  the next start.
- Why an ordinary restart keeps nothing, from the source (inference, not
  measured): Linux restarts through PSCI. `drivers/firmware/psci/psci.c`
  asks for a warm reset (SYSTEM_RESET2) only when the restart mode is
  "warm" or "soft" and the firmware offers it; otherwise it asks for the
  plain reset. The kernel's default mode is "cold". A plain reset very
  likely takes the memory's power away, a warm one keeps it. The two resets
  that kept the log were not asked for by Linux at all.
- Settings in our kernel (pdx245_defconfig, read): MAGIC_SYSRQ on,
  PANIC_TIMEOUT 0 (a panic hangs for ever unless changed), PANIC_ON_OOPS
  off, PSTORE_RAM, PSTORE_CONSOLE and PSTORE_PMSG on, the soft and hard
  lock-up detectors off. The crash store's record size is 4 KiB, so a
  panic's own record holds roughly the last 4 KiB of kernel log; the
  console part (256 KiB) holds much more.
- The test, in two parts, on K15a or K16 (no flash):
  1. Warm restart without a crash. Before: unlock Plasma, list
     `/var/lib/systemd/pstore/` (names only), `sync`. Then
     `echo warm | sudo tee /sys/kernel/reboot/mode` (`kernel/reboot.c`,
     mode_store) and an ordinary `sudo systemctl reboot`, cable out once
     shutdown has started. After the start: slot mark first, then the names
     in `/var/lib/systemd/pstore/`. Expected if a warm reset keeps the
     memory: a new `console-ramoops-0`. This alone tells whether "warm"
     is what keeps the store, and it is an ordinary restart.
  2. The crash. Before: as above, plus
     `sudo sysctl kernel.panic=5` (the panic then restarts after 5 s and
     does not hang; `kernel/panic.c`) and the warm mode again (it does not
     survive a restart). Then `echo c | sudo tee /proc/sysrq-trigger`. The
     screen freezes; the phone should restart by itself within about ten
     seconds. After the start: slot mark first, then the names. Expected:
     `dmesg-ramoops-0` (the panic) and `console-ramoops-0`.
- Stop rule for part 2: if the phone has not restarted 60 s after the
  command, hold Power and Volume Up; Arch should start. If it does not
  start within 3 min of that, fastboot and the rescue image as usual.
- What a crash costs: an unclean stop of the card's file system (ext4
  replays its journal at the next start; `sync` first) and of Droidloom.
  Nothing is written to internal storage.
- Reading the files: they can hold the boot command line, so names only
  first; contents only filtered (the standing filters) and only if Störm
  agrees; copies stay on the phone, mode 600.
- With K16 the PMIC's log (35i, draft 0075) adds the kind of reset the PMIC
  saw for each of the two parts ("Reset Type: WARM_RESET" or
  "HARD_RESET"), which checks the inference above.

### 35d Dark-start test (rundown; needs a second boot image)

- What it is: since K6 the display chain is taken down and up once, 3 s
  after the display driver starts, which cured the dark start. Patch 0030
  made that switchable: `msm.dark_start_cycle=0` on the kernel's boot line
  leaves the chain alone. Since then the panel's vddr supply is handled as
  Sony's driver does (0029). The test asks whether the panel now lights at
  start without the cycle.
- Why it needs an image: the display driver is built in (DRM_MSM=y), so
  the setting can only come from the boot line, and the boot line is inside
  the boot image. The setting is read-only at run time (0444).
- The test: one boot image that differs from K16's only in its boot line
  (the device package's hook can pack it; the kernel and device tree are
  the same files). Flash it to boot_a with fastboot, start once, look, then
  flash K16's own image back. Two flashes in all.
- What to look at: does the lock screen show within the usual time; the
  kernel line "TEST C: start-up display cycle switched off" (0030 prints
  it); whether the screen stays lit through unlock; the display error lines
  (dsi_err_worker) of that start against a normal start.
- If the screen stays dark: SSH still works (the link does not depend on
  the screen), so the readings can still be taken, and the stop rule
  applies as written: started if SSH answers within 3 min.
- Outcome: lit without the cycle means 0030's cycle can go in K17 (a
  smaller, more upstream-like display path); dark means the cycle stays
  and the cause is still open.

### 35e Card speed (decision after readings)

- What is known: K15 ran the card at SDR104; K15a (patch 0071, Sony's
  `sdhci-caps-mask` that forbids DDR50 and SDR104) runs it at SDR50,
  44.4 MB/s read. K15a starts about 5 s slower, all of it after the root
  file system is in use; the root file system is on the card. No card
  error line in 48 starts, most at SDR104.
- What is not known: how much of the 5 s is the card. K15a also changed
  the USB controller's top speed (0072) and the rails' modes (0066), and
  the extra jump sits at the network stage (4.5 s against 1.6 s), which a
  slower card does not obviously explain; the phone's first network device
  is the USB one.
- Why Sony forbids the two modes is not written in Sony's tree. Usual
  reasons are signal quality on the board's card lines or radio
  interference from the 208 MHz clock; neither is shown for this phone.
- The reading that decides: the same kernel with and without the mask, on
  the same card. That is a second boot image whose device tree lacks the
  one property (built from the same kernel build). In it: the read test
  (1 GiB, direct), the start times over three starts, the card's mode line
  from `/sys/kernel/debug/mmc0/ios`, and the kernel's error list.
- This and 35d could share one image and one extra start (boot line and
  device tree both changed). Against that: if the screen stays dark the
  card readings still work over SSH, but two changes in one start make
  each result a little less clean. Störm's choice (section 5).
- Proposal for K16's own image: keep Sony's limit (the rule), and decide
  on the faster mode only from the reading.

### 35f eSIM: the NFC chip's enable line (drafts 0078 and 0079; a first test needs no kernel)

- What is known (5 to 7 December): the eSIM sits on the NFC chip's secure
  element (SN220). With the NFC device down, the chip's enable line (GPIO
  34) is low and slot 2 answers "no ATR received". With the NFC device up
  and slot 2 power-cycled through the modem, the eUICC appears, and with
  ModemManager 2.5 it stays. Sony's driver leaves the line high from its
  start.
- Mainline 7.3.7 (`drivers/nfc/nxp-nci/`, read): the line is requested low
  at probe, raised when the NFC device is brought up and lowered when it
  goes down.
- Two ways, not exclusive:
  1. No kernel change: bring the NFC device up at start, before the modem
     is started (a small unit ordered before pdx245-modem.service, using
     `scripts/pdx245-nfc.py up`, and the driver loaded early through
     modules-load.d). "Up" powers the chip and starts no radio search.
     It can be tried on K15a: the modem is started once per start and
     never stopped, so the test is one restart with the unit in place and
     then the slot status. Weakness: anything that brings NFC down again
     drops the line and the eSIM with it.
  2. Driver change (0078, with 0079 for our tree): a device property,
     `nxp,enable-always-on`. With it the line is requested high and stays
     high in every mode. Because the chip is then powered while nobody
     reads it, and our interrupt is level-triggered, the draft keeps the
     chip's interrupt off until the NFC device is up; without that the
     line would hold the interrupt and a processor thread busy. Compiles;
     untested.
- What the test must show: with the line high before the modem's first
  start, slot 2 lists the eUICC without a power cycle of the slot. If a
  power cycle is still needed, something else is in play and the modem's
  start unit would have to do it.
- Not checked: what the chip draws when powered and idle.

### 35g Touch supplies (review; no change proposed for K16)

- Sony's tree: the touch controller's two supplies belong to the display
  node, not to a touch node: `ts_io` is L4B at 1.8 V and `ts_vddh` is L14B
  at 3.3 V (`somc-asahi-display.dtsi`, panel supply entries 3 and 4, each
  with 100 mA load and 1 ms after switch-on; `pineapple-asahi-common.dtsi`
  for the two rails). So under Android the touch supplies go up and down
  with the panel.
- Our tree: the touch node names no supply. L14B is described (3.296 V,
  the nearest 8 mV step) and nothing uses it; L4B is not described.
- Are they kept on by Linux? No. Linux holds no request for either. They
  are on because the bootloader left them on and Linux has never sent
  anything for them: the RPMh regulator driver sends nothing for a rail
  until Linux first switches it, and the kernel's switch-off of unused
  rails skips rails in that state (both read in 7.3.7 on 5 and 7
  December).
- Why no change now: describing them properly means Linux sends its first
  requests for two panel-side rails at start. The first request for L2G
  (the panel's vddr) resets the phone, and K14b looped on it. Until the
  PMIC's log (0075) says why L2G resets, adding first requests for the
  touch rails at start risks a start loop for no gain; touch works.
- After that is understood: describe L4B, and wire both rails as Sony
  does. The sw82907 driver in our series takes no supplies today (read),
  so either it learns to, or the panel driver owns them as in Sony's tree.

### 35h Voice session changes (review)

- marble-call-audio (Halhadus, 8016413; cloned and read tonight): 13
  patches. Only one touches a built-in file (`drivers/soc/qcom/apr.c`,
  their 0001), and K15 already carries it (our 0054). Everything else is
  in sound modules, a binding document, and that phone's device tree.
- Tried against our K16 tree, in their order: 0002, 0004, 0005, 0006,
  0007 and 0008 apply. 0003 (q6apm.c), 0011 (q6apm-lpass-dais.c) and 0012
  (sc8280xp.c, that phone's routes) each fail in one place. 0009 is for an
  amplifier this phone does not have, 0010 is the binding, 0013 is that
  phone's device tree.
- So marble's series asks no further built-in change of K16. Our settings
  build every sound file concerned as a module.
- Found later the same night, and better: linux-perpetua (the Denial
  project's kernel, branch perpetua/v7.3 at f1a9549) is on Linux 7.3.7,
  our base, and carries a later, general form of the same voice session,
  with no phone named in the kernel. Its Qualcomm sound changes (26 files)
  apply to our K16 tree in every sound file, and compile there with no
  message once another phone's machine driver (`sm8250.c`) is left out.
  The one built-in file it changes beyond what K15 has is the GPR file
  again: six lines, so that a GPR driver can ask the sound processor
  something from its probe and get the answer. That is draft 0085; with
  it our `apr.c` is the same file as theirs.
- So for the voice session K16 should carry 0085, and nothing else built
  in. Details and the choice between the two series are in
  `docs/phone-functions-rundown.md`.
- A choice for K16 (section 5): either K16 is built without the voice
  session and the changed sound modules are built later from K16's tree
  and installed beside it (as ipa.ko was), or the port is done first and
  K16 carries it. The first needs K16's build folder kept on the laptop:
  our settings put type information into modules and refuse a module whose
  type information does not match the running kernel's, so later modules
  must be built against the very kernel file K16 was built with.
- The port itself (two failing places, our own board patch, the sound
  profile, Plasma Dialer's profile name) is Batch IV 38, in
  `docs/phone-functions-rundown.md`.

### 35i Modem stop (rundown; evidence first, then the fix)

What happens (1 and 7 December): writing "stop" to the modem's state resets
the phone. On 1 December a trace showed the modem acknowledging the
shutdown, the first secure shutdown call returning -EINVAL after 100 ms and
seven more polled calls returning -EINVAL; then the reset. One stop that
day, made by rmtfs as it exited, ended cleanly, and the next start of the
modem then reset the phone at once. Patch 0049 (holding the crypto path's
bandwidth through the calls, as Sony's kernel does) did not prevent the
reset on 7 December.

Sony's stop against ours, read line by line tonight
(Sony: `drivers/remoteproc/qcom_q6v5_pas.c`, `qcom_q6v5.c`,
`drivers/firmware/qcom_scm.c` of 69.2.A.2.59, pineapple_mpss_resource;
ours: 7.3.7 with 0049):

| Step | Sony | Ours |
| --- | --- | --- |
| Stop request | skipped when the modem has acknowledged the shutdown | the same |
| Bandwidth | held from before the first call to after the last | the same (0049) |
| Shutdown call | retried up to 50 times, 100 ms apart, on any error | retried up to 50 times, 100 ms apart, on -EINVAL only |
| If it still fails | panic | an error line; carries on |
| Device tree part's shutdown | one call | one call |
| After | load state off, unprepare | unprepare (which sets the load state off) |
| Modem data memory (three regions) | handed to the modem at every start, taken back at every stop | handed over once at probe, taken back only at remove |

So the two stops are the same in every step before the reset, and the
polling is by design: the 2022 change that added it says the first call
starts a decryption and keeps returning errors until the modem's shutdown
is complete. Two things follow.

1. The one difference in the sequence is the memory hand-back, and it sits
   after the shutdown calls. It cannot explain a reset during the calls. It
   can explain the reset at the second start on 1 December: after a stop
   the secure world may no longer treat those regions as the modem's, and
   mainline does not hand them over again. Inference; draft 0083 (second
   part) adds Sony's behaviour behind a switch.
2. Sony's kernel may never stop the modem in ordinary use: it sets
   "recovery disabled" at probe, and Android does not stop the modem short
   of switching off. So "Sony's sequence works" is not shown either; a
   stop may reset this phone under any kernel.

Where the reset really falls is less sure than the trace of 1 December
suggests. The trace went to a file over SSH, and the last lines before a
reset are the ones most likely lost. The steps after the last line seen
(more polled calls, the device tree part's shutdown, the handover of
supplies and clocks, the load state, IPA's "offline" handling) may all have
run.

So the plan is evidence first:

1. A repeat of the stop with the crash store read afterwards (no kernel
   change; K15a). The store keeps the console log over this reset, and
   systemd-pstore now saves it. Before the stop: `sudo dmesg -n 8` (so
   information lines reach the console log) and the kernel's debug lines
   for remoteproc switched on, as in run C. The existing lines already
   bracket the stop: IPA's "received modem stopping event" and "offline
   event", "failed to shutdown", and "stopped remote processor".
2. With K16, draft 0083 (first part) prints one line per step of the stop,
   with each call's return value, so the saved log names the last step
   reached.
3. With K16, draft 0075 offers the PMIC's own log to
   `scripts/pdx245-pon-log.py`: what triggered the reset (PS_HOLD, which is
   the processor or secure world asking; the PMIC's watchdog; a fault or
   over-current on a named PMIC) and its kind (warm or hard). Qualcomm's
   kernels print this log at every start; mainline has no driver for it.
   The draft adds only read-only memory cells to the device tree
   (PMK8550's blocks 5 and 6, as Sony's tree names them) and no driver.
4. Without any kernel change, `scripts/pdx245-lastlogs.py` looks at Sony's
   "last logs" region (256 KiB at 0xffcc0000, reserved in our tree since
   K15a). Sony's kernel reads from it a table of logs left for the start
   before, one of them the secure world's. Whether anything fills it when
   Sony's kernel is not running is not known; the script reads the table
   and prints names and sizes only. If the secure world's last log is
   there, it is the best witness there is.

Candidate fixes, to choose from once the evidence is in:

- The memory hand-back (0083, second part): only matters once a stop gets
  through, or for the start after one.
- If the PMIC's log shows the secure world asked for the reset (PS_HOLD)
  during the calls: the cause is inside the secure world's handling of the
  modem's shutdown, and the realistic design is the present one (start
  once, never stop), made permanent.
- If it shows a fault or over-current on a PMIC: a supply drops when the
  modem's own votes go away, and the fix is a Linux vote for that supply.
- Not drafted: retrying on any error as Sony does (the reset comes before
  the retries end), and halting the modem's own data channels in the IPA
  hardware before the stop, which Qualcomm's IPA driver does and mainline's
  does not (`drivers/net/ipa/ipa_modem.c`, ipa_modem_crashed, read). The
  second is a real difference in what surrounds the stop, but the resets
  of 1 December came with no data connection ever made, which speaks
  against it.

Similar ports (found later the same night, read in the cloned
repositories): the Denial project's phonewave notes the same behaviour on
two phones with newer chips. Its Xiaomi 17 notes say to leave a running
modem alone, because "stopping it, loading IPA and starting it again reset
the phone, as stopping and starting the modem does on the RedMagic 11 Pro"
(`devices/pudding/README.md`). Its design is ours: the modem is started
once and never stopped (dmail's design note). Its kernel, linux-perpetua
(perpetua/v7.3 at f1a9549, on Linux 7.3.7), carries two IPA changes about
this for the RedMagic's chip: after the modem has stopped it halts the
modem's own data channels in the IPA hardware ("Halt the channels the
modem left running before it is started again", `ipa_modem.c`, with a
per-chip list in `data/ipa_data-v5.5.c`), and it holds IPA's power while
a modem restarts. Whether a stop and start then works on that phone is not
said in what was read; the Xiaomi note, later in date, still says it
resets. No SM8650 phone is among their devices. This makes the IPA
candidate above stronger than the 1 December runs alone suggest, and it
is a reason to ask them (section 6).

Online: two searches (remoteproc stop resets on SM8650 or SM8550; the
memory hand-back at stop) found the 2022 polling series and the driver's
history, and no report of this reset. The pages were not read whole and
nothing here rests on them.

### 35j Flight mode off after a restart leaves mobile off (draft for plasma-nm, not the kernel)

- Cause (read in plasma-nm 6.8.3 on 6 December; the same files are
  unchanged in 6.8.4, checked tonight): `libs/handler.cpp` notes in memory
  whether Wi-Fi and mobile were on when flight mode is switched on, and
  restores only those when it is switched off. At a restart the notes
  start from the radios' present state, which is off, so nothing comes
  back; the flight-mode setting itself is kept on disk.
- Draft (`patches/k16-drafts/plasma-nm/0001-...`, against 6.8.4, three
  files, 40 lines): the two notes are kept on disk beside the setting and
  read back at start when flight mode is on; with no stored note both
  radios count as having been on. Not compiled here (no Qt or KDE build
  environment in the sandbox).
- It is a package change (our plasma-nm already carries two patches), so
  it needs no kernel and no flash. Bluetooth has the same loss and is not
  changed by the draft (said in its message).
- Report to KDE: the Upstream doc has the row (6 December). The draft can
  go with the report.

### 35k Camera power chip silent (drafts 0076 and 0077: two tests)

- Where it stands: with the select line driven high, and with the
  converter's enable driven high as well, nothing answers at any address
  on the chip's bus; the bus, speed, address and both pins' settings match
  Sony's tree.
- New tonight, from the chip's data sheet (Renesas SLG51000, revision
  3.11, read whole): the chip has one supply for its logic and bus, VDD
  (2.8 to 5.0 V); the select line counts as high from 0.9 V; the chip is
  ready 10 ms after select goes high; the bus pins take up to 1.8 V; the
  inputs for the low- and high-voltage outputs (VIN3, VIN4, VIN7, VIN5_6)
  may be present or absent without VDD. There is no separate bus supply.
- What that means here: Sony's own driver reads the chip at its probe with
  only the select line raised, so on this board VDD must already be
  present at that moment, and the converter (which Sony's tree raises only
  for output 7) is unlikely to be VDD. If VDD is always there, the chip
  must answer once select is really above 0.9 V. That points at the select
  line not reaching the chip high. A PMIC pad drives high only as far as
  its supply input; if the rail behind "power source 1" of that pad is off
  under our kernel, the pad cannot go high, and nothing shows it: the
  driver reads back the value it wrote, not the pad.
- Draft 0076, a test switch in the PMIC pin driver (off by default): with
  it on, a push-pull output keeps its input buffer, and reading the line
  gives the pad's real level. In 7.3.7 the driver switches that buffer off
  for push-pull outputs (`pinctrl-spmi-gpio.c`, pmic_gpio_direction_output,
  read). The camera test script then reads both lines back after driving
  them.
- Draft 0077, a by-hand user of L1B (1.8 V), as l2g-test: in Sony's tree
  L1B's only user is the main camera ("cam_gyro"), and Sony's camera
  power-up switches it on straight after the chip's select line. Whether
  the pad's supply, the bus's pull-ups or anything else of the chip hangs
  on L1B is not known; this lets it be switched on by hand before the
  chip test. It is Linux's first request for that rail, so it carries the
  risk L2G showed (one reset on demand, not a loop, since nothing happens
  at start).
- Order of the test on K16: read back the two lines first (0076). If
  select reads low while driven high, the pad's supply is missing: try
  again with L1B on. If select reads high and the chip still does not
  answer, the missing piece is VDD itself, and the board's drawing is
  needed (section 6).

### 35l Microphone start click: longer mute (no kernel change needed to test)

- Patch 0055 mutes a capture path for 40 ms after its decimator starts,
  and the length is already adjustable at run time:
  `/sys/module/snd_soc_lpass_va_macro/parameters/va_tx_unmute_delay`
  (milliseconds, takes effect at the next recording).
- Measured on 7 December (raw microphone, cold): 20 to 26 ms of digital
  silence, then in one of three recordings a 2 ms tick at 21 to 22 ms,
  -34 dB. So what is left sits at the moment the mute is released, not in
  the decimator's first 20 ms.
- Test on K15a: the raw cold run of `scripts/pdx245-mic-repeat.sh` at 40
  (as now), 80, 120 and 200 ms, three recordings each, reading the first
  300 ms of each. If the tick moves with the mute's end at every length,
  it is the release step itself (a level step when the path opens), and a
  longer mute does not cure it; a ramp would. If it goes away from some
  length on, that length becomes the default.
- Making it stick needs no new kernel either: one line in a modprobe
  options file in the device package. K16 would only change the patch's
  default to match.
- The voice microphone's own start sound (at about 70 ms, also without
  automatic gain) comes after the raw path is open and is not addressed by
  the mute.

### 35m Microphone quality: hiss rundown (draft 0080; a script)

- What is measured: on 22 November (before 0055) a quiet raw recording
  read -71.6 dB; on 7 December -54 to -56 dB, and in every raw recording
  the level steps up by 6 to 7 dB at 300 ms, when 0055 returns the
  high-pass corner from 150 Hz to 4 Hz as Qualcomm's driver does. So
  low-frequency sound now reaches recordings. Inferred from the timing;
  not measured by frequency. Störm: the hiss matters more than the start
  sound.
- Two different things may be meant by "hiss": low-frequency rumble let in
  by the 4 Hz corner (new since 0055), and high-frequency hiss (there
  before, also on KRecorder recordings in November). They need different
  cures, so the first step is to see where the noise is.
- `scripts/pdx245-mic-spectrum.py` (new; checked against made-up tones):
  band levels of a quiet recording per channel, from below 20 Hz to
  24 kHz.
- Draft 0080: a run-time setting for the corner a path settles on (4, 75
  or 150 Hz; default as now), so the three can be recorded and compared on
  one kernel. Sony's value is 4 Hz; this is a case where Sony's value may
  be worse for our use, because Android's capture path filters afterwards
  and ours records the raw path.
- Readings to take on K16: a 5 s quiet raw recording at each corner, and
  one through the voice microphone, each through the spectrum script; then
  the same with speech, by ear.
- "HD audio": two different things again. For calls, wide-band speech
  comes with VoLTE (Batch IV, IMS), not from the microphone path. For
  recordings, the path already runs at 48 kHz; whether PipeWire opens it at
  16 or 24 bits is a setting to read, not a kernel matter.

### 35n Start-up errors (K15a, after the upgrade of 8 December)

Kernel lines, with what each is and what K16 does about it:

| Line | What it is | K16 |
| --- | --- | --- |
| dsi_err_worker status=5, status=4 (150 lines) | the display host reporting a timeout and a FIFO condition (bits read in `dsi_host.c`); known since K14 | draft 0082 prints the two raw status words in the same line, so the log says which timeout and which FIFO condition |
| iris "session error 0x4000003: fatal error" (5, at 01:18:04) | the video unit's firmware ending a session; the time is inside the encoder tests whose FFmpeg process crashed | none; re-read with the test in section 3 |
| "failed while handling packet", "failed to announce new service" (2 each) | QRTR's name service at a hello from a processor that is not up yet (explained 1 and 5 December) | none; 7.4 has a related fix (K17) |
| cgroup: Unknown subsys name 'cpuset' (2) | the Android container's start | none |
| ufshcd MCQ lines (2) | the storage driver saying the multi-queue mode is not used | none |
| sw82907 lines (3) | our touch driver printing ordinary start-up information as errors | draft 0081 lowers them |
| qcom-apm CMD timeout (1) | a command to the sound processor's manager timing out once at start | none; watch |

User-space lines (not the kernel's; listed so nothing is lost):

- PowerDevil, 108 lines: its DDC monitor probing has no access to the I2C
  devices. It can be switched off with POWERDEVIL_NO_DDCUTIL=1 in a user
  drop-in for plasma-powerdevil.service (read in 6.8.4: README, and
  `daemon/controllers/ddcutildetector.cpp`). A phone has no DDC monitor.
  Proposed for the device package or the System Config table, Störm's
  choice; not a kernel item.
- plasma-xembedsniproxy, plasma-gmenudbusmenuproxy, plasma-kaccess: each
  fails once with "The X11 connection broke" and is restarted. They are
  X11 helpers started before Xwayland is ready. Upstream's to fix; no
  action proposed.
- Portal "Could not register app ID" lines, kwalletd once, one Droidloom
  app launch: seen once each; no action proposed.
- "SocketListener: Failed to start unbound listener" (2): Android's logd.

Crash dumps on record (reviews are on the mop-up list, Batch IV 37):
plasmashell (SIGABRT, 00:32:40, the start before), ffmpeg twice (the
encoder bug), one Flatpak application on 7 December.

## 3. Order of work proposed

Before any build, on K15a (each its own go from Störm):

1. Storage link reading (35a).
2. Crash test, parts 1 and 2 (35c).
3. Microphone mute lengths (35l).
4. Last-logs region reading (35i, point 4).
5. Modem stop repeat with the crash store read (35i, point 1). This one
   resets the phone.
6. eSIM: NFC up before the modem, one restart (35f, way 1).

Then K16 is settled (which drafts, section 5), built, installed, packed and
flashed as K15a was, with the same checks before the flash.

## 4. What the drafts are and how they were checked

`patches/k16-drafts/`, on top of `patches/linux-7.3.7` (84 patches):

| No. | What | For |
| --- | --- | --- |
| 0074 | device tree: L1D minimum 0.912 V | 35a |
| 0075 | device tree: PMK8550 blocks 5 and 6 as read-only memory cells | 35i, 35c, L2G |
| 0076 | PMIC pin driver: test switch to read back push-pull outputs | 35k |
| 0077 | device tree: l1b-test, a by-hand user of L1B | 35k |
| 0078 | NFC driver: `nxp,enable-always-on` | 35f |
| 0079 | device tree: the NFC node gets that property | 35f |
| 0080 | microphone driver: settled high-pass corner adjustable | 35m |
| 0081 | touch driver: start-up prints at information level | 35n |
| 0082 | display host: raw status words in the error line | 35n |
| 0083 | modem driver: one line per stop step; switch for the memory hand-back | 35i |
| 0084 | settings: release name 7.3.7-sm8650-k16 | all |
| 0085 | GPR: the callback is set before a driver's probe (from linux-perpetua) | 35h, call audio |

Checks made off the phone, in the tree K15a was compiled in (Linux 7.3.7
with the 84 patches, K15's settings, clang 18.1.3, the kernel's own build):

- all twelve apply in order;
- the seven changed C files each compile with W=1 and no message
  (`nxp-nci/i2c.c`, `pinctrl-spmi-gpio.c`, `lpass-va-macro.c`, `sw82907.c`,
  `dsi_host.c`, `qcom_q6v5_pas.c`, `apr.c`);
- the device tree compiles with no message: 146,931 bytes, SHA-256
  6552ab50f0789c3d08b964b509610c9bec61e3a17d71976cd7b72dc489ed022c (K15a's:
  146,396 bytes);
- the binding check gives 19 messages: K15a's 17 and the same two for
  l1b-test that l2g-test has (both are test scaffolding). None on the new
  memory cells or the NFC property.

Not done: no whole kernel built; nothing run. 0083 holds two changes and is
to be split before it joins the series. The plasma-nm draft is not
compiled.

Scripts (new, each with a self-test that passes here; none run on the
phone):

- `scripts/pdx245-pon-log.py`: decodes the PMIC's log from the cells of
  0075. Its tables come from Qualcomm's driver as published by Sony, so
  the file is GPL-2.0-only.
- `scripts/pdx245-lastlogs.py`: prints the table of Sony's last-logs
  region (names and sizes); needs root; writes nothing to the region.
- `scripts/pdx245-mic-spectrum.py`: band levels of a recording.

## 5. Decisions for Störm

1. Which drafts K16 takes. Proposed: all twelve, with 0083's switch left
   off and 0076's switch left off (both change nothing until switched).
2. 35d and 35e: one extra image for both, or one each.
3. 35e: K16's own image keeps Sony's card limit (proposed) or not.
4. 35f: way 1 first on K15a (proposed), and whether K16 carries 0078 and
   0079 as well.
5. 35g: no change in K16 (proposed).
6. 35h: K16 with 0085 and without the voice session, the sound modules
   later (proposed; then the build folder is kept), or the port first.
7. 35j: the plasma-nm draft goes into our package after a build on the
   laptop, or waits for KDE.
8. 35n: PowerDevil's DDC probing off, and where that setting is kept.
9. The pre-build tests of section 3: which, and in what order.

## 6. To fetch or to ask

- The board's drawing or service manual for the Xperia 1 VI, if Störm has
  or can find one: it would say what feeds the camera power chip's VDD and
  the two PMIC pads' "power source 1" (35k), and what L4B, L14B, S4C and
  S5C feed.
- Whether Störm knows of the modem ever being stopped under Android on
  this phone without a restart (for 35i, point 2 of the comparison).
- Whether to ask the phonewave and linux-perpetua people what their IPA
  changes cured on the RedMagic 11 Pro, and whether a modem stop works
  there now (35i). Their full history would also name the authors of the
  change behind 0085, who are to be credited before it goes further.
- The two search-result pages on the 2022 polling series were not read
  whole; nothing rests on them. Not needed unless Störm wants the thread
  checked again (it was read whole on 5 December).

## 7. K16 tests and results (Roadmap 36): the plan

After the flash, in this order (Arch first, slot mark first, as always):

1. Slot mark; `uname -r` reads 7.3.7-sm8650-k16; no failed units; start
   times over two starts.
2. The kernel's error list against section 2, 35n: the three touch lines
   gone (0081); the display line now with two more words (0082).
3. 35a: vreg_l1d_0p88 at 912 mV; storage link files unchanged.
4. PMIC log: `scripts/pdx245-pon-log.py` prints entries; kept as the
   reference for an ordinary start.
5. 35c with the PMIC log: after an ordinary restart and after a warm one,
   the log's "Reset Type" for each.
6. 35f: slot 2 with the line high from the start; eUICC listed without a
   power cycle; NFC still comes up and goes down (`pdx245-nfc.py`), and no
   interrupt storm with NFC down (the interrupt's count in
   `/proc/interrupts` stays still).
7. 35k: the two lines read back; then the chip test, without and with L1B.
8. 35m: recordings at the three corners through the spectrum script.
9. 35i: the stop, once, with 0083's lines; the crash store and the PMIC
   log read after it. Then, only if a stop ever completes: the hand-back
   switch on and a second start.
10. 35d and 35e: the extra image or images, then K16's own back.
11. The standing checks of every kernel: Wi-Fi connect time, sound out and
    in, vibration, sensors, mobile data, the video unit's two devices, the
    card's mode line.

Results go to the Hardware doc (progress) and the Image doc (image
details), by "Agree records", as before.

## Sources

- Linux 7.3.7 (gregkh/linux, v7.3.7) with `patches/linux-7.3.7`: the files
  named at each point, read in the work tree.
- Sony, kernel 69.2.A.2.59 (kernel-copyleft): `drivers/remoteproc/
  qcom_q6v5_pas.c`, `qcom_q6v5.c`, `drivers/firmware/qcom_scm.c`,
  `drivers/soc/qcom/pmic-pon-log.c`, `drivers/input/misc/qpnp-power-on.c`,
  `kernel-modules/last_logs/last_logs.c`,
  `kernel-modules/qcom/opensource/securemsm-kernel/tz_log/`.
- Sony's device tree for the same release: `pineapple.dtsi`,
  `pineapple-regulators.dtsi`, `pineapple-qrd.dtsi`,
  `pineapple-asahi-common.dtsi`, `pineapple-pmic-overlay.dtsi`,
  `pmk8550.dtsi`, `somc-asahi-display.dtsi`,
  `pineapple-camera-sensor-asahi-common.dtsi`.
- Renesas, SLG51000 data sheet, revision 3.11 (10 May 2022), 25 pages,
  https://www.renesas.com/en/document/dst/slg51000-datasheet (public).
- Halhadus/marble-call-audio, 8016413.
- denialwm/linux-perpetua, perpetua/v7.3 at f1a9549: the Qualcomm sound
  files, `drivers/soc/qcom/apr.c`, `drivers/net/ipa/`.
- denialwm/phonewave, 28ad2fd: `devices/pudding/README.md`,
  `services/modem/dmail/DESIGN.md`.
- KDE/plasma-nm v6.8.4; KDE/plasma-mobile (the flight-mode tile).
- This repository's status log, 1 to 8 December 2026.
