# Architecture

LightDM performs desktop autologin on X11. The systemd service runs as the
desktop user and supervises one small orchestration entry point:
`launcher/launch-player.sh`.

Responsibilities are isolated as follows:

- `launcher/launch-chromium.sh` and `launch-firefox.sh`: browser-specific start
- `lib/browser.sh`: browser-neutral lifecycle and window readiness
- `lib/audio.sh`: HDMI/PipeWire selection
- `lib/splash.sh`: branded splash lifecycle
- `lib/spotify.sh`: autoplay and expanded Now Playing automation
- `lib/touch.sh`: touch setup boundary
- `lib/config.sh`: atomic configuration writes
- `lib/logging.sh`: common structured log messages
- `lib/util.sh`: X11 initialization and display geometry

The splash is removed as soon as a browser window is detected; startup does not
use a fixed splash delay. Chromium app mode is the default and uses Raspberry
Pi OS's ARM64 Widevine package. Firefox ESR remains selectable. Both use
dedicated persistent profiles.

`Restart=always` recovers browser or launcher exits. Output is retained both in
the system journal and `/var/log/good-cat-player.log`. NetworkManager owns
network reconnection and the stock Bluetooth service remains enabled. No
Docker, Electron, Python runtime, or custom daemon is used.
