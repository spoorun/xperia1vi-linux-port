# Kernel K16 and its image: rundown (Roadmap, Batch IV 35 and 36), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026, written overnight for Störm to read before any step.
Nothing here has been built into a kernel, installed, flashed or run on the
phone. The draft patches are in `patches/k16-drafts/` (README there); three
new scripts are in `scripts/`. Every draft is compiled off the phone
(section 4) and none is tested.

What is read and what is inferred is said at each point. Where a point
rests on something not read whole, it is in section 6 (to fetch or to ask).

Revised on 8 December 2026 in the day, after Störm's review (10:42 to
12:31) and the sources Störm sent. What changed, each marked "Day":

- Section 1: Störm's direction for K16 and K17; one image name at a
  time.
- 35i (modem stop): a second difference in Sony's sequence; what depends
  on a modem restart; what the modem remembers; three leads from an
  SM8650 project that was already in our records.
- 35a, 35b (clock), 35g, 35h, 35k: points from Störm's sources.
- Section 5 (decisions) and section 6 (to fetch) rewritten; section 8
  (possible blockers by level), section 9 (Störm's sources) and section
  10 (corrections) are new.

## 1. What K16 would be

Linux 7.3.7 with the 84 patches of `patches/linux-7.3.7` (K15a), plus
whichever of the twelve drafts 0074 to 0085 Störm takes, with a release
name of its own, `7.3.7-sm8650-k16` (0084), so its modules sit in their own
folder and K15a's stay untouched.

Three of the Roadmap's items turn out to need no new kernel at all and can
be tried on K15a first (35c crash test, 35l microphone mute length, and a
first test of 35f, the eSIM). Two need a second boot image built from the
same kernel (35d dark start, 35e card speed). Section 3 puts the order.

Day, Störm's direction (8 December, 12:15):

- One image name at a time from now on: K16, then K17. No K16A or the
  like.
- K16 is to take on the high-level possible blockers (section 8). The
  other kernel items go to K17. Then the mop-up from K15 and K15a, then
  telephony.
- A split into K16 (evidence) and K16A (behaviour) was proposed earlier
  in the day and is withdrawn. What it rested on is kept, because it
  says which drafts could be confused with each other in one image:
  - modem start: 0078 and 0079 (slot 2 present from the start), 0083's
    call in the start path, and 0074 (L1D feeds the storage the modem's
    files are read from). A modem that fails after the flash would have
    three suspects;
  - sound start: 0085 (0080's default changes nothing);
  - independent of both: 0075, 0076, 0077, 0081, 0082, 0084.
- The proposed contents of K16 and K17 under this direction are in
  section 5.
- Störm, 13:10: test images of the same kernel are allowed as
  sub-images (a, b and so on). So the dark-start and card-speed tests
  (35d, 35e) are sub-images of the kernel they are run on.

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
- Day: Neil Armstrong's FOSDEM slides on this chip in mainline (31
  January 2026; Störm's source; page 8) list its storage as UFS 4.0 at
  gear 5. That is the speed Qualcomm's comment ties to the higher
  voltage, so the reading is more likely than not to show gear 5. The
  reading is still the evidence.
- The reading (8 December, 17:07, K15a): gear 2, rate B, two lanes,
  fast mode. That is the idle step and not the top speed, which the
  lines above did not allow for: the driver sets the gear from the
  link's clock step (`drivers/ufs/host/ufs-qcom.c`,
  `ufs_qcom_freq_to_gear_speed`: 100 MHz is gear 2, 201.5 MHz gear 3,
  403 MHz gear 5, capped by what the link agreed at start), and the
  chip's file gives those three steps (`sm8650.dtsi`, the storage's
  table). Nothing uses the storage, so it sits at the bottom step; the
  regulator listing of the same hour shows L1D with no user, so Linux
  has the link's supply switched off while idle. Under load the link
  would go to gear 5. So "gear 4 or lower: not urgent" does not apply:
  0.912 V is wanted before any real use of the internal storage, which
  is where K16A already puts it. The top gear the link agreed is not
  shown by these files.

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
    Day, from Störm's sources and what they led to:
    - The patch Störm linked is Johan Hovold's "rtc: pm8xxx: add support
      for uefi offset" (19 of 24, 26 January 2023; read whole through
      Störm's browser, with its four comments). It keeps the offset in a
      firmware (UEFI) variable, counted from the GPS epoch. The comment
      Störm pointed at (3045523, Johan Hovold, 27 January 2023) says why:
      that is the firmware's own format, so Linux cannot choose another
      base, or the time would differ between the firmware and Linux. The
      author marked the patch as not for merging yet.
    - In 7.3.7 the boards that give the clock either a memory cell or
      the firmware variable are the SC8280XP family, sa8540p-ride,
      sc7180-ecs-liva and the hamoa PMIC file; none is SM8550 or SM8650.
      Sony's own tree gives the PMK8550 clock neither a cell nor leave
      to set the time (`pmk8550.dtsi`, read).
    - The summary pasted with the link is partly right (the driver can
      keep an offset in a PMIC memory cell) and wrong for this chip as
      mainline stands (no SM8650 board has one).
    - On this phone the firmware variable is out of reach for two
      reasons. Linux reaches such variables on these chips only through
      a secure-world driver, and the kernel's list of machines allowed
      to use it holds laptops and development boards only in 7.3.7, no
      SM8650 machine (`drivers/firmware/qcom/qcom_scm.c`, read; OpenABL
      carries a patch that adds the chip). And writing one is a write to
      internal storage, which our rules forbid.
    - A route with no kernel change and no PMIC write: phonewave's
      `rtc-offset` service keeps the offset in a file and adds it back at
      start (its README, read). Proposed for K17's "clock right at
      start" as a package of ours in that manner.

### 35c Crash test (rundown; needs no new kernel)

Status, 8 December, 14:58 (Störm asked whether this was completed or
should be road-mapped): the rundown below is written; the test has not
been run on the phone. It is on Störm's Roadmap review as K16 IMAGE,
item 6, "Crash test (on K15a; does a panic's log survive)", and stays
there until run.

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

Result of part 1, 8 December, 18:14 (Störm): with the restart mode set
to "warm", `systemctl reboot` shut the phone down and it did not come
back. It did not start by the cable from the laptop, by the power key,
or on a PD wall charger, whose voltage display flashed on and off with
no charge shown; SSH never answered. A long press of Power and Volume
Up switched it off, and it then started normally (18:18:23).
`/sys/fs/pstore` and `/var/lib/systemd/pstore` were empty before and
after. The stop rule in the steps (3 minutes, then Power and Volume
Up) is what brought it back.

- What the kernel did (`drivers/firmware/psci/psci.c`, 7.3.7, read
  again): in "warm" mode it asks the firmware for the PSCI
  SYSTEM_RESET2 architectural warm reset; in the default mode it asks
  for the plain SYSTEM_RESET, as every ordinary restart here does.
