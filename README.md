# Good Cat Player

Good Cat Player converts Raspberry Pi OS Trixie Desktop 64-bit into a
dedicated Spotify Web Player appliance for Raspberry Pi 4 or 5 and the official
800×480 DSI touchscreen. Chromium Spotify app mode is the default because the
official Raspberry Pi Widevine package enables protected playback. Firefox ESR
remains available. Both run in kiosk mode with separate persistent profiles.
At startup, both open and begin playing the **Good Cat Tattoo Radio** playlist. Chromium also expands Spotify's full-screen **Now Playing** canvas by default after the interface finishes loading.
The HDMI output is selected, unmuted, and set to 100% on every startup.
Player logs are written to both journald and `/var/log/good-cat-player.log`,
which rotates daily (or sooner at 1 MiB) and retains seven compressed archives.

Common maintenance commands:

```bash
goodcat status
goodcat version
sudo goodcat config browser chromium
sudo goodcat config rotate true
sudo goodcat config playlist 'https://open.spotify.com/playlist/...'
goodcat logs
```

## Quick start

```bash
chmod +x install.sh uninstall.sh update.sh diagnostics.sh launcher/*.sh
sudo ./install.sh
sudo reboot
```

Sign into Spotify once after reboot. Chromium keeps its login under
`~/.config/good-cat-player/chromium`; Firefox uses
`~/.mozilla/good-cat-player`. Cookies and site storage persist across clean
restarts and reboots. Switch browsers with:

```bash
goodcat browser chromium
goodcat browser firefox
```

Inspect the appliance with `goodcat status`. Use `goodcat restart` or
`goodcat diagnostics` for maintenance.

See [INSTALL.md](docs/INSTALL.md) for setup and
[TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for recovery.

Requirements: Raspberry Pi OS Trixie 64-bit, Pi 4/5, official DSI touchscreen,
HDMI audio, and NetworkManager-managed Ethernet or Wi-Fi. When starting from
Lite, the installer adds the official `rpd-x-core` Desktop packages and LightDM.

This project is independent of Spotify. Spotify and its trademarks belong to
their respective owner. An account and network connection are required.
