#!/usr/bin/env bash
# Bootstrap a Mac from zero: Homebrew, every package in ./Brewfile, dotfiles
# via stow, tmux plugins and nvim plugins. Safe to re-run at any time.
set -uo pipefail

DOTFILES="${DOTFILES:-$HOME/personal/dotfiles}"
DOTFILES_REPO="git@github.com:tghimanshu/dotfiles.git"
STOW_PACKAGES=(zsh git nvim tmux local ohmyposh ghostty aerospace)
TPM_DIR="$HOME/.local/share/tmux/plugins/tpm"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

dry=0
skip_brew=0

usage() {
    cat <<EOF
Usage: $(basename "$0") [--dry] [--no-brew]

  --dry       print what would run, change nothing
  --no-brew   skip 'brew bundle' (just relink dotfiles + plugins)

Keeping the Brewfile current:
  brew bundle dump --file=$HERE/Brewfile --force   # snapshot what's installed
  brew bundle cleanup --file=$HERE/Brewfile        # list what's NOT in it (--force to remove)
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry) dry=1 ;;
        --no-brew) skip_brew=1 ;;
        -h | --help) usage; exit 0 ;;
        *) echo "unknown option: $1"; usage; exit 1 ;;
    esac
    shift
done

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
run() {
    printf '  → %s\n' "$*"
    [[ $dry == 1 ]] || "$@"
}
failed=()

step "Xcode command line tools"
if ! xcode-select -p &>/dev/null; then
    run xcode-select --install
    echo "  Finish the installer popup, then re-run this script."
    exit 0
fi
echo "  already installed"

step "Homebrew"
if ! command -v brew &>/dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
    run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
command -v brew &>/dev/null && echo "  $(brew --version | head -1)"

if [[ $skip_brew == 0 ]]; then
    step "brew bundle ($HERE/Brewfile)"
    run brew bundle --file="$HERE/Brewfile" || failed+=("brew bundle")
fi

step "Dotfiles ($DOTFILES)"
if [[ ! -d "$DOTFILES/.git" ]]; then
    run mkdir -p "$(dirname "$DOTFILES")"
    run git clone "$DOTFILES_REPO" "$DOTFILES" || failed+=("clone dotfiles")
else
    echo "  already cloned"
fi

step "stow: ${STOW_PACKAGES[*]}"
for pkg in "${STOW_PACKAGES[@]}"; do
    # --restow is idempotent; a real (non-symlink) file in the way makes stow
    # refuse that package instead of overwriting it.
    run stow --dir "$DOTFILES" --target "$HOME" --restow "$pkg" ||
        failed+=("stow $pkg (move the conflicting file in ~ aside and re-run)")
done

step "tmux plugins (TPM)"
if [[ ! -d "$TPM_DIR" ]]; then
    run git clone https://github.com/tmux-plugins/tpm "$TPM_DIR" || failed+=("clone tpm")
fi
[[ -x "$TPM_DIR/bin/install_plugins" ]] && { run "$TPM_DIR/bin/install_plugins" || failed+=("tpm install"); }

step "neovim plugins (lazy.nvim)"
if command -v nvim &>/dev/null; then
    run nvim --headless "+Lazy! sync" +qa || failed+=("nvim Lazy sync")
fi

step "macOS defaults"
# instant window resizes (AeroSpace tiling otherwise animates every window); keeps other animations
run defaults write -g NSWindowResizeTime -float 0.001

step "Done"
if [[ ${#failed[@]} -gt 0 ]]; then
    printf '  \033[1;31mneeds attention:\033[0m\n'
    printf '    - %s\n' "${failed[@]}"
    exit 1
fi
echo "  All good. Open a new terminal to pick up the shell config."