- What the phone's firmware did with that request is not known. The
  laptop's USB log for 18:10 to 18:20 may show what, if anything, the
  phone presented on the cable (asked of Störm). The mailing-list
  archive, searched the same evening, has the firmware's own reset
  types for development boards ("bootloader", "edl") and nothing on a
  phone's handling of the plain warm reset.
- The inference above, that a warm reset keeps the memory and so the
  store, is not tested by this: the store was read only after the
  forced power-off, which cuts the memory's power.
- This part was Claude's design, and its "it is an ordinary restart"
  was wrong: the firmware call is a different one.
- Rule proposed to Störm: the restart mode is never set to "warm" or
  "soft" (the same path) on this phone again.
- Part 2 as written above (the warm mode with the crash) is withdrawn.
  Proposed in its place: the crash alone, with the restart mode left
  at its default and `kernel.panic=5`. A panic then restarts through
  the same firmware call as an ordinary restart, which works here
  daily. It answers the question that matters, whether a real panic's
  log survives. The two unplanned resets that kept the log were not
  asked for by Linux, so a panic may well keep nothing; then the PMIC's
  log (K16) and a watchdog reset are the next things to look at.

Result of the replacement, 8 December, 18:53 (Störm): restart mode
"cold" and panic time-out 0 read first; then `kernel.panic=5` and the
sysrq crash. The phone restarted by itself (this start began 18:53:06;
no clean end on record for the one before). `/sys/fs/pstore` and
`/var/lib/systemd/pstore` were empty afterwards. So a panic that
restarts the ordinary way keeps no log on this phone, as predicted:
the store survives only the two kinds of reset Linux did not ask for.
With the kernel's own setting (time-out 0) a real panic hangs until the
phone is forced off, which keeps nothing either. What is left to try
is for K16 and after, with the PMIC's log naming each reset's kind
(Roadmap 37, "Further crash tests").

The laptop's log for the warm restart (Störm, 19:02): the phone left
USB at 18:14:26 and came back at 18:18:32 as itself; nothing between.
Störm had pulled the cable at the restart, as the step said, and
plugged it in again while the phone was dead. So the dead phone put
no device on USB, not even one that failed to identify: a download or
memory-dump mode on USB is not what it was in.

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

The L2G reset, fuller rundown, 8 December: `docs/blockers-rundown.md`,
section 2.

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
- Day: the FOSDEM slides (page 16 viewed, page 17 read) draw the power
  manager as one central resource manager taking votes from every
  processor, and say of Linux's side "Our vote doesn't necessarily
  reflect what's applied"; they also say system power collapse is hard
  to reach. That fits a first request being more than a number: it adds
  Linux to a rail's voters for the first time. It does not explain the
  L2G reset. The PMIC's log (0075) is still the evidence wanted.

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
  `docs/telephony-rundown.md`.
- A choice for K16 (section 5): either K16 is built without the voice
  session and the changed sound modules are built later from K16's tree
  and installed beside it (as ipa.ko was), or the port is done first and
  K16 carries it. The first needs K16's build folder kept on the laptop:
  our settings put type information into modules and refuse a module whose
  type information does not match the running kernel's, so later modules
  must be built against the very kernel file K16 was built with.
