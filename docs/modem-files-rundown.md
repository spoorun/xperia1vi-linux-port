# Modem files rundown (Roadmap 36 c)

Written 8 December 2026, evening, while Störm was out. Störm (spoorun),
including assistance from Claude.

The Roadmap's words: "a writable copy on the card, never the partitions:
ultimately can user somehow still change SIM and/or operator, with
correct settings?"

Reading taken of that: how the modem keeps its settings today, why a
change does not last, what a writable copy on the card would do, what
it risks, and the order of tests. Nothing here is a decision, and
nothing was changed on the phone.

## 0. Summary

- Today the modem's own storage is served from the phone's four
  partitions read-only. Everything the modem writes is held in memory
  and lost at the next start. So a setting the modem is told to keep,
  or chooses itself, does not last. That is measured (1 December).
- A writable copy means four files on the card, copied once from the
  partitions, with the storage service pointed at them. The partitions
  are still never written. The modem's changes then last across a
  restart of the phone.
- That is the way round the modem stop for most of what a stop was
  wanted for: a new operator profile, or any stored setting, takes
  effect at the next start of the phone in place of a restart of the
  modem.
- Whether a change of operator needs any of this is not measured yet.
  The SIM test (Roadmap 35 a) comes first and needs no change at all.
- Chance: good for "settings that last"; not known for "the modem picks
  the right profile for a new SIM by itself".

## 1. What the modem's files are

| Thing | Where it is | Who serves it | Written by the modem? |
|---|---|---|---|
| Its working storage, two alternating copies (`modemst1`, `modemst2`) | partitions | rmtfs | yes, often |
| The factory copy it falls back to (`fsg`) and a small marker (`fsc`) | partitions | rmtfs | rarely |
| The firmware and its fixed data, among them the operator profiles (`modem_pr`: hardware profiles for seven variants of this phone, software profiles by region and operator) | copied from the firmware partition to the card on 1 December (197 files) | tqftpserv | no |
| Files the modem writes for itself | `/var/lib/tqftpserv` on the card | tqftpserv | yes |
| Sony's trim-area units | the trim area | sony-modem-qmi | read here; never written |

The working storage holds the phone's identity numbers and its radio
calibration. Nothing from it is ever recorded, sent or put in git.

## 2. Today, and why a change does not last

