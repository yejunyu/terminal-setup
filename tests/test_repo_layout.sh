#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

require_file() {
  local path="$1"
  [[ -f "$ROOT_DIR/$path" ]] || {
    echo "missing file: $path" >&2
    exit 1
  }
}

require_file "setup.sh"
require_file "lib/common.sh"
require_file "configs/zsh/.zshrc"
require_file "configs/rex/init.lua"
require_file "README.md"
require_file "docs/plans/2026-03-26-terminal-setup-uninstall-design.md"
require_file "docs/plans/2026-03-26-terminal-setup-uninstall.md"
require_file "docs/plans/2026-03-26-zsh-plugin-design.md"
require_file "docs/plans/2026-03-26-zsh-plugin-integration.md"
require_file "docs/plans/2026-03-26-zshrc-uninstall-fallback-design.md"
require_file "docs/plans/2026-03-26-zshrc-uninstall-fallback.md"
require_file "docs/plans/2026-03-26-zsh-brew-shellenv-design.md"
require_file "docs/plans/2026-03-26-zsh-brew-shellenv.md"
require_file "docs/plans/2026-03-27-best-effort-font-install-design.md"
require_file "docs/plans/2026-03-27-best-effort-font-install.md"
require_file "tests/test_zshrc_uninstall_fallback.sh"
require_file "tests/test_zshrc_brew_shellenv.sh"
require_file "tests/test_zshrc_aliases.sh"
require_file "tests/test_best_effort_font_install.sh"
require_file "tests/test_go_proxy_setup.sh"
require_file "tests/test_wsl_layout.sh"
require_file "tests/test_rex.sh"
require_file "tests/test_gdirect.sh"

bash -n "$ROOT_DIR/setup.sh"
bash -n "$ROOT_DIR/lib/common.sh"
bash -n "$ROOT_DIR/tests/test_zshrc_uninstall_fallback.sh"
bash -n "$ROOT_DIR/tests/test_zshrc_brew_shellenv.sh"
bash -n "$ROOT_DIR/tests/test_zshrc_aliases.sh"
bash -n "$ROOT_DIR/tests/test_best_effort_font_install.sh"
bash -n "$ROOT_DIR/tests/test_go_proxy_setup.sh"
bash -n "$ROOT_DIR/tests/test_wsl_layout.sh"
bash -n "$ROOT_DIR/tests/test_rex.sh"
bash -n "$ROOT_DIR/tests/test_gdirect.sh"

grep -q "install" "$ROOT_DIR/setup.sh"
grep -q "uninstall" "$ROOT_DIR/setup.sh"
if grep -Eiq 'zellij|wallpaper' "$ROOT_DIR/setup.sh" "$ROOT_DIR/lib/common.sh" "$ROOT_DIR/configs/zsh/.zshrc" "$ROOT_DIR/README.md"; then
  echo "Obsolete terminal setup is still referenced" >&2
  exit 1
fi
grep -q "font-maple-mono-nf-cn" "$ROOT_DIR/setup.sh"
grep -q "font-maple-mono-nf-cn" "$ROOT_DIR/lib/common.sh"
grep -q "configure_nvim_clipboard" "$ROOT_DIR/lib/common.sh"
grep -q 'grep -qF -- "\$marker"' "$ROOT_DIR/lib/common.sh"
grep -q 'vim.opt.clipboard = "unnamedplus"' "$ROOT_DIR/lib/common.sh"
grep -q 'clip.exe' "$ROOT_DIR/lib/common.sh"
grep -q 'pbcopy' "$ROOT_DIR/lib/common.sh"
grep -q "bash setup.sh install" "$ROOT_DIR/README.md"
grep -q "bash setup.sh uninstall" "$ROOT_DIR/README.md"
grep -q "extract" "$ROOT_DIR/configs/zsh/.zshrc"
grep -q "zsh-syntax-highlighting" "$ROOT_DIR/configs/zsh/.zshrc"
grep -q "zsh-autosuggestions" "$ROOT_DIR/configs/zsh/.zshrc"
grep -q "zsh-syntax-highlighting" "$ROOT_DIR/README.md"
grep -q "zsh-autosuggestions" "$ROOT_DIR/README.md"
grep -q "minimal fallback \`.zshrc\`" "$ROOT_DIR/README.md"

echo "repo layout smoke test passed"
