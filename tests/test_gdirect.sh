#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" PATH="/usr/bin:/bin"
mkdir -p "$HOME/.local/bin" "$HOME/Applications"
set -- --help
source "$ROOT_DIR/setup.sh" >/dev/null

# Keep both package operations and app detection independent of the host.
sw_vers() { echo "${macos:-15.0}"; }
uname() { echo "${arch:-x86_64}"; }
getconf() { echo "glibc ${glibc:-2.35}"; }
gdirect_desktop_installed() { [[ -d "$HOME/Applications/gdirect.app" ]]; }
brew() {
  [[ "$1" != list ]] || return 1
  echo "$*" >> "$tmp/calls"
  [[ "$1" != "${fail:-}" ]]
}

tap="tap mizorewww/gdirect https://github.com/mizorewww/gdirect"
cli="install mizorewww/gdirect/gdirect"
desktop="install --cask mizorewww/gdirect/gdirect-desktop"
check_install() {
  : > "$tmp/calls"
  install_gdirect > "$tmp/log"
  diff -u <(for call in "$@"; do echo "$call"; done) "$tmp/calls"
}

OS_NAME=Darwin
macos=14.7 check_install
check_install "$tap" "$cli" "$desktop"
fail=tap check_install "$tap"
grep -q 'WARN' "$tmp/log"
fail=install check_install "$tap" "$cli" "$desktop"
grep -q 'WARN' "$tmp/log"

touch "$HOME/.local/bin/gdirect"
chmod +x "$HOME/.local/bin/gdirect"
check_install "$tap" "$desktop"
if command -v zsh >/dev/null 2>&1; then
  zsh -f -c '
    source "$1"
    [[ ":$PATH:" == *":$HOME/.local/bin:"* ]] && command -v gdirect >/dev/null
  ' _ "$ROOT_DIR/configs/zsh/.zshrc"
fi
mkdir "$HOME/Applications/gdirect.app"
check_install
rm "$HOME/.local/bin/gdirect"
check_install "$tap" "$cli"

OS_NAME=Linux
check_install "$tap" "$cli"
glibc=2.34 check_install
arch=aarch64 check_install
gdirect() { :; }
check_install

echo "gdirect setup test passed"
