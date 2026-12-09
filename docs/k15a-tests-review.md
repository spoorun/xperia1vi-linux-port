# K15a's tests reviewed for K16 (Roadmap 35, "Review test results to feed into K16")

Authors of this note: Störm (spoorun), including assistance from Claude,
9 December 2026, written overnight. Every result below is Störm's
reading on the phone, as recorded in `docs/status.md` (7 to 9 December);
what follows from each is marked read or inferred. Nothing new was run.

## 1. Results and what each feeds into K16

| Roadmap 35 item | Result (K15a) | Feeds into |
| --- | --- | --- |
| SIM and provider change with the modem stop as it is | O2's SIM (9 December): the modem chose its own operator profile, Telefonica_UK_Commercial, with no action of ours (the Lebara SIM had UK-VoLTE-Vodafone). Mobile data needed the APN picked once by hand in Plasma; the choice held through the next restart. Texts and calls worked and held across restarts. Back to the Lebara SIM: data on LTE, calls and texts at once, no change needed. With both SIMs the calls connected without sound either way (Störm, 9 December). | The modem picks the profile from the SIM at start (read: the active profile; how it decides is inferred). A change of operator needs neither a modem stop nor the writable copy of the modem's files (modem files rundown, 8: answered). The stop drops in weight (Störm, 9 December). Telephony: the APN is a one-off choice per SIM. |
| Crash test (panic, default restart mode) | "Warm" restart mode: the phone shut down and did not come back until forced off (8 December, 18:14). "Cold", panic after 5 s through the sysrq crash: it restarted by itself; both crash-store folders empty. | A restart of the ordinary kind keeps no log, so the crash store cannot be relied on for the reset tests. K16's run streams the kernel log live to the laptop during each reset test (run instructions, G 1 and G 2). Rule kept: never warm or soft. |
| Modem stop repeat (crash store read after) | 9 December, 00:43:02, journal flushed first: the phone reset at once and came back by itself. The crash store kept nothing; at the next start "ramoops: found existing invalid buffer", so RAM was not kept this time, unlike 7 December. | Two kinds of reset on the same stop (inferred from the crash store's state, not shown). The PMIC's log (0075) is the evidence that does not depend on RAM. The step lines (0083) are caught live on the laptop. The stopped start's last 60 journal lines (read 9 December, 3336): ModemManager stopped cleanly at 00:41:49, the last entry is the flush at 00:43:02, and nothing from the stop reached the card; the journal cannot be counted on for an instant reset. |
| Storage link speed reading | HS gear 2, rate B, two lanes (8 December). Gear 2 is the idle step; under load the link runs gear 5. | L1D at 0.912 V before any real use of the internal storage (K16A). |
| Last-logs region reading | No table at 0xffcc0000 (first words 0xfdffffff and 0xffffffff). | Nothing for K16. |
| Camera power chip: converter-first order | Converter on, then the select line: silent, also 200 ms later. | Cause 3 (supply from the converter, order wrong) out as far as tested. K16: the select line read back (0076), then L1B (0077). |
| Camera power chip: bus lines' idle levels | Both lines low with the processor's pull-down and with no pull: no pull-ups on the board. | Cause 4 out in the form tested; the processor's strong pull-up (K15a) is right. |
| Supply rails as Linux recorded them at start | 45 lines; L2G "unknown" or "standby" by the kind of start. | 0093 prints the power manager's raw values before Linux votes; G 1 records the kind of start. |
| Reset timeline from the journals | 15 starts: 10 clean, 4 at deliberate tests, 1 unexplained (7 December about 22:58, during a shutdown). The journal loses its last 20 to 30 s at a reset. | Live streaming during reset tests (as above). The unexplained one stays open. |
| Encryption speed | AES-XTS about 2.7 GiB/s (256-bit keys), 2.4 GiB/s (512-bit). | Internal storage rundown: encryption's cost is small. |
| L2G's entry in the command table | Same block and form as its neighbours (VRM); not the class of LDO that took the power manager down on SC8180X. | Leaves the missing mode as the lead: 0092 and the two-step test. |
| L2G after a power-key start | "Standby" with the key and the cable out, "unknown" with the cable in: 5 of 5 starts. | The rail print at both kinds of start (run instructions, F 5 and F 18). |
| Parked fetches sweep | Done (K16 rundown, section 6). | The kernel's rules on AI-assisted patches: no Signed-off-by from Claude (applied 9 December). |
| Microcontroller exchange | The same as Sony's in everything our driver does; Sony holds power around a modem stop and start, ours does not. | 0091, the power-hold switch. |

## 2. What changes in K16's plan because of these

1. The modem stop is no longer on the path for changing operator.
   What still hangs on it: recovery from a modem crash without a full
   restart, and a switch of profile at run time. For IMS (answered to
   Störm on 9 December, 3284 to 3285): the stop is unlikely to block
   IMS itself, since IMS registers on a modem that was started once;
   any modem restart or crash becomes a full phone restart (inferred).
2. Reset tests are watched live from the laptop, since neither the
   crash store nor the journal can be counted on.
3. The rail print and the PMIC log are read at a cable start and at a
   key start, as the L2G readings showed the kind of start matters.

## 3. A new lead on the stop (overnight, read whole through Störm's browser)

- retroforge-linux/os-build, issue 46 (an AYANEO handheld, SM8550,
  kernels 7.3.4 and 7.3.5): writing "stop" to the ADSP's remote
  processor hard-reset the device, with no panic log, and the issue
  records no cure.
- If the same holds here, the reset may belong to stopping any
  processor through the secure world (PAS), not to the modem or the
  data path (inferred; one report, another chip).

## 4. Proposal: one stop of the CDSP as a diagnostic (not agreed)

- What: on K16 (so that 0083's step lines cover it, since they are in
  the PAS driver shared by all its processors), stop the CDSP once, with
  the kernel log streamed to the laptop, and read the PMIC's log after.
- Why: it separates the two readings of the lead. If the CDSP's stop
  resets the phone too, the data-path drafts (0086 to 0094) cannot cure
  the modem's stop, and the work moves to the PAS stop and the secure
  world. If it does not, the modem's own path stays the suspect.
- Cost: possibly one reset. What the CDSP serves under our Linux is not
  checked (believed nothing; to read before the test: its users in our
  tree and whether anything opens its channels).
- Devil's advocate: a CDSP stop that does not reset proves little about
  the modem, whose stop also tears down the data path and its memory;
  and the ADSP case on SM8550 may have its own cause. It is still the
  cheapest test that can rule the generic reading in.
- Checked: the retroforge issue (read whole), Luca Weiss's IPA v5.2
  series on the kernel list (read whole; its two fixes are in 7.3.7),
  NeoSymbian pull request 38 (read whole); the K16 drafts and the PAS
  driver in 7.3.7 (read). Not checked: the CDSP's users in our tree;
  any SM8650 report of a CDSP or ADSP stop.

## Sources

- `docs/status.md`, entries of 7 to 9 December 2026 (Störm's readings).
- `docs/blockers-rundown.md`, `docs/modem-files-rundown.md`,
  `docs/k16-rundown.md`, `docs/ipa-against-sony-perpetua.md`,
  `docs/internal-storage-rundown.md`.
- retroforge-linux/os-build issue 46, read through Störm's Chrome on
  9 December 2026.
