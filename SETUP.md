# Life OS — Setup Guide & Testing Reference

Everything in this setup is version-controlled across two repos:

| Repo | Purpose |
|------|---------|
| `~/personal/dotfiles` | Config files (stowed to `~` via GNU Stow) |
| `~/personal/dev-env` | Install scripts (idempotent, re-runnable anytime) |

---

## Directory Map

```
~/personal/
├── dotfiles/                   ← GNU Stow packages (configs)
│   ├── nvim/                   → ~/.config/nvim/
│   ├── tmux/                   → ~/.config/tmux/
│   ├── zsh/                    → ~/.zshrc
│   ├── notes/                  → ~/personal/notes/
│   ├── ohmyposh/               → ~/.config/ohmyposh/
│   └── local/                  → ~/.local/scripts/
│
└── dev-env/omarchy/            ← Install scripts
    ├── master.sh               ← Run everything at once
    ├── install-dotfiles.sh     ← Clone dotfiles + stow all packages
    ├── install-dev-tools.sh    ← CLI tools (lazygit, gh, clang, anki...)
    ├── install-yazi.sh         ← Yazi file manager + deps (fd, rg, fzf, zoxide)
    ├── install-ollama.sh       ← Ollama (local LLMs) + Open WebUI
    ├── install-ghostty.sh      ← Ghostty terminal
    ├── install-stow.sh         ← GNU Stow
    ├── install-zsh.sh          ← Zsh
    ├── install-lua.sh          ← Lua + luarocks
    ├── install-rust.sh         ← Rust toolchain
    ├── install-rclone.sh       ← rclone (Google Drive mount)
    ├── install-oh-my-posh.sh   ← Oh My Posh prompt
    └── set-shell.sh            ← Set zsh as default shell
```

---

## Fresh Machine Setup

```bash
# 1. Clone dev-env
git clone git@github.com:tghimanshu/dev-env.git ~/personal/dev-env

# 2. Run master (installs everything + stows dotfiles)
cd ~/personal/dev-env/omarchy
sh master.sh
```

That's it. Every script is idempotent — safe to re-run anytime.

---

## Individual Scripts — What They Do & How to Test

---

### 1. Neovim Config (`dotfiles/nvim/`)

**What changed from your original:**

