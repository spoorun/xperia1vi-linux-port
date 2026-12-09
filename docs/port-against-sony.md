# The port against Sony's, whole: what there is to compare (Roadmap 36 d)

Written 8 December 2026, evening, while Störm was out. Störm (spoorun),
including assistance from Claude.

Störm, 19:34: "What exactly is there to compare? List each thing (pins,
voltage, states, endpoints, supplies, buses, kernel code?" and the
Roadmap's 36 d, "Complete rundown port against Sony and linux-perpetua
(data paths but double check voltages, buses, pins, switches etc...)".

Reading taken of that: first the full list of what can be compared, with
how far each has been compared, stated plainly; then every comparison
that could be made by machine this evening, made; then what is left, in
the order it bears on the blockers. Nothing was changed on the phone.

## 0. Short answers

- Was the earlier rundown complete? No. `docs/dt-compare-sony.md`
  (6 December) compared two things for the whole phone: every pin's pull
  (and the drive strength of the pins we describe) and every supply
  rail's voltage limits. Its own header names what it leaves out. The
  topic rundowns (microphones, headphones and headset, L2G, the modem
  stop, start-up files) each compared one function in depth. No driver
  table in the kernel was compared whole before this evening, and no
  list existed of what there is to compare. Section 1 is that list.
- New this evening: Sony's device tree compiled whole for the first
  time (it is a base file and some twenty overlays, not one file), so
  that supplies with their modes, pins with function, drive and level,
  buses, reserved memory, switched-on hardware blocks and remote
  processors are compared by a script and not by reading. The result
  is `docs/dt-whole-sony.md`, made by `scripts/pdx245-dt-whole.py`.
- What it found is in section 2. In one line: no new fault of the
  weight of the data-path table; one supply's modes differ from Sony's
  in a way to check (L3C), one span of memory is reserved by Sony and
  not by us, and L2G stays the one rail without a starting mode.

## 1. The list: everything there is to compare

"Whole" means every item of that kind has been compared, by machine or
line by line. "In part" means compared for some functions, topic by
topic. "No" means not compared.

### A. The board description (device tree)

| # | Thing | Compared | Where, or what is left |
|---|---|---|---|
| 1 | Supply rails: lowest and highest voltage | whole | 6 December; again this evening |
| 2 | Supply rails: starting voltage, starting mode, allowed modes, load thresholds, always-on | whole, new | this evening, section 2.1 |
| 3 | Supply rails Sony describes and we do not (18, and 11 power-domain levels) | whole, new | this evening, section 2.1: one of them has device users (L6K) |
| 4 | What each device asks of its rails while running: load, voltage, order, waits | in part | display (L2G rundown), camera power chip, storage PHY (0.912 V), Wi-Fi and Bluetooth chip (6 December); the rest no |
| 5 | SoC pins: pull | whole | 6 December |
| 6 | SoC pins our devices set: function, drive strength, output level, asleep state | whole, new | this evening, section 2.2 |
| 7 | SoC pins Sony's devices set and ours do not (89 through devices in use) | listed | 6 December, by function; not acted on |
| 8 | The power chips' own pins | in part | 6 December (those Sony's phone files set) |
| 9 | The sound block's pins | in part | microphone rundown |
| 10 | Serial buses: which are on, speed, devices and their addresses | whole, new | this evening, section 2.3 |
| 11 | Each device on a bus: interrupt line, reset line, supplies, its own settings | in part | taken from Sony's files when each was written (touch, vibration, amplifiers, NFC, camera power chip); not compared by machine |
| 12 | Reserved memory: address, size, mapping | whole, new | this evening, section 2.4 |
| 13 | Hardware blocks switched on, by address | whole, new | this evening, section 2.5 |
| 14 | Remote processors (modem, sound, compute): firmware, memory | whole, new | this evening, section 2.6 |
| 15 | Display: panel mode, timings, command lists, supply order and waits, reset timing | in part | 20 to 25 November (Sony uses command mode, the driver video mode; command lists not compared line by line) |
| 16 | Touch: settings beyond bus and pins | in part | |
| 17 | Sound: codec, amplifiers, microphones in the tree | in part | three rundowns |
| 18 | USB: PHY tuning values, role switch, charger hand-off | no | |
| 19 | Storage: UFS supplies, gears, reset; SD card voltages, drive strengths, detect line | in part | L1D and the link reading; the SD card no |
| 20 | Wi-Fi and Bluetooth chip: supplies, enable lines, clock | in part | 6 December; rows in 2.1 and 2.2 |
| 21 | Battery, charger, fuel gauge: limits, profiles, thresholds | no | Sony's somc-charger files exist |
| 22 | Heat: sensors, trip points, what is slowed down | no | |
| 23 | Clocks: which are kept on, which are left alone | no | |
| 24 | Processor and graphics: speed tables, idle states | no | |
| 25 | Bus bandwidth each device asks for (interconnect) | in part | the crypto path for the modem (patch 0049) |
| 26 | Cameras: sensors, control buses, supplies, clocks, lanes | in part | 5 December; no sensor drivers exist |
| 27 | Small devices: keys, lights, vibration, fingerprint, NFC, sensor hub | in part | each when written; not as a set |
| 28 | Start-up: the boot image's layout, the kernel command line | in part | start-up files rundown |

