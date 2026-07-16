#!/usr/bin/env bash

spotify_is_playing() {
  wpctl status -n 2>/dev/null | sed -n '/Streams:/,/Video/p' | \
    awk '/Chromium|Firefox/{found=1} found && /\[active\]/{active=1} END{exit !active}'
}

spotify_start_playback() {
  local window_id attempt
  for attempt in $(seq 1 60); do
    spotify_is_playing && return 0
    window_id=$(wmctrl -l 2>/dev/null | awk 'tolower($0)~/good cat tattoo radio/ {print $1; exit}')
    if [[ -n $window_id ]] && xdotool windowactivate --sync "$window_id" 2>/dev/null; then
      xdotool key space; return 0
    fi
    if [[ $attempt -eq 20 ]]; then
      window_id=$(browser_window_id)
      if [[ -n $window_id ]] && xdotool windowactivate --sync "$window_id" 2>/dev/null; then
        xdotool key space; return 0
      fi
    fi
    sleep 0.5
  done
  return 1
}

spotify_schedule_now_playing() {
  local width _height x_pos y_pos
  IFS='x+' read -r width _height x_pos y_pos <<<"$PLAYER_GEOMETRY"
  (
    sleep "${NOW_PLAYING_DELAY:-45}"
    xdotool mousemove --sync "$((x_pos + width - 44))" "$((y_pos + 96))"
    sleep 2
    xdotool click 1
  ) &
}
