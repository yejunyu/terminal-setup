# terminal-setup

用于在新环境快速搭建开发环境的安装脚本，支持三种平台：

- macOS：使用 Homebrew。
- Ubuntu：使用 Linuxbrew/Homebrew。
- WSL Ubuntu：使用 Ubuntu `apt` 准备系统依赖，再使用 Linuxbrew/Homebrew 安装开发工具。

脚本会安装并配置 Zsh、Oh My Zsh、powerlevel10k、Neovim、Go、Node.js LTS、pnpm、bun 以及常用 CLI 工具。

## 快速开始

### 1. 获取仓库

把 `<your-repo-url>` 替换成这个仓库的实际地址：

```bash
git clone <your-repo-url> ~/terminal-setup
cd ~/terminal-setup
```

### 2. 运行安装

在 macOS、Ubuntu 或 WSL Ubuntu 中运行同一条命令，脚本会自动识别平台。

```bash
bash setup.sh install
```

macOS 使用 [Superlogical Rex](https://www.superlogical.com/rex)。请单独安装 Rex.app。脚本会在 `~/.config/rex/init.lua` 不存在时写入仓库模板，保留已有配置和符号链接。若 Rex 正在运行，在命令面板中选择 **Reload Config**。Ubuntu 和 WSL 只配置开发环境，不管理桌面终端。

### 3. 使配置立即生效

安装结束后，在当前终端执行：

```bash
exec zsh
p10k configure
```

验证主要工具：

```bash
echo "$SHELL"
zsh --version
go version
node --version
pnpm --version
bun --version
nvim --version
```

首次打开 Neovim：

```bash
nvim
```

等待插件自动安装完成，然后在 Neovim 中执行 `:checkhealth` 检查环境。

安装器会将普通的 Neovim 复制操作（例如 `y`、`yy`）同步到系统剪贴板：macOS 使用 `pbcopy`，WSL 使用 Windows 的 `clip.exe`。因此可直接在宿主应用中粘贴。

## WSL 安装

### Windows 侧安装 WSL

在 PowerShell 中安装 Ubuntu WSL，然后用 Windows 上的终端打开 Ubuntu。

```powershell
wsl --install -d Ubuntu
```

字体需要单独安装在 Windows 中。请打开 [Maple Mono NF CN](https://github.com/subframe7536/maple-font) 的 GitHub 页面，在 Releases 下载并安装 `font-maple-mono-nf-cn` 对应的字体包。WSL 脚本不会安装 Linux 字体。

### WSL 侧：安装开发环境

进入 Ubuntu WSL 后执行：

```bash
sudo apt update
sudo apt install -y ca-certificates curl git
git clone <your-repo-url> ~/terminal-setup
cd ~/terminal-setup
bash setup.sh install
```

WSL 流程会：

- 使用 `apt` 安装 Linuxbrew 所需的系统编译依赖。
- 使用 Linuxbrew 安装 Zsh、Neovim、Go、fnm 和 CLI 工具，和普通 Linux 的工具版本保持一致。
- 安装 fnm、Node.js LTS、pnpm 和 bun。
- 安装 Oh My Zsh、插件、powerlevel10k 和 Neovim 配置。
- WSL 内不安装桌面终端和 Linux 字体。

完成后执行：

```bash
exec zsh
p10k configure
nvim
```

在 Ubuntu 中验证当前用户。

```bash
whoami
```

应该显示你在 WSL 中创建的 Linux 用户名。

## Ubuntu/Linux 前置依赖

WSL Ubuntu 和普通 Linux 都使用 Linuxbrew。WSL 运行脚本前只需要先准备仓库下载所需的 `curl`、`git` 和 `sudo`，脚本会自动安装 Linuxbrew 前置依赖：

```bash
sudo apt-get update
sudo apt-get install -y build-essential procps curl file git
```

Fedora：

```bash
sudo dnf group install development-tools
sudo dnf install procps-ng curl file
```

Arch Linux：

```bash
sudo pacman -S base-devel procps-ng curl file git
```

## macOS 前置依赖

先安装 Xcode Command Line Tools：

```bash
xcode-select --install
```

然后执行：

```bash
git clone <your-repo-url> ~/terminal-setup
cd ~/terminal-setup
bash setup.sh install
```

脚本会安装 Homebrew、开发工具、Codex cask 和 Maple Mono NF CN 字体。macOS 和普通 Linux 使用 Homebrew cask `font-maple-mono-nf-cn` 安装；字体安装失败只会显示警告，不会中断整个流程。

## gdirect（Google Drive）

`bash setup.sh install` 通过 [gdirect 官方 Homebrew tap](https://github.com/mizorewww/gdirect) 安装。macOS 15 及以上安装命令行工具和桌面版，x86_64 Ubuntu 和 WSL（glibc 2.35 及以上）只装命令行工具。已有的组件会保留。平台不支持或下载失败时，脚本会提示并继续装机。

新机器首次使用时，按[官方说明](https://github.com/mizorewww/gdirect/blob/main/docs/configuration/google-cloud.zh-CN.md)准备 Google 桌面应用 OAuth 客户端 JSON。在桌面版选择 **Import JSON file…**，或将下面的路径换成实际文件路径后登录。

```bash
gdirect login --client-secret "$HOME/Downloads/client_secret.json"
```

装机脚本不迁移账号授权，也不指定网卡。请将 OAuth 文件和登录数据保存在仓库外。交互卸载时选择移除 Homebrew 命令行工具会一并移除由其安装的 gdirect CLI，保留桌面版和账号数据。

## 仓库结构

```text
terminal-setup/
├── README.md
├── setup.sh
├── docs/
│   └── plans/
│       ├── 2026-03-26-terminal-setup-uninstall-design.md
│       └── 2026-03-26-terminal-setup-uninstall.md
├── lib/
│   └── common.sh
└── configs/
    ├── rex/
    │   └── init.lua
    └── zsh/
        └── .zshrc
```

## 安装参数

只支持以下命令：

```bash
bash setup.sh install
bash setup.sh uninstall
bash setup.sh --help
```

Go 代理默认配置为 `https://goproxy.cn,direct`。如需修改，在安装命令前设置环境变量：

```bash
GO111MODULE_VALUE=on \
GOPROXY_VALUE=https://proxy.golang.org,direct \
bash setup.sh install
```

## 卸载

```bash
bash setup.sh uninstall
```

卸载过程会逐项询问。WSL 中通过 `apt` 安装的系统依赖不会自动删除；如果需要删除它们，请使用 Ubuntu 自己的 `apt remove`。

查看命令帮助：

```bash
bash setup.sh --help
```

## What Gets Installed

- Homebrew on macOS and Linux/WSL
- Rex defaults in `~/.config/rex/init.lua` on macOS, only when missing
- Homebrew cask: Codex (`brew install --cask codex`) on macOS; Linux/WSL uses Homebrew formulae and does not install Linux casks
- Zsh, Oh My Zsh, and powerlevel10k
- Oh My Zsh plugins: `extract`, `zsh-autosuggestions`, `zsh-syntax-highlighting`
- Neovim plus your `yejunyu/mynvim` LazyVim config
- Go
- fnm + Node.js LTS
- pnpm installed globally through npm
- bun
- Modern CLI tools:
  - tree-sitter
  - bat
  - eza
  - fd
  - ripgrep
  - fzf
  - btop
  - zoxide
  - jq
  - lazygit
  - git-delta
  - yazi

## Notes

- The installer persists TUNA mirror variables for Homebrew in your shell profile files.
- It only updates existing shell profile files; if none exist, it creates `~/.zprofile` instead of creating every possible profile file.
- `HOMEBREW_CORE_GIT_REMOTE` is intentionally not set by default, matching the current TUNA guidance for modern brew installs.
- `setup.sh install` detects the operating system with `uname -s` and applies the correct macOS or Linux installation path.
- On macOS, font casks are installed one by one. If a single font is already present or its install fails, the installer prints a warning and continues.
- `setup.sh uninstall` is interactive. It can remove the unchanged Rex template, Neovim config, shell customizations, `bun`, `fnm`, Node runtimes, and brew-managed tools. WSL Ubuntu system packages are left in place.
- The shell setup enables `extract`, `zsh-autosuggestions`, and `zsh-syntax-highlighting`.
- The generated `.zshrc` bootstraps Homebrew/Linuxbrew `shellenv` where brew is used, so brew-installed commands are available even in non-login `zsh` shells. It also adds the WSL fnm directory to `PATH`.
- Uninstall preserves `zsh`, fonts, and Rex.app.
- When uninstall removes shell customizations, it restores your previous `.zshrc` if one was backed up; otherwise it writes a minimal fallback `.zshrc`.
- On Linux, font installation is best-effort: the installer bootstraps the two primary Nerd Fonts first, then warns if you still need extra CJK fallback fonts.
- On first launch after setup, run `p10k configure` to generate your own `~/.p10k.zsh`.
- On WSL, the installer uses Ubuntu `apt` only for system prerequisites, then installs development tools through Linuxbrew/Homebrew.
- On Linux, the installer installs Homebrew formulae `unzip` and `fontconfig`; macOS uses its separate Xcode Command Line Tools check.

## 卸载行为

`bash setup.sh uninstall` confirms each group separately:

- brew-managed packages on macOS/Linux/WSL
- shell customizations: `oh-my-zsh`, `powerlevel10k`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, and `.zshrc`
  If there was no pre-install `.zshrc` backup, uninstall writes a minimal fallback `.zshrc` instead of leaving the file absent.
- runtimes: `bun`, `fnm`, and installed Node versions
- On macOS, back up and remove `~/.config/rex/init.lua` only if it matches the template and you confirm. Custom files and symlinks are preserved.
- Neovim config: `~/.config/nvim`
- Homebrew/Linuxbrew itself on macOS/Linux/WSL; WSL keeps Ubuntu's system packages

What it keeps:

- `zsh`
- fonts
- Rex.app

## CLI Cheat Sheet

### Replaced commands

- `ls` -> `eza --icons --group-directories-first`
- `ll` -> `eza -la --icons --group-directories-first`
- `lt` -> `eza --tree --level=2 --icons`
- `cat` -> `bat`
- `find` -> `fd`
- `grep` -> `rg`
- `top` -> `btop`
- `lg` -> `lazygit`

### Most useful commands

```bash
bat README.md
eza -la --icons
fd tailwind src
rg "TODO|FIXME" .
z code
zi
y
lg
```

### fzf

- `Ctrl+R`: fuzzy search command history
- `Ctrl+T`: fuzzy search files
- `Alt+C`: fuzzy jump into directories

### yazi

Use the `y` shell function instead of calling `yazi` directly. It syncs the last directory back to your shell:

```bash
y
y ~/Downloads
```

## Rex 默认快捷键（macOS）

| 快捷键 | 操作 |
| --- | --- |
| `Cmd+K` | 打开会话选择器 |
| `Cmd+T` | 新建标签页 |
| `Cmd+D` | 向右分屏 |
| `Shift+Cmd+D` | 向下分屏 |
| `Option+Cmd+方向键` | 切换窗格 |
| `Shift+Cmd+Enter` | 切换窗格缩放 |
| `Shift+Cmd+P` | 打开命令面板 |

## Neovim Quick Commands

- `:Lazy`
  Open plugin manager UI
- `:Lazy sync`
  Install or sync plugins
- `:Lazy update`
  Update plugins
- `:Mason`
  Manage LSPs, formatters, and debuggers
- `:LspInfo`
  Show active LSP clients for current buffer
- `:ConformInfo`
  Show formatter status
- `:checkhealth`
  Run Neovim health checks

Your current LazyVim config already enables:

- `lazyvim.plugins.extras.lang.go`
- `lazyvim.plugins.extras.lang.typescript`
- `lazyvim.plugins.extras.lang.tailwind`

That means Go, TS/TSX, and Tailwind support are already wired on the Neovim side; the main remaining job is installing the external toolchains.

## Go Development Environment

The setup scripts install `go` via Homebrew/Linuxbrew on macOS/Linux/WSL.
During install, they also run:

```bash
go env -w GO111MODULE=on
go env -w GOPROXY=https://goproxy.cn,direct
```

You can override these defaults before install:

```bash
GO111MODULE_VALUE=on GOPROXY_VALUE=https://goproxy.cn,direct bash setup.sh install
```

Verify:

```bash
go version
```

Create a minimal Go project:

```bash
mkdir hello-go
cd hello-go
go mod init example/hello-go
cat > main.go <<'EOF'
package main

import "fmt"

func main() {
    fmt.Println("hello go")
}
EOF

go run .
```

Open it in Neovim:

```bash
nvim main.go
```

Then check:

```vim
:checkhealth
:Mason
:LspInfo
```

If `gopls` is missing, install it from `:Mason`.

## React + TSX + Tailwind Development Environment

The setup scripts install Node LTS via `fnm` and install `pnpm` globally, so you can start a React + TypeScript project with Vite immediately.

Create the project:

```bash
npm create vite@latest my-react-app -- --template react-ts
cd my-react-app
npm install
```

Add Tailwind using the current Vite plugin flow:

```bash
npm install tailwindcss @tailwindcss/vite
```

Update `vite.config.ts`:

```ts
import { defineConfig } from "vite"
import react from "@vitejs/plugin-react"
import tailwindcss from "@tailwindcss/vite"

export default defineConfig({
  plugins: [react(), tailwindcss()],
})
```

Import Tailwind in `src/index.css`:

```css
@import "tailwindcss";
```

Start the dev server:

```bash
npm run dev
```

Open the app code:

```bash
nvim src/App.tsx
```

Then check:

```vim
:checkhealth
:Mason
:LspInfo
```

If TypeScript or Tailwind language servers are missing, install them from `:Mason`.

## Bun

The setup scripts install bun with its official installer.

Basic checks:

```bash
bun --version
bun install
bun run dev
```
