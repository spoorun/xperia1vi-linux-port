# Drafts for kernel K15 (Roadmap 34), not yet agreed

Authors of this note: Störm (spoorun), including assistance from Claude,
5 December 2026.

Seventeen draft patches for the next kernel, K15: thirteen written
overnight on 5 December 2026 for the rundown in `docs/k15-rundown.md`,
0062 the same morning and 0063 to 0065 the same afternoon, each after
Störm's answers. None has been built into a kernel or run on the phone.

Since 5 December 2026 (afternoon) the files are exported from the work
branch on Linux 7.3.7, the base agreed for K15. They apply on plain Linux
7.3.7 after the series in `patches/linux-7.3.5/` (0001-01 to 0048)
without 0001-10, which 7.3.7 already carries in mainline's form:

    git am $(ls patches/linux-7.3.5/*.patch | grep -v 0001-10) patches/k15-drafts/*.patch

0001-09 stays for now: 0029 (the panel's vddr supply) is written on top
of it, so it cannot simply be left out.

Each touched file was compiled on its own (clang 18, W=1) and the device
tree was compiled and checked against the kernel's bindings
(`make CHECK_DTBS=y`); a whole kernel has not been built. Numbers follow
on from 0048, so that agreed patches can move into `patches/linux-7.3.5/`
unchanged.

| No. | What | Roadmap |
|---|---|---|
| 0049 | Modem stop: hold the crypto path's bandwidth vote from the first shutdown call to the last, as Sony's kernel does | 34a |
| 0050 | Binding: the repeater's eUSB slew property | 34b |
| 0051 | Repeater driver: write the eUSB slew from the device tree | 34b |
| 0052 | Test only: repeater switch back to the earlier tuning, and a log line of the values in use | 34b |
| 0053 | Vibration driver: no sleeping in the playback call (the "scheduling while atomic" fault) | 34d |
| 0054 | GPR: frame checks and a port release that waits (Halhadus, marble-call-audio, unchanged) | 34g |
| 0055 | Microphones: 40 ms mute at start and the high-pass filter back to 4 Hz after 300 ms, as Sony's driver | K15 general |
| 0056 | Kernel settings: release name -sm8650-k15, clock driver built in, SLG51000, test regulator driver | K15 general, 34f |
| 0057 | Device tree written in our own form; same tree as K14d apart from four regulator names | Batch V 7 |
| 0058 | Device tree: headphone codec PX supply line, headphone threshold 75 mV | 34c |
| 0059 | Device tree: repeater tuned as Sony's build tunes it | 34b |
| 0060 | Device tree: NFC controller | 34i |
| 0061 | Device tree: camera power chip (SLG51000) | 34f, 34n |
| 0062 | Device tree: L2B and L14B at Sony's 3.3 V (3.296 V, the nearest step) | 34r |
| 0063 | Device tree: the cameras' two control buses on, with Sony's pin settings, and the eleven PM8010 outputs Sony's camera file names as supplies | 34f |
| 0064 | Device tree: video codec (Iris) on, with the name of Sony's firmware file | 34u |
| 0065 | Kernel settings: AT24 EEPROM driver as a module (camera calibration memories) | 34p, 34f |

`sm8650-sony-xperia-asahi-pdx245.dts` here is the device tree these
patches produce, for reading.

Checked on Linux 7.3.7 as well (5 December 2026): the series and these
drafts rebase onto v7.3.7 without conflict; 0001-10 falls away there,
because 7.3.7 carries mainline's own form of it; the compiled device tree
is the same as on 7.3.5; the touched driver files compile.

Sony's device tree source named in the patch messages was corrected on
5 December 2026 from 96a3b46 to 1251ce7 (branch 69.2.A.2.xxx, "add
69.2.A.2.59 device tree"): the files read were always that branch's;
96a3b46 is the head of another branch, without this phone's files. The
header of the device tree (0057) now says "which this port's kernels up
to K14d used", as agreed.

0054 is Halhadus's patch from https://github.com/Halhadus/marble-call-audio
(commit 8016413, GPL-2.0), carried with its author, message and sign-off
unchanged. The others are ours and carry no Signed-off-by: the kernel's
rules for assisted work (Documentation/process/coding-assistants.rst)
leave that line to the person who submits.
