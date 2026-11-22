# Notes taken out of the Overview's Roadmap, 22 November 2026

Störm cleaned the Roadmap on 22 November 2026 so that it is a short list of titles again. The notes that had been written into it are kept here word for word, so that nothing is lost, with a table of where each now lives in the documents.

Part 1 is the file Störm attached. Part 2 is Roadmap text that is not in that file and that the Roadmap no longer carries, taken from the Overview as it stood at revision 340 (22 November 2026, about 11:00).

## Part 1: the attached file, word for word

```text
Added 21 November 2026 (Störm): going Arch-only is brought forward from Batch V (today each kernel needs Nura twice: its boot image is built on Nura, and Nura's start-up service marks the slot successful); the internal partition is to be considered with it; both to be discussed after K14 and Batch III.

Added 21 November 2026 (agreed, Störm): K14d runs on both cards. Mics: all three built-in microphones record by hand through the VA macro with sound topology version 4 (DMIC1 bottom, DMIC3 top, DMIC5 back); the sound profile is next, so that PipeWire offers them. Vibrate: the driver starts once the PMK8550 sleep clock pin is on; a vibration test and feedbackd's rule are next. L2G: described again, unused, as a handle for a by-hand test. Arch only: the laptop makes the same kernel part of the boot image as Nura; qbootctl -m on Arch is agreed, if it is safe; the boot image stays with fastboot; slots are never switched; the internal storage waits until after the main kernel development. The Nura items of this visit: the headphone wake service is switched off; the clock was read on two starts and the clock rule was not installed; the CFI reading covered one start only and is to be repeated on Arch.

Added 21 November 2026 (agreed, Störm): Vibrate: the motor vibrates under fftest on K14d (Arch); strength is not used; feedbackd's rule and a test through Plasma are next (Hardware document, Vibration row).

Added 21 November 2026 (agreed, Störm): Mics: sound profile version 6 is on Arch; PipeWire offers the top and bottom microphones as a stereo pair and apps record. Open: recordings are a little quiet and hiss, levels are still to measure, and version 7 is to add two choices (bottom alone; back with bottom). Vibrate: Plasma's Shell Vibrations work through feedbackd with a device rule, but vibrations are weak and the chip's ready-made taps go unnoticed; no calibration is loaded; next is a brief check of the motor's calibration in the trim area (Hardware document, Microphones and Vibration rows).

Added 21 November 2026 (agreed, Störm), for Batch IV's camera work: the sensors' register tables are in Sony's camera middleware library and can be taken from it without running stock Android (Hardware document, Camera stills row). Note, 22 November 2026: this line was added before Störm had agreed to it; Störm agreed on 22 November 2026 that it stays.

Added 22 November 2026 (agreed, Störm): Mics: sound profile version 7 is on Arch; PipeWire offers three microphone choices as profiles of the sound card (top with bottom, the default; bottom alone; back with bottom), and all three record on the intended channels. Measured at +16 dB: noise floor about -72 dB and speech at arm's length about -47 dB, so recordings are quiet and hiss; that is the level of unprocessed microphones, not a wrong setting. Next: a processed microphone through PipeWire (noise suppression and automatic gain), as a separate choice. Vibrate: the motor's factory calibration is loaded at every start; Störm finds the vibration sufficient for now, and the driver changes for taps and strength are parked for later than K15 (Hardware document, Microphones and Vibration rows; Workspace S77, S80 and S81).

Added: speaker protection (Sony's tuning firmware for the CS35L45 amplifiers) and 24-bit speakers.


1.  Possible task (Störm, 21 November 2026): audio-to-haptics, vibration that follows sound (such as a ringtone or a game). Needs the sound-device part of Sony's cs40l2x driver (cs40l2x.c, left out of K14) and a sound-card link in the device tree carrying audio to the vibration chip's audio port, with its pins; whether Sony's tree has that link is not yet checked (Linux Image, K14).

. Added: screen rotation (T4), which needs the motion sensor; also ambient light and all the other sensors (Störm, 20 November 2026).


Software, in the Workspace doc: the report to KDE about the empty quick-settings preview row (already there); xlsclients (S53; on Arch it is a package, xorg-xlsclients).

1.  Swipe enable, and anything left from this. Done 19 November 2026: OpenSwipe's check, enable and disable work on the phone. The System Settings test for S26 (OpenSwipe issue 27) was done the same day: switching in Settings works (Workspace S51).

1.  Number-field test, keyboard switch test. Done 19 November 2026 (Workspace S19, S46, S51).

Overview revisit. Done 19 November 2026 (this revision).

Get an office suite working somewhat and report office suite bugs.

1.  Modem & Camera. Added, with the modem: the modem data-path firmware (ipa_fws.mbn) and the transmit-power service.

1.  Mapping keys (flashlight, camera, without unlock)
    to get flashlight and camera from off or lockscreen or on, without unlocking. This covers T3 (flashlight) and T5 (camera from the lock screen).
2.
1.  Shell variant (Workspace S36, T2, no back button or gesture).

1.  Plasma dialogs wider than screen (paused 20/22/26 awaiting conf of apps)
```

## Part 2: other text the Roadmap no longer carries (Overview, revision 340)

**Roadmap introduction**

