#!/usr/bin/env bash

touch_configure() {
  "$APP_DIR/launcher/map-touchscreen.sh" || log_warn "Touch mapping failed"
}
