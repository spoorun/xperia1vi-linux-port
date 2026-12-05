# Linux 7.4: what changes for the Xperia 1 VI port

Störm (spoorun), including assistance from Claude. Written 5 December 2026.

Störm asked (5 December 2026, 12:16) for the changes Linux 7.4 brings to be
recorded and explained, with any benefits for later. K15 stays on 7.3.7
(agreed the same day); this file is the list to work from when the port
moves to 7.4.

## How this list was made

- Linux 7.4 is not released. The newest test release is 7.4-rc5
  (fe6ff8d5d, 29 November 2026), so this list can still grow, and a fix
  listed here can still be changed or dropped before the release.
- The full list of changes between Linux 7.3 (c03c1a14507d) and 7.4-rc5
  was taken from torvalds/linux: 22,200 changes, not counting merges.
- Each change was compared, by its title, with the 4,178 changes that
  the stable series added between 7.3 and 7.3.7. 18,018 of the 7.4
  changes are not in 7.3.7. Only those are listed below: the rest
  reach K15 through 7.3.7 already.
- Changes were sorted by the files they touch. For about one change in
  five the file list was not at hand, and the title was used instead.
  A change with an unusual title can be missing from a section.
- The summaries of the pull requests (453 merges by Linus Torvalds) were
  read for the scheduler, arm64, memory, power, networking and build
  parts. The single changes named below were read as commit messages,
  not as code, unless a line says otherwise.
- "Stable" marks a fix that carries a request for the stable series. It
  is likely to reach a later 7.3.x, and so the port, without moving to 7.4.

## Short answer

Nothing in 7.4-rc5 is needed for K15. The gains for this phone are
mostly in three places: power use when idle, the graphics driver's
handling of sleep, and the camera and video drivers. The move also has
costs: seven places where the port's own patches or device tree have to
be reworked (last section).

## Counts (changes in 7.4-rc5 that 7.3.7 lacks)

