# Internal storage: rundown (Roadmap, Batch IV 36, item b), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026. Nothing here has been built for the phone, installed or
run on it. It proposes no write to the internal storage now; it is for
later implementation, and for the go or no-go review after K16's tests.

Störm's scope (8 December, 17:07): the full rundown, with encryption,
firmware updates with and without Android, getting Linux onto the
internal storage, and how to recover if that goes wrong. Why now
(15:45): all of these have to work for the phone to be a daily driver
for Störm and usable by others.

Most of what follows was already in our own records (the Central Guide,
sections I, M, Z and AK; the Overview's stages L and M) and is brought
together here. "Read" means read whole. What could not be reached is in
section 9.

## In plain words (Störm's own summary of 17:43, checked point by point)

1. The phone's internal storage is one chip with many partitions. Yes.
2. Fastboot and Sony's flash mode are there whatever is installed,
   Android or not. Yes, with one correction: they are part of Sony's
   bootloader, not of the "recovery" partition. Sony's recovery needs
   Android's own start-up image and does not start with ours in place.
3. Firmware can be updated without Android: yes, on paper. The tool
   (newflasher, on the laptop) writes Sony's packages through flash
   mode. A firmware-only run is untested here.
4. With Android not kept, Linux needs no new partition. It takes
   Android's data partition as it stands, by name; the partition table
   is not changed and no boot-chain, firmware or secure partition is
   touched. A new partition is needed only if Android is kept as well.
5. If Linux inside goes wrong, fastboot is still there. What is
   flashed is a start-up image, not a card: a rescue image that starts
   the system on an SD card. From that card the inside system is
   repaired or restored. This is today's stop rule, unchanged.
6. Störm's wish (17:43): the whole Linux system encrypted. That means
   a passphrase at start. The boot chain, the firmware partitions and
   the start-up image itself cannot be encrypted, since the bootloader
   has to read them.

## 0. Summary

| Question | Answer as it stands | What decides it |
| --- | --- | --- |
| Can Linux write to this phone's internal storage safely? | Very likely. Starting and reading are shown since 13 November; Linux has made small writes to the partition tables at each new image; the port's first author lists internal storage as working on this phone; the old Sony fault is tied to a command the kernel never sends. Larger writes from our kernel are untried. | A write, read and compare on a partition nothing uses, after L1D is at Sony's voltage. |
| Encryption | Feasible with standard parts. The open point is typing the passphrase at start: it needs the screen and touch working inside the start-up files. | An encrypted system on a spare card first: no internal write at all. |
| Firmware updates | With Android: the full round trip is the known route and it wipes the data partition. Without Android: a firmware-only flash is possible on paper and untested. | One trial at the next Sony release; not before. |
| Recovery | Good while Sony's bootloader stands: a rescue image by fastboot and a card system. Weak in one place: no second slot, and no route if the bootloader itself is lost. | Nothing in the plan writes the bootloader except a firmware update. |

Judgement: no stopper found. The two things that need real tests before
anyone relies on them are the passphrase screen at start and the
firmware-only update. Neither needs the internal storage to be written
first.

## 1. What is on the internal storage now

From the Central Guide, section I (read whole today).

- One 256 GB chip (SK hynix, UFS 4.0). Android's own data partition
  (`userdata`) is about 218 GiB; Android itself (`super`) 14 GiB; the
  rest is small partitions.
- Why 218 GiB of a "256 GB" chip (Störm's question, 18:23): the maker
  counts in decimal units, so 256 GB is 238.4 GiB. The phone listed
  `userdata` as 234 GB on 14 November, which is the same 218 GiB.
  Android itself (`super`) takes 15 GB (14 GiB), and the rest, about
  7 GB, is the two slots' firmware and start-up partitions (Sony's OEM
  partition 1 GiB a slot, the modem 750 MiB a slot, and many small
  ones) and the chip's two small boot units. A file system on top
  takes a little more. `super`'s 14 GiB could be given to Linux later
  without changing the partition table, as a second, separate volume.
- Two slots, a and b, for the boot chain, the firmware partitions
  (modem, signal processors, Bluetooth) and the start-up images. Slot a
  is the one in use. Slot b is marked unbootable and very probably holds
  an older boot chain. Slots are never switched.
- Slot a's start-up image partition holds our Linux image. Its two
  companion partitions were erased on 13 November. Sony's copies of all
  three are kept on the laptop with checksums. Android's own partitions
  (`super`, `userdata`, `metadata`) have not been written since, so
  Android is asleep, not gone; waking it is documented and untested.
- Never written by the port: the boot chain, the trim area, `persist`,
  the modem's own storage. Backed up on 14 November (107 partitions).
- The phone reports secure boot on (`secure: yes`, 9 November; the
  trim-area boot log says the same). So Sony's bootloader cannot be
  replaced by one signed with test keys. That settles OpenABL for this
  phone: it would be refused.
- The Linux system lives on a microSD card (44 MB/s at Sony's speed
  limit). The internal storage is many times faster, which is the
  reason to move.

## 2. Is writing from Linux safe?

- The history (Central Guide, section M, item 43): on Sony's flagships
  of 2017 to 2021 a mainline kernel could make the storage chip erase
  itself, boot chain included. The cause named by a Sony Open Devices
  contributor is the chip's purge function; the kernel defines that
  request and never sends it by itself (checked in the source on
  14 November). Only a storage management tool could.
- Since then the 2021 phones have had their storage switched on in
  mainline after write tests on a spare phone (applied September 2026).
- On this phone: started and read at every start since 13 November;
  all 107 partitions read on 14 November; and, less noticed, written:
  the slot-marking service rewrites the partition tables' entries at
  the first start after each new image (since 21 November). Those are
  small writes from Linux, and nothing has gone wrong.
- The port's first author lists "internal storage" and "full-disk
  encryption" as working on this phone (Nura wiki page, June 2026, as
  recorded in the Central Guide). Zey did not answer our question
  about it.
