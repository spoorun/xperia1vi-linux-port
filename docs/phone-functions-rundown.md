# Phone functions: rundown (Roadmap, Batch IV 38 onward), draft

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026, written overnight for Störm to read. Nothing here has been
built for the phone, installed or run on it.

It covers the Roadmap's phone-function items as read at 03:39 on 8 December
2026: call audio, IMS and VoLTE, call tuning, call recording, three-way
calling, Wi-Fi calling, Bluetooth calls, SIM changes, eSIM, dual SIM and
emergency alerts. The items are named here, not numbered, because the
struck item at the head of that list makes the numbers ambiguous by one.

Starting point: the Calls doc ("X1VI Calls & SIMs", read whole tonight at
revision 1500) and the status log. What is new tonight is marked "New".
"Read" means read in full or in the named part (cloned code, a doc of
ours); what was only seen in search results is in section 5 and nothing
rests on it.

## 1. The main finding: one platform is now shown for most of this

New. The Calls doc left the platform open between the modem's own IMS and
three userspace IMS programs. Two things read tonight move that:

1. linux-perpetua (the kernel of the Denial project's phonewave) is now on
   Linux 7.3.7, the same base as ours, and carries a general AudioReach
   voice session: `q6apm-voice.c`, `q6apm-voice-backend.c`,
   `q6apm-voice-pcm.c`, `q6apm-hostless.c` and changes to the files round
   them. It grew from marble-call-audio's patches and no longer names any
   phone in the kernel (phonewave, `services/audio/voicegen/README.md`).
   Tried tonight: its Qualcomm sound changes against plain 7.3.7 (26 files,
   about 3,800 added lines) apply to our K16 work tree in every sound file,
   and with one file left out (`sm8250.c`, another phone's machine driver)
   they compile there with no message (clang 18.1.3, W=1), together with
   one six-line change to the built-in GPR file, which is draft 0085 for
   K16.
2. phonewave's records (`FEATURES.md`, read in its call rows) show the
   modem's own IMS registering and carrying calls with its modem service
   dmail: calls over VoLTE on the RedMagic 11 Pro (SM8850, Iliad), with
   two-way speech marked partial; IMS registered on a UK network
   (giffgaff) on the Motorola Edge 40 Pro (SM8550, 2 December 2026); and
   VoLTE calls with speech on the Pixel 6, which has a Samsung modem, so
   only the design carries over from that one. dmail's design note (`services/modem/dmail/DESIGN.md`, "VoLTE",
   read) lists the four things the modem wants before it registers, and
   they are more than 81voltd gives.

So the route "modem's IMS, speech in the sound processor, one speech path
for 2G and VoLTE" is shown working on the chips either side of ours, with
open code for every part. The userspace IMS programs stay relevant for one
thing the modem route cannot be seen to do here: Wi-Fi calling.

Proposal: take the modem route as the platform for calls and VoLTE, keep
ModemManager as the one front for the apps, and treat Wi-Fi calling as its
own later piece of work.

Against it, to be fair: no SM8650 phone is among phonewave's devices
(aston and rtwo are SM8550; three are SM8850; one SM8750), so nothing is
proven for this chip; and phonewave replaces ModemManager with dmail, which
we would not, so the IMS part has to be lifted out of dmail and run beside
ModemManager (as the location bridge was).

## 2. The items

### Call audio (voice session)

State (Calls doc, 4 to 5 December): calls connect both ways without sound;
they go over 2G; the earpiece works as a card profile; Plasma Dialer's
development version is installed; Sony's ACDB is in the vendor copy.

The parts, and what each needs:

1. Kernel: the voice session.
   - New: use linux-perpetua's, not marble-call-audio's. Same base as
     ours; applies and compiles (section 1); profile format version 2,
     which carries the board's ports and formats, so no board patch of
     ours is needed in the machine driver for the session itself.
   - It is all modules except the GPR change (draft 0085, built in). If
     K16 carries 0085, the sound modules can be built later from K16's
     tree and installed beside it, with no further flash (K16 rundown,
     35h).
   - To do properly: import their commits as commits, with their authors
     (tonight's check used one squashed difference, kept outside the
     repository). Their history was fetched only 400 commits deep.
   - Licence: GPL-2.0, as the kernel.
2. The voice profile, `qcom/sm8650/SM8650-PDX245-voice.bin` (the kernel
   looks for it under the card's name, as for the topology).
   - Built on the laptop by phonewave's voicegen (MIT) from Sony's ACDB:
     it runs Qualcomm's open graph services (BSD-3-Clause) against a
     stand-in sound processor and records what a call would send. Nothing
     is captured from Android (`voicegen/README.md`, read).
   - It needs a `voice.toml` for this phone (their two examples read): the
     ACDB's path; the receive graph's port, key values, converters,
     endpoint and format; the same for transmit. Ours would be: receive on
     SENARY_MI2S_RX (our speaker link, with the amplifiers in receiver
     mode as sound profile version 10 already sets them); transmit on
     VA_CODEC_DMA_TX_0 (our built-in microphones).
   - Open, from the Calls doc and still open: Sony's call path records
     through the TX macro, ours through the VA macro. Whether Sony's call
     calibration can be pointed at the VA port is the first thing voicegen
     will show (its `list` command prints the ACDB's key vectors).
   - Vendor data: the ACDB and the built profile stay on the laptop and
     the phone, never in git, as the standing rule says.
   - A module the sound processor cannot find makes the graph fail
     (voicegen's README: "status 1"); their cure is to leave such modules
     out or to serve them. On SM8850 the noise suppressor is loaded from
     the phone's DSP partition by a FastRPC listener. Whether Sony's
     handset graph needs one is not known until it is tried.
3. The sound profile (UCM): a "Voice Call" verb whose devices sit on the
   session's policy PCM, with the call volume and microphone mute controls
   named in it (their UCM for the RedMagic and marble's for the Poco F5
   are the models; ours is version 10 for HiFi).
4. Switching to it during a call. Three candidates, all read:
   - WirePlumber already switches a card to a profile whose name starts
     "Voice Call" while ModemManager has a call (Calls doc). Nothing to
     write.
   - Plasma Dialer's development version switches speaker and mute itself
     and wants the profile named exactly "Voice Call" or "VoiceCall".
   - phonewave's callaudio does the switch, the call volume, mute and
     speaker, but follows dmail, not ModemManager.
   Proposal: WirePlumber for the switch, Plasma Dialer for speaker and
   mute; the call volume control is the gap (the audio server never sees
   call speech, so its volume slider does nothing): a small addition, to
   place once the rest works.
5. Test: 2G calls with talking, both ways, earpiece; then the buzz
   question of 5 December again with the amplifiers powered.

Risks: by voicegen's README a graph the sound processor rejects fails
with a status, and a profile that would play silence is refused by
voicegen itself. No reset is recorded for call audio in what was read.

### IMS and VoLTE

State: without IMS every call falls back to 2G (4 and 5 December). The
modem's stored preference reads "voice-centric, voice over PS preferred"
(status log, early December), which is the state in which dmail finds the
modem asks for IMS.

New: what the modem wants before it registers, from dmail's design note
(their facts are from Android traces of their phones; each step waits on
the one before):

1. A link-local data session: WDS on mux 4, no subscription, IPv6, APN
   "linklocal", with an rmnet link on that mux and a link-local address.
2. The connection manager: a QRTR service (0x302, version 1) offered by
   the host, answering every request the modem sends. One answer names
   the modem's end of the link.
3. A handshake over UDP on that link: a hello, then the phone's
   properties as Android has them (maker, model, build, release), then two
   probes. On one network the modem registered without answering the
   hello.
4. The IMS bearer: the modem asks for APN "ims"; the host starts it on
   WDS (mux 3, the SIM's subscription), IPv6 first, and reports its
   address. A request that cannot be met must be refused in the reply
   itself: "a success reply followed by a failure indication reset the
   whole phone" (RedMagic 11 Pro, 2 November 2026).

81voltd (read whole on 1 December) does the fourth through ModemManager
and not the first three.

Package choice, proposed: a small daemon of our own beside ModemManager,
built from dmail's IMS code (`src/ims.rs`, 847 lines, MIT; our location
bridge already builds on dmail's QRTR and QMI code the same way). It would
own the two IMS sessions and their rmnet links, offer service 0x302, do
the handshake, and follow the registration. ModemManager keeps calls,
texts and the internet session; a VoLTE call is still a call of the
modem's voice service, so Plasma Dialer needs no change.

Against that choice: two programs then create rmnet links on one modem,
and ModemManager picks its own mux numbers. Whether it could pick 3 or 4
is to be read in its source before anything is written. The alternative,
81voltd plus the three missing steps, means carrying a fork of a C program
we did not write.

Order: the Roadmap puts this after the modem stop fix, and that stands
for one reason found tonight: the failure in step 4 that reset their phone
is the same kind of event as ours, and the K16 evidence tools (the crash
store, the PMIC's log) should be in place before IMS is tried.

Tests, in the Roadmap's order: register (IMSA's state through qmicli,
keys only); a silent call that stays on 4G or 5G (the access technology
during the call, as read on 5 December); then with speech; then a text
over IMS.

Not known: whether Lebara's network accepts this phone's IMS registration
from Linux as it did under Android (the carrier profile the modem holds is
the one Android left; the modem's own files are never written, so it
stays).

### Call tuning

- HD calling: on the modem route the network and the modem agree the
  codec; the host only has to run the graphs at a rate that carries it.
  Their profiles run both ends at 48 kHz. On 2G in the UK narrow-band is
  the likely outcome; wide-band needs VoLTE. To hear, not to build.
- SAR: Sony's app sets state 5 during calls at the ear; ours keeps 1. A
  small unit can follow ModemManager's call state. After call audio.
- Screen off by proximity: New: neither Plasma Dialer (master, 7 December
  2026) nor Plasma Mobile's shell (10 November 2026) has any proximity
  code (searched in both trees). So it has to be written: during a call on
  the earpiece, follow the proximity sensor and switch the screen off and
  on. Whether our sensor stack offers proximity is to be read in the
  Hardware doc first.
- End call with the power button: no code for it in Plasma Dialer
  (searched). A setting to add, upstream if they want it.
- Speakerphone and switching during a call: a second voice profile (the
  ACDB's speaker keys) and a Speaker device in the Voice Call verb;
  phonewave's callaudio then picks the profile that has it. After the
  earpiece call works.
- Echo: Sony cancels echo in the sound processor with an echo reference;
  the transmit graph built from Sony's handset keys brings that with it if
  its modules load. To judge by ear on the first calls with speech.
- USSD: New: Plasma Dialer has it (`USSDSheet.qml`,
  `declarative-ussd-utils.cpp`); ModemManager has it. To test once, with a
  balance code.
- Emergency calls: never test-dialled (the standing rule). New: dmail's
  note says its IMS has no bearer for emergency calls and they go over
  2G or 3G; on the modem route the modem itself decides. What Plasma
  Dialer does with 999 and 112 on a locked phone is not read; it has no
  emergency code of its own (searched). Open question, section 4.

### Call recording

- On the modem route speech never reaches the audio server. Sony's ACDB
  has an in-call record stream. New: neither marble-call-audio nor
  phonewave records calls (marble's README says so; phonewave's rows have
  none), so the kernel side (a third graph that taps the call) would be
  new work for everyone.
- Plasma Dialer has no record button (KDE bug 461857, Calls doc).
- Proposal: last of the call items; first decide whether Andrews &
  Arnold's network-side recording covers the need for that line.

### Three-way calling, call waiting, switching and merging

- ModemManager 1.24.2 has hold-and-accept, multiparty and transfer (Calls
  doc). New: Plasma Dialer master still has no hold, waiting or conference
  UI (searched 7 December's tree). So the work is UI, through
  ModemManager's existing calls.
- First step costs nothing: with two calls, `mmcli`'s call commands show
  whether the modem and network do it at all on 2G and on VoLTE.

### Wi-Fi calling

- The modem route does not obviously give it: under Android the modem's
  IMS runs over a tunnel that Android's own service builds to the
  operator's gateway. dmail has none.
- ims-go (read on 4 December) does Wi-Fi calling in userspace with the SIM
  read over QRTR; its example covers texts and USSD, not speech.
- So this is a separate build: the tunnel (strongSwan or ims-go's own),
  the SIM's answers over QRTR, and either the modem's IMS pointed at the
  tunnel (not known to be possible from Linux) or a userspace IMS for
  Wi-Fi only.
- Proposal: research again only after VoLTE works; it is the one item
  where a userspace IMS may still be needed.

### Bluetooth calls

- Media over Bluetooth works. A call's speech on the modem route stays in
  the sound processor, so a headset needs either a graph whose endpoints
  are the Bluetooth link inside the sound processor, or the call brought
  out to the host and sent to the headset there. Neither exists in the
  voice session read tonight (its PCM carries no speech).
- Call control over Bluetooth (answer, hang up from the headset) is a
  separate, smaller matter between PipeWire's hands-free code and
  ModemManager; not read tonight (section 5).
- Proposal: after speakerphone; expect new kernel work.

### SIM changes

- ModemManager supports hot swap. The open part is the operator profile:
  the modem holds the one Android last chose, and choosing another
  restarts the modem, which resets the phone. So this item waits on the
  modem stop work (K16, 35i), and may wait for good if a stop can never
  be made safe; then the design is "profile chosen at start, before the
  modem's first use", which a restart of the phone always allows.
- Sony's open ModemConfig shows how a profile is picked from the SIM.

### eSIM

- The eSIM is reached (K15, with the NFC chip's enable line high);
  ModemManager 2.5 keeps both SIMs listed; a profile is switched on in it.
- K16's part is the enable line (35f).
- Next is lpac: its QMI-over-QRTR driver on slot 2
  (`LPAC_APDU=qmi_qrtr`, `LPAC_APDU_QMI_UIM_SLOT=2`, from the Hardware
  map), read-only commands first (`chip info`, `profile list`); our own
  package at a fixed commit (Tasks). Identifiers it prints (the EID, the
  ICCIDs) are never recorded or sent.
- Rundown before any command that changes a profile: enabling, disabling
  or deleting a profile is the one place here where a mistake can lose a
  line until the operator issues a new code.

### Dual SIM

- Under Android both lines were in service at once. Under Linux one line
  is: the modem refused dual standby, and ModemManager handles one active
  SIM. dmail also uses one SIM at a time, by design (its design note,
  "Dual SIM", read): it moves the primary session between slots.
- So "two lines at once" has no working example in any project read.
  What is within reach is switching the active line without a restart:
  cerro's ModemManager patch (picks the primary slot) and dmail's way of
  moving the session are the two models.
- Proposal: switching first (a quick-settings tile was Störm's idea in
  the comparison doc); two lines at once stays research.

### Emergency alerts

- New, and it changes the Calls doc's line: ModemManager 1.24.2 has cell
  broadcast only for modems driven by AT commands. Its QMI modem class has
  none (read: no cell broadcast code in `mm-broadband-modem-qmi.c` at
  1.24.2). ModemManager's main branch (2c0ecd7, 17 November 2026; tags
  1.25.1-dev and 1.25.95-dev exist) does have it for QMI, through the
  modem's messaging service. Our modem is QMI over QRTR.
- So alerts need either the next ModemManager release or a backport of
  that work into our 1.24.2 package.
- cellbroadcastd (cloned and read in part tonight, 598bb61, 14 July 2026):
  a daemon (GPL-3.0-or-later; its library LGPL-2.1-or-later) that sets the
  channels on the modem through ModemManager and stores the messages. Its
  built-in channels are 4370, 4371 to 4372, 4373 to 4378, 4379 and 4397,
  by level; by default it takes the country's channels from the provider
  database. It can send an ordinary desktop notification for each alert
  (off by default, a setting), which Plasma would show like any other.
  It needs mm-glib 1.24 or later, gmobile and the provider database.
- The UK's channels and which networks carry them: not read from a
  primary source tonight (section 5).
- Test: there is no way to make a real alert. ModemManager's own tests
  feed made-up messages; the national test days are the only live check.

## 3. Order proposed

1. With K16: draft 0085, so call audio needs no further flash.
2. Call audio: voicegen on the laptop against Sony's ACDB (the first
   real unknown: the VA port), the sound modules from linux-perpetua, the
   UCM verb, a 2G call with speech.
3. After the modem-stop evidence is in: the IMS daemon, then VoLTE.
4. Call tuning items that need only reading or small units: USSD test,
   SAR unit, hold and waiting through mmcli.
5. eSIM with lpac, read-only first.
6. Emergency alerts: the ModemManager question, then cellbroadcastd.
7. The UI items (proximity, power button, hold and conference UI), which
   are KDE work and can be offered upstream.
8. Last: speakerphone, Bluetooth calls, call recording, Wi-Fi calling,
   two lines at once.

## 4. Questions for Störm

1. The platform proposal of section 1: the modem route for calls and
   VoLTE, ModemManager kept, Wi-Fi calling apart.
2. The IMS daemon: our own from dmail's code (proposed), or 81voltd
   extended.
3. Whether to ask the phonewave people directly about SM8650 and about a
   modem stop (they note the same reset on two phones; K16 rundown, 35i).
4. Emergency calls: how far testing may go. The rule forbids dialling 999
   or 112. Operators offer no test number known to me; this may stay
   untested by decision.
5. Call recording: is network-side recording on the Andrews & Arnold line
   enough for now.
6. Emergency alerts: wait for ModemManager's next release, or backport.

## 5. To fetch or to ask (not read whole; nothing above rests on them)

- UK emergency alert channels and bearers, from a primary source. Seen in
  search results only: two articles by Frazer Rhodes on Medium ("A history
  of Emergency Alerts in the UK, part 2", "Where's my Emergency Alert
  today?") and a Sailfish forum thread on the UK test. A gov.uk or
  operator page would be better.
- PipeWire and WirePlumber on hands-free call control with ModemManager
  (the setting `bluez5.hfphsp-backend-native-modem`): seen in search
  results; the source is the thing to read.
- linux-perpetua's full history, for the authors of the voice session and
  GPR commits (needed for credit before any of it enters our series), and
  for what its IMS-side kernel change is for (it halts the modem's data
  channels after a modem stop on one chip; K16 rundown, 35i).
- LuCiLuna/oneplus9pro-arch issue 4 (asked for earlier; GitHub refused
  three fetches).

## Sources

- Calls doc "X1VI Calls & SIMs", revision 1500, read whole (8 December
  2026).
- denialwm/phonewave 28ad2fd (7 December 2026): `services/audio/voicegen`,
  `callaudio`, `services/modem/dmail` (README; DESIGN.md sections Dual
  SIM, Voice, VoLTE; part of `src/ims.rs`), `calls-manager`, `linux-msm`,
  `FEATURES.md` (call rows), `devices/nx809j/README.md` (calls),
  `devices/pudding/README.md` (modem), two `voice.toml` files.
- denialwm/linux-perpetua, perpetua/v7.3 at f1a9549 (on Linux 7.3.7):
  the Qualcomm sound files, `drivers/soc/qcom/apr.c`, `drivers/net/ipa`.
- Halhadus/marble-call-audio 8016413: README, both notes, the series.
- KDE/plasma-dialer 004258c (7 December 2026) and KDE/plasma-mobile
  db5fae3: searched for proximity, hold, conference, recording, USSD,
  emergency.
- ModemManager 1.24.2 and main at 2c0ecd7: cell broadcast code.
- devrtz/cellbroadcastd 598bb61: README, channel manager, settings.
