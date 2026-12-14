#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$ROOT_DIR/configs/zsh/.zshrc"

grep -qxF "alias vi='nvim'" "$TARGET"
grep -qxF "alias vim='nvim'" "$TARGET"

echo "zsh nvim aliases test passed"