- `rmtfs -r -P` (our package 1.3-3; `packages/arch/rmtfs`): `-P` takes
  the four partitions by name; `-r` opens them read-only, reads each
  into memory, and serves the modem from that. The modem's writes go
  to the memory copy only (rmtfs b30a3eb, `storage.c`, read: a "shadow
  buffer" per file; nothing is written back, and a sync does nothing).
- A separate unit marks the partitions read-only for the kernel as
  well, so nothing else can write them either.
- Measured, 1 December: the starting data profile set by hand worked
  until the next start and was then back to what Android left ("in
  rmtfs's memory only", status log). And the modem's default data line
  is still Android's last choice at every start.
- So today every start begins from Android's last state, whatever
  happened since.

## 3. Operator profiles

- The modem carries its profiles itself: 25 software profiles are
  loaded, and "UK-VoLTE-Vodafone" is active with the Lebara SIM, which
  uses Vodafone's network (read 1 December; reading only).
- Choosing another profile by hand is a change the modem applies when
  it next starts (libqmi's note in `qmicli-pdc.c`, status log of
  1 December). On this phone the modem is never restarted, so that
  means the next start of the phone; and with storage read-only the
  choice is forgotten by then. With storage that lasts, it would be
  there.
- Whether the modem chooses a profile from the SIM by itself is not
  known (an open task since 1 December). No public source was found
  that states it for this modem. It is measured by the SIM test: put
  the other SIM in and read which profile is active and which is
  pending.
- Under Android, Sony has a closed program that runs at each start "to
  swap modem fs" and handles the profile files (status log,
  1 December). What it swaps and where it takes it from is not known:
  the vendor copy has no modem-config folder (Störm, 4 December), and
  the `oem` partition has not been listed (to fetch).

## 4. A writable copy on the card

What it is:

- Four files in a folder on the card, root only: `modem_fs1`,
  `modem_fs2`, `modem_fsg`, `modem_fsc`, copied once from `modemst1`,
  `modemst2`, `fsg` and `fsc`. These are the names rmtfs looks for
  when it is given a folder with `-o` in place of `-P` (rmtfs
  `storage.c`, read).
- rmtfs started with the folder and without `-r`: reads and writes go
  to the files; the modem's sync requests are carried out.
- The partitions stay as they are, still marked read-only, still the
  untouched originals. Going back is one changed line in the unit.

There is a precedent for running the modem on copies and never on the
partitions: the notes for another Qualcomm phone on the Nura wiki say
to do exactly that, because the partitions hold the identity numbers
and the radio calibration (Moto G50 page, read whole).

What it gives:

- Settings last: the modem's default data line, the starting data
  profile, a chosen operator profile, whatever the modem learns about
  a SIM or a network.
- A way round the modem stop for those: restart the phone.

What it risks, and the answer to each:

1. The copies hold the identity numbers and calibration, and the card
   is not encrypted today. Anyone holding the card could read them.
   Answer: root-only files now; the real answer is the encrypted
   system (internal storage rundown), and this is a reason to do that
   first or soon after.
2. A copy gets damaged (the phone forced off in mid-write). The
   modem's storage is built for that: two alternating copies and a
   factory copy. If it still fails, the files are deleted and copied
   again from the partitions, which were never written. Answer:
   nothing is lost that Android did not already have.
3. The copies and the partitions drift apart. That is the purpose.
   If Android is ever started again it finds its own old state.
4. The modem is never told to shut down here, so its last writes
   before a power-off might not be flushed. Answer: to measure in
   test 3 below; the two-copy design covers consistency, and only the
   last seconds of changes could be lost.
5. A setting written now could be wrong and then last. Answer: copy
   the four files aside before any deliberate change; going back is a
   file copy with the modem's service stopped at the next start.
6. Rules: no partition is written (the standing rule holds); the copy
   is a read of the partitions, like the backup of 14 November. The
   files never leave the phone, are never read into a reply, and are
   left out of any backup that leaves the phone.

What it does not give:

- A change that takes effect without restarting the phone.
- Recovery from a modem crash without restarting the phone.

## 5. Other ways looked at

- Leave it read-only and set what is needed at every start (a small
  service). Works for settings we know of (the data line, the starting
  profile); cannot carry what the modem itself learns or chooses.
  Could be kept beside the copy as a safety net.
- Write the partitions. Not considered: the standing rule, and no way
  back.
- A real modem restart. The blocker itself (blockers rundown, 1).

## 6. Tests, in order

1. The SIM test (Roadmap 35 a), on K15a, storage as it is: the O2 card
   in place of Lebara's; does it register, send a text, carry data
   with O2's settings; which profile is active and which pending.
   If all of it works on the Vodafone profile, a change of operator
   needs no profile change for these, and the copy matters only for
   settings that last and for what a profile adds (voice over 4G, to
   judge at Telephony).
2. The copy made, the unit changed, one start. Checks: the modem
   starts, registers, data and texts work as before; the partitions
   still marked read-only.
3. Does it last: set the starting data profile by hand as on
   1 December, wait two minutes, restart the phone, read it back. Then
   the same with a power-off in place of a restart.
4. Only if test 1 showed a pending profile: with the copy in place and
   the O2 card in, one restart, and read which profile is active.
5. Back to the Lebara card: does it come back by itself.

Each of 2 to 5 is one change and one reading. None writes a partition.

Result of test 1, 9 December (K15a, Störm): the modem chose
Telefonica_UK_Commercial for O2's card at start, with nothing asked of
it; data (after the APN was picked once by hand in Plasma), texts and
calls worked and held across restarts. Test 5 the same night: the
Lebara card came back by itself, data, calls and texts at once (in both
tests the calls connected without sound either way; Störm, 9
December). So
tests 2 to 4 are no longer needed for a change of operator between
these two; the copy remains a choice for settings that last (IMS and
VoLTE settings, to judge at Telephony).

## 7. Questions for Störm

1. May the four copies sit on the card before the system is
   encrypted (risk 1), or does this wait for encryption?
2. The folder: `/var/lib/rmtfs`, root only. Agreed?
3. May the safety net of section 5 (a small service that sets the
   known settings at start) stay as well, or copy only?

## 8. Not reached, and to fetch

- What Sony's own program swaps at each start: the `oem` partition's
  folder list (names only) from the firmware package on the laptop.
- A public statement of whether this modem chooses its profile from
  the SIM by itself: none found; the SIM test measures it. (Answered by
  the SIM test, 9 December: it does, at start; see section 6.)

## Sources

- linux-msm/rmtfs, b30a3eb (23 June 2026): `rmtfs.c`, `storage.c`.
- This repository: `packages/arch/rmtfs` (unit and its notes),
  `packages/arch/pdx245-modem`; `docs/status.md`, 1 and 4 December
  2026; `docs/blockers-rundown.md`, 1.5.
- Hardware doc, modem phase 2 (the firmware folders, read 8 December).
- Nura wiki, "Motorola Moto G50 (motorola-ibiza)", read whole through
  Störm's browser, 8 December 2026:
  https://wiki.nura.eco/wiki/Motorola_Moto_G50_(motorola-ibiza)
- Nura wiki, "Modem", read whole the same way (nothing on profiles):
  https://wiki.nura.eco/wiki/Modem
- ycrrongos/SM8650-mainline_linux-cerro, 27e6ed7:
  `patches/cellular-modempr-c1/README.md` (it serves the profile
  folder from the firmware partition mounted read-only, and leaves the
  modem's storage alone).
