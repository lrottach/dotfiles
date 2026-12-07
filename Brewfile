# Everything this setup installs. After `brew install`, add the package here.
# Check for drift: brew bundle cleanup --file=~/.dotfiles/Brewfile

tap "hashicorp/tap"

# Shell
brew "fish"
brew "starship"
brew "atuin"
brew "zoxide"
brew "fastfetch"

# Tools
brew "stow"
brew "gh"
brew "helix"
brew "hashicorp/tap/terraform", trusted: true
brew "terragrunt"

# Apps (macOS only)
if OS.mac?
  cask "ghostty"
  cask "zed"
  cask "font-jetbrains-mono-nerd-font"
end
