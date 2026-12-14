# Terminal Setup Install/Uninstall Design

**Date:** 2026-03-26

## Goal

Extend the existing `terminal-setup` repository so it supports both installation and interactive uninstallation from the same entry script.

## Decisions

- Keep a single entrypoint: `bash setup.sh install` and `bash setup.sh uninstall`
- Keep OS detection inside `setup.sh` with `uname -s`
- Keep `zsh` installed after uninstall
- Keep the default shell as `zsh` after uninstall
- Uninstall `oh-my-zsh` and `powerlevel10k`
- Restore or remove `.zshrc`, and `~/.config/nvim`
- Uninstall Homebrew/Linuxbrew at the end when the user confirms it
- Do not delete fonts

## Install Flow

1. Parse `install` as the subcommand.
2. Detect the operating system.
3. Create a backup directory for any files that will be replaced.
4. Install Homebrew or Linuxbrew using the TUNA mirror configuration.
5. Install shared packages:
   - `git`
   - `curl`
   - `zsh`
   - `neovim`
   - `go`
   - `bat`
   - `eza`
   - `fd`
   - `ripgrep`
   - `fzf`
   - `btop`
   - `zoxide`
   - `jq`
   - `lazygit`
   - `git-delta`
   - `yazi`
   - `zellij`
   - `fnm`
6. Install platform-specific font dependencies.
7. Install `oh-my-zsh`, `powerlevel10k`, and `bun`.
8. Copy `configs/zsh/.zshrc` to `~/.zshrc`.
9. Set up the default Rex config on macOS only if missing.
10. Set the default shell to `zsh`.
12. Install Node LTS through `fnm`.
13. Clone or update `https://github.com/yejunyu/mynvim.git` into `~/.config/nvim`.

## Uninstall Flow

`setup.sh uninstall` will be interactive and confirm each destructive group separately.

### Group 1: Brew-managed packages

Remove these packages when the user confirms:

- `neovim`
- `go`
- `bat`
- `eza`
- `fd`
- `ripgrep`
- `fzf`
- `btop`
- `zoxide`
- `jq`
- `lazygit`
- `git-delta`
- `yazi`
- `zellij`
- `fnm`

Fonts are never removed.

### Group 2: Shell customizations

When the user confirms:

- delete `~/.oh-my-zsh`
- delete the `powerlevel10k` theme directory if it still exists outside the Oh My Zsh tree
- restore the previous `.zshrc` backup if one exists
- otherwise remove `~/.zshrc`

`zsh` itself remains installed, and the default shell remains `zsh`.

### Group 3: Bun and Node runtime artifacts

When the user confirms:

- uninstall `bun`
- remove `~/.bun`
- remove `~/.local/share/fnm` if present
- remove the installed Node versions managed by `fnm`

### Group 4: Rex config

Offer to remove only the unchanged default template on macOS. Preserve custom files and symlinks.

### Group 5: Neovim config

When the user confirms:

- restore the previous `~/.config/nvim` backup if one exists
- otherwise remove `~/.config/nvim`

### Group 6: Homebrew/Linuxbrew

When the user confirms:

- run the official uninstall script for Homebrew/Linuxbrew
- remove the mirror configuration lines that `terminal-setup` added to shell profile files

This group runs last.

## Backup and Restore Model

- Every overwritten file or directory is moved into a timestamped backup directory under `~/.local/state/terminal-setup/backups/<run-id>/`
- The most recent backup is used for interactive uninstall restores
- If no backup exists for a config file, uninstall removes the installed copy instead of restoring

## UX and Logging

- Keep the existing `[INFO]`, `[ OK ]`, `[WARN]`, and `[ERR ]` log format
- Add explicit phase messages for `install` and `uninstall`
- Add interactive yes/no prompts during uninstall
- Default failed commands should still stop the script via `set -euo pipefail`

## Test Scope

- Keep syntax checks for `setup.sh` and `lib/common.sh`
- Add usage assertions so the repo documents and parses the new `install` and `uninstall` subcommands
