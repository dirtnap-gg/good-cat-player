#!/usr/bin/env bash

# shellcheck source=/dev/null
source /etc/default/good-cat-player
export DISPLAY=${DISPLAY:-:0}
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}

player_initialize() {
  until xset q >/dev/null 2>&1; do sleep 0.25; done
  xset s off; xset -dpms; xset s noblank
  xsetroot -solid black
  PLAYER_GEOMETRY=$(xrandr --query | awk -v output="${TOUCH_OUTPUT:-DSI-1}" \
    '$1==output && $2=="connected" {for(i=3;i<=NF;i++) if($i~/^[0-9]+x[0-9]+\+[0-9]+\+[0-9]+/) {print $i; exit}}')
  export PLAYER_GEOMETRY=${PLAYER_GEOMETRY:-800x480+0+0}
}

cursor_hide() {
  unclutter -idle 0.5 -root &
  # Consumed by the orchestration script during cleanup.
  # shellcheck disable=SC2034
  UNCLUTTER_PID=$!
}