- On the chips either side, phonewave runs Linux from the internal
  storage on mainline-based kernels (OnePlus 12R and RedMagic 11 Pro;
  its device notes, read). Those are other makers' storage chips.
- New today: the storage link idles at gear 2 and runs gear 5 under
  load, by the driver's own table (K16 rundown, 35a). Gear 5 is the
  speed Qualcomm's comment ties to Sony's higher voltage on the link's
  supply (L1D). So L1D at Sony's 0.912 V (Roadmap, K16A) comes before
  any real use.
- Rules that stay whatever is decided: no storage management tools
  (nothing that uses the chip's management interface); no purge; no
  slot switching.
- Not settled: discard (trim). It is a different request from purge,
  and Android uses it every day on this chip; our rule has been "no
  trimming tools" as a precaution. Proposal: mount without discard at
  first, and test it deliberately later.

## 3. Where Linux would live: three arrangements

| | A. Linux only | B. Linux beside Android | C. As now |
| --- | --- | --- | --- |
| Linux system | In `userdata` as it is (218 GiB) | In a new partition cut from `userdata` | On the card |
| Android | Gone until a full reinstall | Kept, with a smaller data partition of its own; asleep until its three images are flashed back | Kept asleep |
| Partition table | Untouched | Changed (one partition shrunk, one added) | Untouched |
| Firmware updates | Firmware-only flash, or the round trip (which wipes Linux) | Through Android, if its updater works unlocked; else as A | As B |
| A working phone if Linux breaks | The card as rescue system | Android, after three flashes; or the card | The card it already runs from |
| Risk taken | Large writes to one partition | The same, plus a change to the partition table | None new |

Notes.

- Android's data partition cannot be shared with Linux. It is encrypted
  with keys the secure world holds (general Android design; our storage
  map has `metadata` as its key store), and Android formats a data
  partition it cannot open. So "Android kept" means Android keeps a
  data partition of its own. That is why B changes the partition table.
- B is what phonewave does on the RedMagic 11 Pro: Android keeps
  `userdata`, shrunk, and Linux has a partition of its own at the end
  of the storage (its device note, read). It did the shrinking from a
  rooted Android, switches by slot with a tool of its own, and has the
  maker's emergency loader as a last resort. We have none of those
  three: our Android is not rooted, slot b is not usable, and no
  emergency loader for Sony is known to us. On this phone the switch
  would be three flashes each way on slot a.
- There is no menu between the two. A menu would need a bootloader of
  our own, which secure boot rules out, or a slot per system, which
  needs slot b made good first (section 7).
- The first install need not be written by Linux at all. Sony's
  bootloader can write an image into a partition by fastboot, which is
  how Nura's installer does it (Central Guide). Whether this phone's
  fastboot accepts so large a write is untried.
- For others: A is the arrangement an installer can offer without
  asking anyone to change a partition table.

## 4. Encryption

- The standard design: the Linux system in a LUKS container, opened at
  start with a passphrase. The kernel and start-up files stay outside
  it, in the start-up image partition, as now.
- Typing the passphrase on a phone: unl0kr, an on-screen keyboard for
  the start-up stage, from postmarketOS (buffybox 07e04ac, 30 November
  2026; its notes read). It draws without graphics acceleration and
  takes touch input, and it can act as systemd's password agent. Our
  start-up files are systemd-based, so that is the form to use. Arch's
  user repository has a package (version 3.3.0, for our processor type
  too), but its hook is for the other kind of start-up files; ours
  would need the agent built in. Work, not research.
- What it needs from us: the display and the touch controller working
  inside the start-up files. Today both start later. Their drivers and
  firmware would have to go into the start-up files, and the screen has
  to light there. The dark-start fault (the screen sometimes staying
  dark at start) stops being something to live with: a dark screen at
  the passphrase prompt is a phone that cannot be started.
- A way to try all of this with no internal write: an encrypted copy of
  the system on a spare card. If the passphrase screen works there, it
  works for the internal storage too.
- What it protects: a phone that is lost or taken while switched off.
  What it does not: with an unlocked bootloader, someone who has the
  phone twice can change the start-up image to capture the passphrase.
  And a short PIN is weak here: unlike Android, nothing ties the key to
  the phone's secure hardware, so the passphrase alone carries the
  protection. A longer passphrase is the price.
- A keyboard on the USB port in place of the screen (Störm's question,
  17:43): possible as a fallback, not as the daily way. Our start-up
  files already take keyboards. But this phone's USB port is switched
  to host mode by the sound processor, which today starts only from
  the main system (status log, 18 November), so its firmware would
  have to be in the start-up files too.
- A lighter alternative: leave the system open and encrypt only the
  home folder, opened at login. No passphrase screen at start; weaker
  (logs, temporary files and saved Wi-Fi passwords stay open).
- Speed: the processor has hardware AES, and the chip's own inline
  encryption engine is described in mainline's file for it. Measured
  on K15a, 9 December (`cryptsetup benchmark`, in memory): AES-XTS
  2,698/2,712 MiB/s (encrypt/decrypt) with 256-bit keys and 2,368/2,388
  MiB/s with 512-bit keys; argon2id settled on 4 passes over 1 GiB on 4
  threads for its 2 s target. The benchmark runs one stream (inferred),
  so the processor will not be what limits an encrypted internal
  storage.

## 5. Firmware updates

What Sony updates: the boot chain and secure world, the modem, the
signal processors' and Bluetooth firmware (all in partitions, per
slot), and the files Linux loads for sound, graphics, video and Wi-Fi
(copied to the Linux system from Sony's package). Sony's promise at
launch runs to 2028 by a community listing (K16 rundown, section 8).

With Android (arrangement B or C, or after a reinstall):

1. The round trip (Overview, stage M; Central Guide, section AK, item
   7): back up Linux, reinstall Android in full with newflasher from
   the new package, let it start once, then install Linux again. Known
   to work in the sense that each part is a standard procedure; it
   wipes the data partition, so under A it wipes Linux.
2. Android's own updater. Not a route: Sony's page on unlocking says
   "you will not be able to get any more official software upgrades"
   once the bootloader is unlocked (text fetched by Störm, 17:43). It
   would also write slot b and switch to it, which our rules forbid
   until slot b is understood.

Without Android:

3. A firmware-only flash: newflasher writes whatever images are in its
   folder, so a folder holding only the boot chain, modem, signal
   processor and Bluetooth images would leave everything else alone
   (newflasher 59f12e4, read; Central Guide, section I, item 41). It
   writes the modem, signal processor and Bluetooth images to both
   slots, and the boot chain to the active slot only.
4. Untested on this phone, and one report says Android must start once
   after a firmware update before another system is used (an XDA
   report recorded in the Central Guide). If that is true, route 3
   fails and Android has to be kept or reinstalled for each update.


Störm's question (18:23): how far were newflasher's sources checked for
whether Android must start after a firmware flash?

- newflasher 59f12e4 (`newflasher.c`, 5,796 lines): searched whole for
  its questions, its erase and skip rules and its end-of-run sequence,
  and those parts read; not read line by line. It asks whether to keep
  `userdata` (yes skips the files the package's `update.xml` lists
  for that), never flashes `persist`, sets the active slot to the one
  already active, syncs, and restarts into the mode chosen: Android,
  fastboot, fastbootd, recovery, the same mode, or power off. Nothing
  in it waits for, checks or needs Android afterwards.
- So the claim does not come from the tool. It is one person's report
  on a forum (wxo, XDA, November 2025; Central Guide, section AK) about
  another system after a firmware update. A flasher's source cannot
  confirm or refute it: if true, it is a property of the new firmware,
  not of the flash.
- A route this opens, untested: the full package with "keep userdata"
  and the restart into fastboot, then our start-up image flashed before
  anything starts. Linux in `userdata` would be left alone and Android
  would never run. Whether the modem is then content is exactly the
  open claim.
- What can settle it: someone who has done it (wxo; Igor), or our own
  trial at the next firmware release, with the system backed up first.

Rules that stay: never an older release than the phone has run; never
from the inspection copies; wait before the first Android 17 firmware
until others have moved, since a new boot chain can break our kernel
and the step is probably one-way.

How a new release is found: Sony's download tool (as used on
13 November). Nothing on the phone will announce it under Linux.

