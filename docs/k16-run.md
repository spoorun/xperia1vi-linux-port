# K16: run instructions

Decided by Störm on 9 December 2026, 11:47: the order (decisions, the
leftover K15a reading, build, install, flash with the stop rule; the
read-only checks twice, after a cable start and after a power-key start;
then the tests that can set off a reset, each opened by its ratings
list), the set of 14 patches (A 1), 0081 and 0082 left for after K16
(A 2), the comparison with K15a's settings (A 3), the way back (A 4:
nothing flashed since K15a), the Roadmap's "37 f–h" (A 5), the order of
the stop tests (A 6) and the CDSP stop as Roadmap 37 m. Section B is
done (9 December 2026). On A 7, see G 1 and G 5.

Authors of this note: Störm (spoorun), including assistance from Claude,
9 December 2026, written overnight while Störm was asleep. Nothing here
has been built, installed, flashed or run.

How to read it: section A is what Störm decides first; B is what Claude
does after that go; C to G are Störm's steps, each printed in full, with
where it runs, whether to send the output, and one code box. A step
marked "Stop" is a mandatory stop point and stands alone. A step that
says "if" is a conditional stop. Every journal or log output goes
through the mask agreed on 9 December (mask v3). Every command that
changes the phone carries the aarch64 guard.

When these steps are sent for running, they are sent again in a
message, numbered in that message's sequence, in full; nothing is to be
followed from an earlier message.

## A. Decisions before anything runs

1. What K16 carries: the 14 patches in
   `patches/k16-drafts/k16-image/`, from the Roadmap's K16 image list
   (36). In words:
   i) the PMIC's power-on log described as read-only memory cells (0075);
   ii) the PMIC pin driver's read-back test switch, off (0076);
   iii) the by-hand test device for the camera's 1.8 V rail L1B (0077);
   iv) one log line per step of the modem's stop, and the memory
       hand-back switch, off (0083);
   v) the release name 7.3.7-sm8650-k16 (0084);
   vi) the data path: Sony's LAN receive endpoint and bus limits (0086),
       the route-cache register at 0x1070 (0087), the start-up fields
       switch, off (0088), power held through a modem stop and start,
       switch off (0091), the modem's channels 0 to 8 halted after a
       stop, switch off (0094);
   vii) the camera power chip's driver: the select line low again when
        the chip does not answer, with the chip's IDs and fault log
        printed when it does (0089);
   viii) the hardware-fence buffer reserved at Sony's place too (0090);
   ix) L2G's two allowed modes, no initial mode (0092);
   x) every rail printed at start as the power manager reports it,
      before Linux votes (0093).
   Left out: the storage link's core supply (0074, K16A), the NFC chip's
   enable line (0078, 0079), the microphone filter corner (0080), the
   touch and display start-up prints (0081, 0082) and the GPR change for
   call audio (0085, K16C).
2. Question: the Roadmap's "Changes picked from kernel.org and kernel
   errors" lists only the data-path items. Are the touch and display
   print changes (0081, 0082) meant to stay out of K16? Proposed: out,
   as above.
3. The kernel package for K16 (Claude writes it after the go):
   i) version 7.3.7.k16-1, release name 7.3.7-sm8650-k16;
   ii) 98 patches (K15a's 84 and these 14);
   iii) the device tree checked against 146,990 bytes, SHA-256
        634575a06a3ffc3b8190c1f7cdef37c61f52392e85d736474ad40b85d71d5a9a;
   iv) the settings compared with K15a's running settings in place of
       K14d's. The K14d settings file the K15 and K15a builds used is
       named in Störm's messages of 5 December, not in our records; the
       K15a file is on the phone (its package installs it), so the
       build asks for it and expects one differing line, LOCALVERSION,
       plus the compiler's own lines if the laptop's compiler has
       changed;
   v) the install script names the K16 module folder.
   Devil's advocate: comparing with K15a's settings loses the check
   against K14d's. K15a's own build already passed that check, and K16
   changes no setting but the release name, so nothing is lost that
   K15a did not already prove.
4. The way back: boot-k15a.img on the laptop (31,506,432 bytes, SHA-256
   ee7a4f28e7fd2be9f15324ff2ad236e8e3e13383ade3456fc805efeab262a783),
   with K15a's modules copied aside before the install and back after
   it. Question: has any other image been flashed to boot_a since
   7 December? If so, that image is the way back instead.
5. Question: the Roadmap's "only if 37 e–g hang" and "only if 37 e–g
   reset" (quiet all nine; power hold). Since the start-up fields check
   went in as e, the three stop tests are f to h. Read as f to h?
6. The order of the stop tests (section G). The K16 rundown has the
   hand-back and channel-halt tests only if a stop ever completes; the
   Roadmap lists them as tests. Proposed: f first; if f resets, power
   hold on for the next stop (0091), since a reset with nothing logged
   is what it is for; g and h only once a stop completes. For Störm.
7. The tests that drive a pin or switch a rail (G 1, G 4, G 5) wait for
   their ratings lists to be complete (Manual rule of 8 December). Two
   are not: the panel's rating on L2G, and the camera module's gyro on
   L1B. Each of those steps is closed until the list is complete or
   Störm decides Sony's own value stands in for it.

## B. What Claude does after the go (no phone step)

