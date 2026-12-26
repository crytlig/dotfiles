# List justfile targets
default:
  just -l

# Sync stow
stow:
    stow --verbose --target=$HOME --restow .

# Install tools from mise config
mise:
    mise install

# Upgrade mise tools to latest
mise-upgrade:
    mise upgrade

# macOS defaults
# mru-spaces: MRU Space reordering breaks dinky's workspace numbering
# usesNewQuickSwitcher: Go to Anything (cmd+p) is unavailable without it on Rex 1.0.2
macos:
    defaults write com.apple.dock mru-spaces -bool false
    killall Dock
    defaults write com.superlogical.rex Workspace.experiments.usesNewQuickSwitcher -bool true

# Brew installation files for mac
brew:
    brew bundle --file=./brewfile
    brew services restart sketchybar

# Clean brew packages
brew-clean:
    brew cleanup --prune=all