| Area | Changes |
|---|---|
| Scheduler | 139 |
| arm64 (not device trees) | 135 |
| Qualcomm device trees | 246 (9 touch SM8650 or its power chips) |
| Memory management | 567 |
| Wi-Fi, all drivers and core | 507 (38 touch ath12k or its shared code) |
| Bluetooth | 123 (5 touch the Qualcomm serial driver) |
| Graphics, all drivers | 2,266 (about 70 in the Qualcomm driver) |
| Sound (ASoC) | 546 (58 in Qualcomm's drivers and the codec families this phone uses) |
| USB | 181 |
| UFS storage | 40 |
| Video unit and camera (Iris, CAMSS) | 40 |
| ext4 | 143 |

## The parts Störm named

### ath12k (the WCN7850 Wi-Fi driver): 38 changes

- Country setting: the driver no longer sends the country to the chip
  again at registration when it has not changed (8ab8a5ee16b2), reads
  the pending country under the right lock (04497f2a7721), and reads
  the regulatory domain without the networking lock (a38a54c10692,
  with the core change 8ccf97e5f67b). The first two were tested by
  their author on WCN7850. Benefit: fewer races and less delay in the
  country and scan path. This is the area of the slow first scan (34e),
  but none of these names that fault, so no claim that it fixes it.
- Memory handed to the chip's firmware is aligned to 64 KB
  (f7f05c443361); the message says unaligned pieces can make the
  firmware crash. Benefit: one possible cause of firmware crashes
  removed.
- Receive buffer ring sizes set per memory profile, and a larger default.
- New counters in debugfs for dropped and failed frames. Useful when
  chasing a Wi-Fi fault.
- "calibration-variant" read from the device tree (06cca100ad08). The
  port's tree does not set one today; a later tree could name the
  phone's own calibration file that way.
- The rest serve other chips (IPQ5332 access points, Surface laptops) or
  are tidying.

### hci_qca (Bluetooth over the serial line): 5 changes

- After a failed reopen of the serial port the driver no longer uses it
  (45e28b01e4d0), and two fixes in the serial layer under it: flush and
  send no longer run at once (ee43bade37c4), and a use-after-free on
  unregistering is closed. Benefit: fewer crashes when Bluetooth is
  switched off and on or the phone sleeps. The flush fix is marked
  for stable; the first is not.
- One change is for another chip (QCA2066), one is for crash dumps.
- Bluetooth core: receive handling for serial chips moved into the
  core, and a new "security level changed" event for the settings
  layer. No direct gain for this phone.

### msm (display and Adreno graphics): about 70 changes

- Graphics unit and sleep: the records used to switch between tasks are
  now cleared across sleep (034b2e10481f; marked as a fix for the code
  the Adreno 750 uses), the check before the graphics controller shuts
  down waits for the whole unit (575c09d24b6b), and a bandwidth vote
  left from start is dropped (0989920b0904). Benefit: fewer graphics
  faults after waking, and less power held at idle. These are fixes, so
  they may reach 7.3.x.
- Frequency scaling records idle time from the moment the unit goes
  idle (393dc23e4104). Benefit: the scaling follows load more closely.
- Large pages for graphics buffers (bbe4401e118c); its author measured
  more than twice the speed in one photo-editing test that was held
  back by page handling. Benefit: faster buffer set-up, mostly for
  heavy programs.
- Hang detection that checks whether the unit still makes progress
  (older Adreno generations in this release).
- DisplayPort: hot-plug handling put in one queue (62c6146e5fde) and
  the first parts of several screens on one port (MST). Benefit for
  video out over USB-C, which the port has not switched on yet.
- New power-saving feature "CLX", for Adreno 8xx only. Not this phone.
- Buffer handling fixes (five of them close faults reachable from
  programs).

### arm64: 135 changes

- Big-endian kernels removed. No effect.
- Per-CPU operations that no longer switch preemption off. A small
  gain in responsiveness under load.
- More random bits in program addresses by default (28 bits with 4 KB
  pages). A security gain.
- Page clearing through the common routine.
- Groundwork for bringing CPUs up in parallel at start (not switched
  on yet).
- One fix for CFI in kexec (b059e957d07b). The port does not use kexec.
- The rest is for servers and confidential computing.

### Scheduler: 139 changes

- Shorter waits for tasks that ask for short time slices, and a timer
  fix for repeated picks of the same task. Benefit: a program that
  asks for short slices gets the CPU sooner under load. Few programs
  ask today, so the gain depends on the desktop and sound server
  doing so.
- Idle CPUs of equal depth are picked at random instead of always the
  same one. Spreads wake-ups across cores.
- Idle time is no longer counted twice after a tickless idle period.
  Benefit: correct CPU-use figures.
- Frequency governor: starting it is now locked against a change of
  its rate limit.
- Work continues on "proxy execution" (a task holding a lock borrows
  the waiting task's priority). Not switched on.
- The rest is for virtual machines, servers with several memory nodes,
  and other makers' CPUs.

## Other parts that touch this phone

### Power when idle

- The main clock controller is tied to its power rail, so the rail can
  drop once no clock is in use (23d9b62d602e, with the device tree
  change 108a8d51fba8). Benefit: lower power in sleep.
- CPU idle: power domains now start as "off" in the idle mode that
  SM8650's device tree is written for (6d3080bfe007), so the deepest
  idle state is not held back by a wrong starting state.
- Bus bandwidth votes are read back at start instead of being set to
  the maximum (11a44c6087c6). Benefit: unused buses stay off from the
  start.
- Suspend: USB-C plug messages are no longer acted on while devices
  are still asleep (c7c56b6ec077). This matters once the USB switch
  chip for video out is described, because that chip sits on a bus
  that sleeps.

### Heat

- Temperature sensor limits widened to the hardware's range
  (eca1247443d4), which stops a storm of alarms when a limit above
  120 °C is set.
- A new way for the kernel to ask the modem and other processors to
  cut their heat (2ff581c2185c). In this release it is set up for
  other chips, not SM8650. A later release may add it; it would let
  the phone throttle the modem when hot.

### Storage (UFS)

- A deadlock between clock scaling and management commands is fixed
  (2327df6d2a29), plus fixes for double completion on errors and for
  the interrupt set-up after a controller reset (b3da73f09499).
  Benefit: fewer stalls. The port does not write to the internal
  drive, but it reads it.

### USB

- Network-over-USB (the link SSH uses): four fixes, among them a
  use-after-free (314670251306) and a check of packets from the host.
  All four are marked for stable.
- A fix for a gadget the computer never sees after start
  (39fbb9ba8831) is for controllers that report cable power through a
  path this phone's controller driver does not use (checked in the
  7.3.7 code). No effect expected.
- The Qualcomm USB driver leaves the transceiver to its own code in
  host mode (be7b1c68cd3e), which lets the transceiver switch off in
  sleep.

### Sound

- 24-bit sound is now sent to the processor in a 32-bit container
  (feb416ba626e, marked for stable), and several fixes for buffer
  handling in the playback path.
- The sound processor address is no longer fixed to one processor
  (d3ad9ee48425). Made for another chip, but it changes the same code
  the voice call patches (35b) touch.
- Speaker amplifier (CS35L45): two new features, power management
  that follows the signal level (0ad64fbbb7ed) and a one-wire link
  that keeps several amplifiers in step. Whether Sony uses either on
  this phone's two amplifiers is not checked.
- SoundWire: the interrupt is switched off before the clock is gated
  (6c067677192f).

### Video unit and cameras

- Video unit (Iris): it tries the newer firmware generation first and
  falls back (a9ff61527805); a firmware name in the device tree still
  wins, so the K15 plan holds. Power-off order fixed (9cfae7726a9a).
  Multi-slice encoding and frame-rate listing fixes.
- Camera bus: the driver now sets the bus clock to the rate its
  timings were made for (fa1eb3af12fa), and always allows the sensor
  to hold the clock line.
- Camera receiver: a new driver for the camera's physical link
  (2bc7bb2b8e68) and a new way to describe it (0ee6c8a921b1). The old
  description still works. Sensor nodes written after the move should
  use the new form.

### Modem link

- Name service: local services keep being told after one failed send
  (d5b89d55a322). A fix, not marked for stable.
- Data path (rmnet): three clean-ups of locking. No change in use.

## Costs of moving the port to 7.4

1. Modem restart fix (draft 0049): the helper functions it calls were
   removed (3eda4fa73e30). The patch has to be rewritten on the new
   interface. This also sets the form in which it can go upstream.
2. Device tree: the PCIe part for the Wi-Fi chip moved to a child node
   and the wake line's polarity was corrected (c51818ded215,
   6ade8b5856b6); the "bus-id" property was dropped from the power
   chips' bus (0ba1e23cf0a9). The port's tree has to follow.
3. Device tree: the main clock controller gains a power domain
   (108a8d51fba8). No change in the port's tree, but sleep has to be
   tested again.
4. Panel driver (the port's own): every panel now carries a bridge
   object and the old helper calls are marked as outdated
   (b7797081ccfe). The driver has to be checked against the new calls.
5. Voice call patches (35b): the code they touch changed (see Sound).
6. Power chip helpers: sub-devices are now created through a new call
   (6e19e5d699f3), and the USB repeater driver was moved to it. The
   port's repeater patch (draft 0051) has to be re-applied on the
   changed driver.
7. Graphics: the driver now decides by itself whether the graphics
   unit and the display are one device or two. On this phone the
   result should be as before; to be read at the first start.

## Sources

- torvalds/linux, tags v7.3 and v7.4-rc5; gregkh/linux, tags v7.3.5 to
  v7.3.7 (git history and commit messages).
- The lists behind this file were made with the scripts and files kept
  with the build work (walk74.py, q74.py, all74.tsv); they are not in
  this repository.
