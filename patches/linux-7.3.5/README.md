# Kernel patches for Linux 7.3.5 (Sony Xperia 1 VI, pdx245)

Apply in order on plain Linux 7.3.5 with `git am`.

- 0001 to 0027: K13's commits (Igor Belwon's pdx245 commits and ours), unchanged.
- 0028 to 0038: K14 (21 November 2026).
- 0039: L2G at 1.704 V (K14b). Undone by 0041.
- 0040: drops the simple framebuffer again (K14c).
- 0041: takes the panel's vddr supply (L2G) out again (K14c).
- 0042: switches on the PMK8550 sleep clock output, GPIO 3 (K14d).
- 0043: built-in microphones through the VA macro (K14d). Needs sound
  topology version 4 (sound/topology/SM8650-PDX245-v4.m4).
- 0044: describes L2G, with nothing using it, as a handle for a by-hand
  test (K14d). Test scaffolding, not for upstream.

0001 to 0041 together give K14c; 0001 to 0044 give K14d. The three K14d
patches change the device tree only. See docs/status.md, 2026-11-21.
