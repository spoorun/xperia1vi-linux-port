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
  (answer 181 d). Whether 0001 and 0002 go into the same package is Störm's
  choice. The recipe waits for Arch's geoclue 2.8.2-2 recipe.
