#!/usr/bin/env bash

readonly GOODCAT_CONFIG=/etc/default/good-cat-player
config_set() {
  local key=$1 value=$2 tmp
  [[ $key =~ ^[A-Z][A-Z0-9_]*$ ]] || return 2
  tmp=$(mktemp)
  awk -v key="$key" -v value="$value" '
    BEGIN{done=0} $0~("^" key "="){print key "=\"" value "\""; done=1; next}
    {print} END{if(!done) print key "=\"" value "\""}
  ' "$GOODCAT_CONFIG" >"$tmp"
  install -o root -g root -m 0644 "$tmp" "$GOODCAT_CONFIG"
  rm -f "$tmp"
}
