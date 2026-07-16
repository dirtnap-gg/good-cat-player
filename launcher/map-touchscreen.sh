#!/usr/bin/env bash
set -Eeuo pipefail
if [[ -r /etc/default/good-cat-player ]]; then
  # shellcheck source=/dev/null
  source /etc/default/good-cat-player
fi
TOUCH_DEVICE=${TOUCH_DEVICE:-"10-0038 generic ft5x06 (00)"}
TOUCH_OUTPUT=${TOUCH_OUTPUT:-DSI-1}
ROTATE_180=${ROTATE_180:-false}
TOUCH_INVERTED=${TOUCH_INVERTED:-false}

if ! xinput list --name-only | grep -Fxq "$TOUCH_DEVICE"; then
  fallback=$(xinput list --name-only | grep -iE 'ft5x06|touchscreen' | head -n1 || true)
  [[ -n $fallback ]] || { echo "Touchscreen not detected" >&2; exit 1; }
  TOUCH_DEVICE=$fallback
fi
xrandr --query | grep -q "^$TOUCH_OUTPUT connected" || \
  TOUCH_OUTPUT=$(xrandr --query | awk '/ connected/{print $1; exit}')

# Required native mapping command for the official DSI panel.
xrandr --output "$TOUCH_OUTPUT" --primary
xinput map-to-output "$TOUCH_DEVICE" "$TOUCH_OUTPUT"
if [[ $ROTATE_180 == true ]]; then
  xrandr --output "$TOUCH_OUTPUT" --rotate inverted
else
  xrandr --output "$TOUCH_OUTPUT" --rotate normal
fi

# Compose a 180-degree touch inversion inside the DSI rectangle. A raw
# [-1,0,1;0,-1,1] matrix would incorrectly span both DSI and HDMI displays.
if [[ $TOUCH_INVERTED == true || $ROTATE_180 == true ]]; then
  GEOMETRY=$(xrandr --query | awk -v output="$TOUCH_OUTPUT" \
    '$1 == output && $2 == "connected" {for (i=3; i<=NF; i++) if ($i ~ /^[0-9]+x[0-9]+\+[0-9]+\+[0-9]+/) {print $i; exit}}')
  IFS='x+' read -r WIDTH HEIGHT X_POS Y_POS <<<"$GEOMETRY"
  read -r SCREEN_WIDTH SCREEN_HEIGHT < <(xrandr --current | awk \
    '/^Screen / {gsub(",", "", $8); print $8, $10; exit}')
  read -r SX SY TX TY < <(awk -v w="$WIDTH" -v h="$HEIGHT" \
    -v x="$X_POS" -v y="$Y_POS" -v sw="$SCREEN_WIDTH" -v sh="$SCREEN_HEIGHT" \
    'BEGIN {sx=w/sw; sy=h/sh; printf "%.9f %.9f %.9f %.9f\n", sx, sy, x/sw+sx, y/sh+sy}')
  xinput set-prop "$TOUCH_DEVICE" 'Coordinate Transformation Matrix' \
    "-$SX" 0 "$TX" 0 "-$SY" "$TY" 0 0 1
fi
