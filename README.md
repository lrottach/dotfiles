# dotfiles

macOS setup: fish, starship, atuin, git, helix, ghostty and zed, linked with [GNU Stow](https://www.gnu.org/software/stow/).

## Setup

Requires [Homebrew](https://brew.sh).

```sh
git clone https://github.com/lrottach/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

This installs everything in the `Brewfile`, links all packages into `~`, installs the fish plugins and makes fish the login shell. It is safe to re-run.

## Day to day

- **New tool:** `brew install <name>`, then add it to the `Brewfile`. `brew bundle cleanup --file=~/.dotfiles/Brewfile` lists anything installed but not listed.
- **New config:** create `<package>/` mirroring the path under `~` (e.g. `foo/.config/foo/config.toml`), then run `stow <package>` from `~/.dotfiles`.
- **Edit config:** edit the file in place; it is a symlink into this repo.

`.stowrc` sets the target to `~` and links files one by one, so apps never write into the repo.