Done 9 December 2026: the 14 files are in `patches/linux-7.3.7/` (98 in
all); the kernel package is 7.3.7.k16-1 with the K15a comparison; the
98 files applied with `patch -Np1 -F0` to plain v7.3.7 give the work
branch's tree (3bdf3e646bad); the package's prepare() and settings check
ran here ("98 patches applied"; "2 differing lines, 0 of them not
expected"); the device tree from the patch files matches the package's
figure.

1. The 14 files move from `patches/k16-drafts/k16-image/` into
   `patches/linux-7.3.7/` under their draft numbers; `series`,
   `SHA256SUMS` and that folder's README are extended.
2. `packages/arch/linux-pdx245/PKGBUILD` and `linux-pdx245.install`
   are changed as in A 3, with the K15a comparison.
3. Checked here before the push: the 98 files apply with `patch -Np1
   -F0` to plain v7.3.7 and give the tree checked tonight; the PKGBUILD
   parses.
4. Committed and pushed; Störm pulls (step D 1).

Expected check lines of the build (D 4):

- "source archive matches git tag v7.3.7";
- "98 patches applied";
- "release name 7.3.7-sm8650-k16";
- "settings against K15a's: 2 differing lines, 0 of them not expected"
  (the release name, old and new; more lines, still expected, if the
  laptop's compiler or pahole changed since 7 December: those are the
  compiler's own lines, listed in the file);
- "device tree matches the checked one";
- a module count and the kernel file's size.

## C. On K15a, before the build: the last reading left from 35

1. Arch (via SSH). The stopped start's last 60 journal lines: the start
   whose last entry is 9 December at 00:42 or 00:43, chosen by its end
   time (the start time is not reliable, since the clock is set from a
   file at start). It prints nothing and says so if no start or more
   than one matches. Send me the output.

```
n=$(journalctl --list-boots --no-pager | awk '$8=="2026-12-09" && $9 ~ /^00:4[23]/ {print $1}'); if [ "$(printf '%s\n' "$n" | grep -c .)" = 1 ]; then echo "start $n"; journalctl -b "$n" -n 60 --no-pager -o short-iso | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'; else echo "no single start ends at 00:42 or 00:43 on 9 December: nothing printed"; fi
```

   Result (9 December, Störm's 3336): one start matched. ModemManager
   was masked at 00:41:48 and stopped cleanly at 00:41:49 (no abort);
   the last entry is the flush step at 00:43:01 to 00:43:02; nothing
   from the stop itself reached the card. Recorded in the blockers
   rundown (1.4) and the K15a review (1).

## D. Build on the laptop, install on the phone

1. Laptop. Bring in section B's commit. Send me the output.

```
git -C /home/storm/xperia/port pull --ff-only
```

2. Laptop. The build tools, against 7 December (clang and LLD 23.1.5,
   pahole 1:1.32-1). Send me the output.

```
pacman -Q clang lld llvm pahole
```

3. Laptop. A folder for K16, and K15a's running settings from the phone
   (the file K15a's package installed). Send me the output.

```
mkdir -p /home/storm/xperia/k16 && scp arch:/usr/lib/modules/7.3.7-sm8650-k15a/config /home/storm/xperia/k16/k15a.config && grep -c '^CONFIG_' /home/storm/xperia/k16/k15a.config && grep '^CONFIG_LOCALVERSION=' /home/storm/xperia/k16/k15a.config
```

4. Laptop. The build, about 20 minutes. It reuses the source archive in
   /home/storm/xperia/k15 and writes everything else under
   /home/storm/xperia/k16; the full log is kept in build.log there.
   Send me the output.

```
cd /home/storm/xperia/port/packages/arch/linux-pdx245 && K15A_CONFIG=/home/storm/xperia/k16/k15a.config BUILDDIR=/home/storm/xperia/k16/build SRCDEST=/home/storm/xperia/k15 PKGDEST=/home/storm/xperia/k16 CARCH=aarch64 makepkg -C 2>&1 | tee /home/storm/xperia/k16/build.log | grep -E 'CHECK|ERROR|rror:'
```

5. Laptop. The package's size and checksum. Send me the output.

```
ls -l /home/storm/xperia/k16/linux-pdx245-7.3.7.k16-1-aarch64.pkg.tar.zst && sha256sum /home/storm/xperia/k16/linux-pdx245-7.3.7.k16-1-aarch64.pkg.tar.zst
```

6. Laptop. The way back's checksum (expected ee7a4f28...a783). Send me
   the output.

```
sha256sum /home/storm/xperia/build/boot-k15a.img
```

7. Stop. Send the outputs of 1 to 6 and wait for my reply before 8.

   Result (9 December, Störm, 3356 to 3361 as numbered in the chat):
   pulled to d747985; clang, LLD and LLVM 23.1.5-1, pahole 1:1.32-1;
   K15a's settings file 3378 lines; every build check as expected (98
   patches, release name 7.3.7-sm8650-k16, 2 differing lines and 0 not
   expected, device tree matches); package 38,390,447 bytes, SHA-256
   3743d6637a6e469a3c159fe57f23f54a6adce683822ee3a7d7cd177632e8368f;
   the way back ee7a4f28...a783 as expected.

8. Laptop. The package and two scripts to the phone, into a folder of
   their own. Nothing to send (9 checks it).

```
ssh arch mkdir -p /home/alarm/.cache/k16 && scp /home/storm/xperia/k16/linux-pdx245-7.3.7.k16-1-aarch64.pkg.tar.zst /home/storm/xperia/port/scripts/pdx245-pon-log.py /home/storm/xperia/port/scripts/pdx245-campmic-test.py arch:/home/alarm/.cache/k16/
```

9. Arch (via SSH), needs sudo (the boot image on the card is readable
   by root only: found 9 December, 3399). What is installed now, K15a's module count
   (expected 1178), the package's checksum as the phone sees it, and
   the boot image now on the card. Send me the output.

```
pacman -Q linux-pdx245 device-sm8650-sony-pdx245 && uname -r && find /usr/lib/modules/7.3.7-sm8650-k15a -name '*.ko*' | wc -l && sha256sum /home/alarm/.cache/k16/linux-pdx245-7.3.7.k16-1-aarch64.pkg.tar.zst && sudo sha256sum /boot/pdx245/boot.img && sudo ls -l /boot/pdx245
```

10. Arch (via SSH), needs sudo. K15a's boot image, start-up file,
    kernel file, device tree and module folder copied to
    /boot/pdx245/k15a, so that the way back stays whole. Nothing to send
    (11 checks it).

```
if [ "$(uname -m)" = aarch64 ]; then sudo mkdir -p /boot/pdx245/k15a && sudo cp -a /boot/pdx245/boot.img /boot/pdx245/initramfs-pdx245.img /boot/pdx245/vmlinuz /boot/dtbs/qcom/sm8650-sony-xperia-asahi-pdx245.dtb /boot/pdx245/k15a/ && sudo cp -a /usr/lib/modules/7.3.7-sm8650-k15a /boot/pdx245/k15a/modules-7.3.7-sm8650-k15a; else echo "Not the phone: nothing done"; fi
```

11. Arch (via SSH), needs sudo. The copies read back (K15a's device
    tree 1d17a783...b34a, its boot image ee7a4f28...a783). Send me the
    output.

```
ls -l /boot/pdx245/k15a && find /boot/pdx245/k15a/modules-7.3.7-sm8650-k15a -name '*.ko*' | wc -l && sudo sha256sum /boot/pdx245/k15a/sm8650-sony-xperia-asahi-pdx245.dtb /boot/pdx245/k15a/boot.img
```

12. Stop. Send the outputs of 9 and 11 and wait for my reply before 13.

    Result (9 December, Störm, 3399, 3408 and 3410 as numbered in the
    chat): K15a installed (linux-pdx245 7.3.7.k15.a-1, device package
    0.4-1), 1178 modules; the K16 package 3743d663...368f on the phone;
    the card's boot image ee7a4f28...a783 (root's only, mode 600); the
    copies in /boot/pdx245/k15a read back: boot image ee7a4f28...a783,
    device tree 1d17a783...b34a, 1178 modules.

13. Arch (via SSH), needs sudo. Install the K16 kernel package. pacman
    asks to confirm; it takes K15a's module folder away as an upgrade
    (14 puts it back). It packs no boot image and writes no partition.
    Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then sudo pacman -U /home/alarm/.cache/k16/linux-pdx245-7.3.7.k16-1-aarch64.pkg.tar.zst; else echo "Not the phone: nothing done"; fi
```

14. Arch (via SSH), needs sudo. K15a's module folder put back from the
    copy, into the folder whatever pacman left. Nothing to send (15
    checks it).

```
if [ "$(uname -m)" = aarch64 ]; then sudo mkdir -p /usr/lib/modules/7.3.7-sm8650-k15a && sudo cp -a /boot/pdx245/k15a/modules-7.3.7-sm8650-k15a/. /usr/lib/modules/7.3.7-sm8650-k15a/; else echo "Not the phone: nothing done"; fi
```

15. Arch (via SSH). Both module folders counted, and one module's
    version line from each (they must name their own kernels). Send me
    the output.

```
for k in 7.3.7-sm8650-k16 7.3.7-sm8650-k15a; do echo "$k $(find /usr/lib/modules/$k -name '*.ko*' | wc -l)"; modinfo -k "$k" -F vermagic md4; done
```

16. Arch (via SSH), needs sudo. Pack the boot image from the K16 kernel
    file, device tree and modules (mkinitcpio and our hook; nothing
    writes a partition). The boot line is masked. Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then sudo mkinitcpio -p pdx245 2>&1 | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g; s/(root=)[^ ]+/\1(root)/g'; else echo "Not the phone: nothing done"; fi
```

17. Arch (via SSH), needs sudo. The start-up file's summary (kernel version and
    module list). Send me the output.

```
sudo lsinitcpio -a /boot/pdx245/initramfs-pdx245.img
```

18. Arch (via SSH), needs sudo. A copy of the packed image that alarm
    can read, mode 600, in the K16 folder (the card's copy is root's
    only). Nothing to send (19 checks it).

```
if [ "$(uname -m)" = aarch64 ]; then sudo install -m 600 -o alarm -g alarm /boot/pdx245/boot.img /home/alarm/.cache/k16/boot-k16.img; else echo "Not the phone: nothing done"; fi
```

19. Laptop. The packed image to the laptop, its checksum, and the
    comparison with K15a's image (boot line masked). Send me the output.

```
scp arch:/home/alarm/.cache/k16/boot-k16.img /home/storm/xperia/build/boot-k16.img && sha256sum /home/storm/xperia/build/boot-k16.img && python3 /home/storm/xperia/port/scripts/bootimg-v0-compare.py /home/storm/xperia/build/boot-k15a.img /home/storm/xperia/build/boot-k16.img | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g; s/(root=)[^ ]+/\1(root)/g'
```

20. Stop. Send the outputs of 13 to 19 and wait for my go before E.

    Result (9 December, Störm, 3417 to 3423 as numbered in the chat):
    linux-pdx245 7.3.7.k16-1 installed (module lists written, nothing
    packed or flashed); both module folders 1178, each module naming its
    own kernel; mkinitcpio built the start-up file for 7.3.7-sm8650-k16
    (one warning from the kms hook: no module for
    drm_privacy_screen_register, none expected on a phone, inferred) and
    the hook packed and checked /boot/pdx245/boot.img: 31,510,528 bytes,
    SHA-256 33f5727c9e672759d4cf897f07ceaf5b1dfb7a4b90ea33c69f1d4c1f5e1ba428,
    kernel part the K16 kernel file followed by the package's device
    tree, boot line unchanged, not flashed. The laptop's copy
    (boot-k16.img) has the same checksum; against boot-k15a.img only the
    file size, the kernel part and the start-up file differ.

## E. The flash

1. Arch (via SSH). This start's slot mark and failed units, the last
   reading under K15a. Send me the output.

```
journalctl -b --no-pager -o short-iso | grep -iE 'marked boot successful|already marked' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'; systemctl --failed --no-legend
```

2. Arch (phone's screen). Shut down from the phone's menu. Pull the
   cable once the shutdown has started (with the cable in, the phone
   starts again after a power-off). Nothing to send.

3. Arch (phone's screen). Fastboot mode: hold Volume Up while plugging
   the cable in. Nothing to send.

4. Laptop. First of three single reads. Send me the output.

```
fastboot getvar slot-successful:a
```

5. Laptop. Second read. Send me the output.

```
fastboot getvar slot-retry-count:a
```

6. Laptop. Third read. Send me the output.

```
fastboot getvar slot-unbootable:a
```

7. Laptop. The image's checksum, to compare with D 19. Send me the
   output.

```
sha256sum /home/storm/xperia/build/boot-k16.img
```

8. Stop. Send the outputs of 4 to 7 and wait for my go before 9.

   Result (9 December, Störm, 3430 and 3433 to 3436 as numbered in the
   chat): K15a's start marked successful at 10:28:32, no failed units;
   slot a successful yes, retry count 6, unbootable no; boot-k16.img
   33f5727c...a428. Go given at 16:00.

9. Laptop. The flash. Send me the output.

```
fastboot flash boot_a /home/storm/xperia/build/boot-k16.img
```

10. Laptop. First read after the flash (expected no). Send me the output.

```
fastboot getvar slot-successful:a
```

11. Laptop. Second read (expected 7). Send me the output.

```
fastboot getvar slot-retry-count:a
```

12. Laptop. Third read (expected no). Send me the output.

```
fastboot getvar slot-unbootable:a
```

13. Laptop. Start the phone. Nothing to send.

```
fastboot reboot
```

14. If, the stop rule (one try). If SSH answers within 3 minutes of the
    Sony logo, the phone has started, whatever the screen shows: go on
    with F. If SSH is silent but the screen shows Plasma's lock screen,
    the phone has started and USB is the fault: no flash back; F's
    readings on the phone's own terminal. If SSH is silent and the
    screen is dark, stuck, or shows that the root account is locked:
    hold Power and Volume Up until it vibrates, enter fastboot mode,
    and run 15. Why one try: each start before the slot mark uses one
    of seven tries, a flash resets the count to 7, and slot b is
    unbootable.

15. Laptop, only under 14's last case. The way back. Send me the output.

```
fastboot flash boot_a /home/storm/xperia/build/boot-k15a.img
```

## F. After the flash: read-only (Roadmap 37 a, b, k, d, e)

1. Arch (phone's screen). Unlock Plasma with the screen on. Nothing to
   send.

2. Arch (via SSH). The slot mark first (expected "Marked boot
   successful" and no "already marked"), then the kernel's name and
   build time, start-up times, failed units and the root's mount
   options. Send me the output.

```
journalctl -b --no-pager -o short-iso | grep -iE 'marked boot successful|already marked' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'; uname -r; uname -v; systemd-analyze; systemctl --failed --no-legend; findmnt -no OPTIONS /
```

3. Arch (via SSH). The kernel's error lines, against K15a's list (K16
   rundown, 35n). Send me the output.

```
journalctl -k -b -p err --no-pager -o short-iso | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

4. Arch (via SSH). The switches K16 adds, each expected off (N), the
   rail print on (Y), the crash store's line, and whether the camera
   chip's driver is loaded (expected not). Send me the output.

```
grep -H . /sys/module/ipa/parameters/init_stats_info /sys/module/ipa/parameters/modem_power_hold /sys/module/ipa/parameters/modem_channel_halt /sys/module/qcom_q6v5_pas/parameters/reclaim_at_stop /sys/module/pinctrl_spmi_gpio/parameters/read_back_outputs /sys/module/qcom_rpmh_regulator/parameters/start_print; journalctl -k -b --no-pager | grep -ci ramoops; lsmod | grep -c slg51000
```

5. Arch (via SSH). Roadmap 37 k, first half: every rail as the power
   manager reported it before Linux voted. This start was a cable start
   (fastboot reboot). Send me the output.

```
journalctl -k -b --no-pager -o short-iso | grep -E ': at start: ' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

6. Arch (via SSH), needs sudo. Roadmap 37 b, first half: the PMIC's
   power-on log for this start, with the raw cells kept on the phone.
   Send me the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-pon-log.py --save /home/alarm/.cache/k16/pon-1
```

7. Arch (phone's screen). Roadmap 37 d: with mobile data on, open a web
   page in the browser, send one text to yourself, and receive it.
   Nothing to send; tell me what worked.

8. Arch (via SSH). The data path's lines from this start. Send me the
   output.

```
journalctl -k -b --no-pager -o short-iso | grep -iE ' ipa |qcom-ipa|ipa:' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

9. Stop. Send the outputs of 2 to 8 and wait for my reply before 10.

   Result (9 December, Störm, 3443 to 3457 as numbered in the chat):
   flashed at about 16:02 (slot a then: successful no, retry count 7,
   unbootable no); started at the first try, SSH and Plasma's lock
   screen both; slot marked at 16:03:04 with no "already marked";
   7.3.7-sm8650-k16, built 15:09; start 22.19 s (kernel 0.88, start-up
   file 1.58, user space 19.73), inside K15a's three starts (21.2 to
   24.3 s); no failed units; root rw,relatime. Error lines as K15a's
   list (35n) plus one Bluetooth line not on it ("unexpected event for
   opcode 0xfc48"). Switches all N, the rail print Y; four crash-store
   lines; the camera chip's driver not loaded. Rails at this cable
   start: L2G off (0 mV), L1B off, L1D on at 912 mV in normal mode (the
   K16 tree's minimum is 880 mV; 0074, Sony's 912 mV, waits for K16A).
   PMIC log: the last start a hard reset (PS_HOLD, hard reset type),
   after a charger start. Mobile data and a text both worked (37 d);
   the data path's lines clean.

10. Arch (via SSH), needs sudo. Roadmap 37 e: the start-up fields
    switch on for the next start (0088), by a modprobe setting of its
    own. Nothing to send (11 checks it).

```
if [ "$(uname -m)" = aarch64 ]; then echo 'options ipa init_stats_info=1' | sudo tee /etc/modprobe.d/pdx245-k16-ipa-stats.conf; else echo "Not the phone: nothing done"; fi
```

11. Arch (via SSH). The setting read back. Send me the output.

```
cat /etc/modprobe.d/pdx245-k16-ipa-stats.conf
```

12. Arch (phone's screen). Restart from the phone's menu, with the
    cable in. Nothing to send.

13. Arch (phone's screen). Unlock Plasma with the screen on; then, with
    mobile data on, a web page and one text to yourself as in 7.
    Nothing to send; tell me what worked.

14. Arch (via SSH). The start time and failed units (a second
    sample), the switch as the module took it, and the values 0088 sent
    (its information line). Send me the output.

```
systemd-analyze; systemctl --failed --no-legend; cat /sys/module/ipa/parameters/init_stats_info; journalctl -k -b --no-pager -o short-iso | grep -iE 'stats|smem item|ipa' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

15. If 13 failed: the setting comes out again before anything else (16).
    If 13 worked, it stays for now and 16 is skipped.

16. Arch (via SSH), needs sudo, only under 15's first case. The file
    moved aside (not deleted), for the next start. Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then sudo mv /etc/modprobe.d/pdx245-k16-ipa-stats.conf /home/alarm/.cache/k16/pdx245-k16-ipa-stats.conf.off && ls /etc/modprobe.d; else echo "Not the phone: nothing done"; fi
```

17. Arch (phone's screen). Roadmap 37 k, second half, and 37 b, second
    half: shut down from the phone's menu, pull the cable once the
    shutdown has started, wait 10 seconds, and start the phone with the
    power key, the cable still out. When Plasma's lock screen shows,
    unlock it with the screen on, then plug the cable in. Nothing to
    send.

18. Arch (via SSH). The start time and failed units (a third sample),
    then the rails at this key start. Send me the output.

```
systemd-analyze; systemctl --failed --no-legend; journalctl -k -b --no-pager -o short-iso | grep -E ': at start: ' | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

19. Arch (via SSH), needs sudo. The PMIC's log for this start. Send me
    the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-pon-log.py --save /home/alarm/.cache/k16/pon-2
```

20. Stop. Send the outputs of 14 to 19 and wait for my reply before G.

    Result for 17 to 19 (9 December, 18:18): the power-off and the key
    start were normal; 21.17 s; L2G on in normal mode at this key start
    (off at the cable start); PMIC log: PS_HOLD shutdown, then KPDPWR_N.
    Steps 10 to 16 were done in F2's order (37 e passed at the 16:29 start).

## F2. The restart that did not come back (9 December)

F 12 (restart from the menu, cable in, 16:17) hung after the journal
stopped and before any reset (the PMIC log has no PS_HOLD reset for
it); a forced Power and Volume Up started the phone again. 37 e passed
on that start (0088's line printed; data and a text worked). Until the
hang is found: no restart or power-off from the menu; the emergency
sequence (sync, sysrq s, u, b) restarts without the device shutdown.
Next: unbinding IPA on a running phone, which runs the same
ipa_remove as a restart, with the kernel log live on the laptop and
sysrq w if the command blocks (status.md, 9 December). The key start
of F 17 to 19 waits for a working power-off.

The emergency restart worked (9 December, 17:07; the PMIC log records it
as PS_HOLD with a hard reset type, like a fastboot reboot); its start-up
file phase took 44 s (usually 1.5 s): fsck recovering the journal, since
the sequence did not wait for the read-only remount; next time it waits for
"Emergency Remount complete" before sysrq b. The forced reset after the
hang left the root clean. IPA unbound on the running phone in 1 s, no
reset: its remove path completes on its own. A menu restart with IPA
unbound and initcall_debug on (17:39) got through, after about five minutes
of modem-service stop jobs; the kernel's part ended. Next: the same
restart with IPA bound, photographing the last device line if it hangs.
That restart (17:55, IPA bound, initcall_debug on) got through quickly: the
hang is intermittent, one of three menu restarts (Roadmap Batch IV 37 r).
Parked (Störm, 9 December, 18:09) behind two debug files that print each
device's shutdown on the screen at every start: /etc/tmpfiles.d/pdx245-
shutdown-debug.conf and /etc/sysctl.d/pdx245-console-level.conf. A hang is
met with a forced reset and a photograph of the last lines. The tests go on:
F 17 to 19 (the power-key start), then G.

## G. Tests that can reset the phone or drive a pin

Each needs Störm's go of its own, given after the readings before it.
None writes to storage. Each can reset the phone once; none can loop,
since nothing of it runs at start.

### G 1. L2G hand test, two steps (Roadmap 37 c)

Ratings list (Manual rule), as far as read:

- L2G: PMIC G's LDO 2, asked at 1.704 V (Sony asks 1.7 V,
  `pineapple-asahi-common.dtsi`; 1.704 V is the LDO's next step).
- On L2G in Sony's tree: the panel's vddr (`somc-asahi-display.dtsi`),
  and the PMIC's over-current notifier (`pineapple-qrd.dtsi`,
  periph-6c2; it watches, it draws nothing named).
- The panel's own rating for vddr: not found in any source read. The
  panel is Samsung Display's AMB646FJ01 with Samsung's S6E3FAE driver
  chip (our tree's compatible and Sony's panel file); no data sheet for
  either was found (four searches, 9 December 2026).
- Decision (Störm, 9 December 2026, 3319): where no rating is found,
  Sony's own value stands in. For L2G there is no voltage risk beyond
  Sony's own: the bootloader leaves the rail on for the panel, and the
  test asks the same 1.7 V step again. The risk is the reset seen twice
  on 7 December, with no harm found. So this test is open.

Steps, when open:

1. Arch (via SSH). The test device's files and its present mode. Send me
   the output.

```
ls /sys/devices/platform/l2g-test/ && cat /sys/devices/platform/l2g-test/mode /sys/devices/platform/l2g-test/min_microvolts /sys/devices/platform/l2g-test/max_microvolts
```

2. Laptop. The kernel log streamed live to a file on the laptop, in a
   second terminal, left running (it ends by itself if the phone
   resets). Nothing to send yet.

```
ssh -t arch sudo dmesg -w --time-format iso | tee /home/storm/xperia/k16/l2g-1.log
```

3. Arch (via SSH), needs sudo. Flush the journal to the card first.
   Nothing to send.

```
if [ "$(uname -m)" = aarch64 ]; then sudo journalctl --flush; else echo "Not the phone: nothing done"; fi
```

4. Arch (via SSH), needs sudo. Step (a): the high-power mode alone; no
   voltage, no switch-on. Send me the output, or tell me the phone
   reset.

```
if [ "$(uname -m)" = aarch64 ]; then echo normal | sudo tee /sys/devices/platform/l2g-test/mode; sleep 5; cat /sys/devices/platform/l2g-test/mode; else echo "Not the phone: nothing done"; fi
```

5. Stop. Send 4's output (or that the phone reset) and the last lines of
   the laptop's log, and wait for my reply before 6.

```
tail -n 30 /home/storm/xperia/k16/l2g-1.log | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

6. Arch (via SSH), needs sudo, only if 4 did not reset. Step (b): the
   voltage and the switch-on. The test device sends both when the
   second of its two voltage files is written. Send me the output, or
   tell me the phone reset.

```
if [ "$(uname -m)" = aarch64 ]; then echo 1704000 | sudo tee /sys/devices/platform/l2g-test/max_microvolts; echo 1704000 | sudo tee /sys/devices/platform/l2g-test/min_microvolts; sleep 5; cat /sys/devices/platform/l2g-test/min_microvolts; else echo "Not the phone: nothing done"; fi
```

7. If the phone reset at 4 or 6 and came back: after unlocking Plasma
   with the screen on, 8 and 9. If it did not come back within
   3 minutes: hold Power and Volume Up until it vibrates, then start it
   with the power key, and 8 and 9.

8. Arch (via SSH), needs sudo. What set off the reset: the PMIC's log,
   and the crash store's file names (names only). Send me the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-pon-log.py --save /home/alarm/.cache/k16/pon-l2g; sudo ls /sys/fs/pstore/
```

9. Arch (via SSH). The journal's last 40 lines of the start before.
   Send me the output.

```
journalctl -b -1 -n 40 --no-pager -o short-iso | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

Corrected 9 December (18:30): step 4 first wrote "fast", which this
regulator type does not offer (qcom-rpmh-regulator.c: pmic5_nldo515 maps
the high-power mode to the kernel's "normal"; "fast" is refused), so the
kernel answered "Failed to configure mode: -22" and nothing reached the power
manager. The word is "normal".

Result of (a) (9 December, 18:31, a power-key start, L2G already on in
the high-power mode from the boot chain): "normal" accepted and read back,
no error line, no reset.

Result of (b) (9 December, about 18:38): the first write echoed, then the
phone reset at the second (the voltage and switch-on); nothing reached the
live log or the journal. PMIC log: PS_HOLD with a warm reset type, then
PS_HOLD with a shutdown type, then power-on by the charger (cable in). The
phone came back by itself.

What the results mean (blockers rundown, 2.4): a reset at (a) points to
the power manager failing on any request for this rail; no reset at (a)
or (b) confirms the missing mode; a reset at (b) only leaves the power
manager or this rail and the panel.

Repeat at a cable start (agreed by Störm, 9 December, 18:47; sent
10 December after Störm's "let's get this wrapped tonight"): menu shutdown,
cable pulled, fastboot mode (Volume Up while plugging in), `fastboot
reboot`; L2G's line at start read first (the test print's resource name is
ldog2; qcom-rpmh-regulator.c, the start print, read), and the test goes on
only if L2G reads off. Then (a) and (b) as above, with a conditional stop
between them in place of a mandatory one, the live log in l2g-2.log, and
the PMIC log in pon-l2g-2. Ratings as above (decision 3319 stands).

Result (10 December, 00:34 to 00:36): at this fastboot-reboot start L2G
read "enable 1, mode 7 (normal), voltage 0 mV" at start, so the test
stopped at its condition. The kernel's view afterwards: regulator.12
(vreg_l2g_1p7), state unknown, no users, 1.704 V, mode standby; no
"disabling" line. The RPMh driver starts every rail's state as unknown
(vreg->enabled = -EINVAL; is_enabled returns it), and the regulator core's
unused-rail cleanup treats unknown as off and leaves it (core.c,
regulator_late_cleanup, read). So L2G stays as the boot chain left it, and
part (b) at the key start was Linux's first vote on a rail already on.
The off state at start was seen once (the first K16 start, after the
flash) and could not be reproduced. Closed as not reproducible for now;
the question stays open in blockers rundown 2.4.

### G 2. Modem stop with the step lines (Roadmap 37 f)

No pin or rail is driven by Linux here; the ratings rule does not
apply.

1. Arch (phone's screen). Mobile data off in Plasma. Nothing to send.

2. Arch (via SSH). The remote processors and their states, to name the
   modem's. Send me the output.

```
for r in /sys/class/remoteproc/remoteproc*; do echo "$r $(cat $r/name) $(cat $r/state)"; done
```

3. Laptop. The kernel log streamed live to the laptop, in a second
   terminal, left running. Nothing to send yet.

```
ssh -t arch sudo dmesg -w --time-format iso | tee /home/storm/xperia/k16/stop-1.log
```

4. Arch (via SSH), needs sudo. Flush the journal to the card. Nothing to
   send.

```
if [ "$(uname -m)" = aarch64 ]; then sudo journalctl --flush; else echo "Not the phone: nothing done"; fi
```

5. Stop. Tell me 1 to 4 are done and wait for my go before 6.

6. Arch (via SSH), needs sudo. The stop, by the modem's name. Send me the
   output, or tell me the phone reset.

```
if [ "$(uname -m)" = aarch64 ]; then for r in /sys/class/remoteproc/remoteproc*; do if [ "$(cat $r/name)" = modem ]; then echo "$r"; echo stop | sudo tee $r/state; sleep 10; cat $r/state; fi; done; else echo "Not the phone: nothing done"; fi
```

7. Laptop. The stop's own lines as they reached the laptop before
   anything else (the step lines begin "stop:"). Send me the output.

```
grep -E 'stop:|remoteproc|modem|ipa|qcom_q6v5|smp2p|panic|Oops|SError|watchdog' /home/storm/xperia/k16/stop-1.log | tail -n 60 | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

8. If the phone reset and came back: after unlocking Plasma with the
   screen on, 9 and 10. If it did not come back within 3 minutes: hold
   Power and Volume Up until it vibrates, start it with the power key,
   then 9 and 10. If it did not reset: 9 and 10 as well, and the modem
   is not started again until we have read them.

9. Arch (via SSH), needs sudo. The PMIC's log and the crash store's
   file names. Send me the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-pon-log.py --save /home/alarm/.cache/k16/pon-stop-1; sudo ls /sys/fs/pstore/
```

10. Arch (via SSH). The journal's last 60 lines of the start before (or
    of this start if the phone did not reset). Send me the output.

```
journalctl -b -1 -n 60 --no-pager -o short-iso | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

Result (9 December, 18:48, mobile data off): the stop completed, no
reset; step lines as in the blockers rundown 1.4; secure shutdown answered
after ten tries (decrypt polling); PMIC log unchanged; crash store empty.

### G 3. The next stops (Roadmap 37 f to h, by result), and the CDSP stop (37 m)

Start in place after 37 f (19:00): the modem came up, then the phone reset
(PMIC: PS_HOLD, warm reset). Proposed to Störm: each next stop followed by
a start, with one switch on at a time.
Störm (19:16): option 1, the Roadmap order: 37 g (hand-back), then 37 h
(halt), then the power hold (0091), each stop followed by a start in place
with only that switch on. Asked: 37 m as a CDSP stop and start before 37 g.
Störm (22:32): 37 m's Roadmap line now reads "before 37 g, to show whether a
start after a stop resets the phone for the CDSP too": 37 m is next.

#### G 3a. One stop and one start of the CDSP (Roadmap 37 m), steps 1 to 5

No pin or rail is driven by Linux here; the ratings rule does not apply.
Mobile data stays off, as for 37 f.

1. Arch (phone's screen). Unlock Plasma, screen on. Nothing to send.
2. Arch (via SSH), sudo. Root's file-system check in this start and the one
   before: `for b in -1 0; do echo "start $b"; sudo journalctl -b $b -u
   systemd-fsck-root.service --no-pager -o cat; done | grep -v -e '-- Boot'`
   piped through mask v3.
3. Arch (via SSH), sudo. Whether anything holds the call devices:
   `ls -l /dev/fastrpc* 2>&1; sudo fuser -v /dev/fastrpc* 2>&1`.
4. Laptop. Live log: `ssh -t arch sudo dmesg -w --time-format iso | tee
   /home/storm/xperia/k16/cdsp-1.log`.
5. Arch (via SSH), sudo, guarded: `sync; sudo journalctl --flush; sync`.
6. Stop: outputs of 2 and 3 read, and Störm's go, before the CDSP stop.

Results of 2 and 3 (22:40): in both starts e2fsck recovered root's journal
and cleared nine orphaned inodes (deleted files still held open, owned by
Android app user IDs and user 1000), then clean. /dev/fastrpc-adsp is held
by hexagonrpcd; nothing holds /dev/fastrpc-cdsp or /dev/fastrpc-cdsp-secure.
Go given (Störm: yes to 3774). Next, sent 22:42: unlock; live log (if not
running); sync and flush; the stop by the name cdsp, then `cat` of the state
after 10 s; the stop's lines from cdsp-1.log; the PMIC log (pon-cdsp-1) and
the crash store's names; the journal's last 60 lines only if the phone
reset; the loop-device check (Waydroid's state; how many loop devices; the
first 12 backing files, masked); then a stop before the start.

Result of the stop (22:48:19, mobile data off): remoteproc2 offline; no
reset. Step lines: stop request 0; bandwidth hold taken, first shutdown
call 0 (15 ms); dtb shutdown 0; bandwidth released, memory unmapped;
unprepared (handover 0); done 0; "stopped remote processor cdsp", 17 ms in
all. PMIC log unchanged (newest still the 19:00 warm reset); crash store
empty. Loop devices: 49, backed by /usr/lib/droidloom/images/images/ and
the APEX files under /system/apex and /system_ext/apex: Droidloom's
container, not Waydroid's (waydroid-container inactive).
Next, sent with Störm's go: a fresh live log (cdsp-2.log); sync and flush;
the start by the name cdsp, state after 20 s; 2 minutes' watch; the start's
lines; PMIC log (pon-cdsp-2) and crash store; the journal only if reset;
the call devices; whether Waydroid is installed; then a stop.

Result of the start (22:54:39, mobile data off): running after 20 s; no
reset in the 2-minute watch. Powering up 22:54:39.22; firmware
qcom/sm8650/sony/asahi/cdsp.mbn booted; "remote processor cdsp is now up"
at 22:54:39.80 (0.58 s); GLINK edges (rpmsg_ctrl, QRTR, FastRPC with
compute banks 1 to 8 and 12 to 14) probed; /dev/fastrpc-cdsp and
-cdsp-secure recreated at 22:54. "no reserved DMA memory for FASTRPC" is
an information line (the node has no memory-region; fastrpc.c line 2571).
PMIC log unchanged; crash store empty. Waydroid: no package, no units, no
folders.

Meaning (inferred): a start after a stop works through the same driver and
start path for the CDSP, so the modem's restart reset lies on the modem's
side (IPA, its own memory, its handshakes, or its firmware). 37 g, 37 h and
37 s stand. Correction to the note before G 3a's start: the hand-back
switch is one for every processor of this driver, but it skips shared
regions (the CDSP's) and the ADSP has none, so in practice it acts on the
modem only (qcom_pas_unassign_memory_region read).

#### G 3b. Modem stop with the hand-back on, then a start (Roadmap 37 g)

Sent 9 December after Störm's records of 22:58: unlock; a fresh live log
(g-1.log); the switch set to Y and read back; sync and flush; the modem
stop (10 s); the stop lines (including any "unassign memory" failure); a
conditional stop (on only if no reset, offline, "assigned memory taken
back" and "done, returning 0" with no failure line); sync and flush; the
start (20 s); 2 minutes' watch; the start lines; PMIC log (pon-g-1) and
crash store; the journal only if reset; the switch and device states; then
a stop.

Result (23:03, mobile data off): the switch read back Y. The stop reset
the phone; it came back by itself. Lines that reached the laptop: IPA
"received modem stopping event" 23:03:06.97; stop request 0 at 23:03:07.29;
bandwidth hold, first shutdown call -22, then retries 1 to 8 each -22, the
last at 23:03:08.22; nothing after. In 37 f the tenth call (retry 9)
returned 0 at the same point. PMIC log: one new record, PS_HOLD with a warm
reset. Journal: last line the flush at 23:02:53. After the start: switch N,
modem running, mobile data disconnected. No Waydroid launchers left (0).

Meaning (inferred): the switch is read in one place only (the hand-back
after "unprepared"; qcom_q6v5_pas.c line 488), so everything up to that
point ran as in 37 f, and the lines between retry 9 and the hand-back (a
few milliseconds) did not reach the laptop before the reset. So the
hand-back itself, the SCM call that returns the modem's three regions to
Linux, most likely reset the phone. One run only. 37 g's question (does the
hand-back cure the start reset?) stays unanswered; the switch stays off.

#### G 3c. Modem stop with the channel halt on, then a start (Roadmap 37 h)

Sent after Störm's message of 23:08, in G 3b's form, with the halt switch
(/sys/module/ipa/parameters/modem_channel_halt); its own lines are
"halting modem channels 0x..." and "modem channels halted", at IPA's
modem offline event, after the stop completes (ipa_modem.c read).

Result (23:14 to 23:16, mobile data off): the switches read back power
hold N, halt Y, hand-back N. The stop completed, no reset: "stop: done,
returning 0" 23:14:12.959; IPA's modem offline event; "halting modem
channels 0x000001ff" (channels 0 to 8); "modem channels halted" 2 ms later;
"stopped remote processor modem". The start at 23:16:45 reset the phone
about 12 s after the command (Störm); it came back by itself. PMIC log: a
new PS_HOLD with a warm reset. Journal: last line the start command
(sudo tee on remoteproc0's state). The start's lines (step 3905) were not
sent; asked for again. Afterwards all three switches N, modem running,
mobile data disconnected.

Meaning: the halt is harmless at the stop and does not by itself stop the
start reset.

#### G 3d. Modem stop with the power hold on, then a start (Roadmap 37 s)

Sent after Störm's message of 23:20, in G 3b's form, with
/sys/module/ipa/parameters/modem_power_hold; its lines are "power held for
the modem from its <event> event" and "power held for the modem released:
<reason>" (modem offline; QMI handshake complete) (ipa_modem.c, ipa_qmi.c
read).

37 h's start lines (sent 23:32): powering up 23:16:45.92; firmware
qcom/sm8650/sony/asahi/modem.mbn; IPA's starting event; 5.5 s later the
modem's GLINK edge (rpmsg_ctrl), IPA's running event and "now up" at
23:16:51.42; nothing after; the reset about 6 s later.

Result of 37 s (23:25 to 23:28, mobile data off): switches power hold Y,
halt N, hand-back N. The stop completed, no reset: hold taken at the
stopping event 23:25:21.12; the secure shutdown -22 ten times, 0 at
retry 10 (23:25:22.56); "done, returning 0"; offline event; hold released
("modem offline"). The start at 23:27:47.20: hold taken at the starting
event; GLINK edge, running event and "now up" at 23:27:53.70; nothing after;
the reset about 18 s after the command (about 11 s after "now up"). PMIC
log: a new PS_HOLD with a warm reset. Journal: last lines the start's own
(23:27:47). Afterwards all switches N, modem running, mobile data off.

Meaning: the power hold alone does not stop the reset either. In both
starts no QRTR channel (glink-edge.IPCRTR) opened before the reset, where
the CDSP's opened 1 ms after "now up"; whether the modem's first start
opens it later is not known yet (inferred from absence). Two read-only
reads sent: the unfiltered end of s-1.log (did the kernel go silent after
"now up"?) and the kernel lines after this start's first modem start.

Reads (23:39): s-1.log ends at "now up" (23:27:53.70); no line in the
11 s to the reset, but none was due (healthd's next at 23:28:24; display
error bursts irregular): inconclusive. The first start's 40 lines ended at
23:28:36, before the modem came up: the window was too narrow.
Störm: finish the modem stop now with the two follow-ups (halt and hold
together; a restart without user space's part); if they do not find the
cause, park it.

#### G 3e. Modem stop with the halt and the power hold both on, then a start (37 t)

Sent with Störm's go, in G 3b's form; the journal step dropped (it added
nothing in G 3b to G 3d). Before it, read-only: the modem's own lines from
this start's first modem start, and whether ModemManager, gnss-bridged,
GeoClue and the three helpers are running.

The second follow-up as first proposed (a start with the modem's services
stopped) cannot work: modem-start waits for QRTR services 14 (rmtfs), 4096
(tqftpserv) and 227, 228, 230 (sony-modem-qmi) before starting the modem,
which looks for them while it boots (modem-start read whole). Proposed to
Störm instead (37 u): with the modem stopped, stop ModemManager and
gnss-bridged, restart rmtfs, tqftpserv and sony-modem-qmi fresh, then start
the modem, switches off: the state at boot. pdx245-modem has no stop
action, and rmtfs no longer stops the modem when it exits (no -s since
1 December), so none of this stops or starts the modem by itself.

Reads (23:50): this start's first modem start (23:28:31) came up in 6 s
and opened its QRTR channel (glink-edge.IPCRTR, qcom_smd_qrtr) 0.4 ms
after "now up". ModemManager, gnss-bridged, geoclue, rmtfs, tqftpserv and
sony-modem-qmi all active.

Result of 37 t (23:47 to 23:55, mobile data off): switches hold Y, halt Y,
hand-back N. The stop completed, no reset: hold taken at stopping;
shutdown 0 at retry 10; done 0; offline event; channels 0x000001ff halted;
hold released ("modem offline"). The start at 23:54:35.55: hold taken at
starting; "now up" at 23:54:40.76 (5.2 s); no QRTR channel; nothing after;
the reset 11 s after the command (Störm). PMIC log: a new PS_HOLD with a
warm reset. Afterwards all switches N, modem running.

Meaning: the halt and the hold together do not stop the reset. In every
restart (37 h, 37 s, 37 t) the modem reaches "now up" but never opens its
QRTR channel, which the first start opens at once; the reset follows 6 to
11 s after "now up" (inferred from the lines present and absent).

#### G 3f. Modem restart as at boot (Roadmap 37 u, agreed by Störm in the Roadmap)

pdx245-modem.service, pdx245-sar.service and msm-modem-uim-selection (by its
pdx245.conf) all have Requires= on the helpers or on pdx245-modem, and
systemd stops or restarts a unit when a unit in its Requires= is explicitly
stopped or restarted (systemd.unit, Requires=; whole-page fetch, read as a
summary). So restarting tqftpserv, sony-modem-qmi and rmtfs also restarts
pdx245-modem, whose modem-start finds the modem offline, waits for the
five QRTR services and starts it, then the SAR state and the SIM selection
run again: the order at boot. Steps: the stop as before; a conditional
stop; ModemManager and gnss-bridged masked for this boot only and stopped
(systemctl mask --runtime --now), so nothing activates them again; sync;
the three helpers restarted (the modem starts by itself); 20 s, state;
2 minutes' watch; the start lines; PMIC log (pon-u-1); the states and
pdx245-modem's own lines; then a stop before ModemManager and gnss-bridged
are given back (a reset clears the runtime masks by itself).

Result (10 December, 00:04 to 00:08, mobile data off): switches all N.
The stop completed, no reset (shutdown 0 at retry 10; done 0; offline
event). ModemManager and gnss-bridged masked for the start and stopped
(both inactive). The helpers restarted at about 00:07:47; the boot script
started the modem: powering up 00:07:48.11; IPA's starting event; GLINK
edge, running event and "now up" at 00:07:53.39 (5.3 s); no QRTR channel;
nothing after; the reset about 11 s after the command (Störm). PMIC log: a
new PS_HOLD with a warm reset. Afterwards (new start): modem, adsp and
cdsp running; ModemManager, gnss-bridged, rmtfs, tqftpserv,
sony-modem-qmi, pdx245-modem and pdx245-sar active; msm-modem-uim-selection
inactive (a one-shot; its unit not read); pdx245-modem "modem started".

Meaning (inferred): with nothing in user space talking to the modem and
its helpers fresh, as at boot, the restart still resets the phone at the
same point. User space is ruled out; the cause lies in the kernel or the
firmware. As Störm decided (23:39), the restart reset is parked.

Agreed order (Störm, 9 December 2026, 3318): f first; if f resets, the
next stop is made with the power hold on; g and h only once a stop
completes. The CDSP stop (37 m, agreed 3321) is proposed to run straight
after f if f resets, since it decides whether the modem's own switches
are worth the resets. Written in full once G 2's result is read. The
switches, each set at run time with no restart:

- power hold through the stop: `/sys/module/ipa/parameters/modem_power_hold`;
- channel halt after the stop: `/sys/module/ipa/parameters/modem_channel_halt`;
- memory hand-back: `/sys/module/qcom_q6v5_pas/parameters/reclaim_at_stop`.

### G 4. Camera pins read back (Roadmap 37 i)

Ratings list (Manual rule), from the blockers rundown 3.2a (SLG51000
data sheet 3.11, read whole):

- The select line (PM8550VS, unit 3, GPIO 4, power source 1,
  push-pull, low drive) into the chip's CS: absolute -0.3 V to VDD +
  0.3 V; operating 0 V to VDD; high from 0.9 V; low before VDD rises
  and before it falls.
- The chip's VDD: not known which rail; if it is missing, a high select
  line is outside the rating.
- The converter's enable (PM8550VE GPIO 8): the converter's part and
  rating are not known; it has been driven high before on K15a.

The script mode for it, `pdx245-campmic-test.py readback`, was written
on 9 December (checked against stand-ins only): with the pin driver's
switch on, the select line is held low for 1 s, raised once, its pad
level read, one scan made (and 0x1109 and 0x1115 read if the chip
answers), and taken low again; then the converter's enable is raised,
read and taken low. Reads only on the bus, as agreed in 3225.

1. Arch (via SSH), needs sudo. Load the chip's driver once. With 0089 it
   holds the select line low, raises it, waits 10 ms and reads the chip;
   if the chip does not answer it takes the line low again and says so.
   Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then sudo modprobe slg51000-regulator; echo "modprobe returned $?"; else echo "Not the phone: nothing done"; fi
```

2. Arch (via SSH). The driver's lines from this start. Send me the
   output.

```
journalctl -k -b --no-pager -o short-iso | grep -i slg51000 | sed -E 's/\\x2d/-/g; s/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/(id)/g; s/([0-9a-fA-F]{2}\\?[:_]){5}[0-9a-fA-F]{2}/(addr)/g; s/enx[0-9a-fA-F]{12}/enx(addr)/g; s/fe80::[0-9a-fA-F:]+/(ipv6)/g; s/([0-9]{1,3}\.){3}[0-9]{1,3}/(ip)/g; s/[0-9]{14,}/(num)/g; s/SHA256:[A-Za-z0-9+\/]{43}/SHA256:(key)/g; s/\b[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+){2,}\b/(name)/g'
```

3. If 2 shows the chip's IDs: stop here and send them; the camera work
   goes on from there, not with 4 to 9.

4. Arch (via SSH), needs sudo. The pin driver's read-back switch on.
   Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then echo 1 | sudo tee /sys/module/pinctrl_spmi_gpio/parameters/read_back_outputs; else echo "Not the phone: nothing done"; fi
```

5. Arch (via SSH), needs sudo. The script's reading-only check. Send me
   the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-campmic-test.py check
```

6. Stop. Send 1 to 5 and wait for my go before 7.

7. Arch (via SSH), needs sudo. The read-back. Send me the output.

```
sudo python3 /home/alarm/.cache/k16/pdx245-campmic-test.py readback
```

8. Arch (via SSH), needs sudo. The switch off again. Send me the output.

```
if [ "$(uname -m)" = aarch64 ]; then echo 0 | sudo tee /sys/module/pinctrl_spmi_gpio/parameters/read_back_outputs; else echo "Not the phone: nothing done"; fi
```

What the results mean (blockers rundown, 3.4 and 3.2a): the select line
reading low while driven high is cause 1 (the pad cannot drive high);
high with the chip silent leaves cause 2 (VDD missing) or worse, and
G 5 comes next; the chip answering ends the blocker's first part.

Result of 1 and 2 (10 December, 00:40): modprobe returned 0; "Found chip
selector property"; "Failed to read the MIN register"; "Failed to init
regulator(-6)"; "probe failed (-6); select line taken low". The chip at
bus 16, address 0x75 did not answer while the line was driven high (-6,
ENXIO, as the I2C controller reports an address not acknowledged;
inferred), and 0089 took the line low again. No IDs, so 4 and 5 follow.

Result of 4 and 5 (00:44): read-back switch 1. The check: bus 990000.i2c
is i2c-16 (pins 72 and 73, i2chub0_se4); the chip device 16-0075 present,
no driver bound; the select line (PM8550VS unit 3, GPIO 4) an output, low,
push-pull, low drive, power source 1, pull-down 10 uA, GPIO line free; the
converter enable (PM8550VE unit 8, GPIO 8) an output, low, held by
cam-pmic-vin7-regulator, which is disabled with no users. Go for 7 and 8
given, with the check run again after.

Result of 7 and 8 (00:49): select line driven low 1 s, pad 0; driven
high, pad 1 after 20 ms; one scan with it high: no address on i2c-16
answers, the chip at 0x75 neither (error 6, ENXIO); still high, pad 1;
low again, pad 0. Converter enable low 0, high 1, low 0. Restored: the
converter's regulator bound again, disabled, no users. Read-back switch
0. The check after: both pins outputs and low, now with their input
buffer on as well (left by the read-back; inferred harmless).

Meaning: the pad drives the select line high, so cause 1 is ruled out;
with the line high the chip and every other address on its bus stay
silent. G 5 (37 j) follows, by its own condition.

### G 5. Camera chip test with L1B on (Roadmap 37 j)

Ratings list, as far as read:

- L1B: PMIC B's LDO 1 at 1.8 V, high-power mode from registration (our
  tree), as Sony's.
- On L1B in Sony's tree: camera 0's gyro supply ("cam_gyro",
  `pineapple-camera-sensor-asahi-common.dtsi`) and the PMIC's
  over-current notifier (periph-1c1).
- The gyro part: not named in any source read. Sony's tree names camera
  0 as module SEM52BC0 (sensor ID 0x0888) and its supply "cam_gyro",
  powered second in Sony's order, 1 ms after the camera power chip's
  select line and before the module's 1.8 V I/O rail.
- Decision (Störm, 9 December 2026, 3319): Sony's 1.8 V stands in for
  the rating. One difference from Sony remains, in the order rather than
  the voltage: here the gyro's supply comes on without the module's I/O
  rail, which needs the camera power chip working. Whether that matters
  for this part is not known (inferred: small, and only for as long as
  the test holds the rail on). For Störm before this test.
- Decision (Störm, 9 December 2026, 3350 d): L1B stays off for G 4.
  This test runs only if G 4 reads the select line high with the chip
  silent, in this order: select line low; L1B on; select line high;
  one scan; select line low; L1B off. L1B before the select line keeps
  the chip within its rating whichever rail is its VDD; the gyro has
  power without its I/O rail for about a second (accepted).

The steps follow G 4's result.

Correction (10 December): 0077's own message gives the chip's VDD as 2.8
to 5.0 V (SLG51000 data sheet, revision 3.11), so L1B at 1.8 V cannot be
its VDD, and the sentence above that L1B before the select line keeps the
chip within its rating whichever rail is VDD does not hold. If VDD is
missing, a high select line is outside the rating with or without L1B;
what limits it is that the line is raised once and briefly (3225), as in
G 4. What 37 j asks is whether something on the chip's bus or select path
depends on L1B (inferred). Sent with that said, for Störm to accept or
stop: L1B on, the read-back script, L1B off, in one command so the gyro's
supply is on for about 2 s; the script also raises and lowers the
converter enable after the select line is low, as in G 4.

Result (10 December, 00:57, Störm ran it after 4176, taken as accepting
the correction): L1B at this start "enable 0" (off). Read-back switch 1.
L1B asked at 1.8 V (both files echoed 1800000); the read-back: select
line low 0, high 1 (20 ms and after the scan), low 0; one scan with it
high: no address on i2c-16 answers, the chip ENXIO; converter enable 0,
1, 0; restored. L1B's file set to 0. Afterwards: read-back switch 0;
vreg_l1b_1p8 disabled, no users (the kernel now knows its state). Live
log: no regulator error line around the test (00:57:30 to 00:57:38),
only a display error burst, one haptics workqueue warning and the
converter regulator's rebind.

Meaning: L1B on does not wake the chip. G 4 and G 5 together: the select
line is high at the pad and the chip, and every address on its bus, stays
silent with or without L1B (blockers rundown 3.5, results added).

## H. What is not covered here

- Roadmap 37 l and 37 n to p (the go/stop review, the error review
  with 0081 and 0082, further crash tests, fix sub-images) and status
  suppression on endpoint 2: after the tests above.
- The CDSP-stop diagnostic (35 i review, 4): agreed as Roadmap 37 m;
  its steps follow G 2's result (G 3).
- Sub-images K16A to K16C: their own instructions.
