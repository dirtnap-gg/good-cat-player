# Installation and operation

Flash Raspberry Pi OS Trixie Desktop 64-bit with Raspberry Pi Imager. In the
Imager settings, create a user, configure Wi-Fi if needed, and enable SSH.
Connect the DSI display and HDMI audio before boot.

Copy the repository to the Pi and run:

```bash
chmod +x install.sh uninstall.sh update.sh diagnostics.sh launcher/*.sh
sudo ./install.sh
sudo reboot
```

The installer uses the account that invoked `sudo` as the kiosk/autologin user.
On a Lite base it installs the official Raspberry Pi `rpd-x-core` and LightDM
packages. It selects the X11 backend because touch mapping uses `xinput`.
NetworkManager and Bluetooth remain enabled.

## Update

Replace the repository with the new release, then run:

```bash
sudo ./update.sh
sudo reboot
```

## Uninstall

```bash
sudo ./uninstall.sh
sudo reboot
```

The Firefox profile is deliberately preserved. Delete
`~/.mozilla/good-cat-player` only when you also want to erase the Spotify login.

## Choose the player browser

Chromium app mode is the default and uses Raspberry Pi's Widevine package for
Spotify protected playback. Firefox ESR remains installed as a fallback:

```bash
goodcat browser chromium
goodcat browser firefox
```

Each browser has a separate profile and therefore a separate Spotify login.
Chromium stores its profile in `~/.config/good-cat-player/chromium`; Firefox
uses `~/.mozilla/good-cat-player`.

## SSH

From another computer:

```bash
ssh USER@HOSTNAME.local
```

## Rotate 180 degrees

Edit `/etc/default/good-cat-player`, set `ROTATE_180=true`, then restart:

```bash
sudo systemctl restart good-cat-player
```

## Logs and recovery

```bash
journalctl -u good-cat-player -b --no-pager
sudo systemctl restart good-cat-player
./diagnostics.sh
```
