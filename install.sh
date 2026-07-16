#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly ROOT_DIR
readonly APP_DIR=/opt/good-cat-player
readonly STATE_DIR=/var/lib/good-cat-player
readonly LOG_FILE=/var/log/good-cat-player.log
readonly -a RUNTIME_PACKAGES=(
  firefox-esr chromium libwidevinecdm0
  x11-xserver-utils xinput unclutter feh curl dbus-x11 wmctrl xdotool sqlite3
  logrotate
)
readonly -a DESKTOP_PACKAGES=(rpd-x-core lightdm)
log() { printf '\n[Good Cat Player] %s\n' "$*"; }
die() { printf '\n[Good Cat Player] ERROR: %s\n' "$*" >&2; exit 1; }
on_error() {
  local line=$1 status=$2
  printf '\n[Good Cat Player] ERROR: installer failed at line %s (status %s).\n' "$line" "$status" >&2
  exit "$status"
}
trap 'on_error "$LINENO" "$?"' ERR

validate_source_tree() {
  local file
  local -a required=(
    VERSION goodcat diagnostics.sh assets/splash.png firefox/policies.json
    firefox/profile/user.js systemd/good-cat-player.service
    logrotate/good-cat-player launcher/launch-player.sh
    launcher/launch-chromium.sh launcher/launch-firefox.sh
    launcher/map-touchscreen.sh lib/audio.sh lib/browser.sh lib/config.sh
    lib/logging.sh lib/splash.sh lib/spotify.sh lib/touch.sh lib/util.sh
  )
  for file in "${required[@]}"; do
    [[ -s "$ROOT_DIR/$file" ]] || die "Required project file is missing: $file"
  done
  while IFS= read -r -d '' file; do bash -n "$file"; done < <(
    find "$ROOT_DIR" -type f \( -name '*.sh' -o -name goodcat \) -print0
  )
}

[[ $EUID -eq 0 ]] || die "Run with sudo: sudo ./install.sh"
. /etc/os-release
[[ ${ID:-} =~ ^(raspbian|debian)$ ]] || die "Raspberry Pi OS is required."
[[ $(uname -m) == aarch64 ]] || die "Raspberry Pi OS 64-bit is required."
validate_source_tree

KIOSK_USER=${GOODCAT_USER:-${SUDO_USER:-}}
[[ -n $KIOSK_USER && $KIOSK_USER != root ]] || die "Run sudo from the desktop user account."
KIOSK_HOME=$(getent passwd "$KIOSK_USER" | cut -d: -f6)
[[ -d $KIOSK_HOME ]] || die "Home directory not found for $KIOSK_USER."

log "Installing the Raspberry Pi Desktop X11 core and kiosk runtime"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends "${RUNTIME_PACKAGES[@]}"
if [[ ! -d /etc/lightdm ]]; then
  apt-get install -y "${DESKTOP_PACKAGES[@]}"
fi
[[ -d /etc/lightdm ]] || die "LightDM installation failed."

