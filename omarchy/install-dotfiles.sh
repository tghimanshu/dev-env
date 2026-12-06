#!/usr/bin/env bash

REPO_URL="git@github.com:tghimanshu/dotfiles.git"
REPO_NAME="$HOME/personal/dotfiles/"

is_stow_installed() {
  pacman -Qi "stow" &> /dev/null
}

add_ctrl_f() {
    if [[ -f $HOME/.zshrc ]]; then
        grep -qF "bindkey -s '^f' 'tmux-sessionizer^M'" ~/.zshrc || echo "bindkey -s '^f' 'tmux-sessionizer^M'" >>~/.zshrc
    fi
    if [[ -f $HOME/.bashrc ]]; then
        grep -qF "bind '\"\\C-f\":\"tmux-sessionizer\\n\"'" ~/.bashrc || echo "bind '\"\\C-f\":\"tmux-sessionizer\\n\"'" >>~/.bashrc
    fi

}
add_to_path() {
    if [[ -f $HOME/.zshrc ]]; then
        grep -qF "export PATH=\$PATH:$1" ~/.zshrc || echo "export PATH=\$PATH:$1" >>~/.zshrc
    fi
    if [[ -f $HOME/.bashrc ]]; then
        grep -qF "export PATH=\$PATH:$1" ~/.bashrc || echo "export PATH=\$PATH:$1" >>~/.bashrc
    fi
}


if ! is_stow_installed; then
  echo "Install stow first"
  exit 1
fi

cd ~

# Check if the repository already exists
if [ -d "$REPO_NAME" ]; then
  echo "Repository '$REPO_NAME' already exists. Skipping clone"
else
  git clone "$REPO_URL" $REPO_NAME
fi

# Install TPM (TMUX Plugin Manager)
# Correct target is ~/.local/share/tmux/plugins/tpm — not ~/.local/share/tmux
TPM_DIR="$HOME/.local/share/tmux/plugins/tpm"
if [ -d "$TPM_DIR" ]; then
    echo "TPM already installed at $TPM_DIR — skipping clone."
else
    mkdir -p "$(dirname "$TPM_DIR")"
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

# Proceed if the repo is present (cloned above or already existed)
if [ -d "$REPO_NAME" ]; then
  echo "removing old configs"
  # rm -rf ~/.config/nvim ~/.config/starship.toml ~/.local/share/nvim/ ~/.cache/nvim/ ~/.config/ghostty/config
  mkdir -p ~/.config/backup/
  # Only back up real directories/files — skip if already a stow symlink (idempotent on re-run)
  { [ -e ~/.config/nvim ]     && [ ! -L ~/.config/nvim ]     && mv ~/.config/nvim     ~/.config/backup/nvim.backup; } 2>/dev/null || true
  { [ -e ~/.config/tmux ]     && [ ! -L ~/.config/tmux ]     && mv ~/.config/tmux     ~/.config/backup/tmux.backup; } 2>/dev/null || true
  { [ -e ~/.config/hypr ]     && [ ! -L ~/.config/hypr ]     && mv ~/.config/hypr     ~/.config/backup/hypr.backup; } 2>/dev/null || true
  { [ -e ~/.config/waybar ]   && [ ! -L ~/.config/waybar ]   && mv ~/.config/waybar   ~/.config/backup/waybar.backup; } 2>/dev/null || true
  { [ -e ~/.gitconfig ]       && [ ! -L ~/.gitconfig ]       && mv ~/.gitconfig       ~/.config/backup/gitconfig.backup; } 2>/dev/null || true

  cd "$REPO_NAME"
  # stow zshrc
  # stow ghostty
  stow -R -t ~ tmux
  stow -R -t ~ nvim
  stow -R -t ~ zsh
  stow -R -t ~ ohmyposh
  # stow starship
  stow -R -t ~ local
  stow -R -t ~ git
  stow -R -t ~ hypr
  stow -R -t ~ waybar
  stow -R -t ~ notes

  add_to_path "$HOME/.local/scripts"
  add_ctrl_f

else
  echo "Failed to clone the repository."
  exit 1
fi
