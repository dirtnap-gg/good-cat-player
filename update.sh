#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly ROOT_DIR
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
apt-get update
apt-get upgrade -y
exec "$ROOT_DIR/install.sh"
