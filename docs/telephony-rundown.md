# Telephony: rundown (Roadmap, Batch IV 40 to 50), draft

Named "Phone functions" until 8 December 2026, 13:37, when Störm renamed
the subject and this file to Telephony (the file was
`docs/phone-functions-rundown.md`).

Authors of this note: Störm (spoorun), including assistance from Claude,
8 December 2026, written overnight for Störm to read. Nothing here has been
built for the phone, installed or run on it.

It covers the Roadmap's telephony items (then called phone functions)
as read at 03:39 on 8 December 2026: call audio, IMS and VoLTE, call tuning, call recording, three-way
calling, Wi-Fi calling, Bluetooth calls, SIM changes, eSIM, dual SIM and
emergency alerts. The items are named here, not numbered, because the
struck item at the head of that list makes the numbers ambiguous by one.

Starting point: the Calls doc ("X1VI Calls & SIMs", read whole tonight at
revision 1500) and the status log. What is new tonight is marked "New".
"Read" means read in full or in the named part (cloned code, a doc of
ours); what was only seen in search results is in section 5 and nothing
rests on it.

Revised on 8 December 2026 in the day, after Störm's review (10:42 to
12:15). Störm found two lines of the night's draft answered by a short
search of zeir own (the UK's alert channels; a test route for 999 calls),
and sent sources for both and for other points. What changed:

- Emergency alerts: rewritten from the sources (section 2, last item).
- Emergency calls: a test route exists (Call tuning).
- Wi-Fi calling, Bluetooth calls, call recording, two lines at once:
  Störm's questions answered at each item.
- IMS and VoLTE, SIM changes: what depends on a modem restart, and a limit
  on what the modem remembers.
- Section 3 (order) follows Störm's order of 12:15. Section 6 is new:
  possible blockers by level. Section 7 lists the lines corrected.
- Marked "Day" where a point comes from the day's reading.

Störm, 14:58 on 8 December, which governs everything below:

- The telephony platform is not decided ("I haven't decided on Perpetua
  etc... We'll come to that at Telephony"). Every line below that
  proposes linux-perpetua's voice session, the modem route or a
  particular IMS program is Claude's proposal for the Telephony stage's
  rundown and decision (Roadmap, Call audio: "Rundown on options", then
  "Decision"), and no more.
- The blockers come first: if cameras, voice calls or a change of SIM
  or provider have no chance on this phone, Störm needs to know now
  (section 6, last part).
- The Roadmap's numbers, in Störm's review of 8 December (read at
  revision 16138): Batch IV, K16 is 35 to 39 and telephony 40 to 50.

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

Proposal (Claude's; not decided, Störm 14:58): take the modem route as
the platform for calls and VoLTE, keep ModemManager as the one front for
the apps, and treat Wi-Fi calling as its own later piece of work.

Against it, to be fair: no SM8650 phone is among phonewave's devices
(aston and rtwo are SM8550; three are SM8850; one SM8750), so nothing is
proven for this chip; and phonewave replaces ModemManager with dmail, which
we would not, so the IMS part has to be lifted out of dmail and run beside
ModemManager (as the location bridge was).

Day, a correction to the paragraph above: an SM8650 project was already
in our records and had been read only for one patch. The cerro project
(Nubia Z60 Ultra) records the modem's own IMS registering and a call
being set up over VoLTE on this chip (IMS and VoLTE, below), and two
lines registered at once (Dual SIM, below). So the modem route is shown
on this chip for registration and call set-up. Speech in a call is not
shown on this chip by anyone read (Call audio, below).

Day: this choice does not have to be made before K16 (Störm's question
3). Every route uses kernel parts K15a already has (QRTR, the IPA data
path, rmnet, and IPsec as modules). The one kernel piece is draft 0085,
which the linux-perpetua voice session needs and which does no harm to
marble's; both sound drivers already drop a packet that arrives before
their set-up (`apm_callback`, `prm_callback`, 7.3.7, read), so its risk at
start is small. The build folder of whichever kernel carries 0085 has to
be kept, for sound modules built later.

## 2. The items

### Call audio (voice session)

State (Calls doc, 4 to 5 December): calls connect both ways without sound;
they go over 2G; the earpiece works as a card profile; Plasma Dialer's
development version is installed; Sony's ACDB is in the vendor copy.

The parts, and what each needs:

1. Kernel: the voice session.
   - New, an option proposed and not decided (Störm, 14:58):
     linux-perpetua's in place of marble-call-audio's. Same base as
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

Day, on this chip (Störm asked whether call audio is a blocker or work):

- The cerro project tried speech on SM8650 by another route: Qualcomm's
  own graph manager run in userspace (AGM), with small kernel modules of
  its own to pass memory through. As of 22 October 2026 its note records
  calls being made and answered from the dialler, the far end's voice
  failing, and media sound getting stuck after hang-up until it went back
  to plain playback (`patches/audio-ar-voice-c1/README.md`, read whole).
  It also notes that the older postmarketOS voice daemon does not apply
  to this chip's sound system, and warns against stopping the sound
  processor to clear a stuck graph.
- So no project read has speech in a call on SM8650. The design proposed
  here is a different one from cerro's (the session lives in the kernel,
  and nothing has to be taken away from PipeWire), and it is the one
  shown on the chips either side. That makes call audio work with an
  example to follow, and still unproven on this chip. It is also the one
  function a phone cannot do without, and it can be tried before VoLTE,
  on 2G. Judgement: expected to be work; counted as a possible blocker
  until one call with speech both ways has passed (section 6).
- The two unknowns that could cost quality and not the call itself:
  Sony's call calibration is written for another microphone port than
  the one our microphones are on, and some of the sound processor's call
  modules (echo, noise) may have to be loaded from the phone's own
  partition.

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

Day, four points:

- Shown on this chip, which the night's draft missed. The cerro project
  (SM8650; in our records since 2 December, read until today only for
  its IPA and primary-slot patches) records IMS registering and an outgoing call
  reaching "active" over VoLTE on mainline Linux on 21 October 2026, on a
  Chinese network (`patches/cellular-ims-c1/README.md`, read whole today).
  Its parts: 81voltd for the connection manager service and the IMS
  bearer (with its unit's private-network setting switched off, or it
  cannot open a QRTR socket); a Python helper, qcom-imsd from the
  OpenIMSD project, which switches the modem's IMS services off and on
  through the IMS settings service and sets the voice preference to
  packet-switched (its `main.py` read in the states that send anything);
  and that project's fork of libqmi, because stock libqmi lacked the
  messages. The IMS link needed bringing up by hand. Nothing in it
  restarts the modem or relies on a stored setting: the helper sends its
  settings again at every start. Before the helper ran, their calls
  stayed in "dialing" and ended, on a network that carries calls over
  VoLTE only.
- What that changes: the section-1 doubt "nothing is proven for this
  chip" no longer holds for registration and call set-up. It does still
  hold for speech: the same project did not get the far end's voice by
  its route (Call audio, above). And 81voltd with a settings helper is
  now a shown combination on this chip, which weighs against the
  package choice proposed above (a daemon of our own from dmail's code).
  The choice is reopened in section 4.
- Why VoLTE matters more than a better-sounding call. Without it every
  call is a 2G call. Our own record has the dates (status log, 1 December,
  from Ofcom's pages as updated on 4 November 2026, copied by Störm): 3G
  is off; 2G goes by 2033 at the latest, and Vodafone's, which Lebara
  uses, in spring 2030. BT's page on the alert system (read whole) says
  the same in general terms: the Government is committed to seeing 2G
  phased out over the next years. When 2G goes, a phone without VoLTE makes no calls at all. So
  the hard date for this SIM is spring 2030. Until then a call on 2G has
  no data beside it, and no alert can arrive during it (alerts are on 4G
  and 5G only in the UK).
- What the modem remembers. Our rmtfs serves the modem's own files from
  the partitions read-only and keeps the modem's writes in memory
  (`rmtfs -r -P`, status log, 1 December). So whatever the modem is told
  to remember is lost at every restart of the phone (noted on 1 December,
  22:20: the initial bearer set by hand is "in rmtfs's memory only", so
  the old value is back at the next start). A setting that needs a modem
  restart to take effect can
  therefore be applied in neither way today: a modem restart resets the
  phone (K16 rundown, 35i), and a phone restart forgets the setting.
- What this means for VoLTE: if registration needs only the four steps
  above with the profile Android left (the active software profile is
  UK-VoLTE-Vodafone, and the Lebara SIM uses Vodafone's network; status
  log, 1 December), neither limit bites. If it needs another profile or a stored setting,
  VoLTE waits on one of two things: a modem stop that works, or a
  writable copy of the modem's files (never the partitions), so that a
  restart of the phone applies the change. Neither is shown. The second
  is a decision under the storage rules and gets its own rundown.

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
- Day, a test route for emergency calls (Störm's source). Ofcom's
  telecoms industry guidance page carries BT's procedures for handling
  test 999 calls (the passage as Störm pasted it; the page itself refused
  a direct download here and was otherwise seen only through a fetch
  tool's summary). It is addressed to communications providers: a
  provider that needs test 999 calls writes to BT's call handling centre
  at 999testcalls@bt.com. Two ways are offered: "a single ad-hoc test
  call; placed by an Engineer", who tells the agent in the call that it
  is a test, and batches of test calls booked through the same mailbox
  and scheduled. Scheduled tests can come with scripts that prove the
  call connected and check what the centre was shown (the service type
  and the mobile location data or name and address). The provider is
  told which way fits. Individuals and handset developers are not
  mentioned.
- So the route is through a provider. Andrews & Arnold is one, and the
  second line is theirs. A note asking them how a test call from this
  phone could be arranged is the next step (section 4). The standing
  rule is unchanged until such a test is agreed: no test call dials 999
  or 112.

### Call recording

- On the modem route speech never reaches the audio server. Sony's ACDB
  has an in-call record stream. New: neither marble-call-audio nor
  phonewave records calls (marble's README says so; phonewave's rows have
  none), so the kernel side (a third graph that taps the call) would be
  new work for everyone.
- Plasma Dialer has no record button (KDE bug 461857, Calls doc).
- Proposal: last of the call items; first decide whether Andrews &
  Arnold's network-side recording covers the need for that line.
- Day (Störm, 12:15): recording a call taken on a Bluetooth headset is
  not usually on offer under Android either, so it is not a high-level
  blocker. Corrected at 13:10: the first version of this line said that
  combination was "dropped as a goal". Störm did not say that and is not
  dropping it. Störm's placing: a limit zey can live with if required
  (the speakerphone or a wired headset when a call needs recording).
  Recording on the handset is work to create (a new graph in the
  kernel's sound modules).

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
- Day, how deep this went (Störm asked): shallow. Nothing new was read
  for it in the night; the points above restate the Calls doc, and the
  first one is reasoning, not a finding. Read in the day: phonewave's
  tree has no Wi-Fi calling for Qualcomm modems (searched for iwlan,
  epdg, vowifi and both spellings of the name; no hit in its notes, code
  or settings). Not established from any source read: whether Qualcomm's
  modem builds the tunnel to the operator's gateway itself under Android
  with the host only passing packets, or whether an Android service
  builds it. That decides the route. A search of Sony's kernel for the
  modem's Wi-Fi data path was started and lost when the work
  environment restarted; it is to be run again as the first step of
  this research.
- Störm's question, blocker or work: work to create one, on a design
  nobody read has shown for this kind of modem. It blocks nothing else,
  and the phone makes calls without it wherever there is mobile signal.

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
- Störm's question, blocker or work: work to create one. No project
  read has it on the modem route, so there is nothing to copy; it
  blocks nothing else.

### SIM changes

- ModemManager supports hot swap. The open part is the operator profile:
  the modem holds the one Android last chose, and choosing another
  restarts the modem, which resets the phone. So this item waits on the
  modem stop work (K16, 35i), and may wait for good if a stop can never
  be made safe; then the design is "profile chosen at start, before the
  modem's first use", which a restart of the phone always allows.
- Sony's open ModemConfig shows how a profile is picked from the SIM.
- Day, what depends on a modem restart and what does not (Störm's
  question 1; ModemManager 1.24.2's source read for each):
  - Does not: flight mode (ModemManager uses the modem's low-power mode);
    a SIM taken out and put in (a card refresh, which ModemManager
    follows); switching the phone off or restarting it with the modem
    running (passed on 1 December).
  - Does: activating another operator profile (libqmi's note, status
    log, 1 December); coming back from a modem crash (crash recovery is
    off, so the modem stays down until the phone restarts);
    `mmcli --reset`, a factory reset and power state "off" (ModemManager
    sends the modem's reset or offline mode for these). The three
    commands stay unused.
  - Not verified: switching an eSIM profile. It should be a card
    refresh and no modem restart; the lpac rundown has to confirm that
    before any switch is made.
- So never stopping the modem costs nothing in daily use with the
  present SIMs. It costs a SIM or eSIM of another operator, if that
  operator needs another profile, and it is joined by the limit on what
  the modem remembers (IMS and VoLTE, above).
- Two ways out of that limit, neither shown: a writable copy of the
  modem's files on the card (above), and Sony's own route, in which the
  modem reads Sony's settings units at its start (units 2010, 2209 and
  2003 were read at modem start on 1 December). If one of them carries
  the operator choice, our settings service could serve another value at
  start.
- Measured 9 December (K15a, Störm): with O2's SIM in place of
  Lebara's, the modem chose its own profile at start,
  Telefonica_UK_Commercial (Lebara's start had UK-VoLTE-Vodafone), with
  no action of ours and no modem restart. Mobile data needed the APN
  picked once by hand in Plasma; the choice held through the next
  restart. Texts and calls worked and held across restarts. With the
  Lebara SIM back, data on LTE, calls and texts worked at once with no
  change. With both SIMs the calls connected without sound either way (Störm, 9
  December; call sound is Roadmap 43). So a change of operator between these two needs neither a
  modem stop nor the writable copy; the APN is a one-off choice per
  SIM. How the modem decides is not read (inferred: from the SIM at
  start, as Sony's ModemConfig describes). Not measured: an operator
  whose profile the modem does not carry, and an eSIM profile switch.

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
  the comparison doc); two lines at once stays research. (Withdrawn:
  see Störm's words of 14:58 at the end of this item.)
- Corrected in the day: the line above ("no working example in any
  project read") was wrong against our own status log (6 December,
  01:57). The cerro project (Nubia Z60 Ultra, SM8650, the same chip;
  27e6ed7; its `patches/cellular-dsds-c1/README.md` read whole again
  today) has both lines registered at once, with texts both ways and
  data on the second line, on mainline Linux. It runs the second line
  through a service of its own beside ModemManager, with its own QMI
  clients bound to the second subscription; it says these are not
  stored modem settings, and that the old request our modem refused is
  refused there too and is not needed. Calls on the second line and IMS
  are outside what it tested. It describes itself as an AI-assisted
  project with hardware checkpoints, so its results are its own records,
  not ours.
- So two lines at once is work with an example on this chip for
  registration, texts and data, and unknown for calls. On 6 December our
  modem ran no second line with a profile switched on in slot 2
  ("Secondary GW: session doesn't exist"); cerro's preparation step for
  the second card is the thing to read before anything is tried.
- What Störm wants (13:10), which replaces the answer "not necessary"
  given here earlier in the day: the same behaviour as under Android.
  Texts work on both lines and neither blocks the other; a call can be
  on one line while data runs; and the open question is whether, during
  a call on one line, a call to the other can be shown as waiting and
  switched to.
- What Android does on this phone, from Sony's help guide for the Xperia
  1 VI ("Setting SIMs", read whole): the phone is dual SIM by one card
  and one eSIM (XQ-EC54). A call to the other line while one line is
  unreachable is handled by "Smart Forwarding", which forwards calls to
  the other SIM; it may not be available for some pairs of operators.
  And with one SIM for calls and the other for data, the guide says the
  internet may not be reachable during a call, and gives the cure:
  switch mobile data to the calling SIM automatically for the length of
  the call. Our own record has the phone built as dual standby under
  Android (status log, 1 December).
- So "the same as Android" is four things: both lines registered; texts
  on both; data moved to the calling line during a call; and a divert at
  the network so that a call to the other line arrives as a waiting call
  on the line in use. The first two are shown on this chip (cerro); the
  third is the modem's temporary data switch, which cerro's notes name
  as a request, and it also needs VoLTE, since a 2G call carries no data
  at all; the fourth needs each operator to allow the divert, and
  then call waiting in the dialler (Three-way calling, above).
- So the answer to the open question, as far as read: yes in the way
  Android does it, by a divert and call waiting, if both operators
  allow it; not by the modem taking two calls at once. Whether Lebara
  and Andrews & Arnold each allow such a divert is to ask.
- Störm, 14:58, on a "SIM switch tile" in the draft Roadmap list: with
  dual standby the subscriber can be called or messaged on either SIM,
  can call or message out on either, and can use data on either. The
  one conflict is that calls cannot be made on both at once, which is
  why call waiting needs IMS routing or call forwarding. So no switch
  of the SIM in use is wanted. What is wanted: a switch for the data
  SIM; the outgoing SIM chosen at the time a message is sent or a call
  is placed; nothing for incoming, which depends only on who calls or
  messages. Störm's Roadmap review already has these as "Data SIM
  provider switch tile", a SIM store and display and an outbound SIM
  selector in Spacebar, and the same two in Plasma Dialer.

### Emergency alerts

Rewritten in the day from Störm's sources and from what they led to. The
night's version said the UK's channels and networks were "not read from a
primary source"; Störm found them at once. They are below, with where each
fact comes from. Störm's judgement, which the reading supports: this item
is work to do, not a blocker.

**What has to exist on the phone**

1. The modem told which channels to listen to. Through ModemManager, once
   it can do that for our kind of modem (below).
2. A service that sets the channels at every start, takes each message
   from ModemManager and keeps it. cellbroadcastd does this.
3. Something that shows the message the way an alert must be shown: on
   the screen at once, with its own sound and vibration, even when the
   phone is silent, and kept so it can be read again. Plasma has no such
   piece; an ordinary notification is the least that works.

**The channels, from the two specifications**

ETSI TS 102 900 (v1.3.1, February 2019, EU-ALERT; clauses 1 to 6 read)
names the alert types, sets each beside an American (CMAS) type (its
Table 1), and says in clause 5.2.1 that the identifiers are those of the
matching CMAS types. 3GPP TS 23.041 (v14.2.0; the identifier table of
clause 9.4.1.2.2 from 4352 to 6399, its two notes, and clauses 9.1.3.1
and 9.1.3.4 read) gives the numbers. Together:

| Type (CMAS name) | Local language | Extra languages | Rule in TS 102 900 |
| --- | --- | --- | --- |
| EU-Alert level 1 (Presidential) | 4370 (0x1112) | 4383 | no opt-out |
| EU-Alert level 2 (Extreme) | 4371-4372 | 4384-4385 | opt-out allowed |
| EU-Alert level 3 (Severe) | 4373-4378 | 4386-4391 | opt-out allowed |
| EU-Alert level 4 (Public Safety) | 4396 (0x112C) | 4397 | opt-out allowed |
| EU-Amber (child abduction) | 4379 | 4392 | opt-in |
| EU-Monthly Test (Required Monthly Test) | 4380 (0x111C) | 4393 | optional for a phone |
| EU-Exercise | 4381 | 4394 | for further study |
| EU-Reserved (operator; in EU-Alert, government requests to operators) | 4382 | 4395 | |
| EU-Test (State/Local Test) | 4398 (0x112E) | 4399 | opt-in |

- Within levels 2 and 3 each number is one combination of severity,
  urgency and certainty. 4378 is "severe, expected, likely".
- The local-language numbers (4370 to 4382, 4396, 4398) are for messages
  in languages a phone must take; the others follow the phone's language
  setting (TS 23.041, note to the table).
- Each country decides which types it uses (TS 102 900, 5.2.1). EU-Info
  is obsolete; level 4 replaced it. The introduction names UK-ALERT as
  the United Kingdom's variant of the scheme ("UK-ALERT signifying the
  United Kingdom").
- The summary Störm pasted is right on 4380 and wrong on 4398: by both
  specifications 4398 is EU-Test, the opt-in test; exercise is 4381 and
  operator use 4382.

**What the UK sends (three sources that agree)**

- GOV.UK's own code. alphagov/emergency-alerts-utils (88c4d71, 8 December
  2026, MIT; `emergency_alerts_utils/xml/common.py`, `ibag.py` and
  `cap.py` read) has four channels a sender may pick, and its comment
  says where each goes out: "government" on 4370, "severe" on 4378,
  "test" on 4380 and "operator" on 4382. In one of its two message
  formats the category is written out ("4370-CAT1-ENGLISH",
  "4378-CAT3-ENGLISH", "4380-CAT5-ENGLISH", "4382-CAT7-ENGLISH"); every
  alert is marked severe, expected, likely, which is 4378's combination
  in the specification. alphagov/emergency-alerts-api (adea8a8) has the
  four names without numbers; the operator requests portal (036b2b4,
  README read) and the GOV.UK developer manual page (read whole) hold
  nothing on channels.
- The project team's own account. Frazer Rhodes, who worked on the
  national project, wrote four articles (all read whole in the day,
  through Störm's browser; the site refuses a plain download). The UK
  handset specification took 4370, renamed "Government Alert", with no
  opt-out; 4371 to 4372 as extreme and 4373 to 4378 as severe, both with
  opt-out; and the test channels 4380, 4381 and 4382. Left out at the
  start: Amber alerts, public safety (4396) and the channel for
  targeting by the phone's own position (4400). Phones needed an update
  from their makers to switch the UK's set on.
- What Android listens to in the UK. The Android source's cell broadcast
  app has a UK file (CellBroadcastReceiver, main at 17f1a4acf0,
  `res/values-mcc234/config.xml`, read whole): 4370 always on; 4371 to
  4372; 4373 to 4378; 4380 (monthly test); 4381 (exercise); 4382 only on
  debug builds; each of the first five with its extra-language twin
  (4383, 4384 to 4385, 4386 to 4391, 4393, 4394). Amber, public safety
  and the earthquake and tsunami (ETWS) channels are empty for the UK.

So the UK's set is settled: live alerts on 4370 and within 4371 to 4378
(today's sender uses 4370 and 4378), tests on 4380 to 4382.

**The set for this phone**

- Always on: 4370 to 4378. No setting switches 4370 off.
- Opt-in, for tests and for our own checking: 4380, 4381, 4382.
- The extra-language twins (4383 to 4391, 4393, 4394): Android takes
  them in the UK, and alerts in Wales have gone out in English and Welsh
  (BT's page; a bilingual test is in Rhodes's account of March 2021). To
  include, since they cost nothing; how the UK marks a Welsh message is
  not read.
- Not in the UK's set: 4379, 4396 to 4399. For use abroad the country's
  own list decides (cellbroadcastd takes it from the provider database).
- This replaces the set in the day's first reply (4370 to 4379 and 4396
  always, 4380 to 4382 and 4398 opt-in), which was the standard's whole
  local-language list and wider than the UK uses.

**Which networks carry them**

- 4G and 5G only, on every UK network; not 2G or 3G; no mobile data or
  Wi-Fi needed (gov.uk "How emergency alerts work", read whole; BT's "10
  things to know", read whole, point 5: "You do not need mobile data or a
  Wi-Fi connection"). gov.uk adds that phones other than iOS and Android
  ones "may also receive alerts", which is the only official word on a
  phone like ours.
- Why 4G and 5G (Störm's note on Rhodes's part 1; the reasons are in his
  part 2): it reached most people soonest, with 3G on its way out and
  2G-only phones unlikely to show an alert anyway; 2G and 3G were left
  open for later.
- The specification itself asks for 2G as well as later technologies
  (TS 102 900, 5.4), so 4G and 5G only is the UK's choice.
- Each UK network runs its own broadcast centre; Vodafone's, which our
  Lebara SIM is on, is from a different maker than the other three
  (Rhodes, part 2). A broadcast is repeated while it runs, so a phone
  entering the area or coming back to 4G still gets it (part 1), and in
  the first field test alerts arrived about ten seconds after sending
  (part 3).

**Not part of VoLTE**

- On 4G a warning goes from the broadcast centre through the network's
  core to the base stations, which broadcast it to every phone in the
  cell (TS 23.041, 9.1.3.4, read). IMS has no part in it. That bears out
  the forum post Störm quoted (attah, Sailfish forum, April 2023: alerts
  are "a base LTE feature, not something from the IMS(VoLTE) subsystem").
- So this item does not wait on VoLTE. One link remains: while our calls
  fall back to 2G, no alert can arrive during a call.
- A phone with no SIM file for it accepts warnings on every network, and
  a phone in limited service must still show them (TS 23.041, 9.1.3.1).

**What a phone must do with one (TS 102 900, clause 6.1)**

Show it at once without the user doing anything, ahead of other
functions but without ending a call or data session; a sound and a
vibration used for nothing else; keep it on screen until dismissed; let
it be read again later; no forwarding, replying or copying; cope with
several within seconds; never fetch a link in it by itself. In the UK
the live channels sound even on a silent phone (gov.uk; Rhodes).

**The warning from Sailfish (Störm's source)**

The Sailfish forum thread on the UK tests (55 posts, read whole): Sony
Xperias running Sailfish showed nothing in the UK's tests of 23 April
2023 and 7 September 2025, one of them on Lebara, while Android and
Apple phones beside them sounded. One Xperia in Italy did show an alert,
without sound. A later post says Sailfish 5.2 can subscribe to chosen
channels. So a modem that can receive is not enough: unless the host
asks for the channels and presents the message, nothing appears. A
second-hand account there says the UK's is a plain TS 102 900 system
with level 1 renamed, which the sources above confirm.

**Where the Linux side stands**

- ModemManager 1.24.2 has cell broadcast only for modems driven by AT
  commands; its QMI modem class has none (no cell broadcast code in
  `mm-broadband-modem-qmi.c` at 1.24.2). Its main branch (2c0ecd7, 17
  November 2026; tags 1.25.1-dev and 1.25.95-dev) has it for QMI,
  through the modem's messaging service. Ours is QMI over QRTR. So
  alerts need the next ModemManager release, or that work carried back
  into our 1.24.2 package. How large that is, is not yet counted.
- The `mmcli` options in Störm's pasted summary are real
  (`--cell-broadcast-status`, `--cell-broadcast-set-channels`, and two
  for listing and deleting; read in 1.24.2's `mmcli`). On our modem they
  are expected to answer that there is no such interface until
  ModemManager is newer. A reading that would show it is offered and not
  yet made.
- cellbroadcastd (devrtz, 598bb61, 14 July 2026; daemon GPL-3.0-or-later,
  library LGPL-2.1-or-later): sets the channels through ModemManager and
  stores the messages; needs mm-glib 1.24 or later, gmobile and the
  provider database. By default it takes the country's channels from
  that database; its built-in list, used when the country has none, is
  4370, 4371 to 4372, 4373 to 4378, 4379 and 4397, by level. It can
  raise an ordinary notification per alert (off by default).
- Fault 1, to report upstream: its built-in public-safety channel is
  4397, which is the extra-language twin; the local-language one is 4396.
- The provider database (GNOME mobile-broadband-provider-info, 873ae11,
  19 November 2026) has channel lists for Germany, Israel, the
  Netherlands and the US, and none for the UK. So on a UK SIM
  cellbroadcastd would fall back to its built-in list: the live channels
  are covered, 4379 and 4397 are extra, and no test channel is on. A UK
  entry is a contribution we can write from the sources above.
- Fault 2, not ours to fix but not to copy: the Netherlands entry labels
  4382 as the EU test; by the specifications 4382 is the reserved one
  and EU-Test is 4398.

**How to test**

- No one can make a live alert on demand. But the national tests are not
  the only live check, as the night's version said. gov.uk has a page on
  operator tests (read whole): the Government and the networks run them
  now and then, most phones do not get them, and the message has
  "operator" in its title. Planned ones are listed on gov.uk's "Service
  tests" page (none listed today). With 4380 to 4382 switched on, such a
  test would reach this phone. In the test of 22 June 2021 a phone
  needed the operator channel on, 4G or 5G, the right network and the
  right place, inside a window of minutes (Rhodes).
- National tests so far: 23 April 2023 and 7 September 2025 (gov.uk's
  past alerts page, read; BT). Live alerts on that page run from 2024 to
  August 2026.
- Without the network: ModemManager's own tests feed made-up messages.
- One reading on the phone, when Störm wants it: `mmcli -m any
  --cell-broadcast-status`, which only reads.

**Störm's sources for this item, and what each gave**

| Source | Störm's quote or note | Read how | Gave |
| --- | --- | --- | --- |
| ETSI TS 102 900 v1.3.1 | the introduction's passage on country names (EU-ALERT, NL-ALERT, UK-ALERT) and uniform behaviour when roaming | downloaded, clauses 1 to 6 whole | the types, the opt-out rules, the bearer clause, the handset rules |
| Wikipedia, "EU-Alert" | the UK line: launched in 2023; not in the EU but "is part of ETSI and is implemented as such" | downloaded, whole | a table that agrees with the one above; the list of countries |
| Sailfish forum, UK announcement thread | attah's post that alerts are a base LTE feature and not IMS | raw thread, whole | the Xperia results; the second-hand account of the UK system |
| Frazer Rhodes, Medium, part 1 | "why alerts only work on 4g and 5g" | Störm's browser, whole; parts 2 and 3 and "Where's my Emergency Alert today?" read as well | the UK's channel choice, the reasons for 4G and 5G, the tests of 2021 |
| BT newsroom, "10 things to know" | "No mobile data or wifi needed, but 4g or 5g neeed", with point 5 | downloaded, whole | networks; 2G to be phased out; test dates; the bilingual alert in Wales; opt-out |
| gov.uk, "How emergency alerts work" | link | downloaded, whole | networks; which phones; "other phones" line |
| GOV.UK developer manual, emergency alerts | link | downloaded, whole | how the website is served; nothing on handsets |
| alphagov/emergency-alerts-operator-requests-portal | link | cloned, README | operators upload broadcast logs; no channels. It led to emergency-alerts-utils, which has them |
| Pasted summary (test and operator channels; cellbroadcastd; mmcli) | 4380 and 4398; two mmcli commands | checked against the specifications and ModemManager's source | 4380 right, 4398 wrong; options real; "channels follow the SIM's country" true only where the database has the country |
| Links inside that summary | TS 123 041; a gist; a Pixel support thread; phosh.mobi; a Debian package list | TS 23.041 as above; the gist read whole (pointers to the specifications and to Android's code); the last three not read, not needed: the specifications and the UK sources settle the numbers | |

Störm's long quotes from the specification, BT and the forum are not
copied into this public file; they are given by clause, point and post,
with a short phrase each. The full passages are in the sources.

**Still open**

- The size of the ModemManager work (wait for a release, or carry back).
- Who shows the alert in Plasma, and whether it can sound on a silent
  phone (not read in Plasma's notification code).
- A UK entry for the provider database, and the report of fault 1.
- How a Welsh-language alert is marked.

## 3. Order

Störm's order of 8 December, 12:15, which replaces the night's proposal:

1. The possible blockers are sorted by level (section 6); Störm decides
   the Roadmap from that.
2. A fuller rundown, with fuller sourcing, of the high-level ones.
3. K16 takes on the high-level ones that a kernel can address.
4. K17 takes the other kernel items. One image name at a time: K16, then
   K17, with no K16A or the like.
5. Then the mop-up items left from K15 and K15a.
6. Then telephony.

Inside telephony, the order that the day's reading suggests (to settle
when that stage is reached):

1. Call audio, on 2G, since it is the one function nothing else can
   stand in for and it is unproven on this chip: the voice profile
   built on the laptop from Sony's ACDB, the voice session's sound
   modules, the UCM verb, a call with speech. Which series the sound
   modules come from is the Telephony stage's decision (Störm, 14:58);
   linux-perpetua's needs draft 0085 in the running kernel, marble's
   needs nothing more built in than K15 has.
2. VoLTE: registration first (81voltd with a settings helper as cerro
   shows it, or our own daemon; section 4), then a call that stays on 4G
   or 5G, then speech, then a text over IMS.
3. Items that need only a reading or a small unit: USSD test, SAR unit,
   hold and waiting through mmcli, a note to Andrews & Arnold about a
   test 999 call.
4. Emergency alerts: the ModemManager question, cellbroadcastd, the UK
   entry, the presentation.
5. eSIM with lpac, read-only first.
6. The UI items (proximity, power button, hold and conference), which
   are KDE work and can be offered upstream.
7. Last: speakerphone, a second line in service, Bluetooth calls, call
   recording, Wi-Fi calling.

## 4. Questions for Störm

1. The platform proposal of section 1: the modem route for calls and
   VoLTE, ModemManager kept, Wi-Fi calling apart.
2. The IMS programs, reopened in the day: 81voltd with a settings helper,
   which cerro shows registering on this chip (the helper is Python and
   needs a libqmi fork), or a daemon of our own from dmail's code, or
   81voltd with the helper's few messages rewritten against the libqmi
   we already ship. To decide at the telephony stage, after reading
   whether libqmi's main branch now has those messages.
3. Whether to ask the phonewave people about a modem stop (they note the
   same reset on two phones; K16 rundown, 35i), and the cerro project
   about speech in calls and about its resets.
4. Emergency calls: a note to Andrews & Arnold asking how a test 999
   call from this phone could be arranged (Call tuning). The night's
   line here, that no test route was known, was wrong.
5. Call recording: is network-side recording on the Andrews & Arnold
   line enough for now.
6. Emergency alerts: wait for ModemManager's next release, or carry the
   work back; a UK entry for the provider database; the report of the
   4396 and 4397 slip to cellbroadcastd.
7. A second line: is a divert at the network enough for now.

## 5. To fetch or to ask

Read in the day and no longer open: the UK's alert channels and
networks; the four Rhodes articles; the Ofcom section (whole, through
Störm's browser: it is the passage Störm pasted and nothing more).

Still open:

- Whether Qualcomm's modem builds the Wi-Fi calling tunnel itself under
  Android (Wi-Fi calling). First step: the search of Sony's kernel for
  the modem's Wi-Fi data path.
- PipeWire and WirePlumber on hands-free call control with ModemManager
  (the setting `bluez5.hfphsp-backend-native-modem`): seen in search
  results only; the source is the thing to read.
- linux-perpetua's full history, for the authors of the voice session
  and GPR commits (needed for credit before any of it enters our
  series).
- cerro's preparation step for the second card, and its five
  ModemManager patches not yet read (status log, 6 December).
- OpenIMSD's own site and source (the settings helper cerro uses), and
  whether libqmi's main branch has the IMS settings messages.
- Plasma's notification code, for an alert that sounds on a silent
  phone.
- From the pasted summary's links, not read and not needed: a Pixel
  support thread, phosh.mobi, a Debian package list.

## 6. Possible blockers, by level (for Störm's Roadmap decision)

"High level" here means: it may have no fix on this phone, and other
things hang on it. "Lower level" means: it may stop one function, or
there is a known way round. "Work" means: the route is known and only
the doing is left. The kernel-side ones are in the K16 rundown, section
8; the two lists are meant to be read together.

High level, phone side:

1. Speech in a call. Störm asked whether call audio is a blocker or
   work. Expected to be work: the design is shown on the chips either
   side, and it applies and compiles on our tree. But no project read
   has speech in a call on SM8650, the one that tried by another route
   did not get the far end's voice, and it is the function a phone
   cannot do without. Counted here until one call with speech both ways
   has passed.
2. VoLTE with a UK operator. Registration and call set-up are shown on
   this chip (cerro), on a Chinese network. Not shown: Lebara on
   Vodafone accepting this phone from Linux. Why it is high level: 2G
   goes in spring 2030 on Vodafone, and until then a call has no data
   beside it and can receive no alert. If registration needs another
   operator profile or a stored setting, it is tied to the modem-restart
   limit (K16 rundown, 35i).

Lower level, phone side:

3. Emergency calls: unverified, and they must be verified before the
   phone is relied on as the only phone. The route is a test arranged
   through a provider.
4. A SIM or eSIM of another operator: needs another operator profile,
   which today can be applied neither by a modem restart nor by a
   restart of the phone.
5. Wi-Fi calling: work to create one, on a design not shown for this
   kind of modem by anyone read. Blocks nothing else.
6. Bluetooth calls: work to create one; new kernel work that no project
   read has. Blocks nothing else.
7. Call recording on the handset: work to create one (a new graph).
   Network-side recording may cover the need. Recording over Bluetooth:
   not a high-level blocker, and a limit Störm can live with if
   required; not dropped (corrected at 13:10).
8. Both lines in service as under Android (Störm, 13:10): wanted.
   Shown on this chip for registration, texts and data; calls on the
   second line untried. A call to the other line during a call is done
   under Android by a divert at the network (Dual SIM).
9. Call quality: Sony's calibration is for another microphone port, and
   the echo and noise modules may need loading from the phone's own
   partition. This costs quality, not the call.

Work, phone side (Störm: "not blockers, just need resolving"; agreed):

10. Emergency alerts: a newer ModemManager or the work carried back,
    cellbroadcastd, a UK entry, the presentation.
11. Plasma Dialer's gaps: proximity, hold, waiting and conference,
    ending a call with the power button.
12. USSD test, SAR unit, speakerphone profile, eSIM with lpac (with its
    own rundown before any change to a profile).

Störm's own ranking (8 December, 13:10), which decides:

- High: the modem stop; the supply-rail reset (L2G); camera power.
- Mid: sleep.
- Hard work: voice calls; camera recognition; camera tuning;
  fingerprint set-up; the NFC sensor; NFC payment recognition; NFC use
  through the Tutu wallet (awaited; Workspace doc, Android apps, 20
  November);
  Wi-Fi calling; the pedometer; VoLTE; call quality; microphone
  quality; call recording; dialler functions; the clock offset; the SAR
  unit; USSD; the mop-up; lpac; emergency calls; emergency alerts.
- Blockers Störm can live with if required: the SSH link (restart until
  it works); recording over Bluetooth (the speakerphone or a headset
  instead); no fallback slot (Android is not used); the microphone
  click; the dark start.
- Next focus: the modem stop, the supply-rail reset, camera power, and
  Arch on the internal storage, encrypted, with how to recover if that
  goes wrong.
- Not on Störm's lists and raised in reply: both lines in service;
  Bluetooth calls (a headset in a call).
- Störm, 13:37: dual SIM standby is to be addressed in telephony, as
  under Android: data on one line and calls on the other, voice calls
  passed on, and texts sent and received while the other line is in
  use. Störm takes the Xperia 1 VI to be dual standby, not dual active,
  which is what our record and Sony's help guide say.

Is there any chance (Störm, 14:58: "if there's no chance of cameras,
voice calls, or changing sim/provider, then I need to know now")?
Cameras are in the K16 rundown, section 8. The other two, from what has
been read; nothing here is measured on this phone unless it says so:

- Voice calls. Nothing read says "no chance". Measured here: calls
  connect both ways on 2G, with no sound (4 and 5 December). What is
  missing is speech, which is the sound processor's voice session. It
  is shown with open code on the same sound system on the OnePlus 12R
  (SM8550; "works", 21 October 2026, on a call that fell back to 3G)
  and the RedMagic 11 Pro (SM8850; two-way speech, "partial")
  (phonewave, `FEATURES.md`, at 28ad2fd), and on the Poco F5
  (marble-call-audio's README). On SM8650 nobody read has it; cerro
  failed by another route. What could still stop it here: Sony's call
  calibration is written for another microphone port, and call modules
  the sound processor may want loaded. The test that decides is one 2G
  call with speech both ways. It needs the voice session's sound
  modules, a voice profile built from Sony's ACDB and call settings in
  the sound profile; a kernel change alone tests nothing.
- A change of SIM or provider. Nothing read says "no chance" either,
  and less is at stake than the words "modem stop" suggest. From
  ModemManager's source, a SIM taken out and another put in is a card
  refresh with no modem restart; untried here with another operator's
  SIM. What is blocked today is only a change of the modem's operator
  profile (the one Android left is UK-VoLTE-Vodafone): choosing another
  restarts the modem, which resets the phone, and the modem's files do
  not last over a restart. What the profile is needed for is not
  measured: whether another operator's SIM registers, carries data and
  texts and connects 2G calls with Vodafone's profile left on is the
  test, and it needs no kernel. For VoLTE, cerro registered with the
  settings sent to the modem at run time and no profile change, on a
  Chinese network. The ways out if a profile change does prove
  necessary: a modem stop that works (K16's three tests); modem files
  that last (the rundown on a writable copy on the card); Sony's
  settings units read at modem start; and, on paper and untested,
  letting Android choose the profile once.

## 7. Lines of the night's draft corrected in the day

1. Emergency alerts: "The UK's channels and which networks carry them:
   not read from a primary source tonight." Wrong to leave unread;
   Störm found them at once. Now read (section 2, last item).
2. Questions, emergency calls: "Operators offer no test number known to
   me; this may stay untested by decision." Wrong; BT's procedure,
   published by Ofcom, offers test calls through a provider.
3. Dual SIM: "two lines at once has no working example in any project
   read." Wrong against our own status log of 6 December (cerro).
4. Section 1: "nothing is proven for this chip." Wrong for IMS
   registration and call set-up (cerro); still true for speech.
5. Emergency alerts, test: "the national test days are the only live
   check." Wrong; operator tests exist and are listed on gov.uk.
6. Section 5 listed the Rhodes articles and the Sailfish thread as seen
   in search results only. All are read now.

7. Call recording and section 6 (written in the day): "Recording over
   Bluetooth is dropped (Störm)." Störm did not say that; zey said it
   was not a high-level blocker. Corrected at 13:10.
8. Dual SIM (written in the day): "not necessary". Störm wants both
   lines in service as under Android. Corrected at 13:10.

9. Draft Roadmap list (13:57): "Port linux-perpetua's sound modules",
   and the same presumption in sections 1 to 4 here. Störm has not
   decided the platform (14:58). Marked as proposals.
10. Draft Roadmap list (13:57): "SIM switch tile". No switch of the
    SIM in use is wanted; a data SIM switch is, with the outgoing SIM
    chosen at the time of each call or message (Störm, 14:58).

The cause of the first six is the same: a search, a fetch or a look in
our own records would have answered, and was not made. The others are
misreadings of Störm's words, or a proposal written as if decided.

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

Added in the day (8 December 2026):

- ETSI TS 102 900 v1.3.1 (2019-02), EU-ALERT:
  https://www.etsi.org/deliver/etsi_ts/102900_102999/102900/01.03.01_60/ts_102900v010301p.pdf
  (clauses 1 to 6 read whole; Störm's source).
- ETSI TS 123 041 v14.2.0 (2018-01), which is 3GPP TS 23.041:
  https://www.etsi.org/deliver/etsi_ts/123000_123099/123041/14.02.00_60/ts_123041v140200p.pdf
  (clause 9.4.1.2.2's identifier table from 4352 to 6399 and its notes;
  clauses 9.1.3.1 and 9.1.3.4; the rest not read).
- alphagov/emergency-alerts-utils 88c4d71 (MIT): `xml/common.py`,
  `xml/ibag.py`, `xml/cap.py`. alphagov/emergency-alerts-api adea8a8.
  alphagov/emergency-alerts-operator-requests-portal 036b2b4 (README;
  Störm's source).
- Android Open Source Project, packages/apps/CellBroadcastReceiver, main
  at 17f1a4acf0: `res/values-mcc234/config.xml` (whole) and
  `res/values/config.xml` (the channel arrays).
- gov.uk: "How emergency alerts work" (Störm's source), "About Emergency
  Alerts", "Operator tests", "Service tests", "Announcements", "Past
  alerts": https://www.gov.uk/alerts and the pages under it, each read
  whole on 8 December 2026. GOV.UK developer manual, "Emergency alerts"
  (Störm's source; last updated 25 June 2025).
- BT newsroom, "10 things to know about the UK's Emergency Alerts
  system" (Störm's source; read whole):
  https://newsroom.bt.com/10-things-to-know-about-the-uks-emergency-alerts-system/
- Frazer Rhodes on Medium (read whole through Störm's browser): "A
  history of Emergency Alerts in the UK", parts 1 (Störm's source), 2
  and 3 (March 2022), and "Where's my Emergency Alert today?" (22 June
  2021).
- Sailfish OS forum, "UK emergency announcement didn't work", thread
  15473 (Störm's source; raw text, 55 posts, read whole).
- Wikipedia, "EU-Alert" (Störm's source; read whole).
- Ofcom, "Telecoms industry guidance", the section on 999 test call
  handling (Störm's source and paste; the section read whole through
  Störm's browser):
  https://www.ofcom.org.uk/phones-and-broadband/telecoms-infrastructure/telecoms-industry-guidance
- xsrf's gist on cell broadcast channels (a link in the pasted summary;
  read whole): pointers to the specifications and to Android's code.
- GNOME/mobile-broadband-provider-info 873ae11: `serviceproviders.xml`,
  the channel entries.
- ycrrongos/SM8650-mainline_linux-cerro 27e6ed7 (GPL-2.0; in our records
  since 2 December): `README.md`, `docs/STATUS.md`, `docs/PORTING.md`,
  `docs/GOTCHAS.md`, and the notes of `patches/cellular-ims-c1`,
  `audio-ar-voice-c1`, `cellular-voice-domain-c1`, `cellular-dsds-c1`
  (each read whole); `cellular-ims-c1/qcom-imsd-patches/main.py` in the
  states that send anything. By its own README an AI-assisted project;
  its results are its own records.
- This repository's status log: 1 December (operator profiles, Ofcom's
  2G dates, rmtfs, dual standby), 6 December (cerro's two lines).
- Sony, Xperia 1 VI (XQ-EC54/XQ-EC72) help guide, "Setting SIMs"
  (downloaded and read whole, 8 December 2026):
  https://helpguide.sony.net/mobile/xperia-1m6/v1/en/contents/setting_sim.html
