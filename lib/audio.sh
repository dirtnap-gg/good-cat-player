#!/usr/bin/env bash

audio_select_hdmi() {
  command -v wpctl >/dev/null 2>&1 || return 0
  (
    local delay hdmi_id
    for delay in 2 5 10; do
      sleep "$delay"
      hdmi_id=$(wpctl status -n | sed -n '/Sinks:/,/Sources:/p' | \
        grep -im1 hdmi | grep -oE '[0-9]+\.' | head -n1 | tr -d '.' || true)
      if [[ -n $hdmi_id ]]; then
        wpctl set-default "$hdmi_id" || true
        wpctl set-mute "$hdmi_id" 0 || true
        wpctl set-volume "$hdmi_id" 1.0 || true
      fi
    done
  ) &
}
