#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT_DIR
readonly -a REQUIRED_FILES=(
  VERSION README.md install.sh uninstall.sh update.sh diagnostics.sh goodcat
  assets/splash.png firefox/policies.json firefox/profile/user.js
  launcher/launch-player.sh launcher/launch-chromium.sh launcher/launch-firefox.sh
  launcher/map-touchscreen.sh lib/audio.sh lib/browser.sh lib/config.sh
  lib/logging.sh lib/splash.sh lib/spotify.sh lib/touch.sh lib/util.sh
  systemd/good-cat-player.service logrotate/good-cat-player
)

for file in "${REQUIRED_FILES[@]}"; do
  [[ -s "$ROOT_DIR/$file" ]] || { printf 'Missing required file: %s\n' "$file" >&2; exit 1; }
done

while IFS= read -r -d '' script; do
  bash -n "$script"
done < <(find "$ROOT_DIR" -type f \( -name '*.sh' -o -name goodcat \) -print0)

grep -Fq 'StartLimitBurst=5' "$ROOT_DIR/systemd/good-cat-player.service"
grep -Fq 'copytruncate' "$ROOT_DIR/logrotate/good-cat-player"
grep -Fq 'readonly -a RUNTIME_PACKAGES' "$ROOT_DIR/install.sh"
printf 'Project layout and Bash syntax are valid.\n'
