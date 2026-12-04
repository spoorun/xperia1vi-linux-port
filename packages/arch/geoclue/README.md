# geoclue: patches for the port

Authors of this note: Störm (spoorun) assisted by Claude, 3 December 2026.

Two patches on GeoClue 2.8.2, the version Arch Linux ARM ships (2.8.2-2),
made against the 2.8.2 release's `src/gclue-modem-manager.c`:

- 0001: checks that the modem offers GPS before setting a GPS refresh rate
  and before enabling assisted GPS. On this phone ModemManager's location
  lists no GPS, so GeoClue logs "Failed to set GPS refresh rate … GPS not
  supported" and fails an assertion in enable_agps at every start.
- 0002: skips both when the modem-gps source is disabled in the
  configuration (it is, by /etc/geoclue/conf.d/90-pdx245.conf), so GeoClue
  never reconfigures the modem's GNSS engine through ModemManager while our
  location daemon drives it. The 3G (cell) and Wi-Fi (beaconDB) sources are
  not touched by either patch.

Status, 3 December 2026: syntax-checked with gcc against GLib 2.80 and
libmm-glib 1.24 headers; not yet built or tested on the phone. GeoClue's
main branch (Störm's copy of 3 December 2026) has the same
src/gclue-modem-manager.c as 2.8.2, so main does not fix this. Whether to
Decided by Störm the same evening (answers 116 d and 119 a): no patched
package for now, since today the calls only log a warning; the patches go to
GeoClue with the other reports in Batch VI, and our location daemon warns at
start if ModemManager lists GPS on the modem.

- 0003 (4 December 2026): treats any access technology that includes LTE as
  LTE. On LTE with a 5G leg ModemManager reports "lte, 5gnr", which GeoClue
  rated as an unknown technology, so it dropped the cell and the 3G source
  never queried ("3GPP cell tower info unavailable"). Applies on 2.8.2 alone
  or after 0001 and 0002. Syntax-checked; not yet built or tested. Störm
  agreed our own geoclue package for this, since upstream will be slower
  (answer 181 d). 0001 and 0002 go into the same package (Störm, answer
  202).

The recipe (4 December 2026): Arch Linux's geoclue recipe, tag 2.8.2-2
(commit 460fe14; 0BSD, Arch Linux Contributors), copied by Störm, with
Arch's own 0001-Lock-user-account.patch (GPL-2.0-or-later, geoclue
contributors; its checksum matches Arch's), aarch64 added, pkgrel 2.1, and
our 0001 to 0003 applied after Arch's patch with git apply -3. All four
apply in order to GeoClue 2.8.2 (checked on the release's sources, whose
files match the tag Arch builds from). Not yet built.

- 0004 (4 December 2026, pkgrel 2.2): adds net.hadess.SensorProxy.claim-sensor
  to GeoClue's polkit rules (data/org.freedesktop.GeoClue2.rules.in), so its
  service user may claim iio-sensor-proxy's compass; iio-sensor-proxy's
  policy otherwise allows claims only from active sessions. Agreed by Störm
  (answer 276) after a test with the same grant in
  /etc/polkit-1/rules.d/50-pdx245-geoclue-compass.rules: GeoClue claimed the
  compass and its Wi-Fi locations carried the heading. Not yet built.

Tested on the phone, 4 December 2026 (Störm):

- 2.8.2-2.1 (0001 to 0003), installed about 01:50: with Wi-Fi off, a cell
  fix ("3GPP", 185 m) within a second, and neither "Failed to set GPS
  refresh rate" nor the enable_agps assertion in GeoClue's log.
- 2.8.2-2.2 (0001 to 0004), built 02:07 and installed with the test rule
  removed: "IIO compass claimed" at 02:09:55 and released at 02:10:15, so
  patch 0004 alone lets GeoClue use the compass.
- Seen while testing: GeoClue sends a new location for every compass heading
  change, about 5.2 a second (2 to 7) with the phone lying still (heading
  changes logged from 01:59:01 to 01:59:52). Looked at under Roadmap Batch
  IV 36 (port docs: Tasks; Workspace S98).
