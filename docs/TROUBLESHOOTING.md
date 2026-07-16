# Troubleshooting

## Firefox does not appear

Run `systemctl status good-cat-player` and
`journalctl -u good-cat-player -b`. Confirm `echo $XDG_SESSION_TYPE` reports
`x11`; rerun `sudo ./install.sh` and reboot if it does not.

## Touch is missing or mapped incorrectly

Run `DISPLAY=:0 xinput list` from the graphical user's session. The launcher
first tries `10-0038 generic ft5x06 (00)`, then an `ft5x06`/touchscreen fallback.
Set the exact device and output in `/etc/default/good-cat-player`, then restart
the service. Use `xrandr --query` to discover the DSI output name.

## No HDMI audio

Boot with the HDMI receiver powered on. Check `wpctl status`; select the HDMI
sink with `wpctl set-default ID`. The launcher also selects the first advertised
HDMI sink on every start. On Pi 4, try the HDMI port nearest USB-C power.

## Spotify login or playback recovery

Restart with `sudo systemctl restart good-cat-player`. To completely reset the
browser, stop the service, remove `~/.mozilla/good-cat-player`, copy
`firefox/profile/user.js` back into it, fix ownership, and rerun the installer.
DRM, account eligibility, and Web Player availability are controlled by Spotify.

If Spotify loads but tracks do not play, select Chromium with
`goodcat browser chromium` and verify
`dpkg-query -W libwidevinecdm0`. Firefox on ARM does not use Raspberry Pi's
Chromium Widevine package.

## Network

Run `nmcli device status` and `nmcli connection show`. Network loss does not
terminate Firefox; Spotify resumes when connectivity returns.
