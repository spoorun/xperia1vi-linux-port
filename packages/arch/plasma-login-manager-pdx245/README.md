# plasma-login-manager-pdx245

KDE's Plasma Login Manager 6.8.3 with three patches written for the Xperia 1 VI
port (pdx245) and meant to be offered upstream to KDE:

1. `0001` greeter: add number pad and pattern pad password entry
   (setting `[Greeter] PasswordInput` = `text` (default), `pin` or `pattern`).
2. `0002` greeter: add option to keep the login form shown
   (setting `[Greeter] HideLoginFormWhenIdle`, default `true`).
3. `0003` kcm: show both settings on the Login Screen settings page.

Each patch file starts with a short header (subject, base commit, author,
licence note, description); the diff follows. The patches apply with
`patch -Np1` to tag v6.8.3 (commit 74977cb6d2c004e30ceff121f26f059ced39dff9).
For submission they are to be moved onto plasma-login-manager's master branch
and sent as merge requests on invent.kde.org.

Built on the phone with `makepkg`, exactly as Arch builds its own package
(same KDE release tarball and checksum, same cmake options), plus the patches;
the package provides and conflicts with Arch's `plasma-login-manager`.
Rebuild after every Plasma or Qt update.

pkgrel 3 (30 November 2026): built from the release tarball as Arch does;
patch 0001 version 2 places the pads outside the 10-grid-unit form box, so
they fit a phone screen.
The way back is Arch's own package from pacman's cache (System Config).

Written 30 November 2026 by Störm, assisted by Claude Opus 5.5 (claude.ai).
Records: Workspace S89, System Config, Tasks.