## 6. Recovery, by layer

1. A bad Linux image or system: fastboot and a rescue image whose
   system is on a card. This is today's stop rule and it has been used.
   With Linux inside, a rescue card and its image are kept for this.
2. A damaged Linux system inside: start the rescue card, repair or
   restore from a backup. So a backup routine is part of the move.
3. A forgotten passphrase: the data is gone, by design. The backup is
   the way back.
4. A damaged partition table or data partition: Sony's flash mode with
   newflasher and the stock package puts Android back whole (untested
   here, standard for these phones). This is the one case where the
   package's partition images are wanted.
5. A lost boot chain: no route. Secure boot means only Sony's own
   images start, and we have no emergency loader. Nothing in this plan
   writes the boot chain except a firmware update by Sony's tool.
6. Never at risk from any of this: the trim area, `persist` and the
   modem's own storage, which stay unwritten and are backed up.

The weak place is the single slot. If slot a's boot chain is ever
damaged, slot b is older and marked unbootable (section 7).

## 7. Slot b

- Making slot b a copy of slot a's boot chain and firmware is the
  standard cure on these phones (LineageOS's install page for this
  phone does it with a package of its own). It would give a fallback
  and make a slot per system possible.
- It is a write of Sony's own signed images into slot b's boot-chain
  partitions, from Linux or from a recovery. Our rules forbid it today.
  The gain is real; so is the fact that it is the only step in this
  whole rundown that writes boot-chain partitions outside Sony's tool.