| File | Change |
|------|--------|
| `obsidian.lua` | Fully enabled — vault at `~/notes`, all note keymaps under `<leader>n`, LeetCode daily fetcher wired |
| `alpha.lua` | Added Notes shortcuts on dashboard, rotating dev quotes as footer |
| `misc.lua` | Fixed duplicate `scrollEOF`, enabled `flash.nvim` (`<leader>j/J`), added `yazi.nvim` (`<leader>Y`) |
| `lsp.lua` | Removed `copilot` from LSP servers (it's not an LSP), replaced `pylsp` → `basedpyright` + `ruff`, added `marksman` (markdown), `bashls` |

**Apply:**
```bash
cd ~/personal/dotfiles
stow -t ~ nvim
```

**Test:**
```bash
nvim                          # open dashboard — check new buttons + quote footer
<leader>nd                    # open today's daily note (needs obsidian.nvim installed)
<leader>j                     # flash jump (type a 2-char target)
<leader>Y                     # open yazi file manager (needs yazi installed)
:Mason                        # verify basedpyright, ruff, marksman, bashls are listed
:Lazy                         # verify obsidian.nvim, flash.nvim, yazi.nvim are loaded
```

**Notes vault structure (stowed from `dotfiles/notes/`):**
```
~/personal/notes/
├── daily/       ← daily notes (one per day)
├── projects/    ← one note per project
├── learning/    ← one note per topic
├── dsa/         ← LeetCode / algorithm notes
├── ai/          ← LLM / ML experiment notes
├── systems/     ← C/C++, OS, systems notes
└── templates/   ← daily_template.md, project_template.md, learning_template.md
```

> Note: obsidian.nvim workspace path should point to `~/personal/notes` in `obsidian.lua`

---

### 2. Ollama + Open WebUI (`install-ollama.sh`)

**What it is:** Run LLMs locally on your laptop. 100% private, no API keys, no cost. Open WebUI gives you a ChatGPT-like browser interface talking to your local models.

**Install:**
```bash
sh ~/personal/dev-env/omarchy/install-ollama.sh
```

**Test:**
```bash
# CLI
ollama list                           # see pulled models
ollama run qwen2.5-coder:7b           # chat in terminal (Ctrl+D to exit)
ollama run qwen2.5-coder:7b "explain recursion in C"

# Web UI
xdg-open http://localhost:3000        # Open WebUI in browser

# Pull more models (all free)
ollama pull llama3.2                  # Meta's Llama — great general model
ollama pull mistral                   # Mistral 7B — fast, good reasoning
ollama pull nomic-embed-text          # embeddings model for RAG projects
```

**Use inside Neovim (avante.nvim):**
```lua
-- In your copilot.lua, you can switch avante provider to ollama:
provider = 'ollama',
providers = {
  ollama = { model = 'qwen2.5-coder:7b' }
}
```

---

### 3. Yazi File Manager (`install-yazi.sh`)

**What it is:** A blazing fast terminal file manager with image previews, archive browsing, and native Neovim integration.

**Install:**
```bash
sh ~/personal/dev-env/omarchy/install-yazi.sh
```

**Test:**
```bash
yazi                                  # open in terminal
# Navigate: hjkl or arrow keys
# Open file: Enter
# Quit: q

# Inside Neovim (after stowing dotfiles):
# <leader>Y   → open yazi at current file
# <leader>fy  → open yazi at cwd
```

---

### 4. Dev Tools (`install-dev-tools.sh`)

Installs: `lazygit`, `gh` (GitHub CLI), `clang`, `lldb`, `cmake`, `stylua`, `anki`, `nodejs`, `npm`, `python-pip`

**Install:**
```bash
sh ~/personal/dev-env/omarchy/install-dev-tools.sh
```

**Test:**
```bash
lazygit                               # git TUI (run inside any git repo)
gh auth login                         # authenticate GitHub CLI
gh repo list                          # list your repos
clangd --version                      # C/C++ LSP
stylua --version                      # Lua formatter
anki                                  # open Anki flashcards app
```

---

## Quick Reference — All Keymaps Added

### Neovim — Notes (`<leader>n`)

| Keymap | Action |
|--------|--------|
| `<leader>nd` | Open today's daily note |
| `<leader>ny` | Open yesterday's note |
| `<leader>nm` | Open tomorrow's note |
| `<leader>nn` | Create new note |
| `<leader>nf` | Search notes (full-text grep) |
| `<leader>no` | Quick switch note (fuzzy) |
| `<leader>nb` | Show backlinks |
| `<leader>nt` | Browse by tag |
| `<leader>nl` | Show links in current note |
| `<leader>ni` | Insert template |
| `<leader>nk` | Link to existing note |
| `<leader>nDd` | Fetch today's LeetCode daily → create note in `dsa/` |

### Neovim — Navigation

| Keymap | Action |
|--------|--------|
| `<leader>j` | Flash jump (2-char label anywhere on screen) |
| `<leader>J` | Flash Treesitter jump |
| `<leader>Y` | Open Yazi at current file |
| `<leader>fy` | Open Yazi at cwd |

### Neovim — Git (new additions)

| Keymap | Action |
|--------|--------|
| `<leader>gs` | Git status (fugitive) |
| `<leader>gd` | Git diff split |
| `<leader>gb` | Git blame |

---

## Re-applying After Any Change

```bash
# After editing any dotfile:
cd ~/personal/dotfiles
git add .
git commit -m "your message"
git push

# After adding a new stow package:
cd ~/personal/dotfiles
stow -t ~ <package-name>

# Full nuclear reset (fresh machine or something broke):
cd ~/personal/dev-env/omarchy
sh master.sh
```
