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
libmm-glib 1.24 headers; not yet built or tested on the phone; not yet
compared with GeoClue's main branch (gitlab.freedesktop.org cannot be
reached from Claude's workspace). The recipe still to add: Arch's geoclue
2.8.2-2 recipe with these two patches and pkgrel 2.1, once Störm has copied
Arch's recipe.
