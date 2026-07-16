#!/usr/bin/env bash

log_message() { printf '%s [%s] %s\n' "$(date --iso-8601=seconds)" "$1" "$2"; }
log_info() { log_message INFO "$*"; }
log_warn() { log_message WARN "$*" >&2; }
log_error() { log_message ERROR "$*" >&2; }
