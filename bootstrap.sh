#!/usr/bin/env bash
# Set up a Mac or Ubuntu machine from this repo. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

packages=(fish starship atuin git helix)
if [ "$(uname)" = Darwin ]; then
    packages+=(ghostty zed)
fi

# Ubuntu: Homebrew prerequisites, .NET SDK and PowerShell (Microsoft's recommended apt sources)
if [ "$(uname)" = Linux ]; then
    dotnet_version=11.0 # latest GA .NET; bump when a new version ships

    sudo apt-get update
    sudo apt-get install -y build-essential procps curl file git software-properties-common

    # .NET: Ubuntu's .NET backports PPA
    sudo add-apt-repository -y ppa:dotnet/backports

    # PowerShell: Microsoft package repository
    if ! dpkg -s packages-microsoft-prod >/dev/null 2>&1; then
        ubuntu_version="$(. /etc/os-release && echo "$VERSION_ID")"
        deb="$(mktemp --suffix=.deb)"
        curl -fsSL "https://packages.microsoft.com/config/ubuntu/$ubuntu_version/packages-microsoft-prod.deb" -o "$deb"
        sudo dpkg -i "$deb"
        rm "$deb"
    fi

    # Never take .NET from the Microsoft repository (avoids package mix-ups)
    printf 'Package: dotnet* aspnet* netstandard*\nPin: origin "packages.microsoft.com"\nPin-Priority: -10\n' |
        sudo tee /etc/apt/preferences.d/dotnet-microsoft >/dev/null

    sudo apt-get update
    sudo apt-get install -y "dotnet-sdk-$dotnet_version"
    if [ "$(dpkg --print-architecture)" = amd64 ]; then
        sudo apt-get install -y powershell
    else
        echo "Skipping PowerShell: Microsoft's apt repository only has it for x64"
    fi
fi

# Homebrew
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

# Link packages into ~ (options in .stowrc); -R also removes links to files deleted from the repo
stow -R "${packages[@]}"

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