```text
The order of work from 19 November 2026, in batches, as Störm set it. Items marked "Added" come from the old open tasks (kept as history near the end of this page) and were placed as agreed the same day; Störm may still rearrange them.
```

**Batch III, clock item**

```text
Nura clock timings & rule when we next use Nura for kernel update.
```

**Batch V, slot marking item**

```text
Qbootctl for Arch before dropping Nura
```

**Batch V, power and sleep (moved there from Batch III the same morning)**

```text
Added: power and sleep. The battery drained overnight (T6); the kernel command line keeps unused clocks and power domains on (clk_ignore_unused, pd_ignore_unused), and deep sleep is not yet shown. Added 21 November 2026 (Störm): when automatic sleep is turned back on, check that the sensors still read after the phone has slept; and test iio-sensor-proxy patch 0007 (shutdown order) with the step that stops iio-sensor-proxy before sleep (Central Guide, Section AD). Added 21 November 2026 (agreed, Störm): libssc asks the ADSP to wake the main processor for every sensor event (src/libssc-client.c sets wake-up delivery on every request; Qualcomm's sns_client.proto defines that mode as waking a suspended processor to deliver events), so any open sensor stream, such as the accelerometer held for rotation, would wake the phone at each reading. This fits the OnePlus port stopping iio-sensor-proxy before sleep (patch 0007). The cleaner fix would be a libssc option for no-wake-up delivery with batching, which a step-count service would also need. Not yet tested on the phone. Moved here from Batch III on 22 November 2026 (Störm).
```

**Batch V, cable item (moved there from Batch IV the same morning)**

```text
S37 restart with cable in/charge without starting up (called "Plug/unplug USB start" by Störm on 22 November 2026). Moved here from Batch IV on 22 November 2026 (Störm).
```

**Batch VII, radio item**

```text
Radio (if present). Moved here from Batch III on 22 November 2026 (Störm).
```

**After Batch VI**

```text
After Batch VI, on hold: Stage I (copying slot a's firmware to slot b) and Stage L (Linux on the internal storage).
```

## Where each part now lives

| Part of the notes | Where it lives now |
| --- | --- |
| Going Arch-only, brought forward (21 November) | Overview, Decisions, Made: Nura is dropped completely (22 November). Detail of the slot marking and the boot image: System Config, task "(was 6)"; Image, K14 row |
| K14d on both cards; microphones by hand through the VA macro; vibration driver starting; L2G as a handle | Image, K14 row (already there in full); its title and State cells no longer say "draft". Summary lines in Overview, Tasks Done. L2G test: Overview, Tasks, Todo |
| qbootctl -m on Arch; fastboot only; slots never switched; internal storage waits | Overview, Decisions, Made. Detail: System Config, task "(was 6)" |
| Nura visit items (wake service off; clock; CFI) | System Config, Nura and Arch tables and tasks (already there). Summary line in Overview, Tasks Done |
| Vibration under fftest; feedbackd; calibration | Hardware, Vibration row; System Config, Arch table; Workspace S77 (already there). Summary lines in Overview, Tasks Done |
| Sound profiles 6 and 7; measured levels; processed microphone next | Hardware, Microphones row; Workspace S80 and S81 (already there). Summary lines in Overview, Tasks Done |
| Camera register tables in Sony's camera middleware library | Hardware, Camera stills row (already there). Summary line in Overview, Tasks Done. The note about when Störm agreed to the Roadmap line is kept only here |
| Vibration driver changes parked "for later than K15" | Overview, Decisions, Made, and Tasks, Todo (no Batch yet); System Config, vibration task |
| Speaker protection and 24-bit speakers | Overview, Tasks, Todo (Batch VI). Background: Hardware, Speakers row; Central Guide |
| Audio-to-haptics (possible task) | Image, Unassigned row, word for word; Overview, Tasks, Todo (Batch VII) |
| Screen rotation (T4), ambient light and all the other sensors | Overview, Tasks Done (rotation and the five sensors); Tasks, Todo (stock sensors beyond pedometer and pressure, no Batch yet); Hardware, sensor rows |
| KDE report on the empty preview row; xlsclients (S53) | Workspace (already there); Overview, Issues to file |
| Swipe enable; number-field and keyboard switch tests; Overview revisit; office suite | Overview, Tasks Done |
| Modem data-path firmware (ipa_fws.mbn) and the transmit-power service | Overview, Tasks, Todo (Batch IV) |
| Keys for flashlight and camera without unlocking (T3, T5) | Overview, Tasks, Todo (Batch V) |
| Shell variant (S36; T2) | Overview, Tasks, Todo (Batch V) |
| Plasma dialogs wider than the screen (S66), paused | Overview, Tasks, Todo (Batch V) |
| Power and sleep: battery drain, command line, deep sleep | Overview, Tasks, Todo (Batch V) |
| Power and sleep: sensors after sleep, patch 0007, libssc waking the processor | Hardware, Accelerometer row, user-space cell, word for word |
| S37 cable item | Overview, Tasks, Todo (Batch V) |
| Qbootctl for Arch before dropping Nura | Done 21 November: System Config, task "(was 6)" and Arch table; Overview, Tasks Done |
| Stage I and Stage L, on hold | Overview, Roadmap, "Later" (Störm's wording); the stages themselves are in Overview, History |
