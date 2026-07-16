#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
systemctl disable --now good-cat-player.service 2>/dev/null || true
rm -f /etc/systemd/system/good-cat-player.service /etc/default/good-cat-player
rm -f /usr/local/bin/goodcat
rm -f /var/log/good-cat-player.log
rm -f /etc/logrotate.d/good-cat-player
rm -f /etc/X11/xorg.conf.d/99-good-cat-player-cursor.conf
rm -rf /opt/good-cat-player
if [[ -f /var/lib/good-cat-player/lightdm.conf.saved ]]; then
  cp -a /var/lib/good-cat-player/lightdm.conf.saved /etc/lightdm/lightdm.conf.d/90-good-cat-player.conf
else
  rm -f /etc/lightdm/lightdm.conf.d/90-good-cat-player.conf
fi
rm -f /usr/lib/firefox-esr/distribution/policies.json
systemctl daemon-reload
echo "Good Cat Player removed. Firefox profile data was preserved. Reboot recommended."
