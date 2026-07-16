#!/usr/bin/env bash
set -Eeuo pipefail

[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
case ${1:-} in
  chromium|firefox) browser=$1 ;;
  *) echo "Usage: sudo $0 {chromium|firefox}" >&2; exit 2 ;;
esac

# shellcheck source=../lib/config.sh
source /opt/good-cat-player/lib/config.sh
config_set PLAYER_BROWSER "$browser"
systemctl restart good-cat-player.service
echo "Good Cat Player now uses $browser."