### B. Kernel code: numbers that live in drivers, not in the tree

| # | Thing | Compared | Where, or what is left |
|---|---|---|---|
| 29 | Data path (IPA): endpoint table, bus limits, resource limits | whole, new | this evening; blockers rundown 1.2; draft 0086 |
| 30 | Data path: memory layout, register addresses, messages to the modem, stop and restart steps, against Sony and linux-perpetua | whole but for four parts | `docs/ipa-against-sony-perpetua.md` (20:03): one register address wrong, three fields Sony sends and we do not; left: register bit layouts, each endpoint's settings, bandwidth and power, Sony's stop functions line by line |
| 31 | Remote-processor driver: per-chip data, start and stop steps | whole | stop steps: K16 rundown 35i; per-chip data this evening (same numbers; Sony's differences are the two known ones) |
| 32 | Regulator driver's tables for each power chip (types, ranges, modes) | no | |
| 33 | Pin controller's table (functions per pin, wake lines) | no | mainline's comes from Qualcomm's own engineers |
| 34 | Clock, power-domain and interconnect drivers for this chip | no | |
| 35 | Storage and USB PHY register sequences | no | |
| 36 | Display engine's chip data; panel driver | in part | panel only |
| 37 | Sound drivers (the sound block's parts, codecs) | in part | Sony's read end to end for microphones and headphones |
| 38 | Power-chip drivers: reset reasons, clock, vibration, charging protocol | in part | |
| 39 | Camera: capture chip data, lane tables; sensors | no | nothing to compare with yet |
| 40 | Wi-Fi and Bluetooth drivers' board files | in part | |
| 41 | Services the modem expects from the main processor | in part | storage, files, Sony's three; the memory-sharing service is absent here (cerro carries one; our modem runs without it) |
| 42 | Restart modes, watchdog | no | the warm-restart result of this evening belongs here |
| 43 | Kernel settings (config) | in part | on the agreed order of 22 November; state to confirm in the parked-items sweep |

### C. Outside the kernel: Sony's vendor side

| # | Thing | Compared | Where, or what is left |
|---|---|---|---|
| 44 | Firmware files and versions | whole for what we load | Central Guide |
| 45 | The modem's operator profiles and its stored state | in part | profiles read (1 December); `docs/modem-files-rundown.md` |
| 46 | Sony's start-up scripts: what they write at start (speed, charging, display, sound settings) | no, as a set | read by topic only |
| 47 | Sound: mixer paths, calibration, use cases | in part | three rundowns |
| 48 | Sensors: registry and calibration | in part | |
| 49 | Camera tuning | no | |
| 50 | Heat and power services' settings | no | |
| 51 | Wi-Fi and Bluetooth settings files | in part | |

## 2. This evening's results

The full tables are in `docs/dt-whole-sony.md`. What differs:

### 2.1 Supplies (43 rails in both trees; 20 differ in something)

- L2G is the one rail with no starting mode and no allowed modes
  (known; blockers rundown).
- L3C, the Wi-Fi and Bluetooth chip's 1.2 V: Sony allows retention and
  high power (switch-over at 30 mA); ours allows low power and high
  power. Low power is a mode Sony never asks of this rail. Ours follows
  mainline's reference-board file. To check before anything else is
  built on it.
- S1C (1.2 V, the same chip's radio supply): Sony starts it in
  retention and raises it by load (200 mA); ours holds high power. The
  safe side.
- Seven rails where Sony drops to low power by load and ours holds high
  power (L1B, L2B, L7B, L9B, L3G, L1I, L3I). Costs battery only.
- Seven rails where our fixed figure is 2 to 6 mV from Sony's, through
  rounding to the regulator's step (L2B and L14B 3.296 for 3.3; L2G
  1.704 for 1.7; L1M, L2M, L1N, L2N). Very probably the same after the
  power manager's own rounding; L2G is one of them.
- Six rails where our lowest allowed voltage is Sony's starting
  voltage, above Sony's own lowest (S1C, S2C, S3C, S4I, L1C, L1D).
  Ours is the narrower.
- Sony describes 29 rails we do not. Eleven are the power-domain
  levels, which mainline handles through another driver, so they are
  not missing. The other 18: L4B, L10B, L11B, L2C, L3D, L2E, the RF
  power chip's seven (L1K to L7K), L4M, L7M, L7N, S3G and S5I. L4B
  and L10B are two of L2G's neighbours in the command table.
- Traced the same evening, in Sony's compiled tree: of those 18, one
  has device users. L6K (1.776 V) is asked for by Sony's Wi-Fi driver
  (an antenna-sharing supply) and by its Bluetooth driver (an antenna
  supply). Ours does not describe it, so it stays as the bootloader or
  the modem leaves it; Wi-Fi and Bluetooth work here all the same.
  The other 17 are named only by Sony's over-current watcher (L11B is
  also held on through start-up), and L4B by nothing. So none of the
  17 is a rail one of our devices should be asking for.

### 2.2 Pins (43 pins set by our devices; 42 states match one of Sony's)

Twelve rows differ, most known from 6 December:

- Pin 16 (Wi-Fi enable): ours pull-down, 8 mA; Sony's pull-up, 16 mA,
  driven high when on. New: the drive strength.
- Pins 24 and 27 (Bluetooth UART): pulls differ (ours follow
  mainline's habit; known).
- Pin 107 (sound codec reset) and pins 182, 183 (amplifier lines): the
  output level written in the state differs; the drivers set the level
  themselves afterwards.
- Pins 17, 18, 86, 133, 161, 162: Sony's drivers apply no state to
  them at all (known).

### 2.3 Buses

All six of ours match Sony's in address, speed and the devices'
addresses: touch, vibration, the two amplifiers, the camera power chip,
NFC, and the Bluetooth UART. Sony has three more switched on: a second
UART, an I2C bus with the USB-C sound switch (address 0x0e), and one
with the FM radio chip (0x64).

### 2.4 Reserved memory (36 of our 40 fixed regions sit at Sony's addresses)

- Hardware-fence buffer: Sony reserves 0xd4e23000 to 0xd5100000, just
  under the splash memory; ours reserves mainline's place, 0xe6440000.
  So that span is reserved in Sony's tree and may be ordinary memory
  in ours. If the firmware uses it, Linux must not. A reading settles
  it: whether the span is inside the memory the bootloader hands to
  Linux.
- Two regions Sony lets Linux reuse and ours keeps closed (trace
  memory, 32 MiB; a secure-display region, 68 MiB), and one we reserve
  that Sony does not (76 MiB). Costs memory only.
- The first region is 0x1000 larger in ours because Sony splits a
  chip-information region off it; the same span.
- The other two found only in ours are the splash memory and the
  modem-storage buffer, at the addresses our tree and mainline give
  them.

### 2.5 Hardware blocks

60 blocks are on at the same address in both. 18 are on only in ours
(different naming or addresses for the same hardware: the sound
block's parts, our data-path node). 210 are on only in Sony's; the
list is in the generated file. About 30 are debug and trace parts and
27 are camera parts; the rest are not sorted yet.

### 2.6 Remote processors

Modem, sound and compute processors have the same memory regions in
both. Sony's tree also switches on the secure processor; ours does
not. The driver's
numbers for the modem are the same in both kernels (firmware IDs 4 and
0x26, crash-reason item 421, control service 0x12). Sony's differences
are the two already in the K16 rundown: the modem's extra memory is
handed over at every start and taken back at every stop, and a
shutdown that still fails after 50 tries makes Sony's kernel stop on
purpose.

### 2.7 Data path

Blockers rundown, 1.2: one endpoint wrong, two bus limits swapped,
nine modem endpoints in Sony's table against three in mainline's;
draft 0086.

### 2.8 Added 8 December, 21:54: rails switched by a pin, PMIC pins, who uses each rail

Störm agreed (21:50) to close the gaps named at 21:42. The script now
has sections 7 to 9 (`docs/dt-whole-sony.md`).

1. Rails switched by a pin (section 7): one in both, the camera power
   chip's converter for input 7 (PMIC bus ID 8, pin 8), the same in
   pin, polarity and delays. Only in Sony's: the camera power chip's
   select line as a fixed rail (PMIC bus ID 3, pin 4; ours drives the
   same pin as the driver's select-line GPIO, so not missing), and two
   second analogue supplies for cameras 0 and 1 switched by SoC pins
   81 and 82. Ours has none Sony lacks.
2. PMIC pins set by devices (section 8), drive strength compared as
   the hardware gets it: of our 7, the two camera power chip pins and
   the volume and other keys match Sony's. One real difference: the
   SD card's detect pin (PMIC bus ID 1, pin 12) uses power source 1 in
   ours and 2 in Sony's. The card works, so not urgent; Sony's value
   by default. Sony also parks 27 unused PMIC pins in high impedance
   and drives the fingerprint reader's pin (bus ID 1, pin 9); we set
   none of them.
3. Who uses each rail both trees describe (section 9): 13 rails have
   users in Sony's tree and none in ours. All but one are camera ones:
   eleven rails of the two small camera PMICs (L1M, L2M, L3M, L5M,
   L6M and L1N to L6N, for the four camera modules) and L2I, the 0.9 V
   supply of the six camera receivers (CSI PHYs). The other is L16B
   (the FM radio chip, which we do not describe). L1B's only user in
   Sony's tree is the main camera; ours has the by-hand test device on
   it. These matter when cameras are added, not for the camera power
   chip's silence.

## 3. Limits of this evening's comparison

- Sony's published tree is the branch 69.2.A.2.xxx (device tree
  1251ce7 of June 2025; kernel f82b117). The phone runs 69.2.A.4.110.
  No later branch of this family is published (branch list read this
  evening).
- Which overlays Sony's build merges for this phone is taken from their
  board numbers: the base (version 2 of the chip), fifteen chip-level
  overlays, and Sony's board, sound and camera overlays with
  Qualcomm's Wi-Fi, video and NFC ones for the reference board. The
  reference board's display overlay was left out, since Sony's board
  overlay carries the display. The phone's own shipped tree would
  settle it (to fetch).
- One file is missing from Sony's publication (`pmr735d.dtsi`, the RF
  power chip); a stub stands in, so nothing about that chip's own
  nodes is compared.
- A compiled tree says what is described, not what the drivers do
  with it. And function names differ between the two worlds, so for
  pins only "ordinary pin or special function" is compared.

## 4. Proposed from this

1. L3C's modes: decide whether ours should be Sony's (retention and
   high power). It is the Wi-Fi and Bluetooth chip's rail and works
   today, so not urgent; a candidate for the same sub-image as the
   touch and panel supplies (K16B).
2. A reading on K15a, read-only: whether 0xd4e23000 to 0xd5100000 lies
   inside the memory Linux was given. Answered 9 December: yes, wholly
   (System RAM 0xa1f80000 to 0xd50fffff). Sony's pineapple.dtsi shares
   that buffer with another virtual machine under the hypervisor
   (gunyah-label 5, peer-name 3). Draft 0090 reserves it at Sony's place
   and keeps mainline's (Störm's choice b, 9 December).
3. L6K, the one undescribed rail with users in Sony's tree (Wi-Fi and
   Bluetooth antenna supplies): decide whether to describe it. To
   weigh: it sits on the RF power chip, whose file Sony did not
   publish.
