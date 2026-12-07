# dotfiles

Setup for macOS and Ubuntu: fish, starship, atuin, git and helix everywhere, plus ghostty and zed on macOS. Linked with [GNU Stow](https://www.gnu.org/software/stow/), packages from [Homebrew](https://brew.sh) on both systems.

## Setup

Needs `git` and `curl`, and a user with `sudo`.

```sh
git clone https://github.com/lrottach/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

This installs Homebrew if missing (on Ubuntu with its apt prerequisites), installs everything in the `Brewfile` (apps only on macOS), on Ubuntu also the .NET SDK (Ubuntu's .NET backports PPA) and PowerShell (Microsoft's package repository), links the packages into `~`, installs the fish plugins and makes fish the login shell. It is safe to re-run.

When it finishes, open a new terminal or SSH session to land in fish (the script prints the full path if you want to start it right away).

If a config file already exists where a link should go (e.g. `~/.gitconfig`), stow stops without changing anything: move the file aside and run the script again.

## Day to day

- **New tool:** `brew install <name>`, then add it to the `Brewfile`. `brew bundle cleanup --file=~/.dotfiles/Brewfile` lists anything installed but not listed.
- **New config:** create `<package>/` mirroring the path under `~` (e.g. `foo/.config/foo/config.toml`), run `stow <package>` from `~/.dotfiles`, and add it to the package list in `bootstrap.sh`.
- **New .NET version:** bump `dotnet_version` at the top of the Ubuntu section in `bootstrap.sh` and re-run it.
- **Edit config:** edit the file in place; it is a symlink into this repo.
- **Machine-specific fish settings:** put them in `~/.config/fish/config.local.fish` (not tracked).

`.stowrc` sets the target to `~` and links files one by one, so apps never write into the repo.
