#!/usr/bin/env bash
# Install the Better Stack CLI with the official installer.
#
# Installs the latest release. run_onchange_ runs this only when the script
# changes. dot_zshenv turns off the automatic update of the CLI. To update it:
#   betterstack update
# The installer stops if the archive does not match its entry in SHA256SUMS.
# It has no time limits, so this script sets them.
# This script does not sign in. See "Better Stack CLI" in README.md.
set -euo pipefail

url="https://betterstack.sh"

# GNU timeout is not on a fresh Mac. perl is on macOS and Debian.
limit() {
  if command -v timeout >/dev/null 2>&1; then
    timeout "$@"
  else
    perl -e 'alarm shift; exec @ARGV or die "exec: $!"' "$@"
  fi
}

installer="$(mktemp)"
trap 'rm -f "$installer"' EXIT
curl -fsSL --proto '=https' --tlsv1.2 --connect-timeout 15 --max-time 60 --retry 2 \
  -o "$installer" "$url"

# dot_zshenv puts ~/.local/bin on PATH, so the installer must not edit shell files.
export BETTERSTACK_INSTALL_URL="$url"
export BETTERSTACK_INSTALL_DIR="$HOME/.local/bin"
export BETTERSTACK_NO_MODIFY_PATH=1
export BETTERSTACK_NO_AUTOUPDATE=1
limit 600 sh "$installer" </dev/null
