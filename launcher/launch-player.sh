#!/usr/bin/env bash
set -Eeuo pipefail
exec > >(tee -a /var/log/good-cat-player.log) 2>&1

readonly APP_DIR=/opt/good-cat-player
# shellcheck source=../lib/util.sh
source "$APP_DIR/lib/util.sh"
# shellcheck source=../lib/logging.sh
source "$APP_DIR/lib/logging.sh"
# shellcheck source=../lib/audio.sh
source "$APP_DIR/lib/audio.sh"
# shellcheck source=../lib/browser.sh
source "$APP_DIR/lib/browser.sh"
# shellcheck source=../lib/splash.sh
source "$APP_DIR/lib/splash.sh"
# shellcheck source=../lib/spotify.sh
source "$APP_DIR/lib/spotify.sh"
# shellcheck source=../lib/touch.sh
source "$APP_DIR/lib/touch.sh"

cleanup() {
  trap - EXIT TERM INT
  splash_hide
  if [[ -n ${UNCLUTTER_PID:-} ]]; then
    kill "$UNCLUTTER_PID" 2>/dev/null || true
  fi
  browser_stop
}

on_error() {
  local line=$1 status=$2
  log_error "Launcher failed at line $line (status $status)"
  return "$status"
}

main() {
  player_initialize
  trap cleanup EXIT TERM INT
  trap 'on_error "$LINENO" "$?"' ERR
  touch_configure
  audio_select_hdmi
  cursor_hide
  splash_show
  browser_launch
  browser_wait_for_window 45 || log_warn "Browser window was not detected"
  splash_hide
  spotify_start_playback || log_warn "Spotify autoplay did not confirm"
  spotify_schedule_now_playing
  browser_wait
}

main "$@"
