# plasma-nm 6.8.3 patches

Authors of this note: Störm (spoorun) assisted by Claude, 2 December 2026.

- 0001 (2 December 2026): the cellular library's mobile data switch waits
  for NetworkManager to save the connection's autoconnect change before it
  activates the connection. Without this, switching mobile data on after
  switching it off fails with "no-secrets": NetworkManager refuses secrets
  to an activation whose connection was modified after the activation
  started. Applies to plasma-nm v6.8.3 and to master at 6edeadf
  (2 December 2026). Not yet compiled or tested. Drafted for a merge request
  on invent.kde.org (Störm's choice, 936 b); the bug report draft is
  docs/upstream/2026-12-02-kde-plasma-nm-mobile-data-switch.md.

Source: KDE plasma-nm, https://invent.kde.org/plasma/plasma-nm (read through
its GitHub mirror, https://github.com/KDE/plasma-nm, tag v6.8.3 at 898576c).

- 0002 (3 December 2026): the mobile Wi-Fi page's switch
  (kcms/kcm_wifi_mobile/ui/main.qml) sends its request from onToggled
  instead of onCheckedChanged, so only a tap sends one. Before, every
  change of the switch's state, its own rebinding and NetworkManager's
  reports included, sent a new request, and Wi-Fi flipped off and on
  (NetworkManager's log on the phone, 3 December 2026, 14:48:13). The
  hotspot and roaming switches already use onToggled. Applies to v6.8.3
  and to master at fc94f76 (3 December 2026). Not yet built or tested.
  Authors of this entry: Störm (spoorun) assisted by Claude.
