#!/usr/bin/env bash
set -u
section() { printf '\n== %s ==\n' "$1"; }
run() { "$@" 2>&1 || true; }
section "Browsers and DRM"; run firefox-esr --version; run chromium --version
run dpkg-query -W chromium firefox-esr libwidevinecdm0
section "Service"; run systemctl --no-pager --full status good-cat-player.service
section "Touchscreen"; run xinput list; run xinput list-props "10-0038 generic ft5x06 (00)"
section "Display"; run xrandr --current
section "Audio"; run wpctl status
section "Network"; run nmcli general status; run nmcli device status; run ip route
section "GPU"; run vcgencmd get_config int; run vcgencmd get_throttled
section "Temperature"; run vcgencmd measure_temp
section "Memory"; run free -h
section "Disk"; run df -h /
section "Spotify"; run curl -IL --max-time 10 https://open.spotify.com/
