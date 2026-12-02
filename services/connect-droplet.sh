#!/usr/bin/env bash
set -euo pipefail

script_directory="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config_file="${DROPLET_SESSION_CONFIG:-$script_directory/connect-droplet.env}"

usage() {
  cat <<'EOF'
Usage: ./services/connect-droplet.sh [--check|--close]

Starts a password-authenticated SSH control session using settings from the
ignored services/connect-droplet.env file. Starting a session replaces any
existing session at the configured socket, so every start prompts for the SSH
password. No reusable key is created or installed.

  --check  Report whether the configured session is active.
  --close  End the configured session immediately.
EOF
}

action=start
case ${1:-} in
  "") ;;
  --check) action=check ;;
  --close) action=close ;;
  --help|-h)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

if ! command -v ssh >/dev/null 2>&1; then
  echo "Required command not found: ssh" >&2
  exit 1
fi
if [[ ! -f $config_file ]]; then
  echo "Droplet session config not found: $config_file" >&2
  echo "Copy $script_directory/connect-droplet.env.example to that path and edit it locally." >&2
  exit 1
fi

# This file is local, ignored, and intentionally contains only connection metadata.
# shellcheck disable=SC1090
source "$config_file"

: "${DROPLET_HOST:?Set DROPLET_HOST in $config_file}"
: "${DROPLET_USER:?Set DROPLET_USER in $config_file}"
DROPLET_PORT=${DROPLET_PORT:-22}
DROPLET_SOCKET=${DROPLET_SOCKET:-$HOME/.ssh/ai-assistant.sock}
DROPLET_PERSIST=${DROPLET_PERSIST:-2h}

if [[ $DROPLET_SOCKET == "~/"* ]]; then
  DROPLET_SOCKET="$HOME/${DROPLET_SOCKET:2}"
fi
if [[ ! $DROPLET_HOST =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]]; then
  echo "DROPLET_HOST must be a hostname or IPv4 address." >&2
  exit 1
fi
if [[ ! $DROPLET_USER =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]]; then
  echo "Invalid DROPLET_USER: $DROPLET_USER" >&2
  exit 1
fi
if [[ ! $DROPLET_PORT =~ ^[0-9]+$ ]] || ((DROPLET_PORT < 1 || DROPLET_PORT > 65535)); then
  echo "DROPLET_PORT must be between 1 and 65535." >&2
  exit 1
fi
if [[ $DROPLET_SOCKET != /* ]]; then
  echo "DROPLET_SOCKET must be an absolute path (or start with ~/)." >&2
  exit 1
fi
if [[ ! $DROPLET_PERSIST =~ ^[1-9][0-9]*[smhdw]?$ ]]; then
  echo "DROPLET_PERSIST must be an OpenSSH duration such as 30m, 2h, or 1d." >&2
  exit 1
fi

target="${DROPLET_USER}@${DROPLET_HOST}"
control() {
  ssh -S "$DROPLET_SOCKET" -p "$DROPLET_PORT" -O "$1" "$target"
}

case $action in
  check)
    if control check; then
      echo "Droplet session is active."
    else
      echo "Droplet session is not active." >&2
      exit 1
    fi
    exit 0
    ;;
  close)
    if control exit; then
      echo "Droplet session closed."
    else
      echo "Droplet session was not active." >&2
      exit 1
    fi
    exit 0
    ;;
esac

if control check >/dev/null 2>&1; then
  echo "Closing the existing control session so this run requires a fresh password."
  control exit >/dev/null
  for _ in {1..20}; do
    [[ ! -S $DROPLET_SOCKET ]] && break
    sleep 0.1
  done
fi
if [[ -S $DROPLET_SOCKET ]]; then
  echo "Removing stale control socket: $DROPLET_SOCKET"
  rm -f -- "$DROPLET_SOCKET"
fi

mkdir -p "$(dirname -- "$DROPLET_SOCKET")"
echo "Starting a $DROPLET_PERSIST password-authenticated session for $target."
ssh -M \
  -S "$DROPLET_SOCKET" \
  -p "$DROPLET_PORT" \
  -o ControlPersist="$DROPLET_PERSIST" \
  -o PubkeyAuthentication=no \
  -o PreferredAuthentications=keyboard-interactive,password \
  -o KbdInteractiveAuthentication=yes \
  -o PasswordAuthentication=yes \
  -fN \
  "$target"

control check >/dev/null
echo "Droplet session is ready."
printf 'Reuse: ssh -S %q -p %q %q\n' "$DROPLET_SOCKET" "$DROPLET_PORT" "$target"
printf 'Close: %q --close\n' "$0"