- The port itself (two failing places, our own board patch, the sound
  profile, Plasma Dialer's profile name) is Batch IV 38, in
  `docs/telephony-rundown.md`.
- Day: 0085's risk at start, checked. Both sound drivers' callbacks
  return at once when their driver data is not yet set (`apm_callback`
  in `q6apm.c`, `prm_callback` in `q6prm.c`, 7.3.7, read), so a packet
  that arrives during a probe is dropped as before. The choice of
  telephony programs does not have to be made before K16; every route
  uses kernel parts already in (telephony rundown, section 1).
- Day: speech in a call is not shown on this chip by any project read;
  the cerro project tried by another route and did not get the far
  end's voice (telephony rundown, Call audio). That is the reason
  to carry 0085 in K16: it lets the first speech test be made without a
  further flash.

### 35i Modem stop (rundown; evidence first, then the fix)

Fuller rundown, 8 December: `docs/blockers-rundown.md`, section 1.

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
   there, it is the best witness there is. Result (8 December, 17:07,
   two runs): no table. The region does not hold Sony's header under
   our kernel (the first words read 0xfdffffff and 0xffffffff). So
   nothing fills it when Sony's kernel is not the one running, or what
   fills it wants the header first. No witness here.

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

Added in the day (8 December), after Störm asked how deep this went:
deep in code, thin online, and one project in our own records was left
out. The three parts follow.

Day 1. A second difference in Sony's sequence: the data path (IPA).

- Sony's IPA driver (`kernel-modules/qcom/opensource/dataipa/drivers/
  platform/msm/ipa/ipa_v3/ipa.c` and `rmnet_ipa.c`, the shutdown
  functions read) acts on three of the modem's events. Before the
  shutdown it cleans every modem-side setting out of the IPA hardware
  (`ipa3_q6_pre_shutdown_cleanup`: delays the modem's pipes, clears the
  modem's tables, points exceptions at the main processor). Its comment
  calls this a mandatory procedure after which, if a step fails, the
  main processor "needs to restart", and two of the steps stop the
  kernel on failure. After the shutdown it halts the modem's own data
  channels in the IPA hardware (`ipa3_q6_post_shutdown_cleanup`, from
  IPA version 4 on). Before the next start it cleans again
  (`ipa3_q6_pre_powerup_cleanup`).
- Mainline's IPA driver (`drivers/net/ipa/ipa_modem.c`, read) does its
  own clean-up at the same events and does not halt the modem's
  channels. linux-perpetua adds a halt after the stop, for one chip only
  (`modem_halt_channels` is set in its Kaanapali data and not in the
  data our chip uses; read again today), and holds IPA's power while a
  modem restarts.
- So Sony's sequence differs from ours in two places, not one: the
  memory hand-back and the channel halt. Both come after the shutdown
  calls, so both fit the reset at the second start of 1 December better
  than a reset during the stop. A port of the halt to our chip's data is
  a candidate draft; not written.

Day 2. What depends on a modem restart, and what the modem remembers
(Störm's question: is never stopping the modem a problem?).

- Not for daily use with the present SIMs. Flight mode uses the modem's
  low-power mode; a SIM swap is a card refresh that ModemManager
  follows (both read in ModemManager 1.24.2's source); switching off and
  restarting with the modem running passed on 1 December.
- It is needed for: activating another operator profile (the active one
  is UK-VoLTE-Vodafone, of 25 loaded); coming back from a modem crash
  (recovery is off, as in Sony's kernel, so the modem stays down until
  the phone restarts); and `mmcli --reset`, a factory reset or power
  state "off", for which ModemManager sends the modem's reset or
  offline mode. Those three commands stay unused.
- A second limit joins it. rmtfs serves the modem's files from the
  partitions read-only and keeps the modem's writes in memory
  (`rmtfs -r -P`), so anything the modem is told to remember is gone at
  the next start of the phone. A change that needs a modem restart to
  take effect can therefore be applied in neither way: the modem
  restart resets the phone, and a restart of the phone forgets the
  change.
- Two ways out of the second limit, neither shown. A writable copy of
  the modem's files on the card, never the partitions, so that a
  restart of the phone applies a change; that is a decision under the
  storage rules and needs its own rundown. Or Sony's route: the modem
  reads Sony's settings units at its start (2010, 2209 and 2003 were
  read on 1 December); if one carries the operator choice, our settings
  service could serve another value.
- So the modem stop stops being a high-level matter if either the stop
  is made to work or the modem's settings are made to last. The second
  needs no kernel.

Day 3. The cerro project: an SM8650 phone on mainline, in our records
since 2 December, not used in the night's draft.

The night's draft said no SM8650 phone was among the projects read and
that no report of such a reset was found. Our own status log already
held this project's notes on whole-phone resets (2 December). Its notes
were read whole today (ycrrongos/SM8650-mainline_linux-cerro, 27e6ed7,
GPL-2.0; Nubia Z60 Ultra; by its own README an AI-assisted project with
hardware checkpoints, so these are its records, not ours):

- A reset loop traced to a memory-protection fault in the IPA's own
  context (`patches/stability-ipa-imem-c1/README.md`): the IPA hardware
  touched its modem tables at an address the device tree had not
  mapped (the tables were given at 0x8000 in the shared memory block
  where the stock tree maps 0x3000). Checked against ours today: plain
  Linux 7.3.7 already gives the tables at 0x3000 (`sm8650.dtsi`,
  modem-tables@3000), which is the address Sony's tree maps
  (`pineapple-ipa.dtsi`, 0x14683000, 0x2000), and none of our patches
  touches it. So that exact cause is excluded here. The kind of cause
  is not: a fault of this sort prints a line from the memory-protection
  driver before the reset, and the crash store's console log would hold
  it. That line is now one of the things to look for in step 1 above.
- Resets at the moment the sound processor was started while the modem
  was still starting (`patches/stability-adsp-serialize-c1/README.md`):
  twelve starts in a row ended there, and making the sound processor's
  start wait for the modem ended it. Their word for it is a race in the secure world's loader. For us:
  the stop that resets the phone, and the second start of 1 December,
  may depend on what else the loader is doing at that moment. What our
  other processors were doing at each reset is to be read from the
  journals before the next test.
- A stop of the IPA's receive channel timing out on sleep or on
  disconnect, followed by a fatal error in the modem
  (`patches/cellular-ipa-gsi-stop-c1/README.md`; their patch closes
  open aggregation before the stop, and a unit of theirs keeps the IPA
  from suspending). That is a third thing at a modem stop that can go
  wrong on this chip, and it bears on sleep (section 8).
- A service the modem asks for at start under Android and mainline
  lacks (`patches/cellular-memshare/README.md`): the modem asks the main
  processor for 5 MiB through a memory-sharing service before it brings
  up IPA. Their port of it is untested at a cold start. Our modem works
  without it; noted as a known gap between Android and mainline, not as
  a cause.
- Their standing advice matches ours: never unload the IPA module, and
  power off and on rather than restart after changing it.

Störm's pasted summary on why a stop resets an SM8650 phone: it names no
source, and half of it is about Android's own services, which do not
run here. Its other reasons (the secure world's rules for the modem's
lifetime, the restart policy, shared supplies and clocks) are the
candidates already listed above. It adds no evidence. Its advice to
read the crash store after the reset is step 1 above.

The FOSDEM slides (page 24, viewed) say the hypervisor starts the
processors through the secure loader and sets their memory protections.
That fits the memory hand-back mattering; it is not evidence about the
stop.

Research still thin, to be done for the fuller rundown: the kernel
mailing-list archive for this reset (it refuses plain downloads; Störm's
browser reads it), the linux-msm status page, and a question to the
phonewave and cerro people.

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

Fuller rundown, 8 December: `docs/blockers-rundown.md`, section 3.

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
- Day, how deep this went (Störm asked): medium. The data sheet was read
  whole, with Sony's tree and the pin driver. Not done: a fresh read of
  Sony's camera module (the night leaned on the reading of 7 December);
  a search for anyone with this chip answering on a mainline Sony phone;
  and what "power source 1" is on that PMIC.
- Day, from Störm's source on the camera and video clock controllers
  (Jagadeesh Kona's series of 6 February 2024; the whole thread read
  from the mailing-list archive Störm uploaded on 6 December, 23
  messages; the comment Störm pointed at, 3262398, read through Störm's
  browser as well). The comment says every clock source in the camera
  controller is parked on the crystal when switched off, by the
  hardware's design recommendation. The first version gave each
  controller one power domain (MMCX); 7.3.7 gives each two, MMCX and
  MXC (`sm8650.dtsi`, read), which is where the later series in the
  same archive ended. Nothing in it bears on the silent chip. One later
  message there (Vladimir Zapolskiy, 9 April 2026) notes that camera
  sensors take their clock from this controller without being under
  its power domain, which matters once a sensor driver is tried.
- Day: cameras are possible on this chip in mainline. The cerro project
  records its main camera working (raw frames, software processing,
  focus) and says its pins, supplies and sequences carry over to no
  other board (`docs/STATUS.md`, read). The FOSDEM slides (page 29) say
  the same of the platform: raw capture only, no hardware image
  processing. So the camera question on this phone is the board (the
  silent chip, the supplies, Sony's sensors), not the chip.
- Day, 13:57: Störm sent the data sheet and Renesas's product page.
  The file is the same one read whole in the night (byte for byte:
  revision 3.11, 10 May 2022, 25 pages). Its pictures were looked at
  today (page 4, the block diagram; page 23, the ball map). The block
  diagram adds one fact the text does not carry: VDD feeds the two
  analogue outputs (LDO1 and LDO2) as well as the logic, and those two
  have no input pin of their own. So VDD has to be a rail of 2.8 V or
  more that can carry the cameras' analogue current, which on a phone
  means the battery rail or a boost rail. Sony's tree names no supply
  for it: the node has only the select line (a PMIC pin of PM8550VS)
  and input 7's supply, whose enable pin Sony's own comment calls the
  external boost converter's enable (`pineapple-asahi-common.dtsi`,
  GPIO 8 of PM8550VE). That converter has been tried on, with no
  answer.
- From the same data sheet, for the fuller rundown: the select line
  should be low before VDD comes up; the chip stays locked out below an
  under-voltage threshold set at the factory (2.2 to 2.7 V); and the
  thresholds of the bus pins follow a level of 1.2 V or 1.8 V for which
  the chip has no pin. How that level is chosen is in a section the
  data sheet points to and does not contain, like its register and
  settings chapters.
- Renesas's product page (downloaded; its static text read whole) adds
  that the chip has a user-defined supply controller with its own logic
  and six user-defined pins, set by factory programming. So how Sony's
  unit behaves is partly fixed by Sony's programming of it, which no
  public document shows. The page's list of documents loads by script
  and was not read; the one document it links in its static text is
  this data sheet.

- Day (14:58), the cameras themselves, a first look only. Sony's tree
  matches its four camera modules by an ID value read from each sensor:
  0x0888 (back 0, module SEM52BC0), 0x0650 (back 1, LGI12BC1), 0x0663
  (front 0, SUN12BS0) and 0x0563 (back 2, SEM12BC9)
  (`pineapple-camera-sensor-asahi-common.dtsi`, the `match_id` lines).
  By Sony's part numbering these would be IMX888, IMX650, IMX663 and
  IMX563; that is an inference from the numbers. Our 7.3.7 tree has 17
  IMX sensor drivers and none for these four (`drivers/media/i2c`,
  listed). So each camera needs a sensor driver written, after the
  power chip answers. (Corrected 16:23: none of this was new. The
  status log of 21 November already names the four sensors and records
  that no Linux driver exists for them.)
- Day (14:58), how cerro did it (its `patches/camera-identify-c1` and
  `camera-imx800-c1` notes, read whole): its phone has no camera power
  chip; the main camera's supplies are PMIC outputs and one pin, so its
  result says nothing about ours. Its sensor's register tables were
  exported from that phone's own vendor camera files by a script, with
  no vendor file published. Whether Sony's files hold such tables in a
  readable form is not looked at. (Wrong, corrected 16:23: our status
  log of 21 November records the tables found in Sony's camera
  library, 109 of them, with `scripts/pdx245-camtables.py`.) On our
  phone output 7 of the power
  chip is every camera's I/O supply, so no camera can be tried before
  the chip answers.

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

Day: the order above stands for the readings that need no kernel. Two
are added before the modem stop is repeated (step 5): reading from the
journals what the other processors were doing at each earlier reset
(35i, Day 3), and noting that the saved console log is to be searched
for a memory-protection fault line as well as for the stop's own lines.
Which drafts K16 then carries follows Störm's decision on section 8.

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
| 0086 | data path: the LAN receive endpoint and the bus limits (Sony's values) | modem stop |
| 0087 | data path: the router cache register at 0x1070 (added 9 December) | modem stop |
| 0088 | data path: switch, off, to send the modem its statistics and SMEM item (added 9 December) | data path |
| 0089 | camera power chip driver: CS low again when the probe fails; IDs and fault log printed (added 9 December) | camera power chip |
| 0090 | device tree: hardware-fence buffer reserved at Sony's place too (added 9 December) | memory |
| 0091 | data path: switch, off, to hold power through a modem stop and start (added 9 December) | modem stop |
| 0092 | device tree: L2G's two allowed modes, no initial mode (added 9 December) | supply-rail reset |
| 0093 | power manager's rails: each printed at start before Linux votes (added 9 December) | supply-rail reset, camera power |
| 0094 | data path: switch, off, to halt the modem's channels 0 to 8 after a stop (added 9 December) | modem stop |

9 December, 02:00 to 03:00: the 14 drafts the Roadmap's K16 image list
asks for are set out as one set in `patches/k16-drafts/k16-image/`
(checked: they apply with the kernel package's own `patch -F0` and give
the branch's tree; device tree 146,990 bytes, SHA-256 634575a0...5a9a).
The run instructions are `docs/k16-run.md`; the review of K15a's tests
is `docs/k15a-tests-review.md`. Signed-off-by is removed from every
draft (Störm, 3274 b), and 0085 credits Doctor Logix.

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

Rewritten twice on 8 December: in the day, and again after Störm's
answers of 13:10. Each change is named by what it does; the patch number
follows only as a reference.

Störm's answers (13:10):

- The levels: Störm's own ranking (section 8).
- Test images of the same kernel are allowed as sub-images (a, b and so
  on).
- The writable copy of the modem's files on the card may go to a
  rundown.
- The Assisted-by name in use is right.

Proposed K16: one image for Störm's three high items.

For the modem stop:

1. The PMIC's own power-on log, made readable from Linux. Device tree
   only: two memory blocks of the clock-and-reset PMIC are described as
   read-only cells, and our script decodes them. It names what set off
   any reset: the processor or the secure world asking for it, a PMIC's
   watchdog, or a fault on a named PMIC. (Draft 0075.)
2. One log line for each step of the modem's stop, with each secure
   call's result, so the saved console log names the last step reached.
   (Draft 0083, first half.)
3. The modem's data memory handed back at every stop and handed over
   again at every start, as Sony's kernel does. Behind a switch, off by
   default. (Draft 0083, second half.)
4. The modem's data channels halted in the data-path hardware after a
   stop, as Sony's driver does. Behind a switch, off by default. New;
   not yet written.

For the supply-rail reset (the L2G item: L2G is the panel's 1.7 V
supply, and Linux's first request for it reset the phone):

5. Nothing new in the kernel beyond item 1. The by-hand test device for
   L2G is already in K15a. The test is the by-hand request repeated
   once, with the PMIC's log read afterwards. It resets the phone once,
   on demand, and cannot loop.

For camera power:

6. A test switch in the PMIC pin driver that lets the real level of an
   output pin be read back. Off by default. It shows whether the camera
   power chip's select line really goes high. (Draft 0076.)
7. A by-hand switch for the 1.8 V rail L1B, built like the L2G test
   device. It is itself a first request for a rail, so it is used only
   after item 1 is in place. (Draft 0077.)

For the image itself:

8. A release name of its own, 7.3.7-sm8650-k16, so its modules sit in
   their own folder and K15a's stay untouched. (Draft 0084.)

Settled at 13:37:

9. The change in the sound processor's message layer that the
   voice-call sound modules need (draft 0085) moves to K17 (Störm).
10. Tests are run one thing at a time (Störm's question). The answer
    proposed: K16 is one image that carries the tools and the switches,
    all off. Each test is then its own step on that image, with one
    switch set or one request made, and its own go. A change that
    cannot be switched while the phone runs (a device-tree value, a new
    default) gets a sub-image of its own with that one change: K16a,
    K16b and so on.
11. The storage link's core supply (L1D) at Sony's 0.912 V in place of
    0.88 V (draft 0074) is such a change. Proposed: not in K16 itself;
    a sub-image by itself after the three blockers' tests, if the
    storage reading shows gear 5, and in any case before any write to
    the internal storage.

The whole of Batch IV 35 to 37 as proposed after these answers is in
section 11.

Alongside K16, with no kernel change:

- A rundown: a writable copy of the modem's files on the card, never
  the partitions (agreed to go to a rundown).
- The modem stop repeated once with the crash store read; Sony's
  last-logs region read; and, from the journals, what the other
  processors were doing at each earlier reset.
- A rundown: Arch on the internal storage, encrypted, with the ways
  back (section 8).

Proposed K17: the other kernel items.

- The storage link's core supply at Sony's voltage (draft 0074), if it
  has not already gone in as a sub-image of K16.
- The NFC chip's enable line kept high from the start by a device
  property, for the eSIM (drafts 0078, the driver, and 0079, the device
  tree).
- Microphone: the settled high-pass corner made adjustable, for the
  hiss tests (draft 0080).
- Start-up prints: the touch driver's three lines lowered (draft 0081);
  the display host's error line given its raw status words (draft
  0082).
- The message-layer change for voice-call sound (draft 0085).
- The clock right at start: a package that keeps the offset in a file.
  No kernel change.
- Sleep (mid, in Störm's ranking): two readings first, the screen-off
  drain and what wakes the phone; any kernel piece follows from them.
- The Roadmap's own K17 lines.
- Sub-images: the dark-start test and the card-speed test (K17a, K17b),
  since Störm places the dark start among what zey can live with.

The night's nine decisions, and where each stands:

1. Which drafts K16 takes: replaced by the proposals above.
2. 35d and 35e, one extra image or two: answered; sub-images.
3. 35e, the image keeps Sony's card limit: stands, for whichever image
   carries it.
4. 35f, the eSIM test first on K15a: stands; it needs no kernel.
5. 35g, no change to the touch supplies: stands.
6. 35h, the kernel with the message-layer change and without the voice
   session, the sound modules later (then the build folder is kept):
   stands, for whichever image carries it.
7. 35j, the plasma-nm draft: stands; a package matter.
8. 35n, PowerDevil's DDC probing off: on the mop-up list.
9. The pre-build readings of section 3: stand.

## 6. To fetch or to ask

Read in the day and no longer open: the two patchwork comments Störm
pointed at (3045523 and 3262398), through Störm's browser, and the
camera and video clock thread, from Störm's uploaded archive; OpenABL's
README, whole; issue 4 of LuCiLuna/oneplus9pro-arch (section 9).

Still open:

- The board's drawing or service manual for the Xperia 1 VI, if Störm has
  or can find one: it would say what feeds the camera power chip's VDD and
  the two PMIC pads' "power source 1" (35k), and what L4B, L14B, S4C and
  S5C feed.
- Whether Störm knows of the modem ever being stopped under Android on
  this phone without a restart (for 35i, point 2 of the comparison).
- Whether to ask the phonewave and linux-perpetua people what their IPA
  changes cured on the RedMagic 11 Pro, and whether a modem stop works
  there now; and the cerro project about its resets (35i). linux-
  perpetua's full history would also name the authors of the change
  behind 0085, who are to be credited before it goes further.
- For the fuller rundown of the high-level items: the kernel mailing-
  list archive on stopping the modem on SM8550 and SM8650 and on sleep
  on SM8650 (it refuses plain downloads; Störm's browser reads it); the
  linux-msm status page; the remaining cerro notes (its kernel patch,
  its five ModemManager patches).
- The two search-result pages on the 2022 polling series were not read
  whole; nothing rests on them (the thread itself was read whole on 5
  December).
- Asked of Störm, 8 December, 15:10: the list of documents on the
  Documentation tab of Renesas's SLG51000 page (it loads by script and
  was not read), and any document there besides the data sheet. The
  data sheet's register and settings chapters are missing, and the
  page says the chip's behaviour is partly user-defined. Received at
  15:45 (eight documents and the data sheet again) and read:
  `docs/blockers-rundown.md`, section 3.2.


### Sweep of the parked fetches, 9 December 00:43 (Roadmap 35 n)

Every "to fetch", "to copy" and "not read" item in the Upstream and
Tasks docs and in the rundowns (blockers, modem files, internal
storage, K16, telephony), with where each stands.

Done tonight:

- The kernel's rules on tool-assisted patches
  (`Documentation/process/coding-assistants.rst` and
  `generated-content.rst`, mainline master of 8 December 2026, both
  read whole). An AI agent must not add Signed-off-by; the changelog
  says which tools were used and for what; a bug fix carries a Fixes
  tag, passes checkpatch and says what could not be tested. Applied to
  0087 to 0090 (Fixes tag on 0087, checkpatch clean, "not yet tested"
  in each). Their Signed-off-by lines are Störm's to decide.
- linux-perpetua's authors, from a deeper fetch of its history:
  0085 is Doctor Logix's e8758b2600fe (10 November 2026); 0088's three
  fields are Doctor Logix's 92217a804977, 337d669e965d and
  874b3d18e4d7 (19 October); the LAN endpoint and bus limits of 0086
  are Doctor Logix's fa7d19c97813 and 829eb59dc815 (19 October); the
  restart power hold, the channel halt and the marker word are
  Reixo's 04ceb136a9ae, 7e54e1068561 and a024142b90c3 (26 October).
  None carries Signed-off-by.
- The linux-msm status page (read whole): SM8650 rows give versions
  only (remoteproc 6.8, IPA 6.8, camera 6.19, watchdog WIP); nothing on
  stopping the modem.
- Already done before tonight, and closed here: Koskovich's thread
  (read 8 December through Störm's browser); KDE's location pages
  (Störm's copies, 4 December); Sony's unlock page (Störm's text,
  8 December); the unl0kr package (cloned instead); the plasma-nm
  recipe (Störm's copy, 3 December); the Renesas documents.

Still open, and who can close it:

- The kernel mailing-list threads on stopping the modem on SM8550 and
  SM8650, on the data path's channel stop timing out, and on sleep on
  SM8650. ratatoskr.run, an archive of the same lists, came up in
  tonight's search results (lore refuses plain downloads); whether its
  pages can be read is not yet tried. To try before asking for Störm's
  browser.
- cerro's kernel patch and its five ModemManager patches (local copy;
  for the blockers and the telephony stage).
- The `oem` partition's folder list (names only), from the firmware
  package on Störm's laptop.
- A board drawing or service manual; whether Störm knows of the modem
  being stopped under Android without a restart.
- Whether to ask the linux-perpetua, phonewave and cerro people about
  their modem stops (Störm's decision).
- KDE's work item 187 (draft LLM guidelines), for Störm to copy.
- Telephony stage, parked until then: Wi-Fi calling's tunnel (a search
  of Sony's kernel), PipeWire's hands-free setting
  (`bluez5.hfphsp-backend-native-modem`), OpenIMSD and libqmi's IMS
  messages, Plasma's alert sound on a silent phone, linux-perpetua's
  voice session authors.
- Batch VII: the third-party lock screen pull request.
- Not needed, by their titles: the GreenPAK forum thread, the two
  search pages on the 2022 polling series, and the pasted summary's
  Pixel, phosh and Debian links.

Closed 9 December 2026 through Störm's Chrome (read whole):

- The mailing-list threads on stopping the modem: read overnight (the
  dtb_firmware thread, Luca Weiss's IPA v5.2 series, NeoSymbian pull
  request 38, retroforge issue 46); findings in
  `docs/k15a-tests-review.md`, 3 and 4.
- Sleep on SM8650: the LPASS LPI pin controller patch of 12 November
  (v1, sm8650 driver only) and its v2 of 18 November (two patches: the
  power callbacks moved into the common driver, then system-sleep
  callbacks added, pm_runtime_force_suspend and _resume). The problem it
  fixes: with a SoundWire consumer active when suspend starts, the pin
  controller keeps its LPASS clock votes through the whole suspend; on
  the Glymur reference board that kept CX and DDR from collapsing in
  s2idle. Applied by Bartosz Golaszewski on 23 November for v7.5
  (brgl tree, d4a6257af491 and 55d571be69fa); tested only on Glymur's
  board, which uses the sm8650 driver. Our 7.3.7 has the old,
  runtime-only callbacks in pinctrl-sm8650-lpass-lpi.c (built in). For
  the sleep work, not K16: a one-line backport candidate (the
  SYSTEM_SLEEP_PM_OPS line in the sm8650 driver, or both v2 patches).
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

## 8. Possible blockers, by level (for Störm's Roadmap decision)

"High level" here means: it may have no fix on this phone, and other
things hang on it. "Lower level" means: it may stop one function, or
there is a known way round. "Work" means: the route is known and only
the doing is left. The phone-side ones are in
`docs/telephony-rundown.md`, section 6; the two lists are meant to
be read together.

High level, kernel side:

1. The modem cannot be stopped or restarted without resetting the phone,
   and the modem's settings do not last over a restart of the phone
   (35i). Hanging on it: another operator's SIM or eSIM where it needs
   another operator profile; any modem setting that takes effect only
   after a modem restart; recovery from a modem crash without a restart
   of the phone. It may have no fix inside the secure world. A way
   round that needs no kernel exists on paper (settings that last).
   Evidence tools: the crash store, 0083's step lines, 0075.
2. Linux's first request for some supply rails resets the phone (seen on
   L2G; unexplained). Hanging on it: describing the panel's and the
   touch controller's supplies (35g); switching the panel's supplies off
   in sleep; every rail Linux has not asked for yet, the camera's among
   them (0077 is such a first request). Evidence tool: 0075.
3. Sleep. Three things are known. The FOSDEM slides (page 42) say
   mainline supports the chip well and devices less so, and list
   reliable low-power sleep among what is lacking at the start of 2026;
   where 7.3.7 stands is not read. On 6 December
   the phone went to sleep five times at 5 % battery and woke two to
   three seconds later each time, with nothing showing what woke it
   (status log). And the cerro project records, on this chip, the IPA's
   stop timing out on sleep with a fatal error in the modem, and USB
   not coming back after sleep. Hanging on it: battery life with the
   screen off, and a call arriving while asleep. No reading of ours yet
   says what the phone draws with the screen off; that reading is the
   first step, and it needs no kernel.
4. Cameras, for the camera function only; nothing else hangs on them.
   The power chip is silent (35k), there is no board drawing, each of
   Sony's sensors and lenses needs a driver or settings (not surveyed),
   and the chip's image processing is not used in mainline, so pictures
   are processed in software. The chip itself is not the obstacle
   (cerro's main camera works).

Is there any chance of cameras (Störm, 14:58: "if there's no chance of
cameras, voice calls, or changing sim/provider, then I need to know
now")? Voice calls and a change of SIM or provider are in the telephony
rundown, section 6. For cameras, from what has been read:

- Nothing read says "no chance". The chip takes pictures on mainline
  with processing in software (cerro's main camera), and Sony's open
  kernel drives this very power chip, so what it needs is in Sony's
  tree unless the firmware or the chip's own factory programming does
  part of it.
- Three gates stand in a row, and the cameras are the least certain of
  the three functions Störm named. First, the power chip, which does
  not answer; nothing has been found yet that explains it, and K16's
  two camera tests (the pins' real levels; the 1.8 V rail) are the next
  evidence. If both leave it silent, what feeds the chip's own supply
  is the open question, and without a board drawing it may stay open.
  Second, four sensor drivers that do not exist in mainline (35k).
  Third, tuning.
- A "no" cannot be given before the first gate is tried, and a "yes"
  cannot be given before a sensor answers with its ID.

Lower level, kernel side:

5. No slot to fall back to if slot a fails to start, and the way back
   to Android is untested (the Roadmap's standing lines). A risk at
   every flash, not a blocker to any function. It is also the reason
   not to touch the boot chain (section 9, OpenABL).
6. The USB link to the laptop drops, sometimes needing a restart of the
   phone (usually at low battery), and the phone has restarted by
   itself (S54; the Roadmap's wording). K17 by Störm's decision. 0075 in K16 would name
   the cause of any self-restart as a side gain.
7. Display memory faults at start: cosmetic as far as seen (35b, 7).

Work, kernel side: L1D at Sony's voltage (0074); the NFC chip's enable
line for the eSIM (0078, 0079); the microphone corner (0080); the
start-up prints (0081, 0082); the clock at start (a package, 35b); the
flight-mode patch (35j); the crash test, dark start and card speed
(35c to 35e); the video encoder (FFmpeg's fault, mop-up).

Störm's own ranking (8 December, 13:10), which decides:

- High: the modem stop; the supply-rail reset (the L2G item); camera
  power.
- Mid: sleep.
- Hard work, kernel side: camera recognition and tuning; the NFC
  sensor; microphone quality; the clock offset.
- Blockers Störm can live with if required: the SSH link (restart until
  it works); no fallback slot (Android is not used); the microphone
  click; the dark start.
- Next focus: the modem stop; the supply-rail reset; camera power; and
  Arch on the internal storage, encrypted, with how to recover if that
  goes wrong.

Arch on the internal storage: what is on record before its rundown is
written.

- It is on the Roadmap as a rundown and then a move, "if feasible", and
  has been on hold since 14 November behind the storage rules: no
  deliberate writes to the internal storage from Linux, and no
  formatting, purging, provisioning or trimming tools on it.
- Why the rules exist: mainline's device trees still carry the warning
  not to touch the internal storage on Sony's flagships of 2018 to 2021
  (four files in 7.3.7, read again today), and the device trees of the
  2022 and 2023 flagships in 7.3.7 do not switch it on at all. On this
  phone it has been started and read at every start since 13 November
  without harm, and the slot mark is written to it after each new
  image. Larger writes from Linux have not been tried.
- What the rundown has to settle: evidence that writing is safe on this
  generation, before the first write; where the system goes and what
  becomes of Android's data partition; how the encrypted system is
  unlocked at start; how the start-up files choose between the card and
  the internal system; the ways back (a rescue boot image by fastboot
  with the card as the rescue system; Sony's flash mode, whose restore
  commands are untested); and what a Sony firmware update costs
  afterwards, since the one route known to work reinstalls Android and
  with it the data partition.
- One limit to state now: an unlocked bootloader starts any boot image.
  Encryption protects a phone that is lost while switched off. It does
  not protect against someone who changes the boot image and hands the
  phone back.

Sony's and Qualcomm's own parts on a Linux-only phone (Störm's follow-on
question, whether they need security updates like a PC's firmware):

- What stays theirs: the start-up chain and the secure world, in
  partitions; and the firmware for the modem, the signal processors,
  Wi-Fi, Bluetooth, graphics and video, which Linux loads from files or
  from the modem partition. Fixes for these come only in Sony's
  releases. The parts reachable over the air (modem, Wi-Fi, Bluetooth)
  matter most.
- The phone's release on record is 69.2.A.4.110 (downloaded 13
  November). Whether Sony has issued a later one is to check.
- Sony's promise at launch, as reported by GSMArena (read whole): three
  Android versions and four years of security patches. A community
  listing (endoflife.date, read) gives 1 April 2028 as the end. Sony's
  own page is not read.
- The Roadmap's route for taking a release is the firmware round trip
  (Android reinstalled with newflasher, then Linux again); a
  firmware-only flash is possible in principle and untested. A full
  flash writes the active slot's start-up chain too, and no usable slot
  stands behind it.

## 9. Störm's sources of 8 December for this rundown, and what each gave

| Source | Read how | Gave |
| --- | --- | --- |
| Neil Armstrong, "Snapdragon 8 Gen 3 mainline" slides, FOSDEM, 31 January 2026 (44 pages) | the text of every page; pages 16 and 24 viewed as pictures; the other pictures not viewed | storage at gear 5 (35a); the power manager and votes (35g); the secure loader and memory protections (35i); graphics speed set by feature and product code, with only the common speeds supported (our 903 MHz question); raw-only cameras (35k); the bootloader can be replaced, shown on a handheld; lacking: reliable low-power sleep, some sound features, advanced panel and camera work. Nothing on the modem stop or the camera power chip |
| Patchwork, camera and video clock controllers for SM8650, comment 3262398 | Störm's browser; the whole thread also from Störm's uploaded archive | 35k |
| Patchwork, "rtc: pm8xxx: add support for uefi offset", comment 3045523, with a pasted summary on the PMIC clock offset | Störm's browser, whole with its four comments | 35b, item 10 |
| OpenHandheldCollective/OpenABL (17df098) | cloned; README whole | see below |
| Patchew, Neil Armstrong's first SM8650 device tree, version 4 | downloaded, whole | one review reply, on layout and one interrupt flag; nothing on the clock or the modem |
| Pasted summary on why stopping the modem resets an SM8650 phone | read | no source named; no evidence added (35i) |
| LuCiLuna/oneplus9pro-arch, issue 4 (asked for earlier) | Störm's browser, whole | on an SM8350 phone, starting the video encoder resets the chip at once with nothing in the crash store; its reporter puts it down to the driver having no data for that chip. Our chip has its own data in the driver, and our encoder failure is a crash in FFmpeg, not a reset. A note for the mop-up item, no more |

OpenABL: advised against on this phone; useful as a reference only.

- What it is: Qualcomm's own second-stage bootloader with a menu and
  standard Linux boot added, flashed over the phone's own in both slots.
  It lists SM8650.
- Its images are signed by qtestsign with test keys. qtestsign's README
  (msm8916-mainline/qtestsign, read whole) says it is only for devices
  without firmware secure boot, and that most production devices have
  that permanently on and "will fail to boot when flashing modified
  firmware".
- OpenABL's README says the stage before it does not fall back to the
  other slot, and that a bad image is restored through the chip's
  emergency download mode with the device's own flat build. We have no
  such route for this phone, slot b is flagged unbootable, and the way
  back to Android is untested.
- Whether firmware secure boot is on in this phone is not read from the
  phone; for a retail phone it is to be assumed on. (Wrong, corrected
  8 December, 17:18: it is on record. The Central Guide, section I,
  item 37, has `secure: yes` from the phone on 9 November, and section
  H, item 25, has "Secure Boot on" from the trim-area boot log. So a
  bootloader signed with test keys would be refused on this phone.)
- It would be a write to the boot chain on internal storage, which our
  rules forbid. The cerro project, on this chip, keeps its stock boot
  chain for the same reason (`docs/GOTCHAS.md`).
- Of use as reading: how it boots from a card, and its kernel patch for
  firmware variables (35b).

## 10. Lines of the night's draft corrected in the day

1. 35i: "No SM8650 phone is among their devices" and "no report of this
   reset". True of phonewave and of the two searches; but the cerro
   project, an SM8650 phone with notes on whole-phone resets, was in
   our own status log and was left out. Added as Day 3.
2. 35i: "The one difference in the sequence is the memory hand-back."
   There are two; the second is the data path's channel halt. Added as
   Day 1.
3. The day's own proposal to split the drafts between K16 and K16A is
   withdrawn (section 1).
4. 35b, item 10: the clock offset was left "to decide with the 7.4
   work" with one route named. Two more are now read (the firmware
   variable, which is out of reach here, and a file kept by a service),
   and the second is proposed.
5. Section 11 (13:57): "Port linux-perpetua's sound modules". The
   telephony platform is not decided (Störm, 14:58). Reworded.
6. Section 11 (13:57): "SIM switch tile". No switch of the SIM in use
   is wanted; a data SIM switch is (Störm, 14:58). Reworded.
7. The reply of 13:57 asked Störm what Renesas's documentation tab
   lists, in place of asking Störm to fetch it. The rule is to ask for
   the fetch; asked at 14:58's reply (section 6).
8. 35k (14:58): the four sensors and the lack of drivers were given as
   new, and Sony's register tables as "not looked at". Both were in
   our status log since 21 November, with the tables found. A search
   of our own records was not made. Corrected at 16:23.

## 11. Draft Roadmap lists (8 December, 13:57)

Störm asked for a draft Roadmap list to replace Batch IV items 35 to
37, as short job headers with summaries under them, and for suggested
changes to telephony (38 to 49). An earlier, longer version of this
section (13:37) was not in the form of a roadmap and is replaced; it is
in this file's history. The Roadmap is Störm's to change.

K16 IMAGE. Key elements: modem stop; supply-rail reset (L2G); camera
power chip; PMIC power-on log.

1. Blockers rundown (modem stop, supply-rail reset, camera power:
   fuller, with sources; before the build)
2. Modem files rundown (a writable copy on the card, never the
   partitions)
3. Storage link speed reading (on K15a; decides when L1D goes in)
4. Last-logs region reading (on K15a)
5. Reset timeline from the journals (what else was starting at each
   reset)
6. Crash test (on K15a; does a panic's log survive)
7. Modem stop repeat (on K15a; crash store read after; one reset)
8. PMIC power-on log (readable from Linux; names what set off a reset)
9. Modem stop step lines (one log line per step)
10. Modem memory hand-back switch (as Sony; off by default)
11. Modem data-channel halt switch (as Sony; off by default; to write)
12. Camera pin read-back switch (the select line's real level)
13. Camera 1.8 V rail hand switch (L1B; a first rail request)
14. Release name (7.3.7-sm8650-k16)
15. Build and flash K16

K16 TESTS & RESULTS. One at a time.

1. Post-flash checks (slot mark, units, Wi-Fi start-up and scan times,
   standing checks)
2. PMIC log reference (ordinary start and restart)
3. L2G hand test (PMIC log and crash store read after)
4. Modem stop test (step lines)
5. Modem stop test, hand-back on
6. Modem stop test, channel halt on
7. Camera pins read back
8. Camera chip test, 1.8 V rail on
9. Fix sub-images (K16a, K16b and so on; one change each)
10. L1D at 0.912 V as a sub-image (after the blocker tests; storage
    link speed read again)

MOP-UP AFTER K16

1. FFmpeg Iris video bug
2. Keyboard height in plasma-keyboard
3. PowerDevil's DDC setting
4. Flight mode patch (plasma-nm draft: build, test, report to KDE)
5. Crash dump reviews (plasmashell, FFmpeg, one Flatpak app)
6. tpm2-tss .pacnew files
7. VPN client autostart
8. Unrecorded phone changes
9. After-upgrade script wording
10. SSH key types on the phone
11. Login manager file header

To add to K17: dark-start test (K17a); card speed test (K17b); eSIM:
NFC chip's enable line; voice-call sound change; mic quality: filter
corner; start-up prints; clock at start (a package); touch and panel
supplies (after the L2G result); sleep readings; mic start click
(optional; no kernel change).

TELEPHONY (38 to 49), suggested changes only:

- Call audio: add "voice profile settings for this phone (microphone
  port)"; add "kernel change for voice-call sound (in K17)"; reword
  "Port and write the sound patches" to "Port and write the sound
  modules" (reworded at 14:58: which series is not decided); mark the
  research line done.
- IMS, VoLTE: replace its note with "shown on this chip by cerro with
  no modem restart; waits on the modem stop only if another operator
  profile is needed"; package choice gains "81voltd with a settings
  helper (as cerro)"; add "check libqmi for the IMS settings messages".
- Call tuning, emergency calls: add "test 999 call through a provider
  (note to Andrews & Arnold)".
- Call recording: add "Bluetooth recording (can live without)"; add
  "network-side recording on the Andrews & Arnold line (decide)".
- Wi-Fi calling: add first "does the modem build the tunnel itself".
- Bluetooth calls: add "call control from the headset"; add "call sound
  to the headset (new kernel work)".
- SIM changes: add "operator profile change (waits on the modem stop or
  on modem settings that last)".
- eSIM function: add "NFC chip's enable line (K17)"; add "lpac,
  read-only first"; add "confirm a profile switch is a card refresh".
- Dual SIM: rename "Dual SIM standby (as under Android)"; add "second
  line registered (own service)"; "texts on both lines"; "data moved to
  the calling line during a call"; "calls passed on from the other line
  (divert; ask both operators)"; "data SIM switch tile" (reworded at
  14:58: not a switch of the SIM in use); "outgoing SIM chosen at the
  time of each message or call (Spacebar, Plasma Dialer)".
- Emergency alerts: add "ModemManager: size the backport or wait";
  "package cellbroadcastd"; "UK channels (4370 to 4378; tests 4380 to
  4382)"; "UK entry for the provider database"; "alert display and
  sound in Plasma"; "report cellbroadcastd's 4396 slip".

Störm's Roadmap review (read at revision 16138, 8 December, 15:00)
replaces the lists above where they differ. What it holds, in brief:
Batch IV, 35 K16 IMAGE (the 13:57 list, with "Kernel change for voice
call sound (and GPR change for call audio 0085)" added as item 14 and
as a key element), 36 K16 TESTS & RESULTS (with "Voice call test" added
as item 9), 37 K16A SUBIMAGE (L1D at 0.912 V; clock at start, a
package; eSIM, NFC chip enable line; results and testing), 38 K16B
SUBIMAGE (touch supply regulators; touch and panel supplies; results
and testing), 39 MOP-UP AFTER K16 (13 lines); telephony 40 to 50; and
in Batch V, K17 IMAGE 5 to 10. Points raised with Störm in the reply of
15:10 are in the status log.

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

Added in the day (8 December 2026):

- Sony, kernel 69.2.A.2.59: `kernel-modules/qcom/opensource/dataipa/
  drivers/platform/msm/ipa/ipa_v3/ipa.c` (the three clean-up functions)
  and `rmnet_ipa.c` (where they are called). Sony's device tree:
  `pineapple-ipa.dtsi`.
- Linux 7.3.7: `arch/arm64/boot/dts/qcom/sm8650.dtsi` (the IPA node, the
  shared memory block, the camera and video clock controllers),
  `drivers/firmware/qcom/qcom_scm.c` (the list of machines for firmware
  variables), `sound/soc/qcom/qdsp6/q6apm.c` and `q6prm.c` (callbacks).
- ModemManager 1.24.2: `src/mm-shared-qmi.c`, `src/mm-broadband-modem-
  qmi.c` (operating modes used for reset, power off and low power).
- ycrrongos/SM8650-mainline_linux-cerro 27e6ed7 (GPL-2.0): `README.md`,
  `docs/STATUS.md`, `docs/GOTCHAS.md`, `docs/PORTING.md`, and the notes
  of `patches/stability-ipa-imem-c1`, `stability-adsp-serialize-c1`,
  `cellular-ipa-gsi-stop-c1`, `cellular-memshare`, `cellular-modempr-c1`
  and `usb-qmp-resume-c1`, each read whole. By its own README an
  AI-assisted project.
- denialwm/linux-perpetua f1a9549: `drivers/net/ipa/` (the channel halt
  and its per-chip setting), read again. denialwm/phonewave 28ad2fd:
  `services/clock/rtc-offset/README.md`.
- Neil Armstrong (Linaro), "Snapdragon 8 Gen 3 mainline: from day-1
  patches to product reality", FOSDEM 2026, slides (Störm's source):
  https://archive.fosdem.org/2026/events/attachments/SXNNMZ-snapdragon_8_gen_3_mainline_from_day-1_patches_to_product_reality/slides/267187/fosdem_20_bqxykvk.pdf
- Kernel mailing lists: "[PATCH 0/5] Add support for videocc and camcc
  on SM8650" (Jagadeesh Kona, 6 February 2024) and its replies, from
  Störm's uploaded archive and
  https://patchwork.ozlabs.org/project/devicetree-bindings/cover/20240206113145.31096-1-quic_jkona@quicinc.com/
  ; "[19/24] rtc: pm8xxx: add support for uefi offset" (Johan Hovold, 26
  January 2023) and its comments,
  https://patchwork.ozlabs.org/project/rtc-linux/patch/20230126142057.25715-20-johan+linaro@kernel.org/
  (both through Störm's browser).
- Patchew, "arm64: dts: qcom: add initial SM8650 dtsi", version 4 (Neil
  Armstrong, 24 November 2023), with Stephan Gerhold's reply.
- OpenHandheldCollective/OpenABL 17df098: `README.md`, `Scripts/`,
  `Linux/` (the kernel patch). msm8916-mainline/qtestsign 0eef3b5:
  `README.md`.
- LuCiLuna/oneplus9pro-arch, issue 4 (through Störm's browser).
- This repository's status log, 1, 2 and 6 December 2026 (rmtfs,
  operator profiles, cerro, sleep at 5 %).
- Renesas, SLG51000 product page (Störm's source; static text read
  whole, 8 December 2026):
  https://www.renesas.com/en/products/slg51000?tab=documentation
  ; the data sheet's pictures on pages 4 and 23 viewed the same day.
- Sony's device tree: `pineapple-camera-sensor-asahi-common.dtsi` (the
  camera power chip's node and its two supplies) and
  `pineapple-asahi-common.dtsi` (the PM8550VE pins), read again.
