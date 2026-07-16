#!/usr/bin/env bash
set -Eeuo pipefail
# shellcheck source=/dev/null
source /etc/default/good-cat-player
IFS='x+' read -r width height x_pos y_pos <<<"${PLAYER_GEOMETRY:-800x480+0+0}"
profile="$HOME/.config/good-cat-player/chromium"
mkdir -p "$profile"
exec chromium --user-data-dir="$profile" --app="$SPOTIFY_URL" --kiosk \
  --window-position="$x_pos,$y_pos" --window-size="$width,$height" \
  --no-first-run --no-default-browser-check --disable-session-crashed-bubble \
  --autoplay-policy=no-user-gesture-required --ozone-platform=x11
