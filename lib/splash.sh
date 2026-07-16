#!/usr/bin/env bash

SPLASH_PID=""
splash_show() {
  feh --borderless --hide-pointer --geometry "$PLAYER_GEOMETRY" \
    "$APP_DIR/assets/splash.png" &
  SPLASH_PID=$!
}
splash_hide() {
  if [[ -n ${SPLASH_PID:-} ]]; then
    kill "$SPLASH_PID" 2>/dev/null || true
  fi
  SPLASH_PID=""
}
