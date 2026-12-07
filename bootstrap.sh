#!/usr/bin/env bash
# Set up a Mac or Ubuntu machine from this repo. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

packages=(fish starship atuin git helix)
if [ "$(uname)" = Darwin ]; then
    packages+=(ghostty zed)
fi

# Homebrew (and its prerequisites on Ubuntu)
if [ "$(uname)" = Linux ]; then
    sudo apt-get update
    sudo apt-get install -y build-essential procps curl file git
fi
if ! command -v brew >/dev/null; then
    for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        [ -x "$brew" ] && break
    done
    if [ ! -x "$brew" ]; then
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
            [ -x "$brew" ] && break
        done
    fi
    eval "$("$brew" shellenv bash)"
fi

# Packages and apps
brew bundle --file=Brewfile

# Link packages into ~ (options in .stowrc)
stow "${packages[@]}"

# Fish plugins listed in fish_plugins
fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update'

# Fish as login shell
fish_path="$(brew --prefix)/bin/fish"
if ! grep -qx "$fish_path" /etc/shells; then
    echo "$fish_path" | sudo tee -a /etc/shells >/dev/null
fi
if [ "$(uname)" = Darwin ]; then
    current_shell="$(dscl . -read ~ UserShell | awk '{print $2}')"
else
    current_shell="$(getent passwd "$USER" | cut -d: -f7)"
fi
if [ "$current_shell" != "$fish_path" ]; then
    sudo chsh -s "$fish_path" "$USER"
fi

echo
echo "Done. Open a new session, or start fish now with: exec $fish_path"
