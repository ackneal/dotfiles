# dotfiles

Personal development environment configuration managed as symlinks.

## Installation

```sh
git clone https://github.com/ackneal/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

`install.sh` handles the full setup:

- Installs brew packages: `fd`, `fzf`
- Enables fzf key bindings (`Ctrl+R`, `Ctrl+T`, `Alt+C`) and tab completion
- Appends `bootstrap.sh` to `~/.zshrc` (idempotent)
- Symlinks configs:
  - `gitconfig` → `~/.gitconfig`
  - `vimrc` → `~/.vimrc`
  - `vscode/settings.json` → `~/Library/Application Support/Code/User/settings.json`
  - `vscode/keybindings.json` → `~/Library/Application Support/Code/User/keybindings.json`
  - `opencode/AGENTS.md` → `~/.config/opencode/AGENTS.md`
  - `opencode/opencode.json` → `~/.config/opencode/opencode.json`
- Sets opencode provider to `github-copilot`

After installation, restart your shell or run `source ~/.zshrc`.

## opencode

Switch AI provider at any time:

```sh
opencode-switch github-copilot
opencode-switch anthropic
```
