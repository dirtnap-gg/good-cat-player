#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=/dev/null
source /etc/default/good-cat-player
profile="$HOME/.mozilla/good-cat-player"
mkdir -p "$profile"
exec firefox-esr --no-remote --profile "$profile" --kiosk --kiosk-monitor 0 "$SPOTIFY_URL"
