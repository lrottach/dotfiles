#!/usr/bin/env bash
# Set up a Mac from this repo. Requires Homebrew. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

# Packages and apps
brew bundle --file=Brewfile

# Link every package into ~ (options in .stowrc)
stow */

# Fish plugins listed in fish_plugins
fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update'

# Fish as login shell
fish_path="$(brew --prefix)/bin/fish"
if ! grep -qx "$fish_path" /etc/shells; then
    echo "$fish_path" | sudo tee -a /etc/shells >/dev/null
fi
if [ "$(dscl . -read ~ UserShell | awk '{print $2}')" != "$fish_path" ]; then
    chsh -s "$fish_path"
fi
