#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_STATE_HOME="$tmp/state"
mkdir -p "$HOME"

# Load the real entry points, replacing all unrelated installers for this test.
set -- --help
source "$ROOT_DIR/setup.sh" >/dev/null
for step in xcode-select install_homebrew brew_install brew_install_casks \
  brew_install_font_casks_best_effort install_linux_prereqs install_wsl_prereqs \
  install_linux_fonts_best_effort install_gdirect configure_go_proxy install_oh_my_zsh \
  install_zsh_plugins install_p10k install_bun configure_default_zsh \
  configure_fnm_node install_nvim_config; do
  eval "$step() { :; }"
done

OS_NAME=Linux
for IS_WSL in 0 1; do
  run_install >/dev/null
  [[ ! -e "$HOME/.config/rex" ]]
done

OS_NAME=Darwin
IS_WSL=0
run_install >/dev/null
target="$HOME/.config/rex/init.lua"
template="$ROOT_DIR/configs/rex/init.lua"
cmp "$template" "$target"
confirm_action() { return 1; }
uninstall_rex_config
cmp "$template" "$target"
confirm_action() { return 0; }
uninstall_rex_config
[[ ! -e "$target" ]]
cmp "$template" "$BACKUP_DIR/$(backup_key_for_path "$target")"

echo '-- local bindings' > "$target"
setup_rex
uninstall_rex_config
grep -qxF -- '-- local bindings' "$target"
mv "$target" "$tmp/custom"
ln -s "$tmp/missing" "$target"
setup_rex
uninstall_rex_config
[[ -L "$target" && ! -e "$tmp/missing" ]]
echo "Rex setup test passed"
