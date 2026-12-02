# Config files of the port

Authors of this note: Störm (spoorun) assisted by Claude, 23 November 2026.

The files under `configs/arch/files/` and `configs/nura/files/` are system files made or changed for the port between 16 and 19 November 2026, laid out by the path each has on the phone. They were written here on 23 November 2026 from the text recorded in the System Config document (revision 168, "File contents" and "File and script contents"). They were not read back from the phone that day, so a file changed on the phone since its entry may differ. The files directly in `configs/arch/` and `configs/nura/` are later ones, committed as they were made (21 November 2026 onwards). Nura (postmarketOS) is being dropped; its files are kept as a record.

| File here | Path on the phone | As described in System Config |
|---|---|---|
| `configs/nura/files/usr/local/bin/pdx245-swr-wake.py` | `/usr/local/bin/pdx245-swr-wake.py` | /usr/local/bin/pdx245-swr-wake.py (as Störm copied it from the chat of 16 November 2026; to check against the file on Nura): |
| `configs/nura/files/etc/systemd/system/pdx245-swr-wake.service` | `/etc/systemd/system/pdx245-swr-wake.service` | /etc/systemd/system/pdx245-swr-wake.service: |
| `configs/nura/files/etc/ssh/sshd_config.d/50-pdx245-keys-only.conf` | `/etc/ssh/sshd_config.d/50-pdx245-keys-only.conf` | /etc/ssh/sshd_config.d/50-pdx245-keys-only.conf (18 November 2026): |
| `configs/nura/files/etc/nftables.d/49_pdx245-ssh-usb-only.nft` | `/etc/nftables.d/49_pdx245-ssh-usb-only.nft` | /etc/nftables.d/49_pdx245-ssh-usb-only.nft (18 November 2026): |
| `configs/nura/files/etc/nftables.d/52_pdx245-kdeconnect.nft` | `/etc/nftables.d/52_pdx245-kdeconnect.nft` | /etc/nftables.d/52_pdx245-kdeconnect.nft (18 November 2026): |
| `configs/nura/files/etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf` | `/etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf` | /etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf (18 November 2026): |
| `configs/nura/files/etc/sysctl.d/60-pdx245-hardening.conf` | `/etc/sysctl.d/60-pdx245-hardening.conf` | /etc/sysctl.d/60-pdx245-hardening.conf (18 November 2026): |
| `configs/nura/files/etc/udev/rules.d/90-pdx245-hide-internal.rules` | `/etc/udev/rules.d/90-pdx245-hide-internal.rules` | /etc/udev/rules.d/90-pdx245-hide-internal.rules (18 November 2026): |
| `configs/arch/files/etc/UPower/UPower.conf.d/50-soc-qcom.conf` | `/etc/UPower/UPower.conf.d/50-soc-qcom.conf` | /etc/UPower/UPower.conf.d/50-soc-qcom.conf: |
| `configs/arch/files/etc/wireplumber/wireplumber.conf.d/51-qcom.conf` | `/etc/wireplumber/wireplumber.conf.d/51-qcom.conf` | /etc/wireplumber/wireplumber.conf.d/51-qcom.conf: |
| `configs/arch/files/etc/environment.d/50-soc-qcom-gstreamer.conf` | `/etc/environment.d/50-soc-qcom-gstreamer.conf` | /etc/environment.d/50-soc-qcom-gstreamer.conf: |
| `configs/arch/files/etc/NetworkManager/conf.d/50-random-mac.conf` | `/etc/NetworkManager/conf.d/50-random-mac.conf` | /etc/NetworkManager/conf.d/50-random-mac.conf (Nura's file, word for word): |
| `configs/arch/files/etc/systemd/network/70-wlan-keep-name.link` | `/etc/systemd/network/70-wlan-keep-name.link` | /etc/systemd/network/70-wlan-keep-name.link: |
| `configs/arch/files/home/alarm/.config/kded_device_automounterrc` | `/home/alarm/.config/kded_device_automounterrc` | /home/alarm/.config/kded_device_automounterrc: |
| `configs/arch/files/etc/modules-load.d/system_heap.conf` | `/etc/modules-load.d/system_heap.conf` | /etc/modules-load.d/system_heap.conf: |
| `configs/arch/files/etc/systemd/zram-generator.conf` | `/etc/systemd/zram-generator.conf` | The text above is the interim version of 17 November 2026, replaced on 18 November 2026 by this one (in force): |
| `configs/arch/files/etc/sysctl.d/61-pdx245-zram.conf` | `/etc/sysctl.d/61-pdx245-zram.conf` | /etc/sysctl.d/61-pdx245-zram.conf (18 November 2026): |
| `configs/arch/files/etc/systemd/system/-.slice.d/10-pdx245-oomd.conf` | `/etc/systemd/system/-.slice.d/10-pdx245-oomd.conf` | /etc/systemd/system/-.slice.d/10-pdx245-oomd.conf and /etc/systemd/system/system.slice.d/10-pdx245-oomd.conf (18 November 2026, the same text): |
| `configs/arch/files/etc/systemd/system/system.slice.d/10-pdx245-oomd.conf` | `/etc/systemd/system/system.slice.d/10-pdx245-oomd.conf` | /etc/systemd/system/-.slice.d/10-pdx245-oomd.conf and /etc/systemd/system/system.slice.d/10-pdx245-oomd.conf (18 November 2026, the same text): |
| `configs/arch/files/etc/systemd/system/user@.service.d/10-pdx245-oomd.conf` | `/etc/systemd/system/user@.service.d/10-pdx245-oomd.conf` | /etc/systemd/system/user@.service.d/10-pdx245-oomd.conf (18 November 2026): |
| `configs/arch/files/etc/systemd/user/app.slice.d/10-pdx245-oomd.conf` | `/etc/systemd/user/app.slice.d/10-pdx245-oomd.conf` | /etc/systemd/user/app.slice.d/10-pdx245-oomd.conf (18 November 2026): |
| `configs/arch/files/etc/systemd/network/10-usb0.network` | `/etc/systemd/network/10-usb0.network` | /etc/systemd/network/10-usb0.network: |
| `configs/arch/files/etc/sudoers.d/10-wheel` | `/etc/sudoers.d/10-wheel` | /etc/sudoers.d/10-wheel: |
| `configs/arch/files/etc/NetworkManager/conf.d/10-usb0-unmanaged.conf` | `/etc/NetworkManager/conf.d/10-usb0-unmanaged.conf` | /etc/NetworkManager/conf.d/10-usb0-unmanaged.conf: |
| `configs/arch/files/etc/systemd/logind.conf.d/10-phone-power-key.conf` | `/etc/systemd/logind.conf.d/10-phone-power-key.conf` | /etc/systemd/logind.conf.d/10-phone-power-key.conf: |
| `configs/arch/files/etc/systemd/system/plasma-mobile.service` | `/etc/systemd/system/plasma-mobile.service` | /etc/systemd/system/plasma-mobile.service (KDE's file from the Plasma Mobile 6.8.3 source; our one change is XDG_VTNR=1; note that it sets LANG=C.UTF-8 for the session): |
| `configs/arch/files/etc/nftables.conf` | `/etc/nftables.conf` | /etc/nftables.conf (third version, installed 18 November 2026; it differs from the second only in its first line, the two header lines about the third version, and the fo |
| `configs/arch/files/etc/ssh/sshd_config.d/50-pdx245-keys-only.conf` | `/etc/ssh/sshd_config.d/50-pdx245-keys-only.conf` | /etc/ssh/sshd_config.d/50-pdx245-keys-only.conf (17 November 2026): |
| `configs/arch/files/etc/sysctl.d/60-pdx245-hardening.conf` | `/etc/sysctl.d/60-pdx245-hardening.conf` | /etc/sysctl.d/60-pdx245-hardening.conf (17 November 2026, rewritten 15:47): |
| `configs/arch/files/etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf` | `/etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf` | /etc/systemd/resolved.conf.d/50-pdx245-no-llmnr.conf (17 November 2026): |
| `configs/arch/files/etc/udev/rules.d/90-pdx245-hide-internal.rules` | `/etc/udev/rules.d/90-pdx245-hide-internal.rules` | /etc/udev/rules.d/90-pdx245-hide-internal.rules (17 November 2026): |
| `configs/arch/files/etc/udev/rules.d/91-pdx245-swclock-offset.rules` | `/etc/udev/rules.d/91-pdx245-swclock-offset.rules` | /etc/udev/rules.d/91-pdx245-swclock-offset.rules (18 November 2026): |
| `configs/arch/files/home/alarm/.local/bin/droidloom-appid-links` | `/home/alarm/.local/bin/droidloom-appid-links` | /home/alarm/.local/bin/droidloom-appid-links (19 November 2026): |
| `configs/arch/files/home/alarm/.config/systemd/user/droidloom-appid-links.path` | `/home/alarm/.config/systemd/user/droidloom-appid-links.path` | /home/alarm/.config/systemd/user/droidloom-appid-links.path (19 November 2026): |
| `configs/arch/files/home/alarm/.config/systemd/user/droidloom-appid-links.service` | `/home/alarm/.config/systemd/user/droidloom-appid-links.service` | /home/alarm/.config/systemd/user/droidloom-appid-links.service (19 November 2026): |

Recorded in System Config and left out here, with the reason:

- /root/20-no-scan-random-address.conf (moved aside; recorded as): a record of a file moved aside, not a file in use.
- End of /home/alarm/.bashrc: the end of /home/alarm/.bashrc only; kept in the document.
- /etc/environment.d/50-gmpwidevine.conf: a Widevine setting; Widevine material is not redistributed.
- /etc/systemd/zram-generator.conf (17 November 2026; active): the interim zram setting of 17 November 2026, replaced the next day.
- /etc/fstab: /etc/fstab holds this SD card's own filesystem ID.
- /usr/lib/firefox/defaults/pref/gmpwidevine.js (the Asahi installer's file; the same file i: a Widevine preference file from the Asahi installer; not ours and not redistributed.
- /etc/pacman.d/droidloom.conf (written by Droidloom's installer): written by Droidloom's installer; not ours.
- Our lines in /etc/pacman.conf (line numbers as read): two lines of /etc/pacman.conf; kept in the document.
- user.js in the Firefox profile ending .default-release: one line of a Firefox profile; kept in the document.
- /etc/nftables.conf (second version, installed 17 November 2026, afternoon, replaced by the: the second version of the firewall, replaced by the third on 18 November 2026.

The sensor packages (hexagonrpcd-pdx245, iio-sensor-proxy-pdx245, pdx245-sensors), also recorded in System Config, are in `packages/arch/`.
