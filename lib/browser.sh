#!/usr/bin/env bash

BROWSER_PID=""
browser_launch() {
  case ${PLAYER_BROWSER:-chromium} in
    chromium) "$APP_DIR/launcher/launch-chromium.sh" & ;;
    firefox) "$APP_DIR/launcher/launch-firefox.sh" & ;;
    *) log_error "Unsupported browser: $PLAYER_BROWSER"; return 2 ;;
  esac
  BROWSER_PID=$!
  log_info "Started ${PLAYER_BROWSER:-chromium} (pid $BROWSER_PID)"
}

browser_window_id() {
  wmctrl -lx 2>/dev/null | awk 'tolower($0)~/chromium|firefox/ {print $1; exit}'
}

browser_wait_for_window() {
  local timeout=${1:-45} elapsed=0
  while (( elapsed < timeout * 4 )); do
    [[ -n $(browser_window_id) ]] && return 0
    kill -0 "$BROWSER_PID" 2>/dev/null || return 1
    sleep 0.25; ((elapsed+=1))
  done
  return 1
}

browser_stop() {
  [[ -n ${BROWSER_PID:-} ]] || return 0
  kill -TERM "$BROWSER_PID" 2>/dev/null || true
  wait "$BROWSER_PID" 2>/dev/null || true
}
browser_wait() { wait "$BROWSER_PID"; }