log "Installing application files"
install -d -m 0755 "$APP_DIR" "$APP_DIR/launcher" "$APP_DIR/lib" "$APP_DIR/assets" "$STATE_DIR"
install -m 0755 "$ROOT_DIR/launcher/launch-player.sh" "$APP_DIR/launcher/"
install -m 0755 "$ROOT_DIR/launcher/launch-chromium.sh" "$APP_DIR/launcher/"
install -m 0755 "$ROOT_DIR/launcher/launch-firefox.sh" "$APP_DIR/launcher/"
install -m 0755 "$ROOT_DIR/launcher/map-touchscreen.sh" "$APP_DIR/launcher/"
install -m 0755 "$ROOT_DIR/launcher/set-browser.sh" "$APP_DIR/launcher/"
install -m 0644 "$ROOT_DIR"/lib/*.sh "$APP_DIR/lib/"
install -m 0755 "$ROOT_DIR/diagnostics.sh" "$APP_DIR/diagnostics.sh"
install -m 0644 "$ROOT_DIR/VERSION" "$APP_DIR/VERSION"
install -m 0755 "$ROOT_DIR/goodcat" /usr/local/bin/goodcat
install -m 0644 "$ROOT_DIR/assets/splash.png" "$APP_DIR/assets/"
install -d -o "$KIOSK_USER" -g "$KIOSK_USER" -m 0700 "$KIOSK_HOME/.mozilla/good-cat-player"
install -d -o "$KIOSK_USER" -g "$KIOSK_USER" -m 0700 \
  "$KIOSK_HOME/.config/good-cat-player/chromium"
install -o "$KIOSK_USER" -g "$KIOSK_USER" -m 0600 \
  "$ROOT_DIR/firefox/profile/user.js" "$KIOSK_HOME/.mozilla/good-cat-player/user.js"

POLICY_DIR=/usr/lib/firefox-esr/distribution
install -d -m 0755 "$POLICY_DIR"
install -m 0644 "$ROOT_DIR/firefox/policies.json" "$POLICY_DIR/policies.json"

# The DSI panel orientation quirk can rotate the KMS hardware cursor plane
# independently of the desktop. Software composition keeps the arrow upright.
install -d -m 0755 /etc/X11/xorg.conf.d
cat >/etc/X11/xorg.conf.d/99-good-cat-player-cursor.conf <<'EOF'
Section "Device"
    Identifier "Good Cat Player VC4"
    Driver "modesetting"
    Option "SWcursor" "true"
EndSection
EOF

install -d -m 0755 /etc/lightdm/lightdm.conf.d
if [[ ! -e $STATE_DIR/lightdm.conf.saved && -e /etc/lightdm/lightdm.conf.d/90-good-cat-player.conf ]]; then
  cp -a /etc/lightdm/lightdm.conf.d/90-good-cat-player.conf "$STATE_DIR/lightdm.conf.saved"
fi
SESSION_LINE=""
for session in LXDE-pi-x LXDE-pi; do
  if [[ -f /usr/share/xsessions/$session.desktop ]]; then
    SESSION_LINE="user-session=$session"
    break
  fi
done
cat >/etc/lightdm/lightdm.conf.d/90-good-cat-player.conf <<EOF
[Seat:*]
autologin-user=$KIOSK_USER
autologin-user-timeout=0
$SESSION_LINE
EOF

if [[ ! -e /etc/default/good-cat-player ]]; then
cat >/etc/default/good-cat-player <<'EOF'
# Set true to rotate both the DSI display and touch input by 180 degrees.
ROTATE_180=false
# Set true only when both touch axes are physically reversed.
TOUCH_INVERTED=false
PLAYER_BROWSER=chromium
SPOTIFY_URL="https://open.spotify.com/playlist/0YR3QtrXKuBEdS0WpkLYtK?locale=en-US"
TOUCH_DEVICE="10-0038 generic ft5x06 (00)"
TOUCH_OUTPUT="DSI-1"
EOF
printf 'KIOSK_USER="%s"\n' "$KIOSK_USER" >>/etc/default/good-cat-player
fi

touch "$LOG_FILE"
chown "$KIOSK_USER:$KIOSK_USER" "$LOG_FILE"
chmod 0644 "$LOG_FILE"

sed "s|@USER@|$KIOSK_USER|g" "$ROOT_DIR/logrotate/good-cat-player" \
  >/etc/logrotate.d/good-cat-player
chown root:root /etc/logrotate.d/good-cat-player
chmod 0644 /etc/logrotate.d/good-cat-player

sed -e "s|@USER@|$KIOSK_USER|g" -e "s|@HOME@|$KIOSK_HOME|g" \
  "$ROOT_DIR/systemd/good-cat-player.service" >/etc/systemd/system/good-cat-player.service

# Bookworm supports both Wayland and X11. The kiosk requires X11 for xinput.
if command -v raspi-config >/dev/null 2>&1; then
  raspi-config nonint do_wayland W1 || die "Could not select the X11 backend."
fi
systemctl enable NetworkManager.service bluetooth.service lightdm.service good-cat-player.service
systemctl daemon-reload

log "Verifying installation"
firefox-esr --version
chromium --version
dpkg-query -W libwidevinecdm0
[[ -f /opt/WidevineCdm/gmp-widevinecdm/latest/libwidevinecdm.so ]] || \
  die "Widevine ARM64 library was not installed."
systemd-analyze verify /etc/systemd/system/good-cat-player.service
logrotate --debug /etc/logrotate.d/good-cat-player &>/dev/null
[[ -s $APP_DIR/assets/splash.png ]] || die "Splash asset was not installed."
log "Installation complete. Reboot with: sudo reboot"
