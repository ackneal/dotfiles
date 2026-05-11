#!/bin/bash
set -e

DOTFILES="$( cd "$(dirname "$0")" && pwd )"

# ── Homebrew tools ────────────────────────────────────────────────────────────
echo "› Installing brew packages..."
brew install fd fzf
# brew install universal-ctags  # required by vim-gutentags, install if using vimrc

"$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc || true

# ── zsh bootstrap ─────────────────────────────────────────────────────────────
echo "› Setting up zsh bootstrap..."
if ! grep -qF "source $DOTFILES/bootstrap.sh" ~/.zshrc; then
  echo "source $DOTFILES/bootstrap.sh" >> ~/.zshrc
fi

# ── Symlinks: flat files ──────────────────────────────────────────────────────
echo "› Linking config files..."
ln -sf "$DOTFILES/gitconfig" ~/.gitconfig
ln -sf "$DOTFILES/vimrc"    ~/.vimrc

# ── Symlinks: vscode/ → ~/Library/Application Support/Code/User/ ─────────────
VSCODE_DIR="$HOME/Library/Application Support/Code/User"
mkdir -p "$VSCODE_DIR"
ln -sf "$DOTFILES/vscode/settings.json"    "$VSCODE_DIR/settings.json"
ln -sf "$DOTFILES/vscode/keybindings.json" "$VSCODE_DIR/keybindings.json"

# ── Symlinks: opencode/ → ~/.config/opencode/ ────────────────────────────────
mkdir -p ~/.config/opencode
ln -sf "$DOTFILES/opencode/AGENTS.md"       ~/.config/opencode/AGENTS.md
ln -sf "$DOTFILES/opencode/opencode.json"   ~/.config/opencode/opencode.json

echo "› Switching opencode provider to github-copilot..."
zsh -c "source '$DOTFILES/opencode.zsh' && opencode-switch github-copilot"

echo ""
echo "✓ Done. Restart your shell or run: source ~/.zshrc"