- Proposal: not part of the move. A decision of its own, after the
  first large writes have gone well.

## 8. Order proposed (for later; nothing now)

1. `cryptsetup benchmark` on the phone (a reading; no risk).
2. An encrypted system on a spare card, with the passphrase screen at
   start. This also forces the display and touch into the start-up
   files and settles the dark start.
3. L1D at Sony's voltage (K16A).
4. A write, read and compare on a slot-b partition nothing uses, then
   the partition restored from the 14 November backup and compared
   again. The first deliberate larger write.
5. The way to Android and back, tested once (three images each way).
   While Android runs: the readings for the blockers; whether it offers
   an update; nothing else.
6. Störm's choice of arrangement (A, B or C), then the install: by
   fastboot if the bootloader accepts it, from the rescue card if not.
7. A backup routine, before the card stops being the daily system.
8. A firmware-only update: tried at the next Sony release, with a full
   backup first.

## 9. Not reached, and to fetch

- Sony's page on unlocking the bootloader (what it says about official
  upgrades afterwards): blocked for Claude's tools. Asked of Störm,
  who sent its text at 17:43 (section 5, 2).
- Whether Android must start once after a firmware flash: one report,
  not confirmed anywhere read.
- Whether this phone's fastboot accepts a write as large as a system
  image: untried.
- The Arch user repository's page for unl0kr refused Claude's fetch;
  its package files were cloned and read instead.

## 10. Questions for Störm

1. Which arrangement: A (Linux only), B (Linux beside Android, with
   the partition table changed) or C (as now)? It need not be answered
   before K16.
2. At start: a passphrase typed on the screen, or the lighter
   home-folder encryption opened at login?
3. Slot b: leave as it is, or take up section 7 later as its own item?
4. May step 1 (the benchmark) and step 2 (the encrypted spare card) go
   on the Roadmap ahead of the move?

Störm, 18:23: "So internal storage without Android." Taken as the
direction (arrangement A), in line with the decision of 13 November
2026 that Linux only is the goal; with the whole system encrypted
(17:43). Questions 2 to 4 stay open.

## Sources

- Our own: the Central Guide (revision 628, exported and read in its
  sections I, M item 43, Z's record and AK); the Overview (stages L and
  M, rules); this repository's status log; `packages/arch/
  device-sm8650-sony-pdx245/pdx245-mkinitcpio.conf`.
- postmarketOS buffybox 07e04ac (30 November 2026): `README.md`,
  `unl0kr/README.md`, the agent's two unit files.
- Arch user repository, unl0kr package files at 0bc37fa (4 May 2025):
  `PKGBUILD` and its two hook files.
- munjeni/newflasher 59f12e4 (26 September 2026): `readme.md`; its
  source as recorded in the Central Guide.
- denialwm/phonewave 28ad2fd: `devices/nx809j/README.md` (installing
  and slots), `devices/aston/README.md`, `image/README.md` (installing).
- Linux 7.3.7: `drivers/ufs/host/ufs-qcom.c` (gear by clock step),
  `arch/arm64/boot/dts/qcom/sm8650.dtsi` (the storage's clock steps and
  its inline encryption engine).
