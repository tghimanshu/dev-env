#!/bin/env bash

# Install life management tools
yay -S --noconfirm --needed nb buku

# 3. Point nb at your brain
nb env set NB_DIR ~/personal/notes
nb env set NB_DEFAULT_EXTENSION md
nb env set EDITOR nvim
