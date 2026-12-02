# Draft: KDE bug report, plasma-nm mobile data switch

Authors of this note: Störm (spoorun) assisted by Claude, 2 December 2026.

Draft for Störm to file on bugs.kde.org (product plasma-nm; pick the
closest component). Search there for a duplicate first. Fill in the two
versions marked below from Plasma's Info Center before filing.

---

**Summary:** Switching mobile data on after switching it off fails with
"no-secrets" ("The connection was modified since activation")

**STEPS TO REPRODUCE**
1. Have a mobile broadband connection whose password is stored by
   NetworkManager (gsm.password-flags 0), and let it connect.
2. Switch Mobile Data off in Plasma Mobile's quick settings.
3. Switch Mobile Data on again.

**OBSERVED RESULT**
The connection does not come up. NetworkManager logs:

```
device (qrtr0): Activation: starting connection 'Lebara' (...)
device (qrtr0): state change: disconnected -> prepare (reason 'none', managed-type: 'full')
device (qrtr0): state change: prepare -> need-auth (reason 'none', managed-type: 'full')
modem["qrtr0"]: modem-secrets: The connection was modified since activation
device (qrtr0): state change: need-auth -> failed (reason 'no-secrets', managed-type: 'full')
device (qrtr0): Activation: failed for connection 'Lebara'
```

Choosing the same APN in the cellular settings' APN list then connects.

**EXPECTED RESULT**
The connection comes up.

**ADDITIONAL INFORMATION**
When switched on, CellularModem::setMobileDataEnabled()
(libs/cellular/cellularmodem.cpp) sets the last used connection to
autoconnect, sends the update and calls
NetworkManager::activateConnection() straight away, without waiting for
the update. NetworkManager copies the connection when the activation starts
and refuses secrets to the activation once the saved connection no longer
matches that copy (nm_settings_connection_has_unmodified_applied_connection(),
which ignores only secrets and timestamps). The update lands after the copy,
so the request for the stored password fails. Switching off had set
autoconnect to false on every connection of the modem, so every switch-on
after a switch-off changes the connection. activateProfile(), used by the APN
list, changes autoconnect only on its local copies and does not send an
update before activating, which is why that path works.

The same code is on master (6edeadf, 2 December 2026). A fix that activates
once the update has completed is offered as a merge request: (link to be
added).

**SOFTWARE/OS VERSIONS**
- Linux: 7.3.5 (aarch64), Arch Linux ARM, Sony Xperia 1 VI (SM8650)
- Plasma Mobile: 6.8.3
- plasma-nm: 6.8.3
- KDE Frameworks: (from Info Center)
- Qt: (from Info Center)
- NetworkManager: 1.58.1
- ModemManager: 1.24.2 (with a local patch that binds the connection's
  QMI clients to the primary SIM subscription; it does not touch secrets)