4. The data-path driver against linux-perpetua and Sony, file by file
   (item 30): done the same evening but for four parts; see
   `docs/ipa-against-sony-perpetua.md`, which proposes two more drafts
   (0087, 0088).
5. The script joins the standing checks: run again at every change of
   our device tree.
6. The remaining "no" rows, in the order they bear on the blockers:
   42 (restart modes, after this evening), 41 (what the modem expects),
   32 and 34 (regulator and clock tables), 18 (USB), 21 and 22
   (charging and heat, before daily use), then the rest.

## Sources

- sonyxperiadev/kernel-copyleft-dts, branch 69.2.A.2.xxx, 1251ce7
  (folder `qcom`); sonyxperiadev/kernel-copyleft, the same branch,
  f82b117 (header files; `drivers/remoteproc/qcom_q6v5_pas.c`;
  `kernel-modules/qcom/opensource/dataipa`). Branch lists of both read
  8 December 2026.
- Linux 7.3.7 with our patches and drafts to 0086 (the k16-work tree,
  768be5add): our device tree compiled; `drivers/remoteproc/
  qcom_q6v5_pas.c`; `drivers/net/ipa`.
- denialwm/linux-perpetua, perpetua/v7.3 at f1a9549: `drivers/net/ipa`.
- ycrrongos/SM8650-mainline_linux-cerro, 27e6ed7:
  `patches/cellular-memshare/README.md`.
- This repository: `docs/dt-compare-sony.md`, `docs/k16-rundown.md`,
  `docs/blockers-rundown.md`, `docs/status.md`.
