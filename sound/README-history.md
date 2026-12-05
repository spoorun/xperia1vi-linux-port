# Earlier versions of the sound profile and topology

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

Kept as history (Störm, 23 November 2026). None of these is installed; the
profile in use is `sound/ucm/PDX245/` (version 7) with topology version 4.
The files are the ones sent to the phone at the time; they were not
committed then.

Sound profile (ALSA UCM), `sound/ucm/history/`:

| Version | Sent | Devices in it |
|---|---|---|
| v1 | 14 November 2026, 23:08 | Speaker |
| v2 | 15 November 2026, 11:22 | Speaker, Headphones |
| v3 | 15 November 2026, 11:23 | Speaker, Headphones (HiFi.conf the same as v2) |
| v4 | 15 November 2026, 15:20 | Speaker, Headphones |
| v5 | 15 November 2026, 15:46 | Speaker, Headphones, Headset |
| v6 | 21 November 2026, 17:43 | Speaker, Headphones, Mic |

Topology sources, `sound/topology/history/`: version 1 (14 November 2026,
22:31; speakers) and version 2 (15 November 2026, 11:01). Versions 3 and 4
are in `sound/topology/`.

`sound/ucm/PDX245-previous-v4/` was committed on 21 November 2026 as the
profile in use before version 6. Whether it equals v4 or v5 here is printed
by `scripts/port-add-wrap2.sh` when it runs.

Version 7 (22 November 2026; Speaker, Headphones, Mic1, Mic2, Mic3) is in `sound/ucm/history/v7/`; it was replaced by version 8, which adds the headset microphone, on 24 November 2026.

Version 8 (24 November 2026; adds the Headset device) is in `sound/ucm/history/v8/`. Its Headset device asked for one capture channel, which the mainline driver does not offer, so PipeWire offered no usable card profile while it was installed. Version 9 (the same day) drops that setting.

Version 9 (24 November 2026; Speaker, Headphones, Mic1, Mic2, Mic3, Headset) is in `sound/ucm/history/v9/`; it was replaced by version 10, which adds the Earpiece device (Sony's handset path in mainline terms), on 5 December 2026.
